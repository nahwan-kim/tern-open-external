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

**Links in remote panes.** A file or folder link in a pane on a remote host opens this Mac's copy when the path
lies in a folder Syncthing keeps alike on both machines (`SYNCED` at the top of `window.luau`: `~/projects`, and
the other host's `~/second-brain` as this Mac's `~/Documents/second-brain`). A path outside them, or one with no
copy here yet, keeps Tern's handling, which opens the remote file in Tern.

## Install

```sh
tern plugin install github.com/nahwan-kim/tern-open-external
# or, from a clone: tern plugin link .
```

To use Finder or another app for folders, change `FOLDER_APP` at the top of `window.luau`; for another line-aware
editor, `LINE_EDITOR`; for other synced folders, `SYNCED`. Then run `tern plugin reload open-external`.

## Limits

- **Why not ⌘⇧:** Tern's ⇧-click extends the text selection on mouse-down, before any plugin sees the click, and
  plugins cannot clear that selection.
- **Other schemes:** `tern-<plugin>:`, `mailto:` and other non-http URLs keep Tern's handling.
- **Agent transcripts only:** links in omp surfaces reach `tern.route.link` with the modifiers. In a plain terminal
  grid, a simulated ⌘⌥-click on an OSC 8 link did not reach the route.
- **Bare paths:** paths Tern detects in output by itself arrive at `route.open` without the modifiers, so they keep
  Tern's handling.
- **Remote panes:** only paths under a home directory map to this Mac (`/Users/NAME/…`, `/home/NAME/…`, `~/…`);
  another host's dotfiles and system files are not this Mac's, so they keep Tern's handling.
- macOS only (`open`).

## Develop

```sh
luau test/paths.test.luau
tern plugin types . && luau-lsp analyze --definitions=tern.d.luau --platform=standard window.luau paths.luau
```

## License

MIT
