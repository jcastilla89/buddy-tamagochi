#!/bin/bash
# Mochi + Pulse — Combined Status Line Wrapper
# Shows Mochi pet status first, then the claude-pulse usage bars.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --- Mochi status ---
MOCHI_OUTPUT=$(bash "$SCRIPT_DIR/statusline.sh" 2>/dev/null || echo "")

# --- Pulse status ---
PYTHON_CMD="$HOME/AppData/Local/Microsoft/WindowsApps/PythonSoftwareFoundation.Python.3.13_qbz5n2kfra8p0/python.exe"
PULSE_SCRIPT="$HOME/.claude-pulse/claude_status.py"
PULSE_OUTPUT=""
if [[ -f "$PULSE_SCRIPT" ]]; then
  PULSE_OUTPUT=$("$PYTHON_CMD" "$PULSE_SCRIPT" 2>/dev/null || echo "")
fi

# --- Combine ---
if [[ -n "$MOCHI_OUTPUT" && -n "$PULSE_OUTPUT" ]]; then
  printf "%b | %b" "$MOCHI_OUTPUT" "$PULSE_OUTPUT"
elif [[ -n "$MOCHI_OUTPUT" ]]; then
  printf "%b" "$MOCHI_OUTPUT"
elif [[ -n "$PULSE_OUTPUT" ]]; then
  printf "%b" "$PULSE_OUTPUT"
fi
