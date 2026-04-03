#!/bin/bash
# Mochi Tamagotchi — Status Line Output
# Outputs a compact pet status for the Claude Code status bar.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Global state file
STATE_FILE="$HOME/.claude/buddy-tamagochi.local.md"

if [[ ! -f "$STATE_FILE" ]]; then
  exit 0
fi

# Parse state
FRONTMATTER=$(sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$STATE_FILE")

NAME=$(echo "$FRONTMATTER" | grep '^name:' | sed 's/^name: *//' | sed 's/^"\(.*\)"$/\1/')
STAGE=$(echo "$FRONTMATTER" | grep '^stage:' | sed 's/^stage: *//' | sed 's/^"\(.*\)"$/\1/')
XP=$(echo "$FRONTMATTER" | grep '^xp:' | sed 's/^xp: *//')
LEVEL=$(echo "$FRONTMATTER" | grep '^level:' | sed 's/^level: *//')
MOOD=$(echo "$FRONTMATTER" | grep '^mood:' | sed 's/^mood: *//' | sed 's/^"\(.*\)"$/\1/')
HUNGER=$(echo "$FRONTMATTER" | grep '^hunger:' | sed 's/^hunger: *//')
STREAK=$(echo "$FRONTMATTER" | grep '^streak_days:' | sed 's/^streak_days: *//')
ACHIEVEMENTS=$(echo "$FRONTMATTER" | grep '^achievements:' | sed 's/^achievements: *//' | sed 's/^"\(.*\)"$/\1/')

NAME="${NAME:-Mochi}"
STAGE="${STAGE:-egg}"
XP="${XP:-0}"
LEVEL="${LEVEL:-0}"
MOOD="${MOOD:-content}"
HUNGER="${HUNGER:-5}"
STREAK="${STREAK:-0}"

# --- Next stage threshold ---
case "$STAGE" in
  egg)       NEXT_XP=50;   NEXT_STAGE="Hatchling" ;;
  hatchling) NEXT_XP=200;  NEXT_STAGE="Sprout" ;;
  sprout)    NEXT_XP=500;  NEXT_STAGE="Buddy" ;;
  buddy)     NEXT_XP=1500; NEXT_STAGE="Champion" ;;
  champion)  NEXT_XP=5000; NEXT_STAGE="Legend" ;;
  legend)    NEXT_XP=9999; NEXT_STAGE="MAX" ;;
  *)         NEXT_XP=50;   NEXT_STAGE="Hatchling" ;;
esac

# --- XP progress bar (8 chars wide) ---
if (( NEXT_XP > 0 )); then
  PROGRESS=$(( (XP * 8) / NEXT_XP ))
  if (( PROGRESS > 8 )); then PROGRESS=8; fi
else
  PROGRESS=8
fi
XPBAR_FILLED=""
XPBAR_EMPTY=""
for ((i=0; i<PROGRESS; i++)); do XPBAR_FILLED="${XPBAR_FILLED}━"; done
for ((i=PROGRESS; i<8; i++)); do XPBAR_EMPTY="${XPBAR_EMPTY}─"; done

# --- Face with passive animation ---
SEC=$(date +%S | sed 's/^0//')
SEC=${SEC:-0}

case "$MOOD" in
  excited)
    if (( SEC % 2 == 0 )); then FACE="(OvO)"; else FACE="(OVO)"; fi
    ;;
  happy)
    if (( SEC % 2 == 0 )); then FACE="(owo)"; else FACE="(OwO)"; fi
    ;;
  content)
    if (( SEC % 3 == 0 )); then FACE="(._.)"; else FACE="(. .)"; fi
    ;;
  hungry)
    if (( SEC % 2 == 0 )); then FACE="(T_T)"; else FACE="(;_;)"; fi
    ;;
  sleepy)   FACE="(-_-) z" ;;
  dormant)  FACE="(u_u) zz" ;;
  *)        FACE="(._.)" ;;
esac

# --- Stage decoration ---
case "$STAGE" in
  egg)       DECO_L=""; DECO_R="" ;;
  hatchling) DECO_L="~"; DECO_R="~" ;;
  sprout)    DECO_L="*"; DECO_R="*" ;;
  buddy)     DECO_L="+"; DECO_R="+" ;;
  champion)  DECO_L="★"; DECO_R="★" ;;
  legend)    DECO_L="♛"; DECO_R="♛" ;;
  *)         DECO_L=""; DECO_R="" ;;
esac

# --- Achievement count ---
if [[ -z "$ACHIEVEMENTS" ]]; then
  ACH_COUNT=0
else
  ACH_COUNT=$(echo "$ACHIEVEMENTS" | tr ',' '\n' | wc -l | tr -d ' ')
fi

# --- Hunger icons ---
if (( HUNGER <= 2 )); then
  HUNGER_ICON="♥"
elif (( HUNGER <= 5 )); then
  HUNGER_ICON="♡"
elif (( HUNGER <= 8 )); then
  HUNGER_ICON="!"
else
  HUNGER_ICON="!!"
fi

# --- Streak fire ---
STREAK_TEXT=""
if (( STREAK >= 3 )); then
  STREAK_TEXT=" ${STREAK}d"
fi

# --- Colors ---
# Face color based on mood
case "$MOOD" in
  excited)  FACE_COLOR="\033[38;2;255;215;0m" ;;    # Gold
  happy)    FACE_COLOR="\033[38;2;119;221;119m" ;;   # Green
  content)  FACE_COLOR="\033[38;2;173;216;230m" ;;   # Light blue
  hungry)   FACE_COLOR="\033[38;2;255;165;0m" ;;     # Orange
  sleepy)   FACE_COLOR="\033[38;2;147;112;219m" ;;   # Purple
  dormant)  FACE_COLOR="\033[38;2;128;128;128m" ;;   # Gray
  *)        FACE_COLOR="\033[0m" ;;
esac

# Name color - white bold
NAME_COLOR="\033[1;97m"

# XP bar colors - filled is cyan, empty is dim
XP_FILLED_COLOR="\033[38;2;0;255;204m"
XP_EMPTY_COLOR="\033[2m"

# Stage decoration color
case "$STAGE" in
  champion)  DECO_COLOR="\033[38;2;255;215;0m" ;;   # Gold stars
  legend)    DECO_COLOR="\033[38;2;255;100;255m" ;;  # Pink crown
  *)         DECO_COLOR="\033[38;2;150;150;150m" ;;  # Gray
esac

# Dim color for secondary info
DIM="\033[2m"
RESET="\033[0m"

# --- Build output ---
# Format: ★ (owo) Mochi Lv.3 ━━━━──── 60/200 ♥ 3d ★
printf "${DECO_COLOR}${DECO_L}${RESET} "
printf "${FACE_COLOR}${FACE}${RESET} "
printf "${NAME_COLOR}${NAME}${RESET} "
printf "${DIM}Lv.${LEVEL}${RESET} "
printf "${XP_FILLED_COLOR}${XPBAR_FILLED}${RESET}${XP_EMPTY_COLOR}${XPBAR_EMPTY}${RESET} "
printf "${DIM}${XP}/${NEXT_XP}${RESET} "
printf "${FACE_COLOR}${HUNGER_ICON}${RESET}"
printf "${STREAK_TEXT}"
printf " ${DIM}${ACH_COUNT}/24${RESET}"
printf " ${DECO_COLOR}${DECO_R}${RESET}"
