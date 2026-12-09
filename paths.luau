--!strict
-- Link URLs to paths, and paths on another host to this Mac's copy of them. Pure: no `tern` here,
-- so `luau test/paths.test.luau` runs it.

local paths = {}

local function decode(s: string): string
	return (s:gsub("%%(%x%x)", function(h: string): string
		return string.char(tonumber(h, 16) :: number)
	end))
end

-- The path a link names, or nil for a non-file URL. A relative path resolves against `cwd`.
function paths.link_path(url: string, cwd: string?): string?
	local p: string
	if url:sub(1, 7):lower() == "file://" then
		-- file://HOST/path: the host part (empty, localhost or a Mac's name) is dropped.
		local rest = url:sub(8)
		local slash = rest:find("/", 1, true)
		if not slash then
			return nil
		end
		p = decode((rest:sub(slash):gsub("[?#].*$", "")))
	elseif url:match("^tern%-[%w%-]+:") or paths.split_line(url):match("^%a[%w+.-]*:") then
		-- http:, mailto:, tern-<plugin>:, … A bare path never has a scheme; `app.ts:42` is a path
		-- with a line, so the scheme test looks at what is left without one.
		return nil
	else
		p = url
	end
	if p == "" then
		return nil
	end
	if p:sub(1, 1) ~= "/" and p:sub(1, 1) ~= "~" then
		if not cwd or cwd == "" then
			return nil
		end
		p = (cwd:gsub("/+$", "")) .. "/" .. p
	end
	return p
end

-- `p` without a trailing `:LINE[:COL]`, and that suffix (`""` when there is none).
function paths.split_line(p: string): (string, string)
	local base, suffix = p:match("^(.-)(:%d+:%d+)$")
	if not base then
		base, suffix = p:match("^(.-)(:%d+)$")
	end
	if base and base ~= "" then
		return base, suffix :: string
	end
	return p, ""
end

-- The home directory a path of this machine starts with (`/Users/NAME`, `/home/NAME`).
function paths.home_of(p: string): string?
	return p:match("^(/Users/[^/]+)/") or p:match("^(/home/[^/]+)/")
end

-- An absolute path with `.`, `..` and repeated `/` worked out by its text alone (no symlinks), a
-- trailing `/` kept; nil when `..` climbs above the root.
function paths.normalize(p: string): string?
	local parts: { string } = {}
	for part in p:gmatch("[^/]+") do
		if part == ".." then
			if #parts == 0 then
				return nil
			end
			table.remove(parts)
		elseif part ~= "." then
			table.insert(parts, part)
		end
	end
	local out = "/" .. table.concat(parts, "/")
	if #parts > 0 and p:sub(-1) == "/" then
		out ..= "/"
	end
	return out
end

-- A folder Syncthing keeps on every host: `remote` under the other host's home is `here` under
-- this one's (relative to each home, a trailing `/` optional).
export type Synced = { remote: string, here: string }

-- This Mac's copy of `p`, a path on another host, when it lies in one of the `synced` folders:
-- `home` is this Mac's home. Nil for a path outside them: another host's file of the same name
-- is not this one (its `~/.zshrc` is not ours). `..` is worked out first, so it cannot climb out
-- of a synced folder or a home.
function paths.to_local(p: string, home: string, synced: { Synced }): string?
	-- The line goes first, so `..:1` is a `..` like any other, and comes back on the result.
	local base, suffix = paths.split_line(p)
	local rest: string?
	if base:sub(1, 2) == "~/" then
		local n = paths.normalize(base:sub(2))
		rest = if n then n:sub(2) else nil
	elseif base:sub(1, 1) == "/" then
		local n = paths.normalize(base)
		rest = if n then n:match("^/Users/[^/]+/(.*)$") or n:match("^/home/[^/]+/(.*)$") else nil
	end
	if not rest then
		return nil
	end
	for _, s in synced do
		local folder = s.remote:gsub("/+$", "")
		local here = s.here:gsub("/+$", "")
		if folder ~= "" and here ~= "" and (rest == folder or rest:sub(1, #folder + 1) == folder .. "/") then
			return home .. "/" .. here .. rest:sub(#folder + 1) .. suffix
		end
	end
	return nil
end

return paths
