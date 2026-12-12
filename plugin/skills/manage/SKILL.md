---
name: manage
description: Create, list, open, rename or remove Claude Desktop instances with Router for Claude's command line, and add a terminal command or a launcher app for one. Use when the user wants a new Claude Desktop instance (for another account, client or project), wants to see which instances exist or run, open one, give it a shortcut, or remove it, or types /router-for-claude:manage. Needs Router for Claude installed (see the install skill).
---

# Manage Claude Desktop instances

Each instance is Claude Desktop running on its own data folder, so it has its own account, conversations and
settings. Router for Claude's command line, `router-for-claude`, does the work. If it is not found, try
`"/Applications/Router for Claude.app/Contents/MacOS/RouterForClaude"`; if neither exists, offer the install skill.

Start with :

```bash
router-for-claude list      # ● running, ○ not running, [command] if it has one
```

## New instance

Ask for what is missing, with sensible defaults :

- **Name** (required), for example "Work" or "Client A".
- **Copy settings from** : by default the first instance in the list. This copies the MCP servers and app preferences
  (`claude_desktop_config.json`) and the desktop extensions. Accounts, conversations and sign-in data are never copied :
  the user signs in to the new instance on its own. `--fresh` copies nothing.
- **Terminal command** : suggest `claude-<name in lowercase, dashes>`.
- **Launcher app** in ~/Applications (Dock, Spotlight) : optional.
- **Open it now** : usually yes.

```bash
router-for-claude new "Client A" --from "Claude" --command claude-client-a --launcher --open
```

Other options : `--dir <folder>` (data folder; default is a new folder under
`~/Library/Application Support/Router for Claude/Instances`), `--no-settings`, `--no-extensions`.

After creating it, tell the user :
- to sign in inside the new window; with Router for Claude running, a Google or SSO sign-in comes back to that window;
- the command, if one was made; if `router-for-claude` warns that `~/.local/bin` is not on the PATH, give them the
  line to add to `~/.zshrc`.

## An instance that already exists

Someone who already starts Claude with `--user-data-dir` can register that folder :

```bash
router-for-claude add "Personal" --dir ~/.claude-personal
router-for-claude add "Claude" --default          # Claude's default folder
router-for-claude import                          # every running instance not in the list
```

## Other commands

```bash
router-for-claude open "Client A"                 # open or show it
router-for-claude rename "Client A" "Client B"
router-for-claude command "Client B" claude-b     # add a terminal command (--none removes it)
router-for-claude launcher "Client B"             # add a launcher app (--remove removes it)
router-for-claude dock "Client B" --color "#7EA2C5" # own name and icon in the Dock (--off turns it off)
router-for-claude status                          # who holds claude:// links, what runs
```

`dock` runs the instance from its own copy of Claude Desktop, signed again on the Mac, so its Dock tile shows its
name and icon (`--color`, `--picture <file>` or `--claude-icon`). Tell the user that macOS asks once for the
keychain password ("Claude Safe Storage", answer Always Allow), again after each Claude update, and that a running
instance shows the change only after it is reopened.

## Remove

Ask before removing, and say which instance. `remove` keeps the data folder; `--delete-data` moves it to the Trash and
is refused while the instance runs. Never delete Claude's default folder.

```bash
router-for-claude remove "Client B"
router-for-claude remove "Client B" --delete-data   # only if the user asked to delete its data
```
