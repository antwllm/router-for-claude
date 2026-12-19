# Changelog

## 1.3.1

- Signed with a Developer ID and notarized by Apple : macOS opens a downloaded copy without the "could not verify"
  warning, and Open Anyway is no longer needed. From this version on, an update is only accepted if it is signed by
  the same developer.

## 1.3.0

- New home : downloads, updates, the Homebrew cask and the Claude Code plugin now come from
  github.com/antwllm/router-for-claude. Copies from 1.2.0 find this version in the old place and switch over by
  updating. If you added the plugin marketplace, add it again : `/plugin marketplace add antwllm/router-for-claude`.
- Router for Claude stays free, but it is no longer open source : see LICENSE. Versions 1.0.0 to 1.2.0 keep the MIT
  License.

## 1.2.0

- Updates from the menu : "Check for Updates…" in the menu bar and in Settings. A new version shows as "Update to
  version X.Y.Z…" at the top of the menu (checked at launch, then every 6 hours). The app downloads the release,
  checks its SHA-256 and signature, replaces itself and restarts ; Claude instances stay open. On Windows the menu
  item opens the download page. Copies older than 1.2.0 do not have it : install 1.2.0 by hand once.
- Own name and icon in the Dock : an instance can run from its own copy of Claude Desktop (an APFS clone, signed
  again on this Mac), so it shows under its name and icon in the Dock, the app switcher and Force Quit. Copies are
  rebuilt after each Claude update. Instance menu, new instance form, and `router-for-claude dock`.

## 1.1.0

- Fixed : after a sign-in, or when opening an instance that is already running, a second Claude process
  started on the same folder and showed a second window. The running instance is now brought to the front.
- Launcher apps : Claude's current icon, Claude's mark on one of twelve soft colours, or a picture of your own.
  The icon can be changed later from the instance's menu.
- New flat app icon.

## 1.0.0

First public version.

- macOS menu bar app : open, quit and create Claude Desktop instances.
- New instance : own data folder, settings, MCP servers and desktop extensions copied from another instance,
  optional terminal command and launcher app.
- Sign-ins (Google, SSO) land in and come back to the instance that started them.
- `claude://` links : chooser window, or straight to the only running instance.
- `router-for-claude` command line, also through Homebrew's symlink.
- English and French.
- Windows version, experimental and not yet tested on a real machine.
