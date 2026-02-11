#!/bin/bash
# Context Gate — PreToolUse hook
# Hard-blocks expensive/context-heavy tools when the context limit is approaching
# Write and Edit are allowed through so Claude can still save checkpoints
#
# Matcher in settings.json targets: Read|Bash|Grep|Glob|Task|WebFetch|WebSearch|NotebookEdit
# Everything else (Write, Edit, AskUserQuestion, etc.) passes through unblocked

COUNTER_FILE="$HOME/.claude/.tool-counter"
COUNT=$(cat "$COUNTER_FILE" 2>/dev/null || echo "0")

if [ "$COUNT" -ge 65 ]; then
    echo "BLOCKED by Context Guardian [$COUNT tool calls]. Context limit is imminent."
    echo ""
    echo "REQUIRED ACTIONS:"
    echo "1. Use the Write tool to save your current task state to ~/.claude/checkpoints/CHECKPOINT.md"
    echo "2. Tell the user: 'I need to run /compact to continue — my context is full.'"
    echo "3. After /compact resets the counter, you can resume from the checkpoint."
    echo ""
    echo "Write and Edit tools are NOT blocked — use them to checkpoint."
    exit 1
fi
