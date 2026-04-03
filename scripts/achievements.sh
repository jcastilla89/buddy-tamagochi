#!/bin/bash
# Mochi Tamagotchi — Achievement Engine
# Sourced by hook scripts. Requires lib.sh to be sourced first.

# --- Achievement definitions ---
# Each achievement: id, name, description, xp, condition check

ACHIEVEMENT_IDS=(
  first_session first_file first_edit first_commit
  builder_10 builder_50 builder_100 builder_500
  shipper_10 shipper_50 shipper_100
  night_owl early_bird
  streak_3 streak_7 streak_14 streak_30
  vibe_100 vibe_500 vibe_1000
  tool_master marathon centurion creator_50
)

get_achievement_name() {
  case "$1" in
    first_session) echo "First Steps" ;;
    first_file)    echo "Hello World" ;;
    first_edit)    echo "Tinker" ;;
    first_commit)  echo "Shipped It" ;;
    builder_10)    echo "Builder I" ;;
    builder_50)    echo "Builder II" ;;
    builder_100)   echo "Builder III" ;;
    builder_500)   echo "Builder IV" ;;
    shipper_10)    echo "Shipper I" ;;
    shipper_50)    echo "Shipper II" ;;
    shipper_100)   echo "Shipper III" ;;
    night_owl)     echo "Night Owl" ;;
    early_bird)    echo "Early Bird" ;;
    streak_3)      echo "On a Roll" ;;
    streak_7)      echo "Week Warrior" ;;
    streak_14)     echo "Fortnight" ;;
    streak_30)     echo "Monthly Master" ;;
    vibe_100)      echo "Vibe Coder I" ;;
    vibe_500)      echo "Vibe Coder II" ;;
    vibe_1000)     echo "Vibe Coder III" ;;
    tool_master)   echo "Tool Master" ;;
    marathon)      echo "Marathon" ;;
    centurion)     echo "Centurion" ;;
    creator_50)    echo "Creator" ;;
    *) echo "Unknown" ;;
  esac
}

get_achievement_description() {
  case "$1" in
    first_session) echo "Start your first session" ;;
    first_file)    echo "Create your first file" ;;
    first_edit)    echo "Edit your first file" ;;
    first_commit)  echo "Make your first commit" ;;
    builder_10)    echo "Edit 10 files" ;;
    builder_50)    echo "Edit 50 files" ;;
    builder_100)   echo "Edit 100 files" ;;
    builder_500)   echo "Edit 500 files" ;;
    shipper_10)    echo "Make 10 commits" ;;
    shipper_50)    echo "Make 50 commits" ;;
    shipper_100)   echo "Make 100 commits" ;;
    night_owl)     echo "Use a tool between 1-5 AM" ;;
    early_bird)    echo "Use a tool before 7 AM" ;;
    streak_3)      echo "3-day coding streak" ;;
    streak_7)      echo "7-day coding streak" ;;
    streak_14)     echo "14-day coding streak" ;;
    streak_30)     echo "30-day coding streak" ;;
    vibe_100)      echo "100 total tool uses" ;;
    vibe_500)      echo "500 total tool uses" ;;
    vibe_1000)     echo "1000 total tool uses" ;;
    tool_master)   echo "Use all 6 core tool types" ;;
    marathon)      echo "Session longer than 2 hours" ;;
    centurion)     echo "Run 100 commands" ;;
    creator_50)    echo "Create 50 files" ;;
    *) echo "Unknown achievement" ;;
  esac
}

get_achievement_xp() {
  case "$1" in
    first_session) echo 10 ;;
    first_file)    echo 10 ;;
    first_edit)    echo 10 ;;
    first_commit)  echo 15 ;;
    builder_10)    echo 25 ;;
    builder_50)    echo 50 ;;
    builder_100)   echo 100 ;;
    builder_500)   echo 200 ;;
    shipper_10)    echo 30 ;;
    shipper_50)    echo 75 ;;
    shipper_100)   echo 150 ;;
    night_owl)     echo 20 ;;
    early_bird)    echo 20 ;;
    streak_3)      echo 30 ;;
    streak_7)      echo 75 ;;
    streak_14)     echo 150 ;;
    streak_30)     echo 300 ;;
    vibe_100)      echo 25 ;;
    vibe_500)      echo 75 ;;
    vibe_1000)     echo 150 ;;
    tool_master)   echo 50 ;;
    marathon)      echo 40 ;;
    centurion)     echo 50 ;;
    creator_50)    echo 75 ;;
    *) echo 0 ;;
  esac
}

get_achievement_category() {
  case "$1" in
    first_session|first_file|first_edit|first_commit) echo "First Steps" ;;
    builder_*)     echo "Builder" ;;
    shipper_*)     echo "Shipper" ;;
    night_owl|early_bird) echo "Time" ;;
    streak_*)      echo "Streak" ;;
    vibe_*)        echo "Vibe Coder" ;;
    tool_master|marathon|centurion|creator_50) echo "Mastery" ;;
    *) echo "Other" ;;
  esac
}

# --- Check if an achievement's condition is met ---
# Requires BUDDY_* globals from parse_state()
# Optional: CURRENT_HOUR and SESSION_SECONDS can be set by the caller

check_condition() {
  local id="$1"
  case "$id" in
    first_session) (( BUDDY_SESSIONS >= 1 )) ;;
    first_file)    (( BUDDY_FILES_CREATED >= 1 )) ;;
    first_edit)    (( BUDDY_FILES_EDITED >= 1 )) ;;
    first_commit)  (( BUDDY_COMMITS >= 1 )) ;;
    builder_10)    (( BUDDY_FILES_EDITED >= 10 )) ;;
    builder_50)    (( BUDDY_FILES_EDITED >= 50 )) ;;
    builder_100)   (( BUDDY_FILES_EDITED >= 100 )) ;;
    builder_500)   (( BUDDY_FILES_EDITED >= 500 )) ;;
    shipper_10)    (( BUDDY_COMMITS >= 10 )) ;;
    shipper_50)    (( BUDDY_COMMITS >= 50 )) ;;
    shipper_100)   (( BUDDY_COMMITS >= 100 )) ;;
    night_owl)
      local hour="${CURRENT_HOUR:-$(current_hour)}"
      (( hour >= 1 && hour < 5 ))
      ;;
    early_bird)
      local hour="${CURRENT_HOUR:-$(current_hour)}"
      (( hour >= 5 && hour < 7 ))
      ;;
    streak_3)      (( BUDDY_STREAK_DAYS >= 3 )) ;;
    streak_7)      (( BUDDY_STREAK_DAYS >= 7 )) ;;
    streak_14)     (( BUDDY_STREAK_DAYS >= 14 )) ;;
    streak_30)     (( BUDDY_STREAK_DAYS >= 30 )) ;;
    vibe_100)
      local total=$(( BUDDY_FILES_CREATED + BUDDY_FILES_EDITED + BUDDY_COMMANDS_RUN + BUDDY_SESSION_TOOL_COUNT ))
      (( total >= 100 ))
      ;;
    vibe_500)
      local total=$(( BUDDY_FILES_CREATED + BUDDY_FILES_EDITED + BUDDY_COMMANDS_RUN + BUDDY_SESSION_TOOL_COUNT ))
      (( total >= 500 ))
      ;;
    vibe_1000)
      local total=$(( BUDDY_FILES_CREATED + BUDDY_FILES_EDITED + BUDDY_COMMANDS_RUN + BUDDY_SESSION_TOOL_COUNT ))
      (( total >= 1000 ))
      ;;
    tool_master)
      local count
      count=$(count_tool_types)
      (( count >= 6 ))
      ;;
    marathon)
      local secs="${SESSION_SECONDS:-0}"
      (( secs >= 7200 ))
      ;;
    centurion)     (( BUDDY_COMMANDS_RUN >= 100 )) ;;
    creator_50)    (( BUDDY_FILES_CREATED >= 50 )) ;;
    *) return 1 ;;
  esac
}

# --- Check all achievements, return newly unlocked ones ---
# Prints space-separated list of newly unlocked achievement IDs

check_achievements() {
  local new_achievements=""

  for id in "${ACHIEVEMENT_IDS[@]}"; do
    # Skip already unlocked
    if has_achievement "$id"; then
      continue
    fi

    # Check condition (suppress errors from arithmetic on empty values)
    if check_condition "$id" 2>/dev/null; then
      if [[ -z "$new_achievements" ]]; then
        new_achievements="$id"
      else
        new_achievements="$new_achievements $id"
      fi
    fi
  done

  echo "$new_achievements"
}

# --- Apply newly unlocked achievements ---
# Updates XP, hunger, achievements list, stage, level, mood
# Sets ACHIEVEMENTS_XP_GAINED global (do NOT call in a subshell)

apply_achievements() {
  local new_ids="$1"
  ACHIEVEMENTS_XP_GAINED=0

  for id in $new_ids; do
    local xp
    xp=$(get_achievement_xp "$id")
    ACHIEVEMENTS_XP_GAINED=$(( ACHIEVEMENTS_XP_GAINED + xp ))

    # Add to achievements list
    if [[ -z "$BUDDY_ACHIEVEMENTS" ]]; then
      BUDDY_ACHIEVEMENTS="$id"
    else
      BUDDY_ACHIEVEMENTS="${BUDDY_ACHIEVEMENTS},${id}"
    fi
  done

  # Apply XP
  BUDDY_XP=$(( BUDDY_XP + ACHIEVEMENTS_XP_GAINED ))

  # Recalculate level and stage
  BUDDY_LEVEL=$(calculate_level "$BUDDY_XP")
  BUDDY_STAGE=$(calculate_stage "$BUDDY_XP")

  # Feed: reduce hunger by 2 per achievement
  local count=0
  for _ in $new_ids; do count=$(( count + 1 )); done
  local hunger_reduction=$(( count * 2 ))
  BUDDY_HUNGER=$(( BUDDY_HUNGER - hunger_reduction ))
  if (( BUDDY_HUNGER < 0 )); then
    BUDDY_HUNGER=0
  fi

  # Update last fed time
  BUDDY_LAST_FED=$(now_iso)

  # Recalculate mood
  BUDDY_MOOD=$(calculate_mood "$BUDDY_HUNGER" "$BUDDY_STREAK_DAYS")
}
