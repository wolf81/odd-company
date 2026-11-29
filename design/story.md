# Story

The main quest. Names are placeholders; rename freely.

## The setup

King Robloxia's Royal Advisor wanted the throne. One night the Advisor
locked the king in the castle dungeon, took the crown, and banished the
king's four most loyal subjects to the far lands, each under a curse so
they couldn't come back to help.

The Advisor also split the key to the **Royal Gate**, the only way to the
castle, into four pieces and gave one to each cursed subject to guard.

## The player

A trusted soldier of the king, laying low in the start village since the
Usurper took over.

The quest starts when a **spy** loyal to the king slips into the village,
finds the player, explains what happened (the Usurper, the imprisoned king,
the four cursed subjects and the split gate key) and asks the player to
rescue the king. The spy can turn up again later with hints, e.g. in
Crossroads Town.

**Side story, same world:** the **Noob** is the player's childhood friend
and **Elliot** the hungry pizza delivery guy. Neither is part of the main
quest, but you can recruit them from the start (see `PLAN.md`, Allies).

## How the game goes

1. **Start village**: the spy gives you the mission. Recruit the Noob (and
   Elliot, after the pizza). Cross the first world: the bridge, the Hamlet,
   the forest gate, the forest.
2. **The pass** through the north cliffs leads to **Crossroads Town**, the
   hub. Every land connects only to this town, so you pass through it
   between bosses: shops, an inn, later quests. Freed subjects can move
   here and open a shop or give quests.
3. **The four lands**, in any order. Each has a cursed subject at its camp,
   at the end of its path. Beating them breaks the curse: they **join your
   party** and give you a piece of the gate key.
4. **The Royal Gate** (north side of town) opens once you have all 4 pieces.
5. **Castle Robloxia**: your party fights **the Usurper** and frees the king.
6. **The ending**: the king names his loyal soldier as heir (or makes you
   captain of the guard; still to decide).

## The lands

Built in `src/shared/World/Lands.luau` (positions in studs; north is -Z).

| Land | Look | Cursed subject (boss, not built yet) | Camp landmark |
|---|---|---|---|
| Crossroads Town (hub) | walled town, X 0, Z -400 | — | — |
| Sunbaked Dunes (west gate) | desert, dunes, cacti, an oasis | Royal Chef | sandstone ruins |
| Tanglewood (east gate) | jungle, big trees, a pond | Royal Jester | stepped temple |
| Frostfang Peaks (north-west gate) | snow, pines, a frozen lake | Royal Wizard | broken wizard's tower |
| Greywind Tundra (north-east gate) | tundra, dead trees, boulders | Royal Knight | standing stones |
| Castle Robloxia (Royal Gate, north) | not built yet | The Usurper (Royal Advisor) | — |

## Ideas for later

- The Usurper uses the abilities of all four subjects against you in the
  final fight.
- Each freed subject's odd ability makes the next land play differently.
- Crossroads Town fills up as you free more subjects.

## Still to decide

- Who the spy is (a name and a look), and where they turn up later.
- The ending: does the player become king, or captain of the guard?
- What each subject's ability is in battle.
- Which enemies roam each land (they use Builderman and Bacon girl for now).
