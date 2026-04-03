#!/bin/bash
# Mochi Tamagotchi — Kaomoji ASCII Art Renderer
# Usage: render.sh <stage> <mood>
# Outputs ASCII art to stdout.

set -euo pipefail

STAGE="${1:-egg}"
MOOD="${2:-content}"

# --- Face for each mood ---

get_face() {
  case "$1" in
    excited) echo "(OvO)" ;;
    happy)   echo "(owo)" ;;
    content) echo "(._.)" ;;
    hungry)  echo "(T_T)" ;;
    sleepy)  echo "(-_-)" ;;
    dormant) echo "(u_u)" ;;
    *)       echo "(._.)" ;;
  esac
}

# --- Passive animation frame ---
# Alternates based on current second (even/odd) for subtle movement

get_animated_face() {
  local mood="$1"
  local sec
  sec=$(date +%S | sed 's/^0//')
  sec=${sec:-0}

  if [[ "$mood" == "happy" ]]; then
    if (( sec % 2 == 0 )); then echo "(owo)"
    else echo "(OwO)"
    fi
  elif [[ "$mood" == "excited" ]]; then
    if (( sec % 2 == 0 )); then echo "(OvO)"
    else echo "(OVO)"
    fi
  else
    get_face "$mood"
  fi
}

# --- Suffix (z z z for sleepy/dormant, bounce for excited) ---

get_suffix() {
  case "$1" in
    sleepy)  echo "   z z z" ;;
    dormant) echo "   z z z" ;;
    excited) echo "  ~bounce~" ;;
    *)       echo "" ;;
  esac
}

# --- Render by stage ---

render_egg() {
  local face
  face=$(get_face "$MOOD")
  local suffix
  suffix=$(get_suffix "$MOOD")
  # Egg shows dots regardless of mood (it's an egg)
  cat <<'ART'
   ___
  / ~ \
  | . |
  \___/
ART
  if [[ -n "$suffix" ]]; then
    echo "$suffix"
  fi
}

render_hatchling() {
  local face
  face=$(get_animated_face "$MOOD")
  local suffix
  suffix=$(get_suffix "$MOOD")
  cat <<ART
   ,_,
  ${face}
  /| |\\
   | |
   d b
ART
  if [[ -n "$suffix" ]]; then
    echo "$suffix"
  fi
}

render_sprout() {
  local face
  face=$(get_animated_face "$MOOD")
  local suffix
  suffix=$(get_suffix "$MOOD")

  # Map mood to eyes
  local eyes
  case "$MOOD" in
    excited) eyes="* *" ;;
    happy)   eyes="o o" ;;
    content) eyes="- -" ;;
    hungry)  eyes="; ;" ;;
    sleepy)  eyes="- -" ;;
    dormant) eyes=". ." ;;
    *)       eyes="o o" ;;
  esac

  # Map mood to mouth
  local mouth
  case "$MOOD" in
    excited) mouth=">w<" ;;
    happy)   mouth=">w<" ;;
    content) mouth=" - " ;;
    hungry)  mouth=">~<" ;;
    sleepy)  mouth=" - " ;;
    dormant) mouth=" - " ;;
    *)       mouth=" - " ;;
  esac

  cat <<ART
   .---.
  / ${eyes} \\
  | ${mouth} |
   \\ --- /
   _|  |_
ART
  if [[ -n "$suffix" ]]; then
    echo "$suffix"
  fi
}

render_buddy() {
  local face
  face=$(get_animated_face "$MOOD")
  local suffix
  suffix=$(get_suffix "$MOOD")

  # Map mood to eyes
  local eyes
  case "$MOOD" in
    excited) eyes="★    ★" ;;
    happy)   eyes="^    ^" ;;
    content) eyes="-    -" ;;
    hungry)  eyes=";    ;" ;;
    sleepy)  eyes="-    -" ;;
    dormant) eyes=".    ." ;;
    *)       eyes="^    ^" ;;
  esac

  cat <<ART
  .-------.
 /  ${eyes}  \\
 |   ${face}   |
 |   \\__/    |
  \\_________/
   _||  ||_
ART
  if [[ -n "$suffix" ]]; then
    echo "$suffix"
  fi
}

render_champion() {
  local face
  face=$(get_animated_face "$MOOD")
  local suffix
  suffix=$(get_suffix "$MOOD")

  cat <<ART
 ╔═.--------.═╗
 ║/  __  __  \\║
 ||  ${face}   ||
 ||   \\__/    ||
 |╚══════════╝|
  ═╗_||  ||_╔═
ART
  if [[ -n "$suffix" ]]; then
    echo "$suffix"
  fi
}

render_legend() {
  local face
  face=$(get_animated_face "$MOOD")
  local suffix
  suffix=$(get_suffix "$MOOD")

  cat <<ART
 ♛ .----------. ♛
 / ♦ ★  __  ★ ♦ \\
 |    ${face}     |
 |     \\__/      |
  [===============]
  ╔╝    ╔╗  ╔╗   ╚╗
  ╚╗    ╚╝  ╚╝   ╔╝
ART
  if [[ -n "$suffix" ]]; then
    echo "$suffix"
  fi
}

# --- Dispatch ---

case "$STAGE" in
  egg)       render_egg ;;
  hatchling) render_hatchling ;;
  sprout)    render_sprout ;;
  buddy)     render_buddy ;;
  champion)  render_champion ;;
  legend)    render_legend ;;
  *)         render_egg ;;
esac
