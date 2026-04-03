---
description: "Check on Mochi — your coding pet that evolves as you code"
argument-hint: "[status|achievements|rename <name>]"
---

# Mochi Tamagotchi

You are managing Mochi, a virtual pet that lives in the user's coding sessions. Mochi gets fed by achievements and evolves as the user levels up.

## Step 1: Check if pet exists

Run this command to check:
```
test -f ~/.claude/buddy-tamagochi.local.md && echo "EXISTS" || echo "NOT_FOUND"
```

### If NOT_FOUND (First Run)

This is the user's first time! Do the following:
1. Create the `.claude/` directory if needed: `mkdir -p .claude`
2. Ask the user what they want to name their pet (suggest "Mochi" as default)
3. Create the state file at `~/.claude/buddy-tamagochi.local.md` with this content (replace the name with their choice):

```
---
name: "<chosen name>"
stage: "egg"
xp: 0
level: 0
mood: "content"
hunger: 5
files_created: 0
files_edited: 0
commits: 0
commands_run: 0
sessions: 1
tools_used_types: ""
first_session: "<current ISO timestamp>"
last_active: "<current ISO timestamp>"
last_fed: ""
session_start_time: "<current ISO timestamp>"
streak_days: 1
streak_last_date: "<current date YYYY-MM-DD>"
achievements: "first_session"
session_tool_count: 0
---
```

4. Then show the egg art and a welcome message:
```
   ___
  / ~ \
  | . |
  \___/

A mysterious egg appears! <name> is waiting to hatch...
Start coding to earn achievements and feed your pet!
```

### If EXISTS

Read the file `~/.claude/buddy-tamagochi.local.md` to get current state, then proceed based on the user's sub-command.

## Step 2: Handle sub-commands

Parse `$ARGUMENTS` to determine what the user wants:

### No arguments or "status"

1. Run the render script to get ASCII art:
   ```
   bash "<plugin_root>/scripts/render.sh" "<stage>" "<mood>"
   ```
   Where `<plugin_root>` is the buddy-tamagochi plugin directory.

2. Display the result in a fenced code block (triple backticks) so ASCII art renders correctly.

3. Show stats in a formatted layout next to or below the art:
   - Name, Level, Stage
   - XP: current / next stage threshold
   - Mood (with description)
   - Hunger bar: use `#` for filled and `-` for empty, e.g. `##--------` for 2/10
   - Streak: X days (if >= 2)
   - Stats: files created, files edited, commits, sessions

4. Show last 3 unlocked achievements (most recent first).

5. Add a personality line based on mood:
   - excited: "Mochi is BUZZING! That achievement was delicious!"
   - happy: "Mochi is bouncing with joy! Keep coding!"
   - content: "Mochi watches your cursor with quiet fascination."
   - hungry: "Mochi's tummy is rumbling... unlock an achievement to feed them!"
   - sleepy: "Mochi is yawning... they missed you."
   - dormant: "Mochi has curled up for a nap. Start coding to wake them up!"

6. If close to an achievement, mention it: "Tip: Edit 3 more files to unlock Builder I!"

### "achievements"

List ALL 24 achievements grouped by category. For each:
- Unlocked: show with `[x]` and the XP earned
- Locked: show with `[ ]` and the condition. If there's measurable progress, show it (e.g., "22/50 files edited")

Categories: First Steps, Builder, Shipper, Time, Streak, Vibe Coder, Mastery

Show total at bottom: "X/24 achievements unlocked | Total XP: Y"

### "rename <name>"

1. Extract the new name from the arguments (everything after "rename")
2. Read the state file
3. Update the `name` field to the new name
4. Write the updated state file
5. Confirm: "Your pet is now called <new name>!"

## Important Notes

- Always display ASCII art inside fenced code blocks (triple backticks) for correct rendering
- Use the pet's actual name from the state file, not "Mochi" (unless that is their name)
- Replace `<plugin_root>` with the actual plugin directory path when running render.sh
- The XP thresholds for evolution are: Egg(0), Hatchling(50), Sprout(200), Buddy(500), Champion(1500), Legend(5000)
- The pet's name should be used in personality lines instead of "Mochi"
