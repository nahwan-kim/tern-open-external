# Open External for Tern

**⌘-click** a link in a [Tern](https://stencil.so/tern) agent transcript to open it in a Mac app. Plain clicks still open links the way Tern normally does.

<img src="images/links.png" width="360" alt="Example transcript with three links: Project page, Source folder and app.ts:42">

With `⌘` held down, these links open a browser, a file manager and an editor, respectively.

## Install

```sh
tern plugin install github.com/nahwan-kim/tern-open-external
```

If you already cloned the repository, run `tern plugin link .` from its root **instead**.

Install on the **Mac displaying the window**. A remote host does not need this plugin. The plugin uses macOS `open`.

## First use

In an agent reply, hold `⌘` and click a web link. Try a link to an existing local file next. Use actual links, not plain text that happens to look like a path.

## What opens

| Action | Result |
| --- | --- |
| `⌘`-click web link (`http`, `https`) | Opens the URL in your default browser |
| `⌘`-click folder link | Opens the folder in QSpace Pro, or in Finder if QSpace Pro is not installed |
| `⌘`-click file link | Opens the file in its default app; file types claimed by no app (such as `.luau`) open in the default text editor |
| `⌘`-click file link with line (`app.ts:42`, `app.ts:42:7`) | Opens the file at that line via `/usr/local/bin/code -g`, falling back to the file's default app if `/usr/local/bin/code` is not present |
| Plain click or any other modifier | Tern's own handling, unchanged |

A missing **local** path shows a `파일을 찾지 못했어요` notification. The editor lookup uses the exact path above, not `$PATH`.

## Remote panes

For a link to `/home/dev/projects/site/app.ts` on another machine, the plugin looks for `~/projects/site/app.ts` on the viewing Mac. The plugin **does not sync files**. If a local copy exists, you open that copy, even if its contents differ.

- Paths under `/Users/NAME/`, `/home/NAME/` and `~/` can map locally, including dotfiles such as `~/.zshrc`.
- System paths, `/Users/Shared` and remote paths with no local counterpart stay with Tern.

## Optional settings

If you need different defaults, use a linked clone. Change the constants at the top of [window.luau](window.luau), then run `tern plugin reload open-external`.

- `FOLDER_APP` chooses the file manager. Set it to `"Finder"` to prefer Finder.
- `LINE_EDITOR` is the absolute path of an editor CLI that accepts `-g file:line:column`.
- `ALIASES` maps different folder layouts. For example, the following entry maps remote `~/notes/` to local `~/Documents/notes/`:

```lua
{ remote = "notes/", here = "Documents/notes/" },
```

## Limitations

- Agent transcript links pass modifier keys to `tern.route.link`. Plain terminal OSC 8 links may not. Automatically detected paths reach `route.open` without modifiers.
- `mailto:`, `tern-<plugin>:` and other non-web schemes keep Tern's behavior.
- Adding `⇧` extends the text selection before plugins see the click, so use `⌘` alone.

## Development

**Type-checking on Tern 0.9.56:** `tern plugin types .` can emit two definitions of `PaneEvent`. If `luau-lsp` reports a redefinition followed by unknown globals, check with `grep -n '^export type PaneEvent' tern.d.luau`. Use a compatible, previously generated definition file or regenerate it with a Tern build that fixes the duplicate. This affects static analysis, not plugin installation.

```sh
luau test/paths.test.luau
tern plugin types . && luau-lsp analyze --definitions=tern.d.luau --platform=standard window.luau paths.luau
```

## License

[MIT](LICENSE)
