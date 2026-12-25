---
name: plugin-setup
description: Install the recommended plugins and tools
disable-model-invocation: true
---

# Setup Plugins

Install the recommended Claude Code plugins and tools with interactive selection.

## Instructions

1. When running as an agent, prefix all `claude` CLI commands with `unset CLAUDECODE &&` to avoid the nested session error.

2. **Step 0 — Windows prerequisite**: Check the platform. If on Windows:
   - Read `~/.claude/settings.json`
   - Check if the `env` object contains `CLAUDE_CODE_GIT_BASH_PATH`
   - If missing, add it:

     ```json
     "env": {
       "CLAUDE_CODE_GIT_BASH_PATH": "C:\\Program Files\\Git\\bin\\bash.exe"
     }
     ```

   - Inform the user the path was set (default: `C:\Program Files\Git\bin\bash.exe`) and ask them to confirm it matches their Git installation before continuing.

3. **Step 1 — Ask install mode**: Use `AskUserQuestion` to ask the user:
   - "Install all (Recommended)" — skip to installing everything from the install list below
   - "Let me choose" — proceed to Step 2

4. **Step 2 — Interactive selection** (only if "Let me choose"):
   - Do NOT use `AskUserQuestion` for this step. Instead, for each group (each `###` heading under Install List), print a numbered list of its entries with their descriptions (the comment above each command).
   - Then ask the user as a plain text message to reply with the numbers or names of the entries they want installed, or "all" / "none" for the group.
   - Wait for the user's reply before moving to the next group.

   After installation, in either mode, tell the user to restart Claude Code to activate the plugins and skills.

5. **Step 3 — Global CLAUDE.md instructions**: After installation, offer to load this plugin's `CLAUDE.md` as global instructions by importing it, not copying it, so every plugin update reaches the user without a merge.
   - **Config folder**: `$CLAUDE_CONFIG_DIR` when set, else `~/.claude`. The user's global file is `<config folder>/CLAUDE.md`; every "it" below means that file.
   - **Import path**: read `<config folder>/plugins/known_marketplaces.json` and take `installLocation` of the `dawidnitka` entry, then append `/plugins/base/CLAUDE.md`. That is the marketplace copy, which plugin updates refresh; never the `plugins/cache/...` copy, whose folder name changes with every version. Check that the file exists. When the path starts with the home folder, write that part as `~`. The import line is `@` plus the path, e.g. `@~/.claude/plugins/marketplaces/dawidnitka/plugins/base/CLAUDE.md`. No `dawidnitka` entry, or no file there: say so and skip this step. Claude Code loads `@` imports in the user's global file without an approval dialog.
   - **It already has an import of that file**: say so and skip this step.
   - **It does NOT exist**: Use `AskUserQuestion` to ask:
     - "Yes, create it with the import (Recommended)" — write the import line, then a blank line and `# My Instructions`, where the user adds their own rules
     - "No, skip" — do nothing
   - **It DOES exist**: Read it and the plugin's `CLAUDE.md` (`../../CLAUDE.md` relative to this skill's base directory). List the existing file's sections and rules that the plugin's file already covers, then use `AskUserQuestion` to ask:
     - "Add the import and remove the duplicates (Recommended)" — back the file up next to it as `CLAUDE.md.bak-<date>`, put the import line first, then remove the listed duplicates. Claude Code joins imported text rather than overriding it, so a rule left in both places loads twice, and when the two copies differ Claude may follow either
     - "Add the import only" — put the import line first and change nothing else
     - "Skip" — do nothing
   - Afterwards tell the user that `/memory` lists the imported file under User instructions after a restart, and that their own file holds only additions: a rule that contradicts the base belongs in the base, not in an override.

6. **Step 4 — Statusline**: Offer to install the bundled statusline (lean single-line: model, folder, branch, context bar, cost).
   - Use `AskUserQuestion` to ask:
     - "Yes, install (Recommended)" — proceed
     - "No, skip" — do nothing
   - If yes:
     - Copy this skill's `scripts/statusline.sh` to `~/.claude/statusline.sh` and make it executable (`chmod +x ~/.claude/statusline.sh`). The script requires `jq`.
     - Read `~/.claude/settings.json` and add the `statusLine` setting (merge into the existing JSON, don't clobber other keys):

       ```json
       "statusLine": {
         "type": "command",
         "command": "~/.claude/statusline.sh"
       }
       ```

     - If `statusLine` already exists, show the current value and ask before overwriting.
     - Tell the user to restart Claude Code to see the statusline.

## Install List

### Plugins

From the `dawidnitka` marketplace, which is already added when this skill runs.

```bash
# PR/MR creation and descriptions, a Playwright browser, skill creation, token-saving setup
/plugin install extras@dawidnitka
# Personal coding tutorials with spaced repetition, based on your own code
/plugin install coding-tutor@dawidnitka
```

After installing `extras`, mention `/extras:setup-token-savings`: it installs RTK and context-mode, which shrink command output before it reaches Claude. The user starts it after the restart.

### Tools

```bash
# OpenSpec: the spec-driven planning workflow the base plugin's CLAUDE.md and openspec-* skills rely on
npm install -g @fission-ai/openspec@latest
# Impeccable: frontend design skill with review agents and a design hook
npx impeccable install --providers=claude --scope=global
```

- **OpenSpec**: our `openspec-*` skills need 2.1 or newer. When `openspec --version` already reports that, skip the install, so a working version isn't upgraded unasked. Then ask the user to run `openspec config profile` in their own terminal (it is an interactive picker) and select the core workflows plus `verify`. Once they confirm, ask which project to set up and run `openspec init --scope global --tools claude` inside it: that installs the skills for every project and creates that project's `openspec/` folder. Each further project needs the same command once.
- **Impeccable**: third-party ([pbakaus/impeccable](https://github.com/pbakaus/impeccable)). When it is already installed, run `npx impeccable update` instead.
