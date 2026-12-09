# Open External for Tern

A [Tern](https://stencil.so/tern) plugin: ⌘-click a link in an agent's transcript (omp's file and `폴더 열기`
links, web links) to open it outside Tern.

| Click | Opens |
| --- | --- |
| ⌘ on a web link (`http`, `https`) | the page in the default browser |
| ⌘ on a folder link | the folder in QSpace Pro, or in Finder on a Mac without QSpace Pro |
| ⌘ on a file link | the file in its default app; a type no app claims (`.luau`) in the default text editor |
| ⌘ on a file link with a line (`app.ts:42`, `app.ts:42:7`) | the file in VS Code at that line (`code -g`), or in its default app on a Mac without `code` |
| plain click, or any other modifier | Tern's own handling, unchanged |

A missing path shows a "파일을 찾지 못했어요" toast.

**Links in remote panes.** A file or folder link under the home of a pane on a remote host opens the same path
under this Mac's home: `/Users/lab/projects/a.ts` opens `/Users/hwan/projects/a.ts`. `ALIASES` at the top of
`window.luau` lists folders that lie elsewhere here (the other host's `~/second-brain` is this Mac's
`~/Documents/second-brain`). A path outside the home, or one with nothing here, keeps Tern's handling, which opens
the remote file in Tern.

## Install

```sh
tern plugin install github.com/nahwan-kim/tern-open-external
# or, from a clone: tern plugin link .
```

To use Finder or another app for folders, change `FOLDER_APP` at the top of `window.luau`; for another line-aware
editor, `LINE_EDITOR`; for folders that lie elsewhere on this Mac, `ALIASES`. Then run `tern plugin reload open-external`.

## Limits

- **Why not ⌘⇧:** Tern's ⇧-click extends the text selection on mouse-down, before any plugin sees the click, and
  plugins cannot clear that selection.
- **Other schemes:** `tern-<plugin>:`, `mailto:` and other non-http URLs keep Tern's handling.
- **Agent transcripts only:** links in omp surfaces reach `tern.route.link` with the modifiers. In a plain terminal
  grid, a simulated ⌘⌥-click on an OSC 8 link did not reach the route.
- **Bare paths:** paths Tern detects in output by itself arrive at `route.open` without the modifiers, so they keep
  Tern's handling.
- **Remote panes:** only paths under a home directory map to this Mac (`/Users/NAME/…`, `/home/NAME/…`, `~/…`),
  dotfiles included: a remote `~/.zshrc` link opens this Mac's `~/.zshrc`. System files and `/Users/Shared` keep
  Tern's handling.
- macOS only (`open`).

## Develop

```sh
luau test/paths.test.luau
tern plugin types . && luau-lsp analyze --definitions=tern.d.luau --platform=standard window.luau paths.luau
```

## License

MIT
