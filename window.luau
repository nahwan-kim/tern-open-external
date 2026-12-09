--!strict
-- ⌘-click on a link in an omp surface opens it outside Tern: an http(s) URL in the
-- default browser, a folder in FOLDER_APP, a file in its default app (`open`), a file link
-- with a line (`file.ts:42`) in LINE_EDITOR at that line. A link in a pane on a remote host
-- opens this Mac's copy when it lies in a SYNCED folder. A plain click, every other modifier,
-- other URL schemes (`tern-<plugin>:`, mailto:), remote links with no copy here and bare paths
-- Tern finds itself (they reach route.open without the modifiers) keep Tern's built-in handling.

local paths = require("./paths")

local FOLDER_APP = "QSpace Pro"

-- Opens `path:LINE[:COL]` at that line; `-g` is VS Code's flag for it (Cursor takes it too). A
-- Mac without it opens the file in its default app, line dropped.
local LINE_EDITOR = "/usr/local/bin/code"

-- Folders Syncthing keeps alike on our Macs, relative to each home: the other host's
-- `~/second-brain` is this Mac's `~/Documents/second-brain`. First match wins.
local SYNCED: { paths.Synced } = {
	{ remote = "projects/", here = "projects/" },
	{ remote = "second-brain/", here = "Documents/second-brain/" },
	{ remote = "Documents/second-brain/", here = "Documents/second-brain/" },
}

-- This Mac's home: $HOME, else the home the plugin's data folder lies under.
local env_home = (tern.getenv("HOME") or ""):gsub("/+$", "")
local HOME = if env_home ~= "" then env_home else paths.home_of(tern.plugin.data)

-- $1 path, $2 folder app, $3 line editor. `~` expands to this Mac's home; a trailing
-- :LINE[:COL] that names no file is the line to open at. A folder opens in Finder when this
-- Mac lacks the folder app (9ooniq-lab has no QSpace Pro). A file no app claims (`.luau`)
-- opens in the default text editor (`open -t`). Exit 3: nothing there.
local OPEN_SH = [[
p=$1
case $p in "~" | "~/"*) p=$HOME${p#"~"} ;; esac
line=
if [ ! -e "$p" ]; then
	q=$(printf '%s' "$p" | sed -E 's/(:[0-9]+){1,2}$//')
	[ -e "$q" ] || exit 3
	line=${p#"$q"}
	p=$q
fi
if [ -d "$p" ]; then open -a "$2" "$p" 2>/dev/null || exec open "$p"; exit 0; fi
if [ -n "$line" ] && [ -x "$3" ]; then exec "$3" -g "$p$line"; fi
open "$p" 2>/dev/null || exec open -t "$p"
]]

local function remote_pane(cx: WindowCx, pane: number): boolean
	for _, h in cx.hosts:list() do
		if h.kind == "remote" then
			for _, id in h.panes do
				if id == pane then
					return true
				end
			end
		end
	end
	return false
end

-- This Mac's copy of a remote pane's `path`, or nil when there is none (Tern then opens the
-- remote file itself).
local function local_copy(path: string): string?
	if not HOME then
		return nil
	end
	local here = paths.to_local(path, HOME, SYNCED)
	if not here then
		return nil
	end
	local base = paths.split_line(here)
	local ok, found = pcall(function(): boolean
		return tern.fs.exists(here) or tern.fs.exists(base)
	end)
	return if ok and found then here else nil
end

local function report(what: string)
	return function(r: ProcessResult, wcx: WindowCx?)
		if r.status == 0 or not wcx then
			return
		end
		if r.status == 3 then
			wcx:toast("error", "파일을 찾지 못했어요", what)
		else
			wcx:toast("error", "열지 못했어요", if r.stderr ~= "" then r.stderr else what)
		end
	end
end

tern.route.link(function(link: LinkRequest, cx: WindowCx): RouteDecision?
	local m = link.mods
	if not m.cmd or m.alt or m.shift or m.ctrl then
		return nil
	end
	if link.url:match("^[Hh][Tt][Tt][Pp][Ss]?://") then
		tern.process.run({ "/usr/bin/open", link.url }, { timeout_ms = 10000 }, report(link.url))
		return { handled = true }
	end
	local info = cx.session:pane(link.pane)
	local path = paths.link_path(link.url, if info then info.cwd else nil)
	if path and remote_pane(cx, link.pane) then
		path = local_copy(path)
	end
	if not path then
		return nil
	end
	tern.process.run(
		{ "/bin/sh", "-c", OPEN_SH, "sh", path, FOLDER_APP, LINE_EDITOR },
		{ timeout_ms = 10000 },
		report(path)
	)
	return { handled = true }
end)
