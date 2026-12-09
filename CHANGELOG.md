# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.3.0] - 2026-12-10

### Changed
- a file or folder link under a remote pane's home opens the same path under this Mac's home, not only in `~/projects` and `~/second-brain`; `ALIASES` (was `SYNCED`) now only lists folders that lie elsewhere here (`~/second-brain` as `~/Documents/second-brain`)

## [0.2.0] - 2026-12-09

### Features
- a file or folder link in a pane on a remote host opens this Mac's copy when it lies in a folder Syncthing keeps alike on both machines (`SYNCED`: `~/projects`, and the other host's `~/second-brain` as `~/Documents/second-brain`); other remote links keep Tern's handling
- a file link with a line (`app.ts:42`, `app.ts:42:7`) opens in VS Code at that line (`LINE_EDITOR`, `code -g`); without `code` the file opens in its default app as before

## [0.1.0] - 2026-12-05

### Features
- ⌘-click on a web link opens it in the default browser, on a folder link in QSpace Pro (Finder on a Mac without it), on a file link in its default app (the default text editor for a type no app claims)
- a missing path shows a "파일을 찾지 못했어요" toast; a trailing `:LINE[:COL]` that names no file is dropped
