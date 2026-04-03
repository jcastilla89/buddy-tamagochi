#!/bin/bash
# Mochi Tamagotchi — PostToolUse Hook
# Fires on every tool use. Tracks activity, checks achievements, feeds Mochi.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Read hook input from stdin
HOOK_INPUT=$(cat)

# Source shared libraries
source "$PLUGIN_ROOT/scripts/lib.sh"
source "$PLUGIN_ROOT/scripts/achievements.sh"

# Quick exit if pet doesn't exist yet
if ! state_exists; then
  exit 0
fi

# Parse current state
parse_state

# Extract tool info from hook input
TOOL_NAME=$(echo "$HOOK_INPUT" | jq -r '.tool_name // ""')
TOOL_INPUT=$(echo "$HOOK_INPUT" | jq -r '.tool_input // ""')

# --- Increment counters ---

BUDDY_SESSION_TOOL_COUNT=$(( BUDDY_SESSION_TOOL_COUNT + 1 ))
BUDDY_LAST_ACTIVE=$(now_iso)

case "$TOOL_NAME" in
  Write)
    BUDDY_FILES_CREATED=$(( BUDDY_FILES_CREATED + 1 ))
    add_tool_type "Write"
    ;;
  Edit|MultiEdit)
    BUDDY_FILES_EDITED=$(( BUDDY_FILES_EDITED + 1 ))
    add_tool_type "Edit"
    ;;
  Bash)
    BUDDY_COMMANDS_RUN=$(( BUDDY_COMMANDS_RUN + 1 ))
    add_tool_type "Bash"
    # Check for git commit
    COMMAND_TEXT=$(echo "$HOOK_INPUT" | jq -r '.tool_input.command // ""')
    if echo "$COMMAND_TEXT" | grep -q 'git commit'; then
      BUDDY_COMMITS=$(( BUDDY_COMMITS + 1 ))
    fi
    ;;
  Read)
    add_tool_type "Read"
    ;;
  Grep)
    add_tool_type "Grep"
    ;;
  Glob)
    add_tool_type "Glob"
    ;;
  Agent)
    add_tool_type "Agent"
    ;;
  *)
    # Track any other tool type
    add_tool_type "$TOOL_NAME"
    ;;
esac

# --- Time-of-day context for achievements ---

CURRENT_HOUR=$(current_hour)

# --- Session duration for marathon ---

SESSION_SECONDS=0
if [[ -n "$BUDDY_SESSION_START" ]]; then
  SESSION_SECONDS=$(seconds_since "$BUDDY_SESSION_START")
fi

# --- Check for new achievements ---

OLD_STAGE="$BUDDY_STAGE"
NEW_ACHIEVEMENTS=$(check_achievements)

if [[ -n "$NEW_ACHIEVEMENTS" ]]; then
  # Apply achievements (updates XP, hunger, mood, stage, level, sets ACHIEVEMENTS_XP_GAINED)
  apply_achievements "$NEW_ACHIEVEMENTS"
  NEW_STAGE="$BUDDY_STAGE"

  # Build notification message
  MSG=""

  # Check for evolution
  if [[ "$OLD_STAGE" != "$NEW_STAGE" ]]; then
    MSG="EVOLUTION! ${BUDDY_NAME} evolved from ${OLD_STAGE} to ${NEW_STAGE}! "
  fi

  # List new achievements
  for id in $NEW_ACHIEVEMENTS; do
    local_name=$(get_achievement_name "$id")
    local_xp=$(get_achievement_xp "$id")
    MSG="${MSG}${BUDDY_NAME} unlocked ${local_name}! +${local_xp} XP. "
  done

  MSG="${MSG}(Total: +${ACHIEVEMENTS_XP_GAINED} XP | Lv.${BUDDY_LEVEL} ${NEW_STAGE} | Hunger: ${BUDDY_HUNGER}/10)"

  # Write updated state
  write_state

  # Output system message
  jq -n --arg msg "$MSG" '{"systemMessage": $msg}'
else
  # No achievements — silently update counters
  write_state
fi

exit 0
