# Mochi — Claude Code Tamagotchi Plugin

A virtual pet that lives in your Claude Code sessions. Mochi gets fed by coding achievements, evolves as you level up, and reacts to your work in real time. Designed for vibe coding — it hooks into Claude Code's tool events, so it sees everything your AI writes on your behalf.

No death. No punishment. Just a happy little creature that gets excited when you code.

---

## Installation

1. Clone or copy this plugin to a known path
2. Register it in Claude Code (add to plugin settings or symlink into `~/.claude/plugins/local/buddy-tamagochi/`)
3. Restart Claude Code to load hooks
4. Run `/mochi` to hatch your pet

---

## Quick Start

```
> /mochi
```

On first run, Mochi asks you to name your pet. Then it creates an egg in your project. Start coding — every file you edit, every commit you make, every command you run earns progress toward achievements. Each achievement feeds Mochi and gives XP. Enough XP and Mochi evolves.

---

## Commands

### `/mochi` or `/mochi status`

Shows your pet with ASCII art, stats, and recent achievements.

```
   ,_,
  (o.o)        Mochi (Lv.3 Hatchling)
  /| |\        XP: 73/200 | Mood: happy
   | |         Hunger: ##-------- (2/10)
   d b         Streak: 3 days

  Recent: First Steps, Hello World, Tinker
  "Mochi is bouncing with joy! Keep coding!"
```

### `/mochi achievements`

Lists all achievements grouped by category. Shows unlocked (checkmark) and locked (lock) with progress hints.

```
  Builder
    [x] Tinker — Edit your first file (+10 XP)
    [x] Builder I — Edit 10 files (+25 XP)
    [ ] Builder II — Edit 50 files (22/50) (+50 XP)
    [ ] Builder III — Edit 100 files (+100 XP)
    [ ] Builder IV — Edit 500 files (+200 XP)
```

### `/mochi rename <name>`

Renames your pet. Example: `/mochi rename Pixel`

---

## How It Works

### The Core Loop

1. You code (or your AI codes for you)
2. Claude Code's tools fire (Edit, Write, Bash, etc.)
3. The PostToolUse hook tracks what happened
4. Achievement thresholds are checked
5. If an achievement unlocks: Mochi gets fed, gains XP, and may evolve
6. You see a notification in the conversation

### Achievements = Food

Achievements are the only way to feed Mochi. Each achievement unlocked reduces hunger by 2 (minimum 0). No achievements for a while? Mochi gets hungry, then sleepy — but never dies.

### XP and Leveling

Each achievement gives XP. Your level is calculated as `floor(sqrt(xp / 5))`. Higher levels come slower, keeping the grind interesting.

### Streaks

Consecutive days of coding activity build a streak. Streaks unlock their own achievements (On a Roll at 3 days, Week Warrior at 7, etc.) and keep Mochi happy.

---

## Evolution Stages

Mochi evolves through 6 stages as XP accumulates:

| Stage | XP Required | Description |
|-------|-------------|-------------|
| Egg | 0 | A mysterious egg. Something is stirring inside. |
| Hatchling | 50 | A tiny creature has emerged! Curious and wobbly. |
| Sprout | 200 | Growing fast. Starting to show personality. |
| Buddy | 500 | A full companion. Expressive and engaged. |
| Champion | 1500 | Battle-tested. Decorated and proud. |
| Legend | 5000 | Majestic final form. A true coding legend. |

### Evolution Art

```
EGG           HATCHLING        SPROUT          BUDDY           CHAMPION         LEGEND

 ___            ,_,            .---.          .-------.       ╔═.--------.═╗   ♛ .----------. ♛
/ ~ \          (o.o)          / o o \        /  ^    ^  \     ║/ ★  __  ★ \║   / ♦ ★  __  ★ ♦ \
| . |          /| |\         |  >w<  |      |   (owo)   |    ||  (◕‿◕)   ||  |    (◕ω◕)     |
\___/           | |           \ --- /       |   \__/    |    ||   \__/    ||  |     \__/      |
                d b            _|  |_        \_________/     |╚══════════╝|   [===============]
                                              _||  ||_       ═╗_||  ||_╔═    ╔╝    ╔╗  ╔╗   ╚╗
                                                                              ╚╗    ╚╝  ╚╝   ╔╝
```

When Mochi evolves, you see a transition:

```
✨ EVOLUTION! ✨

   ,_,              .---.
  (o.o)    →→→     / o o \
  /| |\            |  >w<  |
   | |              \ --- /
   d b               _|  |_

Hatchling → Sprout! +50 XP bonus!
```

---

## Achievements

24 achievements across 8 categories. Total XP available: 1880.

### First Steps
| ID | Name | Condition | XP |
|---|---|---|---|
| `first_session` | First Steps | Start your first session | 10 |
| `first_file` | Hello World | Create your first file | 10 |
| `first_edit` | Tinker | Edit your first file | 10 |
| `first_commit` | Shipped It | Make your first commit | 15 |

### Builder
| ID | Name | Condition | XP |
|---|---|---|---|
| `builder_10` | Builder I | Edit 10 files | 25 |
| `builder_50` | Builder II | Edit 50 files | 50 |
| `builder_100` | Builder III | Edit 100 files | 100 |
| `builder_500` | Builder IV | Edit 500 files | 200 |

### Shipper
| ID | Name | Condition | XP |
|---|---|---|---|
| `shipper_10` | Shipper I | Make 10 commits | 30 |
| `shipper_50` | Shipper II | Make 50 commits | 75 |
| `shipper_100` | Shipper III | Make 100 commits | 150 |

### Time
| ID | Name | Condition | XP |
|---|---|---|---|
| `night_owl` | Night Owl | Use a tool between 1-5 AM | 20 |
| `early_bird` | Early Bird | Use a tool before 7 AM | 20 |

### Streak
| ID | Name | Condition | XP |
|---|---|---|---|
| `streak_3` | On a Roll | 3-day coding streak | 30 |
| `streak_7` | Week Warrior | 7-day coding streak | 75 |
| `streak_14` | Fortnight | 14-day coding streak | 150 |
| `streak_30` | Monthly Master | 30-day coding streak | 300 |

### Vibe Coder
| ID | Name | Condition | XP |
|---|---|---|---|
| `vibe_100` | Vibe Coder I | 100 total tool uses | 25 |
| `vibe_500` | Vibe Coder II | 500 total tool uses | 75 |
| `vibe_1000` | Vibe Coder III | 1000 total tool uses | 150 |

### Mastery
| ID | Name | Condition | XP |
|---|---|---|---|
| `tool_master` | Tool Master | Use all 6 core tool types | 50 |
| `marathon` | Marathon | Session longer than 2 hours | 40 |
| `centurion` | Centurion | Run 100 commands | 50 |
| `creator_50` | Creator | Create 50 files | 75 |

---

## Mood System

Mochi's mood is determined by hunger level and recent activity. Mood affects the pet's face and personality text.

| Mood | Trigger | Face | Personality |
|------|---------|------|-------------|
| excited | Achievement just unlocked | `(OvO)` | "Mochi is BUZZING! That achievement was delicious!" |
| happy | Hunger 0-3 | `(owo)` | "Mochi is bouncing with joy! Keep coding!" |
| content | Default/neutral | `(._.)` | "Mochi watches your cursor with quiet fascination." |
| hungry | Hunger 4-6 | `(T_T)` | "Mochi's tummy is rumbling... unlock an achievement to feed them!" |
| sleepy | Hunger 7-8 | `(-_-)` | "Mochi is yawning... they missed you." |
| dormant | Hunger 9-10 | `(u_u)` | "Mochi has curled up for a nap. Start coding to wake them up!" |

### Passive Animation

As you work, the PostToolUse hook cycles through subtle face variants in its system messages:
- Frame 1: `(owo)` → Frame 2: `(OwO)` → Frame 3: `(owo)`
- On achievement unlock: `(OvO)!!`

---

## Hunger

Hunger is a number from 0 (full) to 10 (max hungry). It drives mood but has no permanent consequences.

- **Increases**: +1 per 6 hours of inactivity (checked on session start)
- **Decreases**: -2 per achievement unlocked
- **Caps at 10**: Mochi goes dormant but never dies
- **Resets naturally**: Just start coding and unlock achievements

---

## Technical Details

### Architecture

The plugin uses two hooks and one command:

- **PostToolUse hook** (`hooks/scripts/post-tool-use.sh`): Fires on every tool use. Reads stdin JSON, increments activity counters, checks achievement thresholds. Outputs a systemMessage only when something interesting happens (achievement unlock, evolution). Target execution: <100ms.

- **SessionStart hook** (`hooks/scripts/session-start.sh`): Fires once per session. Calculates hunger decay since last activity, checks streak continuity, increments session counter, outputs a greeting.

- **`/mochi` command** (`commands/mochi.md`): Markdown command interpreted by Claude. Reads state file, runs render script for ASCII art, composes a rich response with stats and personality.

### State File

All state lives in `.claude/buddy-tamagochi.local.md` (per-project, YAML frontmatter). Atomic writes via temp file + mv. Fields:

```yaml
---
name: "Mochi"           # Pet name
stage: "hatchling"       # Current evolution stage
xp: 73                   # Total XP earned
level: 3                 # Current level
mood: "happy"            # Current mood
hunger: 2                # 0-10 hunger level
files_created: 5         # Total files created (Write tool)
files_edited: 22         # Total files edited (Edit tool)
commits: 3               # Total git commits detected
commands_run: 47         # Total bash commands
sessions: 8              # Total sessions
tools_used_types: "Bash,Read,Write,Edit,Grep,Glob"  # Unique tool types seen
first_session: "2026-04-01T10:00:00Z"   # When the pet was created
last_active: "2026-04-01T21:30:00Z"     # Last tool use timestamp
last_fed: "2026-04-01T21:00:00Z"        # Last achievement unlock
session_start_time: "2026-04-01T20:00:00Z"  # Current session start
streak_days: 3           # Consecutive days of activity
streak_last_date: "2026-04-01"           # Last active date for streak calc
achievements: "first_session,first_file,first_commit,builder_10"  # Unlocked IDs
session_tool_count: 14   # Tool uses this session (resets each session)
---
```

### Dependencies

- `jq` (JSON parsing from hook stdin)
- `sed` (YAML frontmatter parsing)
- `date -d` (timestamp arithmetic)
- All confirmed available in Git Bash on Windows 11.

### Shared Scripts

- `scripts/lib.sh` — State parsing/writing, stage/level/mood calculation
- `scripts/achievements.sh` — Achievement definitions and check engine
- `scripts/render.sh` — Kaomoji ASCII art renderer (stage + mood → art)
