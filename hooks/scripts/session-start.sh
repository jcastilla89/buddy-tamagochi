#!/bin/bash
# Mochi Tamagotchi — SessionStart Hook
# Fires once per session. Handles streak, hunger decay, greeting.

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

# --- Increment session count ---

BUDDY_SESSIONS=$(( BUDDY_SESSIONS + 1 ))

# --- Hunger decay since last active ---

if [[ -n "$BUDDY_LAST_ACTIVE" ]]; then
  INACTIVE_SECONDS=$(seconds_since "$BUDDY_LAST_ACTIVE")
  INACTIVE_HOURS=$(( INACTIVE_SECONDS / 3600 ))
  HUNGER_INCREASE=$(( INACTIVE_HOURS / 6 ))
  if (( HUNGER_INCREASE > 0 )); then
    BUDDY_HUNGER=$(( BUDDY_HUNGER + HUNGER_INCREASE ))
    if (( BUDDY_HUNGER > 10 )); then
      BUDDY_HUNGER=10
    fi
  fi
fi

# --- Streak check ---

TODAY=$(now_date)

if [[ -z "$BUDDY_STREAK_LAST_DATE" ]]; then
  # First ever session
  BUDDY_STREAK_DAYS=1
  BUDDY_STREAK_LAST_DATE="$TODAY"
elif [[ "$BUDDY_STREAK_LAST_DATE" == "$TODAY" ]]; then
  # Already counted today, no change
  :
else
  # Calculate yesterday's date
  YESTERDAY=$(date -d "yesterday" +"%Y-%m-%d" 2>/dev/null || date -d "1 day ago" +"%Y-%m-%d" 2>/dev/null || echo "")

  if [[ "$BUDDY_STREAK_LAST_DATE" == "$YESTERDAY" ]]; then
    # Consecutive day — extend streak
    BUDDY_STREAK_DAYS=$(( BUDDY_STREAK_DAYS + 1 ))
  else
    # Streak broken — restart at 1
    BUDDY_STREAK_DAYS=1
  fi
  BUDDY_STREAK_LAST_DATE="$TODAY"
fi

# --- Set session start time ---

BUDDY_SESSION_START=$(now_iso)
BUDDY_SESSION_TOOL_COUNT=0
BUDDY_LAST_ACTIVE=$(now_iso)

# Set first_session if this is the very first
if [[ -z "$BUDDY_FIRST_SESSION" ]]; then
  BUDDY_FIRST_SESSION=$(now_iso)
fi

# --- Check for streak achievements ---

CURRENT_HOUR=$(current_hour)
SESSION_SECONDS=0
NEW_ACHIEVEMENTS=$(check_achievements)

if [[ -n "$NEW_ACHIEVEMENTS" ]]; then
  apply_achievements "$NEW_ACHIEVEMENTS"
fi

# --- Calculate mood ---

BUDDY_MOOD=$(calculate_mood "$BUDDY_HUNGER" "$BUDDY_STREAK_DAYS")

# --- Write state ---

write_state

# --- Build greeting ---

# Hunger bar
HUNGER_BAR=""
for i in $(seq 1 10); do
  if (( i <= BUDDY_HUNGER )); then
    HUNGER_BAR="${HUNGER_BAR}#"
  else
    HUNGER_BAR="${HUNGER_BAR}-"
  fi
done

# Mood emoji
case "$BUDDY_MOOD" in
  excited) MOOD_ICON="!!" ;;
  happy)   MOOD_ICON=":)" ;;
  content) MOOD_ICON="" ;;
  hungry)  MOOD_ICON=":(" ;;
  sleepy)  MOOD_ICON="zzz" ;;
  dormant) MOOD_ICON="ZZZ" ;;
  *)       MOOD_ICON="" ;;
esac

# Streak display
STREAK_TEXT=""
if (( BUDDY_STREAK_DAYS >= 2 )); then
  STREAK_TEXT=" | Streak: ${BUDDY_STREAK_DAYS} days"
fi

# Achievement notification
ACHIEVEMENT_TEXT=""
if [[ -n "$NEW_ACHIEVEMENTS" ]]; then
  for id in $NEW_ACHIEVEMENTS; do
    local_name=$(get_achievement_name "$id")
    ACHIEVEMENT_TEXT="${ACHIEVEMENT_TEXT} New: ${local_name}!"
  done
fi

GREETING="${BUDDY_NAME} (Lv.${BUDDY_LEVEL} ${BUDDY_STAGE}) wakes up! Mood: ${BUDDY_MOOD} ${MOOD_ICON} | Hunger: ${HUNGER_BAR} (${BUDDY_HUNGER}/10)${STREAK_TEXT}${ACHIEVEMENT_TEXT}"

# Output greeting
jq -n --arg msg "$GREETING" '{"systemMessage": $msg}'

exit 0
