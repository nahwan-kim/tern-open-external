--!strict
-- Run: luau test/paths.test.luau
local paths = require("../paths")

local failed = 0
local function eq(name: string, got: any, want: any)
	if got ~= want then
		failed += 1
		print(`FAIL {name}: got {tostring(got)}, want {tostring(want)}`)
	end
end

local SYNCED: { paths.Synced } = {
	{ remote = "projects/", here = "projects/" },
	{ remote = "second-brain/", here = "Documents/second-brain/" },
}
local HOME = "/Users/hwan"

-- link_path
eq("file url", paths.link_path("file:///Users/lab/a%20b.md", nil), "/Users/lab/a b.md")
eq("file url host and fragment", paths.link_path("file://lab.local/x/y.ts#L3", nil), "/x/y.ts")
eq("web link", paths.link_path("https://example.com", nil), nil)
eq("relative", paths.link_path("src/a.ts:4", "/Users/lab/projects/p/"), "/Users/lab/projects/p/src/a.ts:4")
eq("relative without cwd", paths.link_path("src/a.ts", ""), nil)

-- split_line
local base, line = paths.split_line("/a/b.ts:42:7")
eq("line and col base", base, "/a/b.ts")
eq("line and col", line, ":42:7")
base, line = paths.split_line("/a/b.ts:42")
eq("line base", base, "/a/b.ts")
eq("line", line, ":42")
base, line = paths.split_line("/a/b.ts")
eq("no line", line, "")
eq("no line base", base, "/a/b.ts")

-- home_of
eq("home of plugin data", paths.home_of("/Users/hwan/Library/Application Support/Tern/plugin-data/x"), "/Users/hwan")
eq("home of linux", paths.home_of("/home/lab/.local"), "/home/lab")
eq("no home", paths.home_of("/tmp/x"), nil)

-- to_local
eq("lab project", paths.to_local("/Users/lab/projects/toy/a.ts:3", HOME, SYNCED), "/Users/hwan/projects/toy/a.ts:3")
eq("tilde project", paths.to_local("~/projects/toy/", HOME, SYNCED), "/Users/hwan/projects/toy/")
eq("projects folder itself", paths.to_local("/Users/lab/projects", HOME, SYNCED), "/Users/hwan/projects")
eq("second brain", paths.to_local("/Users/lab/second-brain/index.md", HOME, SYNCED), "/Users/hwan/Documents/second-brain/index.md")
eq("unsynced dotfile", paths.to_local("/Users/lab/.zshrc", HOME, SYNCED), nil)
eq("prefix only", paths.to_local("/Users/lab/projects-old/a", HOME, SYNCED), nil)
eq("outside home", paths.to_local("/tmp/projects/a", HOME, SYNCED), nil)

-- `..` is worked out before matching: it cannot climb out of a synced folder or a home.
eq("dotdot out of projects", paths.to_local("/Users/lab/projects/toy/../../.zshrc", HOME, SYNCED), nil)
eq("dotdot in tilde", paths.to_local("~/projects/../../../System/x.app", HOME, SYNCED), nil)
eq("dotdot as user name", paths.to_local("/Users/../projects/a.ts", HOME, SYNCED), nil)
eq("dotdot across synced folders",
	paths.to_local("/Users/lab/second-brain/notes/../../projects/toy/a.ts", HOME, SYNCED),
	"/Users/hwan/projects/toy/a.ts")
eq("dotdot with a line", paths.to_local("/Users/lab/projects/..:1", HOME, SYNCED), nil)
eq("dotdot with line and col in tilde", paths.to_local("~/projects/..:1:2", HOME, SYNCED), nil)
eq("dotdot inside with a line",
	paths.to_local("/Users/lab/projects/a/../b.ts:3:4", HOME, SYNCED),
	"/Users/hwan/projects/b.ts:3:4")
eq("dot and double slash", paths.to_local("/Users/lab/./projects//toy/a.ts", HOME, SYNCED), "/Users/hwan/projects/toy/a.ts")
eq("synced without trailing slash",
	paths.to_local("/Users/lab/notes/a.md", HOME, { { remote = "notes", here = "Documents/notes" } }),
	"/Users/hwan/Documents/notes/a.md")
eq("synced without slash keeps its boundary",
	paths.to_local("/Users/lab/notes-old/a.md", HOME, { { remote = "notes", here = "Documents/notes" } }),
	nil)

-- normalize
eq("normalize", paths.normalize("/a/./b//c/../d/"), "/a/b/d/")
eq("normalize root", paths.normalize("/a/.."), "/")
eq("normalize above root", paths.normalize("/.."), nil)

-- A bare file name with a line is a path, not a URL scheme.
eq("bare name with line", paths.link_path("app.ts:42", "/Users/lab/p"), "/Users/lab/p/app.ts:42")
eq("bare name with line and col", paths.link_path("Makefile:10:2", "/Users/lab/p"), "/Users/lab/p/Makefile:10:2")
eq("url with port", paths.link_path("http://localhost:8080", "/Users/lab/p"), nil)
eq("plugin url with number", paths.link_path("tern-notes:42", "/Users/lab/p"), nil)
eq("mailto", paths.link_path("mailto:a@b.c", "/Users/lab/p"), nil)

if failed > 0 then
	error(`{failed} failed`)
end
print("paths: all passed")
