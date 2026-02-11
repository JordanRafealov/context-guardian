#!/bin/bash
# Context Guardian — Installer for Claude Code
# Prevents context limit deaths with automatic checkpointing + hard tool blocking
#
# Usage: bash install.sh

set -e

SCRIPTS_DIR="$HOME/.claude/scripts"
CHECKPOINTS_DIR="$HOME/.claude/checkpoints"
SETTINGS_FILE="$HOME/.claude/settings.json"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Context Guardian — Installing..."
echo ""

# Create directories
mkdir -p "$SCRIPTS_DIR"
mkdir -p "$CHECKPOINTS_DIR"

# Copy scripts
cp "$SCRIPT_DIR/scripts/context-guardian.sh" "$SCRIPTS_DIR/"
cp "$SCRIPT_DIR/scripts/context-gate.sh" "$SCRIPTS_DIR/"
cp "$SCRIPT_DIR/scripts/session-resume.sh" "$SCRIPTS_DIR/"
cp "$SCRIPT_DIR/scripts/compact-reload.sh" "$SCRIPTS_DIR/"
chmod +x "$SCRIPTS_DIR/context-guardian.sh"
chmod +x "$SCRIPTS_DIR/context-gate.sh"
chmod +x "$SCRIPTS_DIR/context-resume.sh" 2>/dev/null
chmod +x "$SCRIPTS_DIR/session-resume.sh"
chmod +x "$SCRIPTS_DIR/compact-reload.sh"

echo "Scripts installed to $SCRIPTS_DIR"

# Initialize counter
echo "0" > "$HOME/.claude/.tool-counter"

# Check if settings.json exists
if [ ! -f "$SETTINGS_FILE" ]; then
    echo "No settings.json found. Creating one with Context Guardian hooks..."
    cp "$SCRIPT_DIR/settings-template.json" "$SETTINGS_FILE"
    echo "Created $SETTINGS_FILE"
else
    echo ""
    echo "settings.json already exists at $SETTINGS_FILE"
    echo ""
    echo "You need to MANUALLY merge the hooks from settings-template.json into your existing settings."
    echo "Open both files and add the hook entries under PreToolUse, PostToolUse, and SessionStart."
    echo ""
    echo "Quick reference — add these hooks:"
    echo ""
    echo "  PreToolUse:  context-gate.sh    (matcher: Read|Bash|Grep|Glob|Task|WebFetch|WebSearch|NotebookEdit)"
    echo "  PostToolUse: context-guardian.sh (no matcher — fires on every tool call)"
    echo "  SessionStart: session-resume.sh (no matcher — fires on every session start)"
    echo "  SessionStart: compact-reload.sh (matcher: compact — fires after /compact)"
    echo ""
    echo "See settings-template.json for the exact JSON to copy."
fi

echo ""
echo "Installation complete."
echo ""
echo "IMPORTANT: Add the following to your CLAUDE.md for Claude to understand the system:"
echo ""
echo "  ## Context Guardian Protocol"
echo "  - A PostToolUse hook counts tool calls and warns at 25/40/55"
echo "  - A PreToolUse hook BLOCKS Read/Bash/Grep/Glob at 65+ calls"
echo "  - When blocked: write ~/.claude/checkpoints/CHECKPOINT.md, then run /compact"
echo "  - /compact resets the counter to 0 and re-injects the checkpoint"
echo "  - On session start, any checkpoint < 24h old is automatically loaded"
echo ""
echo "Restart Claude Code to activate."
