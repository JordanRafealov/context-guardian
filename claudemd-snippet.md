## Context Guardian Protocol (MANDATORY)

A hook-based system prevents context limit deaths. Follow it without exception.

### How It Works

A PostToolUse hook counts every tool call. A PreToolUse hook blocks expensive tools at the hard limit.

| Tool Calls | What Happens |
|---|---|
| 25, 30, 35 | Gentle reminder every 5 calls |
| 40-54 | Warning on every call |
| 55-64 | Critical warning -- tools blocked at 65 |
| 65+ | Read, Bash, Grep, Glob, Task, WebFetch, WebSearch BLOCKED. Only Write/Edit allowed. |

### Checkpointing

Write `~/.claude/checkpoints/CHECKPOINT.md` with this format:

```markdown
# Checkpoint -- [Date Time]

## Current Task
[What you're working on]

## Accomplished
- [What's done]

## In Progress
- [What's in the middle of]

## Remaining
- [What still needs to be done]

## Key Files
- [File paths being worked on]

## Key Decisions / Context
- [Anything that would be lost on compaction]
```

**When to checkpoint:**
- After completing any subtask
- When Context Guardian warns (40+ tool calls)
- Before running /compact
- Before ending a session

### Compaction Protocol

1. **Before /compact**: ALWAYS write/update CHECKPOINT.md first
2. **After /compact**: The compact-reload hook re-injects the checkpoint automatically. Read it and continue.
3. **Counter resets**: Tool counter resets to 0 after compaction

### When Blocked (65+ calls)

Your only options are:
1. Write CHECKPOINT.md (Write tool is not blocked)
2. Tell the user to run /compact
3. After /compact, counter resets and work continues
