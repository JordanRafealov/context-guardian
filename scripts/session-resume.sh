#!/bin/bash
# Session Resume — SessionStart hook
# Loads active checkpoint if one exists (< 24h old)
# Resets tool counter for fresh session

COUNTER_FILE="$HOME/.claude/.tool-counter"
CHECKPOINT_FILE="$HOME/.claude/checkpoints/CHECKPOINT.md"

# Reset tool counter on session start
echo "0" > "$COUNTER_FILE"

# Check for active checkpoint
if [ -f "$CHECKPOINT_FILE" ]; then
    # Check file age (works on macOS and Linux)
    if stat -f %m "$CHECKPOINT_FILE" > /dev/null 2>&1; then
        # macOS
        FILE_AGE=$(( $(date +%s) - $(stat -f %m "$CHECKPOINT_FILE") ))
        CHECKPOINT_TIME=$(stat -f "%Sm" -t "%b %d %H:%M" "$CHECKPOINT_FILE" 2>/dev/null)
    else
        # Linux
        FILE_AGE=$(( $(date +%s) - $(stat -c %Y "$CHECKPOINT_FILE") ))
        CHECKPOINT_TIME=$(date -r "$CHECKPOINT_FILE" "+%b %d %H:%M" 2>/dev/null)
    fi

    if [ "$FILE_AGE" -lt 86400 ]; then
        echo ""
        echo "===== ACTIVE CHECKPOINT (updated: $CHECKPOINT_TIME) ====="
        cat "$CHECKPOINT_FILE"
        echo "===== END CHECKPOINT ====="
        echo ""
        echo "If resuming this work, continue from the checkpoint above."
        echo "If starting fresh work, say so and the checkpoint will be cleared."
    else
        echo "Stale checkpoint found (>24h old) -- ignoring."
    fi
fi
