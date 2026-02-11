#!/bin/bash
# Compact Reload — SessionStart hook (compact matcher)
# Fires after /compact: resets counter, re-injects checkpoint

COUNTER_FILE="$HOME/.claude/.tool-counter"
CHECKPOINT_FILE="$HOME/.claude/checkpoints/CHECKPOINT.md"

# Reset tool counter after compaction
echo "0" > "$COUNTER_FILE"

echo "POST-COMPACTION: Context compacted. Counter reset to 0."
echo "Re-read CLAUDE.md and MEMORY.md for full context."

# Re-inject checkpoint if it exists
if [ -f "$CHECKPOINT_FILE" ]; then
    echo ""
    echo "===== CHECKPOINT (preserved through compaction) ====="
    cat "$CHECKPOINT_FILE"
    echo "===== END CHECKPOINT ====="
    echo ""
    echo "Continue from this checkpoint. Re-read any files referenced above before proceeding."
fi
