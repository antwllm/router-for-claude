---
name: install
description: Install, update, check or uninstall Router for Claude, the free menu bar app that runs several Claude Desktop instances (one per account) and sends sign-ins and claude:// links to the right one. Use when the user asks to install Router for Claude, to run several Claude Desktop accounts side by side, to fix Google or SSO sign-ins that land in the wrong Claude window, to update or remove Router for Claude, or types /router-for-claude:install.
---

# Install Router for Claude

Router for Claude is a free, independent tool (github.com/antwllm/router-for-claude), not made by Anthropic.
On macOS it is a menu bar app; on Windows it is an experimental notification area app.

Work through the steps below. Tell the user in one line what you are about to do before each step that changes their
machine, and report plainly what was installed and what was not verified.

## 1. Look at the machine

Run these and read the results before choosing anything :

```bash
uname -s                                   # Darwin = macOS
sw_vers -productVersion 2>/dev/null        # needs 13 or later
ls -d "/Applications/Claude.app" 2>/dev/null
ls -d "/Applications/Router for Claude.app" "$HOME/Applications/Router for Claude.app" 2>/dev/null
command -v router-for-claude && router-for-claude version
command -v brew
curl -fsSL https://api.github.com/repos/antwllm/router-for-claude/releases/latest | grep -m1 '"tag_name"'
```

- macOS older than 13 : stop, Router for Claude does not support it.
- Claude Desktop missing : say so; Router for Claude is useless without it (claude.ai/download).
- Already installed at the latest version : say so and stop, unless the user asked to reinstall.
- Windows : go to section 5.

## 2. Pick the install method (macOS)

Use the first that applies, unless the user asked for another :

1. **Homebrew** (`brew` found). Homebrew 7 and later refuses to install from a third-party tap until the user trusts
   it. Trusting a tap is the user's decision : explain that `brew trust --tap antwllm/tap` lets Homebrew load recipes
   from that repository, and ask before running it.

   ```bash
   brew tap antwllm/tap
   brew trust --tap antwllm/tap        # only after the user said yes
   brew install --cask router-for-claude
   ```

   If an app is already in /Applications from another method, `brew install` refuses : ask the user before adding
   `--force`.

2. **Release DMG** (no Homebrew). Download it with curl into a new temporary folder, check its checksum, copy the app :

   ```bash
   V=$(curl -fsSL https://api.github.com/repos/antwllm/router-for-claude/releases/latest | sed -n 's/.*"tag_name": *"v\([^"]*\)".*/\1/p' | head -1)
   T=$(mktemp -d) && cd "$T"
   curl -fsSLO "https://github.com/antwllm/router-for-claude/releases/download/v$V/Router-for-Claude-$V.dmg"
   curl -fsSLO "https://github.com/antwllm/router-for-claude/releases/download/v$V/Router-for-Claude-$V.dmg.sha256"
   shasum -a 256 -c "Router-for-Claude-$V.dmg.sha256"     # must say OK, otherwise stop
   MP=$(hdiutil attach -nobrowse -readonly "Router-for-Claude-$V.dmg" | tail -1 | awk -F'\t' '{print $NF}')
   pkill -x RouterForClaude; rm -rf "/Applications/Router for Claude.app"
   ditto "$MP/Router for Claude.app" "/Applications/Router for Claude.app"
   hdiutil detach -quiet "$MP"
   mkdir -p "$HOME/.local/bin"
   printf '#!/bin/sh\nexec "/Applications/Router for Claude.app/Contents/MacOS/RouterForClaude" "$@"\n' > "$HOME/.local/bin/router-for-claude"
   chmod 755 "$HOME/.local/bin/router-for-claude"
   open -a "Router for Claude"
   ```

   Never remove quarantine attributes or change Gatekeeper settings. The app is not notarized yet : on first open,
   macOS says it "could not verify" it. Tell the user to click Done (not Move to Bin), open System Settings › Privacy
   & Security, click Open Anyway next to Router for Claude, and confirm. Right-click › Open no longer works for this
   since macOS 15. It is needed once : updates from the menu do not ask again.

## 3. Check it works

```bash
sleep 3; pgrep -lx RouterForClaude
router-for-claude status        # or the full path above if ~/.local/bin is not on PATH
```

`status` should show `claude:// handler: io.github.antwllm.routerforclaude`. If `router-for-claude` is not found,
tell the user to add `export PATH="$HOME/.local/bin:$PATH"` to `~/.zshrc` (Homebrew installs put it in its own bin
folder instead).

## 4. Tell the user what to expect

- A branching icon in the menu bar : open an instance, create one (New instance…), manage them.
- On first launch it adds the Claude instances already running and starts at login.
- The first time it hands a link to a running instance, macOS asks to let it control Claude : they should allow it.
- Why sign-ins now land in the right window : holding `claude://` links makes Claude Desktop sign in through the
  macOS web authentication session, whose answer goes back to the instance that asked.
- To create instances from here, use the `manage` skill of this plugin.

## 5. Windows (experimental)

Say clearly that the Windows version has not been tested on a real machine yet. If the user still wants it, in
PowerShell :

```powershell
$v = (Invoke-RestMethod https://api.github.com/repos/antwllm/router-for-claude/releases/latest).tag_name.TrimStart('v')
$arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'x64' }
$dir = "$env:LOCALAPPDATA\Programs\Router for Claude"
New-Item -ItemType Directory -Force $dir | Out-Null
$zip = "$env:TEMP\router-for-claude.zip"
Invoke-WebRequest "https://github.com/antwllm/router-for-claude/releases/download/v$v/Router-for-Claude-$v-windows-$arch.zip" -OutFile $zip
Expand-Archive $zip -DestinationPath $dir -Force
Start-Process "$dir\RouterForClaude.exe" -ArgumentList '--tray'
```

## Update

Homebrew : `brew upgrade --cask router-for-claude`. Otherwise run the same method again : it replaces the app and
keeps the settings and instances.

## Uninstall

Ask before uninstalling. Instances, their data and the shortcuts made for them stay.

```bash
brew uninstall --cask router-for-claude       # Homebrew install
# other installs:
"/Applications/Router for Claude.app/Contents/MacOS/RouterForClaude" release
"/Applications/Router for Claude.app/Contents/MacOS/RouterForClaude" login off
pkill -x RouterForClaude; rm -rf "/Applications/Router for Claude.app" "$HOME/.local/bin/router-for-claude"
```

On Windows : `RouterForClaude.exe --release`, then delete its folder.
