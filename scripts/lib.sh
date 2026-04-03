#!/bin/bash
# Mochi Tamagotchi — Shared Library
# Sourced by all hook scripts and utilities.

set -euo pipefail

STATE_FILE="$HOME/.claude/buddy-tamagochi.local.md"

# --- State existence check ---

state_exists() {
  [[ -f "$STATE_FILE" ]]
}

# --- Parse full state into global variables ---

parse_state() {
  local frontmatter
  frontmatter=$(sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$STATE_FILE")

  BUDDY_NAME=$(echo "$frontmatter" | grep '^name:' | sed 's/^name: *//' | sed 's/^"\(.*\)"$/\1/')
  BUDDY_STAGE=$(echo "$frontmatter" | grep '^stage:' | sed 's/^stage: *//' | sed 's/^"\(.*\)"$/\1/')
  BUDDY_XP=$(echo "$frontmatter" | grep '^xp:' | sed 's/^xp: *//')
  BUDDY_LEVEL=$(echo "$frontmatter" | grep '^level:' | sed 's/^level: *//')
  BUDDY_MOOD=$(echo "$frontmatter" | grep '^mood:' | sed 's/^mood: *//' | sed 's/^"\(.*\)"$/\1/')
  BUDDY_HUNGER=$(echo "$frontmatter" | grep '^hunger:' | sed 's/^hunger: *//')

  BUDDY_FILES_CREATED=$(echo "$frontmatter" | grep '^files_created:' | sed 's/^files_created: *//')
  BUDDY_FILES_EDITED=$(echo "$frontmatter" | grep '^files_edited:' | sed 's/^files_edited: *//')
  BUDDY_COMMITS=$(echo "$frontmatter" | grep '^commits:' | sed 's/^commits: *//')
  BUDDY_COMMANDS_RUN=$(echo "$frontmatter" | grep '^commands_run:' | sed 's/^commands_run: *//')
  BUDDY_SESSIONS=$(echo "$frontmatter" | grep '^sessions:' | sed 's/^sessions: *//')
  BUDDY_TOOLS_USED=$(echo "$frontmatter" | grep '^tools_used_types:' | sed 's/^tools_used_types: *//' | sed 's/^"\(.*\)"$/\1/')

  BUDDY_FIRST_SESSION=$(echo "$frontmatter" | grep '^first_session:' | sed 's/^first_session: *//' | sed 's/^"\(.*\)"$/\1/')
  BUDDY_LAST_ACTIVE=$(echo "$frontmatter" | grep '^last_active:' | sed 's/^last_active: *//' | sed 's/^"\(.*\)"$/\1/')
  BUDDY_LAST_FED=$(echo "$frontmatter" | grep '^last_fed:' | sed 's/^last_fed: *//' | sed 's/^"\(.*\)"$/\1/')
  BUDDY_SESSION_START=$(echo "$frontmatter" | grep '^session_start_time:' | sed 's/^session_start_time: *//' | sed 's/^"\(.*\)"$/\1/')

  BUDDY_STREAK_DAYS=$(echo "$frontmatter" | grep '^streak_days:' | sed 's/^streak_days: *//')
  BUDDY_STREAK_LAST_DATE=$(echo "$frontmatter" | grep '^streak_last_date:' | sed 's/^streak_last_date: *//' | sed 's/^"\(.*\)"$/\1/')

  BUDDY_ACHIEVEMENTS=$(echo "$frontmatter" | grep '^achievements:' | sed 's/^achievements: *//' | sed 's/^"\(.*\)"$/\1/')
  BUDDY_SESSION_TOOL_COUNT=$(echo "$frontmatter" | grep '^session_tool_count:' | sed 's/^session_tool_count: *//')

  # Default empty numerics to 0
  BUDDY_XP=${BUDDY_XP:-0}
  BUDDY_LEVEL=${BUDDY_LEVEL:-0}
  BUDDY_HUNGER=${BUDDY_HUNGER:-5}
  BUDDY_FILES_CREATED=${BUDDY_FILES_CREATED:-0}
  BUDDY_FILES_EDITED=${BUDDY_FILES_EDITED:-0}
  BUDDY_COMMITS=${BUDDY_COMMITS:-0}
  BUDDY_COMMANDS_RUN=${BUDDY_COMMANDS_RUN:-0}
  BUDDY_SESSIONS=${BUDDY_SESSIONS:-0}
  BUDDY_STREAK_DAYS=${BUDDY_STREAK_DAYS:-0}
  BUDDY_SESSION_TOOL_COUNT=${BUDDY_SESSION_TOOL_COUNT:-0}
}

# --- Extract a single field from frontmatter ---

get_field() {
  local field="$1"
  sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$STATE_FILE" \
    | grep "^${field}:" \
    | sed "s/^${field}: *//" \
    | sed 's/^"\(.*\)"$/\1/'
}

# --- Atomic state write ---

write_state() {
  local temp_file="${STATE_FILE}.tmp.$$"
  cat > "$temp_file" <<EOF
---
name: "${BUDDY_NAME}"
stage: "${BUDDY_STAGE}"
xp: ${BUDDY_XP}
level: ${BUDDY_LEVEL}
mood: "${BUDDY_MOOD}"
hunger: ${BUDDY_HUNGER}
files_created: ${BUDDY_FILES_CREATED}
files_edited: ${BUDDY_FILES_EDITED}
commits: ${BUDDY_COMMITS}
commands_run: ${BUDDY_COMMANDS_RUN}
sessions: ${BUDDY_SESSIONS}
tools_used_types: "${BUDDY_TOOLS_USED}"
first_session: "${BUDDY_FIRST_SESSION}"
last_active: "${BUDDY_LAST_ACTIVE}"
last_fed: "${BUDDY_LAST_FED}"
session_start_time: "${BUDDY_SESSION_START}"
streak_days: ${BUDDY_STREAK_DAYS}
streak_last_date: "${BUDDY_STREAK_LAST_DATE}"
achievements: "${BUDDY_ACHIEVEMENTS}"
session_tool_count: ${BUDDY_SESSION_TOOL_COUNT}
---
EOF
  mv "$temp_file" "$STATE_FILE"
}

# --- Calculate evolution stage from XP ---

calculate_stage() {
  local xp="${1:-$BUDDY_XP}"
  if   (( xp >= 5000 )); then echo "legend"
  elif (( xp >= 1500 )); then echo "champion"
  elif (( xp >= 500  )); then echo "buddy"
  elif (( xp >= 200  )); then echo "sprout"
  elif (( xp >= 50   )); then echo "hatchling"
  else echo "egg"
  fi
}

# --- Calculate level from XP ---
# level = floor(sqrt(xp / 5))

calculate_level() {
  local xp="${1:-$BUDDY_XP}"
  if (( xp <= 0 )); then
    echo 0
    return
  fi
  # Use awk for sqrt since bash doesn't have it
  awk "BEGIN { printf \"%d\", sqrt($xp / 5) }"
}

# --- Calculate mood from hunger + context ---
# Priority: dormant > sleepy > hungry > happy > content

calculate_mood() {
  local hunger="${1:-$BUDDY_HUNGER}"
  local streak="${2:-$BUDDY_STREAK_DAYS}"

  if   (( hunger >= 9 )); then echo "dormant"
  elif (( hunger >= 7 )); then echo "sleepy"
  elif (( hunger >= 4 )); then echo "hungry"
  elif (( streak >= 3 )); then echo "happy"
  else echo "content"
  fi
}

# --- Check if a specific achievement is already unlocked ---

has_achievement() {
  local id="$1"
  local list="${BUDDY_ACHIEVEMENTS}"
  # Check comma-separated list
  [[ ",$list," == *",$id,"* ]]
}

# --- Add tool type to the used set ---

add_tool_type() {
  local tool="$1"
  if [[ -z "$BUDDY_TOOLS_USED" ]]; then
    BUDDY_TOOLS_USED="$tool"
  elif [[ ",$BUDDY_TOOLS_USED," != *",$tool,"* ]]; then
    BUDDY_TOOLS_USED="${BUDDY_TOOLS_USED},${tool}"
  fi
}

# --- Count unique tool types ---

count_tool_types() {
  if [[ -z "$BUDDY_TOOLS_USED" ]]; then
    echo 0
    return
  fi
  echo "$BUDDY_TOOLS_USED" | tr ',' '\n' | sort -u | wc -l | tr -d ' '
}

# --- Timestamp helpers ---

now_iso() {
  date -u +"%Y-%m-%dT%H:%M:%SZ"
}

now_date() {
  date +"%Y-%m-%d"
}

current_hour() {
  date +"%H" | sed 's/^0//'
}

seconds_since() {
  local timestamp="$1"
  if [[ -z "$timestamp" ]]; then
    echo 0
    return
  fi
  local then_epoch now_epoch
  then_epoch=$(date -d "$timestamp" +%s 2>/dev/null || echo 0)
  now_epoch=$(date +%s)
  echo $(( now_epoch - then_epoch ))
}
