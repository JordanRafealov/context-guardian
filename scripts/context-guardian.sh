#!/bin/bash
# Context Guardian — PostToolUse hook
# Counts tool calls and warns Claude with escalating urgency
# Resets on session start and after /compact

COUNTER_FILE="$HOME/.claude/.tool-counter"

# Initialize counter if missing
if [ ! -f "$COUNTER_FILE" ]; then
    echo "0" > "$COUNTER_FILE"
fi

# Increment counter
COUNT=$(cat "$COUNTER_FILE" 2>/dev/null || echo "0")
COUNT=$((COUNT + 1))
echo "$COUNT" > "$COUNTER_FILE"

# Escalating warnings — continuous after threshold, not just at specific counts
if [ "$COUNT" -ge 55 ]; then
    echo "CONTEXT GUARDIAN CRITICAL [$COUNT tool calls]: STOP ALL WORK. Write CHECKPOINT.md NOW. Run /compact. Tools will be BLOCKED at 65."
elif [ "$COUNT" -ge 40 ]; then
    echo "CONTEXT GUARDIAN WARNING [$COUNT tool calls]: Checkpoint NOW. Write ~/.claude/checkpoints/CHECKPOINT.md with current task state, then run /compact."
elif [ "$COUNT" -ge 25 ] && [ $((COUNT % 5)) -eq 0 ]; then
    echo "CONTEXT GUARDIAN [$COUNT tool calls]: Consider checkpointing soon. Write CHECKPOINT.md when you reach a good stopping point."
fi
