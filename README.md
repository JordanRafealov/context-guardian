# Context Guardian

Prevents context limit deaths in Claude Code. Never lose work to "context limit reached" again.

## The Problem

Claude Code has a finite context window. During long sessions, the context fills up and Claude loses all state -- current task, decisions made, files being edited, everything. Gone.

The built-in `/compact` command helps, but Claude has to remember to run it. It doesn't.

## The Solution

Context Guardian is a set of Claude Code hooks that:

1. **Count** every tool call in the session
2. **Warn** Claude with escalating urgency as the count rises
3. **Block** expensive tools at the hard limit, forcing Claude to save state and compact
4. **Preserve** work across compactions via automatic checkpoint loading
5. **Resume** sessions by re-injecting the last checkpoint on startup

### How It Works

| Tool Calls | Behavior |
|---|---|
| 0-24 | Normal operation |
| 25, 30, 35 | Gentle reminder every 5 calls |
| 40-54 | Warning on every single call |
| 55-64 | Critical warning -- announces imminent block |
| 65+ | **Hard block** on Read, Bash, Grep, Glob, Task, WebFetch, WebSearch. Only Write/Edit allowed so Claude can save the checkpoint. |

When blocked, Claude's only option is to:
1. Write its current state to `~/.claude/checkpoints/CHECKPOINT.md`
2. Ask you to run `/compact`
3. After `/compact`, the counter resets and work continues from the checkpoint

### Checkpoint Format

Claude saves a structured checkpoint with: current task, what's done, what's in progress, what's remaining, key files, and important context. This survives compaction and session restarts.

### Session Resume

On session start, if a checkpoint exists (< 24h old), it's automatically injected into Claude's context. Claude picks up right where it left off.

## Installation

```bash
git clone https://github.com/AISystemsSociety/context-guardian.git
cd context-guardian
bash install.sh
```

The installer:
- Copies scripts to `~/.claude/scripts/`
- Creates `~/.claude/checkpoints/` directory
- Initializes the tool counter
- If no `settings.json` exists, creates one with the hooks pre-configured
- If `settings.json` exists, tells you which hooks to add manually

### Manual Hook Setup

If you have an existing `settings.json`, merge in the hooks from `settings-template.json`:

**PreToolUse** -- blocks expensive tools at 65+ calls:
```json
{
  "matcher": "Read|Bash|Grep|Glob|Task|WebFetch|WebSearch|NotebookEdit",
  "hooks": [{
    "type": "command",
    "command": "bash ~/.claude/scripts/context-gate.sh",
    "statusMessage": "Context gate check..."
  }]
}
```

**PostToolUse** -- counts and warns (no matcher = every tool):
```json
{
  "hooks": [{
    "type": "command",
    "command": "bash ~/.claude/scripts/context-guardian.sh",
    "statusMessage": "Context guardian..."
  }]
}
```

**SessionStart** -- loads checkpoint on start:
```json
{
  "hooks": [{
    "type": "command",
    "command": "bash ~/.claude/scripts/session-resume.sh",
    "statusMessage": "Loading session context..."
  }]
}
```

**SessionStart** (compact matcher) -- reloads after `/compact`:
```json
{
  "matcher": "compact",
  "hooks": [{
    "type": "command",
    "command": "bash ~/.claude/scripts/compact-reload.sh",
    "statusMessage": "Re-injecting context after compaction..."
  }]
}
```

### CLAUDE.md Instructions

Copy the contents of `claudemd-snippet.md` into your project's `CLAUDE.md` file. This teaches Claude the checkpoint protocol -- when to save, what format to use, and what to do when blocked.

## Customizing Thresholds

Edit the numbers in the scripts to adjust sensitivity:

- `context-guardian.sh` -- warning thresholds (default: 25/40/55)
- `context-gate.sh` -- hard block threshold (default: 65)

Lower thresholds = more aggressive (safer but more compactions). Higher = more relaxed.

## Architecture

```
PreToolUse                    PostToolUse
    |                              |
    v                              v
context-gate.sh              context-guardian.sh
(blocks at 65+)              (counts + warns)
    |                              |
    |     ~/.claude/.tool-counter  |
    +----------> reads <-----------+
                writes

SessionStart
    |
    v
session-resume.sh -----> loads CHECKPOINT.md
compact-reload.sh -----> reloads after /compact, resets counter
```

## Files

| File | Hook | Purpose |
|---|---|---|
| `context-guardian.sh` | PostToolUse | Counts tool calls, warns at thresholds |
| `context-gate.sh` | PreToolUse | Blocks expensive tools at 65+ |
| `session-resume.sh` | SessionStart | Loads checkpoint, resets counter |
| `compact-reload.sh` | SessionStart (compact) | Re-injects checkpoint after /compact |
| `settings-template.json` | -- | Hook configuration to merge into settings.json |
| `claudemd-snippet.md` | -- | Instructions to add to CLAUDE.md |

## Requirements

- Claude Code CLI
- Bash
- macOS or Linux (session-resume.sh handles both `stat` variants)

## License

MIT
