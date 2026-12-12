<p align="center"><img src="docs/images/icon.png" width="128" alt="Router for Claude icon"></p>

<h1 align="center">Router for Claude</h1>

<p align="center">
Run several Claude Desktop instances side by side, one per account, and make sure each sign-in and each
<code>claude://</code> link lands in the right one.
</p>

<p align="center"><a href="https://antwllm.github.io/router-for-claude/">Website</a> · <a href="https://github.com/antwllm/router-for-claude/releases/latest">Download</a></p>

<p align="center"><img src="docs/images/screen-manager.png" width="640" alt="The Router for Claude window with four Claude instances"></p>

> Router for Claude is a free, independent tool. It is not made, endorsed or supported by Anthropic.
> Claude is a trademark of Anthropic, PBC.

## Why

Claude Desktop accepts a `--user-data-dir` option : started with a different folder, it runs as a separate
instance, with its own account, conversations and settings. That is handy for a work account and a personal one,
or one account per client. Two things get in the way :

- **Creating an instance by hand** means picking a folder, remembering the command, and setting up the MCP
  servers and extensions again.
- **Sign-ins go to the wrong window.** When Claude Desktop holds `claude://` links, a "Continue with Google" or SSO
  sign-in returns through a `claude://` link, and macOS hands it to whichever instance it finds first. You end up
  signed in to the wrong account, in the wrong window.

Router for Claude fixes both, from the menu bar.

## What it does

- **Menu bar menu** : open any instance (a dot marks the running ones), quit one, create one.
- **New instance in one click** : name it, and Router for Claude creates its data folder, copies the settings and
  MCP servers (`claude_desktop_config.json`) and the desktop extensions from an instance you pick, and opens it.
  Accounts, conversations and sign-in data are never copied.
- **Shortcuts for each instance**, if you want them :
  - a terminal command (for example `claude-work`) in `~/.local/bin`;
  - a launcher app in `~/Applications`, for the Dock, Launchpad and Spotlight;
  - its own name and icon in the Dock while it runs, to tell your Claude windows apart
    (see [Own name and icon in the Dock](#own-name-and-icon-in-the-dock)).
- **Sign-ins land in the right instance.** Router for Claude holds `claude://` links. Claude Desktop then signs in
  through the macOS web authentication session, whose answer goes back to the exact process that asked. Router for
  Claude also notes the instance where a sign-in started, sends it any `claude://` answer without asking, and brings
  it back to the front once the sign-in is done.
- **Other `claude://` links** : a small window asks which instance should open them (keys 1 to 9, Esc to cancel),
  always or only when several instances run.
- **Command line** : `router-for-claude list | open | new | add | rename | command | launcher | dock | remove | status`.
- English and French.

## Install (macOS 13 or later)

### Homebrew

Homebrew asks you to trust a tap before it installs from it :

```bash
brew tap antwllm/tap
brew trust --tap antwllm/tap
brew install --cask router-for-claude
```

### From Claude Code

This repository is also a Claude Code plugin marketplace. In Claude Code :

```
/plugin marketplace add antwllm/router-for-claude
/plugin install router-for-claude@router-for-claude
```

Then ask "install Router for Claude" (or run `/router-for-claude:install`) : Claude checks your Mac, picks Homebrew
or the DMG, installs and checks the app. `/router-for-claude:manage` creates and manages
instances for you ("make me a Claude instance for client A, with a terminal command").

### Download

Get `Router-for-Claude-<version>.dmg` from the [releases](https://github.com/antwllm/router-for-claude/releases), open
it and drag the app to Applications.

**First launch.** The app is not notarized by Apple yet, so the first time macOS says it "could not verify" it.
Click **Done** (not Move to Bin), open **System Settings › Privacy & Security**, scroll down to the line about
Router for Claude and click **Open Anyway**, then confirm. Only once : updates from the menu do not ask again. The
same applies to a Homebrew install. (Right-click › Open no longer works for this since macOS 15.)

**Updates.** Router for Claude checks for a new version at launch and every 6 hours. When there is one, the menu
shows "Update to version X.Y.Z…" ; "Check for Updates…" (menu or Settings) checks right away. The update downloads
the release from GitHub, checks its SHA-256 and signature, replaces the app and restarts it. Your Claude instances
stay open. With Homebrew, the cask is
marked `auto_updates`, so `brew upgrade` leaves the app to update itself (`brew upgrade --greedy` still works).

On first launch, Router for Claude adds the Claude instances that are running, starts at login, and opens its
window. macOS may ask once to let it control Claude : that is how it hands a link to one precise instance.

## Use

### From the menu bar

Click the branching icon : pick an instance to open it, or choose **New instance…**. **Manage instances…** lists
them all, with their folder, their command and a menu to rename, add or remove shortcuts, show the data folder, or
remove the instance (its data stays unless you ask to move it to the Trash).

### From the terminal

```bash
router-for-claude list
router-for-claude new "Client A" --from Claude --command claude-client-a --launcher --open
router-for-claude add "Personal" --dir ~/.claude-personal     # an instance you already had
router-for-claude open "Client A"
router-for-claude help
```

Terminal commands go to `~/.local/bin`. If that folder is not on your `PATH`, add this line to `~/.zshrc` :

```bash
export PATH="$HOME/.local/bin:$PATH"
```

### Own name and icon in the Dock

**What for.** Every instance runs Claude Desktop, so in the Dock, the app switcher (⌘-Tab) and Force Quit they all
show up as "Claude" with the same icon. With several accounts open, you cannot tell which tile is which. Turn this
option on for an instance and it shows under its own name (the instance's name) and its own icon (Claude's icon,
Claude's mark on a colour, or your picture), the same icon as its launcher app.

**Turn it on** : in **Manage instances…**, the instance's menu › **Own name and icon in the Dock…**, or the
**Own name and icon in the Dock** switch when you create an instance. From the terminal :

```bash
router-for-claude dock "Client A" --color "#7EA2C5"     # or --picture ~/logo.png, or --claude-icon
router-for-claude dock "Client A" --off                 # back to Claude.app
router-for-claude new "Client B" --dock --open
```

If the instance is running, the change shows the next time it opens.

**Why a copy of Claude.** macOS takes the name and icon of a running app from the app itself, and no app can change
another app's Dock tile. So an instance with this option runs from its own copy of Claude Desktop :

- the copy is an APFS clone of `/Applications/Claude.app` : Finder and `du` show its full size (about 750 MB), but
  it shares its blocks with Claude.app and takes almost no space on the disk;
- its `Info.plist` gets the instance's name (`CFBundleDisplayName`), an identifier of its own
  (`io.github.antwllm.routerforclaude.dock.<id>`) and no `claude://` link type, and its icon is replaced.
  `CFBundleName` stays "Claude" : Claude Desktop (Electron) finds its helper apps through it;
- editing the app breaks Anthropic's signature, so Router for Claude signs the main app again on your Mac, ad hoc.
  The entitlements only Anthropic's team may hold (keychain groups, associated domains) are left out, and library
  validation is turned off so the copy can load Claude's own frameworks, which keep Anthropic's signature;
- copies live in `~/Library/Application Support/Router for Claude/Dock Apps.noindex/<id>/<instance name>.app`
  (Spotlight skips that folder). The file carries the instance's name because the Dock shows an app's file name,
  not the name in its `Info.plist`. Its date is set to the build time, so the Dock does not keep an older icon in
  its cache. The terminal command and launcher app of the instance open its copy, or Claude.app if the copy is
  missing.

**Security.** Router for Claude only copies a Claude.app signed by Anthropic (team `Q6L2SF6YDW`, identifier
`com.anthropic.claudefordesktop`) and refuses otherwise. A copy is weaker than Claude.app on one point : signed ad hoc,
it has to accept libraries that are not signed by its own team, so a program already running under your account
could change the copy on disk and have its code loaded, with the keychain access you granted. Before starting a copy,
Router for Claude checks its signature seal (about 0.7 s) and rebuilds it if anything inside was changed. If that
trade-off does not suit an instance, leave the option off : it then runs from Claude.app as before.

**Updates.** A copy does not update itself. When Claude Desktop updates, Router for Claude rebuilds each copy from
the new version : when Router for Claude starts, every five minutes, when a Claude instance quits, and before it
opens an instance. A copy is never replaced while it runs : quit the instance and open it again to get the new
version. Renaming the instance or changing its icon rebuilds its copy the same way.

**What to expect.**

- The first time a copy opens, macOS asks for your login keychain password : "Claude wants to use your confidential
  information stored in “Claude Safe Storage”". That is the key Claude uses to encrypt its sign-in data. Type the
  password and choose **Always Allow**. The question comes back after each Claude update, since the rebuilt copy is
  a new app for the keychain.
- macOS permissions (microphone, camera, screen recording, automation) are asked again for each copy : they belong to
  an app, and the copy is a different app from Claude.app.
- **Keep in Dock** on a copy's tile is not a good idea : a copy started from the Dock gets no data folder and opens
  Claude's default account. Put the instance's launcher app in the Dock instead.

#### Troubleshooting

| What you see | What to do |
|---|---|
| The tile still shows "Claude" and Claude's icon | The instance was running when you turned the option on, or it was opened by an old shortcut or by a Router for Claude older than this option (it starts Claude.app). Quit it and open it again from an up-to-date Router for Claude, its command or its launcher. |
| macOS asks for the "Claude Safe Storage" password at every launch | You chose **Allow** instead of **Always Allow**. Answer **Always Allow** once. |
| You clicked **Deny** and the instance asks you to sign in again | Claude could not read its encryption key. Quit the instance, open it again, and this time allow access. |
| A copy is older than Claude.app | It was running during the update. Quit the instance and open it again : the copy is rebuilt first. |
| The log says `is not signed by Anthropic` | The Claude.app found on this Mac is not Anthropic's. Reinstall Claude Desktop from claude.ai : until then the instance runs from that Claude.app, without a copy. |
| The instance does not open, or opens Claude.app's tile | The copy could not be built or signed. Look in `~/Library/Logs/RouterForClaude.log` for `dock app`. Router for Claude falls back to Claude.app, so the instance still works. Running `router-for-claude dock "<name>"` rebuilds the copy and shows the error. |
| Something is off and you want the plain Claude back | `router-for-claude dock "<name>" --off`, or **Turn off** in the sheet. The copy is deleted and the instance runs from Claude.app again. Its data folder is not touched. |

### Where things are

| What | Where |
|---|---|
| Settings (instances, options) | `~/Library/Application Support/Router for Claude/settings.json` |
| Data of the instances it creates | `~/Library/Application Support/Router for Claude/Instances/<name>` (or the folder you chose) |
| Copies of Claude for the Dock | `~/Library/Application Support/Router for Claude/Dock Apps.noindex/<id>/<instance name>.app` |
| Log | `~/Library/Logs/RouterForClaude.log` (link queries are never written : they can hold sign-in tokens) |

## How it works

- Each instance is Claude Desktop started with `--user-data-dir=<folder>`. Router for Claude finds the running
  instances by reading that argument, and opens one the same way as `open -n -a Claude --args --user-data-dir=…`.
- It registers as the handler of the `claude` URL scheme. Claude Desktop takes the scheme back each time it starts,
  so Router for Claude claims it again every second for half a minute after each Claude launch, then every five
  minutes.
- A link meant for a running instance is sent with the same "open URL" Apple event macOS would send, addressed to
  that instance's process. An instance that is not running is started with the link.
- Claude Desktop writes `[Auth] Starting ASWebAuth`, `Using system browser` and `ASWebAuth completed` to
  `~/Library/Logs/Claude/main.log`. Router for Claude reads those lines, together with the last Claude instance you
  were in, to know where a sign-in belongs.

## Windows (experimental)

A Windows version (C#, .NET 8) has the same ideas : a notification area icon, new instances with
copied settings, a terminal command (`.cmd` added to your `PATH`) and a Start menu shortcut per instance, and the
`claude://` chooser (registered under `HKCU\Software\Classes\claude`). It has not been tested
on a real Windows machine yet, and Claude Desktop's sign-in flow on Windows may differ. Download
`Router-for-Claude-<version>-windows-x64.zip` from the releases, unzip, run `RouterForClaude.exe`. Feedback welcome.

## Uninstall

```bash
scripts/uninstall.sh            # from this repository, or: brew uninstall --cask router-for-claude
```

`claude://` links go back to Claude Desktop. Your instances, their data and the shortcuts already made keep
working. Add `--purge` to also delete Router for Claude's settings and log.

## License

Free to download and use, not open source : see [LICENSE](LICENSE). Versions 1.0.0 to 1.2.0 were published under
the MIT License.
