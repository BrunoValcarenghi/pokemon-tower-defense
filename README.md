# Pokemon Reverse Tower Defense

An independent 2D Reverse Tower Defense fan game inspired by Pokemon FireRed, built with GameMaker Studio 2 for HTML5 (itch.io).

![Bulbasaur](docs/gifs/bulbasaur.gif) ![Charmander](docs/gifs/charmander.gif) ![Squirtle](docs/gifs/squirtle.gif)

## About the Project

Pokemon Reverse Tower Defense is an independent fan-made project that reimagines the classic Kanto journey from Pokemon FireRed in a Reverse Tower Defense format.

Instead of placing static towers, your team of Pokemon marches in formation along authentic FireRed routes, attacking wild Pokemon and defending trainers positioned along the way. Wild Pokemon can be weakened and captured directly on the map, while route trainers and Gym Leaders block your path until defeated.

Development is being carried out in stages, progressing city by city through Kanto. Version 0.6 expands the complete Kanto & Sevii Islands 1-3 campaign (175 playable areas, all 8 Gym Badges, and the Pokemon League) with **built-in Nuzlocke Mode**, **24 global persistent Achievements** with tiered Poke Ball badges, **Pokemon Nicknaming**, **Reset Save**, **all 9 official FireRed in-game NPC trades** (`149/151 reachable Gen-1 species`), and full **3-language support (English, Português, and Español)**!

## Legal Disclaimer

This is an unofficial fan-made project, developed independently by a fan, with no affiliation, association, sponsorship, or endorsement from Nintendo, Game Freak, Creatures Inc., or The Pokemon Company.

Pokemon, its characters, sprites, names, trademarks, and other intellectual properties belong to their respective owners, particularly Nintendo Co., Ltd., Creatures Inc., and Game Freak Inc.

This project is developed strictly for non-commercial purposes, as a tribute to the franchise and out of personal interest in game development.

There is no intention to commercialize, claim ownership of, or obtain rights to any intellectual property belonging to Nintendo, Game Freak, Creatures Inc., or The Pokemon Company.

All rights to the original intellectual property remain with their respective owners.

## Also Available on itch.io

You can also play the game directly in your browser on itch.io.

**[Visit itch.io Page](https://vlcrngh.itch.io/)**

## Features in This Release

### Reverse Tower Defense Gameplay

- Starter selection at Professor Oak's Lab (Bulbasaur, Charmander, or Squirtle).
- Team marching system based on each Pokemon's Speed stat, keeping tight formation along authentic Kanto routes.
- Full type effectiveness system (weaknesses, resistances, and immunities) and dynamic attack range calculated from Attack and Speed.
- One signature move per evolution stage (including special non-damaging moves like Splash and Harden).
- Real-time wild Pokemon capture directly on the route, preserving remaining HP on catch.
- Persistent HP and fainted status between consecutive routes (healing only via Pokemon Centers, Mom's House, or Bag items).
- Post-route FireRed-style evolution sequence with skip and cancel controls.
- Authentic Shiny Pokemon system (1/1024 odds) with official FireRed shiny palettes and sparkle effects.

### Routes, Cities, and Progression

- **Pallet Town:** Professor Oak's Lab and Mom's House.
- **Route 1 (South and North):** Forward path and authentic ledge-jumping return path.
- **Viridian City:** Pokemon Center, Poke Mart, interactive NPCs with item gifts, and full PC Box Storage.
- **Route 22 and Route 23 Gate:** Rival Blue battle, pond fishing support (with Fishing Rod), and 8-Badge League Gate check.
- **Route 2 and Viridian Forest:** Multi-area forest progression with Bug Catchers, ground items, and secondary shortcut paths after defeating trainers.
- **Pewter City and Pewter Gym:** Pokemon Center, Poke Mart, NPCs, sequential 1-trainer-at-a-time Gym battle against Camper Liam and Gym Leader Brock, earning the Boulder Badge and TM39 Rock Tomb.

### Authentic FireRed Interface

- 16:9 presentation with a 4:3 gameplay viewport and a live captured-team sidebar.
- Full keyboard and mouse support (`Arrow Keys / WASD`, `Z / Left Click` to confirm or capture, `X / Right Click` to cancel, `M / Enter` for Menu, `Tab` for 1x/2x speed).
- **Party and 3-Page Summary:** Info, Skills, and Known Moves with type sprites.
- **4-Pocket Bag:** Items (Potions, Revive, Repel), Key Items, Poke Balls (with priority selection), and TMs (with official FireRed learnset compatibility).
- **PC Box Storage:** 4 boxes (120 slots) with Move, Summary, Withdraw/Store, and Release actions.
- **Trainer Card and Options:** Live play time, Pokedex count, earned Gym Badges, PT-BR / English language switch, and SFX/Music volume controls.

## Update - Version 0.2

### New Routes, Cities, and Progression

- **Route 3:** Multi-area progression from Pewter City toward Mt. Moon with trainers, wild encounters, and reverse return paths.
- **Mt. Moon Pokemon Center:** Pre-cave Pokemon Center featuring the classic Magikarp Salesman ($500 with confirmation prompt) and return access to Route 3.
- **Mt. Moon (1F, B1F, and B2F):** Multi-floor cave exploration with optional ladder branches, Team Rocket battles, wild cave Pokemon, and a collectible Moon Stone with full FireRed stone-evolution animation.
- **Route 4 East:** Exit from Mt. Moon into Cerulean City with a dedicated grass-training return loop.
- **Cerulean City:** Pokemon Center, city-specific Poke Mart stock, Route 5 lock (requires Cascade Badge), Route 9 lock (requires HM01 Cut), and return path to Route 4.
- **Cerulean Gym:** Sequential battles against Swimmer Luis, Picnicker Diana, and Gym Leader Misty, rewarding the **Cascade Badge** and **TM03 Water Pulse** (with authentic blue Water TM and Cascade Badge sprites).
- **Route 24 and Route 25:** Rival Blue bridge battle, Nugget Bridge trainers, multi-part Route 25 trainer gauntlet, water fishing spawns (when carrying a Fishing Rod), and **Bill's Sea Cottage** event awarding the **S.S. Ticket**.

### New Systems and Interface

- **Authentic 3-Screen Pokedex:** Replaced the Save button in the Pause Menu with a full FireRed-style Pokedex (Table of Contents, Species List, and Entry Details) tracking Seen and Caught Pokemon.
- **HTML5 and Windows Auto-Save:** Progress automatically saves after clearing routes (persisting via browser storage on itch.io/HTML5) and resumes from the last visited Pokemon Center.
- **HM Pocket and Map Gates:** Key Items pocket expanded to `KEY / HMs` so HMs work passively from the Bag without needing to be taught (only TMs are taught to Pokemon). Added `HM01 Cut` checks for Diglett's Cave (end of Route 2 North) and Route 9 (Cerulean City).
- **City-Specific Poke Marts:** Viridian, Pewter/Mt. Moon, and Cerulean each carry distinct progression-appropriate inventories (unlocking Repel, Super Potion, Great Ball, and Revive as you advance).
- **Trainer Card Badges:** Aligned badge slots and added Cascade Badge display upon defeating Misty.

### Gameplay, Balance, and Quality of Life

- **3x Battle Speed:** Added `3x` speed mode (`1x / 2x / 3x`) with rebalanced Speed-based marching pace.
- **Tactical 1v1 Trainer Battles:** Team forms a strict single-file queue against Trainers and Gym Leaders, and wild Pokemon no longer attack while you are battling a Trainer.
- **Combat and XP Rebalance:** Attack range now scales with Level, Attack, and Speed; damage formula and Trainer/Wild XP curves were rebalanced for smoother progression.
- **Starting Inventory and Shiny Odds:** Starting Bag adjusted to 5 Poke Balls and 2 Potions; Shiny Pokemon odds adjusted to `1/256`.
- **Fixes and Audio:** Removed accidental `X` quick-return during routes, fixed Viridian Forest reverse return, increased overall audio volume, and set default volume to `100%`.

## Update - Version 0.3

### New Routes, Cities, Gyms, and Dungeons (71 Playable Areas)

- **Route 5, Underground Path (5-6), and Route 6:** Cerulean South Rocket encounter, Route 5 with Saffron Gate check, Underground Path featuring the authentic FireRed in-game trade (`Nidoran-M` for `Nidoran-F`), and Route 6 trainers and pond leading into Vermilion City (with Saffron Gate checks both forward and reverse).
- **Vermilion City:** Pokemon Center, city-specific Poke Mart (Magnet and Leftovers), Fishing Guru gifting the **Old Rod** (enabling water spawns across routes with ponds/rivers), and in-game trade (`Spearow` for `Farfetch'd`).
- **S.S. Anne (1F, B1F, Deck, 2F, and Captain's Quarters):** Multi-deck ship progression with Sailors, Gentlemen, Rival Blue battle, and the Captain event rewarding **HM01 Cut** before the ship sets sail.
- **Vermilion Gym:** Sequential battles against Sailor Dwayne, Engineer Baily, Gentleman Tucker, and Gym Leader **Lt. Surge**, awarding the **Thunder Badge** and **TM34 Shock Wave**.
- **Diglett's Cave and Route 2 East:** Connects Vermilion to Route 2 (`HM01 Cut` required to pass through), with Diglett/Dugtrio spawns, in-game trade (`Abra` for `Mr. Mime`), and **Prof. Oak's Aide** awarding **HM05 Flash** (for 10+ caught Pokedex species).
- **Route 11:** Multi-part trainer route with cleared shortcuts and the **Sleeping Snorlax (Lv.30)** blocking the bridge (wakes up as a capturable **2x HP Boss** with the Poke Flute).
- **Route 9, Route 10 North, and Pre-Rock Tunnel Center:** Mountain route (requires `HM01 Cut`) with cleared shortcuts, ledge-aware reverse return path, and the Pokemon Center outside Rock Tunnel.
- **Power Plant (5 Areas) and Boss Zapdos:** Accessible with **HM03 Surf**, featuring wild Electric Pokemon (Voltorb, Magnemite, Pikachu, Electabuzz) and a one-time capturable **2x HP Boss Zapdos (Lv.50)**.
- **Rock Tunnel (6 Areas) with Flash Darkness:** Without `HM05 Flash`, the cave stays pitch-black with only a small FireRed lantern circle around your lead Pokemon (hiding distant wilds and items) and forces a longer winding path; with `HM05 Flash`, lighting is restored and your team takes the direct path.
- **Route 10 South and Lavender Town:** Exit gauntlet with cleared red shortcut leading into **Lavender Town Pokemon Center**, complete with its own Poke Mart, future routes (`Route 8`, `Pokemon Tower`, `Route 12`), and the **Rock Slide Move Tutor**.

### New Gameplay Systems, Options, and Tutorial

- **Live Dynamic Team Reordering (Sidebar Drag-and-Drop):** Click and drag any Pokemon on the left team sidebar to reorder your party at any time, including live mid-route position swapping.
- **Battle Style (`SHIFT` / `SET`) and Toggleable `LEVEL CAP`:** Added `LEVEL CAP` (ON by default, caps party level to the next Gym Leader's ace; can be turned OFF to level freely) and `BATTLE STYLE` (`SHIFT` allows live sidebar reordering during battle; `SET` locks reordering while actively in combat).
- **Persistent User Options:** Language (`PT-BR / English`), SFX/Music volumes, Level Cap, and Battle Style now save automatically and persist across page reloads.
- **Pre-Starter Interactive Tutorial:** Added a `"View Tutorial? Yes / No"` prompt before choosing your starter with a 6-page bilingual guide covering controls, catching, live sidebar reordering, held items/HMs, menus, Level Cap, and Shift/Set battle styles.
- **Route Quick-Return (`ESC`):** Press `ESC` on any active route to pause and confirm returning to your last visited Pokemon Center.
- **Held Items and Party Management:** Added 8 held items (`Oran Berry`, `Miracle Seed`, `Charcoal`, `Mystic Water`, `Magnet`, `Quick Claw`, `Leftovers`, `Exp. Share`), strictly 1 held item per Pokemon and 1 purchase per save in Poke Marts, authentic FireRed held-item badges on Party and Sidebar, `POKEMON -> ITEM` management (`Move / Take / Swap`), and swap confirmation prompts from the Bag.
- **Complete Gen-1 Evolutions, Move Tutors, and Link Trades:** Configured all 56 level/trade evolutions and 16 Evolution Stone evolutions, added Cerulean (`Mega Punch` or `Mega Kick`) and Lavender (`Rock Slide`) Move Tutors, and authentic FireRed Link Trade cutscenes.

### Combat, Capture, and Visual Polish

- **Level and HP-Based Capture System:** Capture rate now scales dynamically by Pokemon level, remaining HP percentage, Poke Ball tier, status effects, and Boss difficulty, with a **2x catch rate bonus for Shiny Pokemon**.
- **Combat and Economy Rebalance:** Speed-based attack cooldowns, lead 100% / party 50% (65% with Exp. Share) XP split, official FireRed trainer healing items (`Potion`, `Super Potion`, `Full Heal`), status conditions (`PSN`, `PAR`, `FRZ`, `SLP`, `BRN`) with cure items, 50% reward defeat money penalty, and `STRUGGLE` stalemate protection.
- **Authentic FireRed Item Icons and Visual Fixes:** Imported official FireRed icons for all 21 Bag/Mart items, unified Vermilion Gym layout and background, polished S.S. Anne decks and corridors, and paginated long NPC dialogs with accept/decline prompts on item gifts.

## Update - Version 0.4

### New Routes, Cities, Gyms, Dungeons, and Safari Zone (123 Playable Areas)

- **Pokemon Tower (2F to 7F):** Multi-floor Lavender Town tower with unidentifiable Ghost encounters (until obtaining the Silph Scope), Rival Blue battle, Channelers, 5F Purified Zone full heal, Ghost Marowak on 6F, and Mr. Fuji on 7F awarding the **Poke Flute**.
- **Routes 7 and 8, Underground Path (7-8), and Celadon City:** New routes with cleared shortcuts, Celadon Pokemon Center, Department Store Poke Mart (Evolution Stones, Hyper Potion, Full Heal, and Held Items), Tea Lady NPC, Eevee Gift NPC, and **Celadon Gym** against **Erika** awarding the **Rainbow Badge** and **TM19 Giga Drain**.
- **Celadon Game Corner and Rocket Hideout (B1F to B4F):** Playable FireRed **Slot Machine** (1-3 coin bets and multiple payout lines), **Prize Exchange** (Abra, Clefairy, Dratini, Scyther, Pinsir, Porygon, TMs `Ice Beam`, `Thunderbolt`, `Flamethrower`, `Shadow Ball`, `Iron Tail`, Moon Stone, and Leftovers), and multi-floor **Rocket Hideout** maze featuring the **Lift Key** and **Giovanni** awarding the **Silph Scope**.
- **Route 16, Cycling Road (Routes 17 and 18), and Routes 12-15:** Second **Sleeping Snorlax (Lv.30)** blocking Route 16, Fly House awarding **HM02 Fly**, **Super Rod** Fishing Guru on Route 12, **Prof. Oak's Aide** awarding **Exp. Share** on Route 15 (50+ caught Pokedex species), Bikers and coastal trainers, and expanded ocean fishing spawns.
- **Fuchsia City and Fuchsia Gym:** Pokemon Center, city-specific Poke Mart (Ultra Ball, Hyper Potion, Full Heal), Fishing Guru gifting the **Good Rod**, Safari Warden exchanging **Gold Teeth** for **HM04 Strength**, and **Fuchsia Gym** against **Koga** awarding the **Soul Badge** and **TM06 Toxic**.
- **Safari Zone (6 Areas - Center, East, North, and Secret House):** Unique no-combat exploration mode where **Red walks directly across the map** with **30 Safari Balls** (no entry fee); wild Safari Pokemon do not attack and flee after a random timer; manual clickable **Gold Teeth** Poke Ball on the sand in the final area; **Secret House** awarding **HM03 Surf**; Menu, Bag, and sidebar reordering locked while inside (`ESC` exits cleanly back to Fuchsia City).

### New Systems, Pokedex Coverage, and Polish

- **Interactive Kanto Fly Map (`HM02 Fly`):** Use `HM02 Fly` from the Bag in any Pokemon Center to open the official Kanto map and fast-travel to any discovered city.
- **Tiered Fishing Rods (`Old Rod`, `Good Rod`, `Super Rod`):** Water spawns automatically scale to the strongest rod in your Bag, unlocking rare species including Dratini and Dragonair in the Safari Zone.
- **FireRed + LeafGreen Complete Spawns (Zero Version Exclusives):** Added LeafGreen exclusives (`Sandshrew`, `Bellsprout`, `Vulpix`, `Slowpoke`, `Staryu`, `Pinsir`) across Kanto routes, ponds, Celadon Casino, and Safari Zone (`134 reachable species`).
- **Startup Language Selector (English Default) and Battle Indicators Option:** Added an upfront language selection screen before the tutorial (defaulting to English) and a persisted `INDICATORS` (`ON / OFF`) toggle in `OPTION` to enable or hide floating damage, heal, and capture popups.
- **UI and Visual Polish:** Added dark high-contrast backgrounds behind floating battle texts, removed visual clutter circles around Pokemon and Poke Balls, fixed Bag `CANCEL` alignment when scrolling large inventories, fixed Pokemon Tower floor directions and Biker sprites, and polished Slot Machine indicators and coastal tile borders.

## Update - Version 0.5

### Complete Kanto Story, Sevii Islands 1-3, and Pokemon League (175 Playable Areas, 8 Badges)

- **Routes 19, 20, 21, and Seafoam Islands (Articuno):** Ocean surfing routes linking Fuchsia City, Seafoam Islands, Cinnabar Island, and Pallet Town; multi-floor Seafoam Islands cavern (1F to B4F) culminating in a capturable **2x HP Boss Articuno (Lv.50)**.
- **Saffron City, Fighting Dojo, Silph Co., and Saffron Gym:** All 4 Saffron gates unlocked with Tea; **Fighting Dojo** rewarding **Hitmonlee** or **Hitmonchan (Lv.25)**; 5-floor **Silph Co.** (unlocked after rescuing Mr. Fuji in Pokemon Tower) with **Card Key**, Rival Blue, warp pads, **Lapras (Lv.25)** gift, 9F healing bed, Boss **Giovanni**, and the **Master Ball (100% catch rate)**; and **Saffron Gym** (6-warp-pad puzzle + **Sabrina** awarding **Marsh Badge** and **TM29 Psychic**).
- **Cinnabar Island, Pokemon Mansion, Fossil Lab, and Cinnabar Gym:** 4-floor **Pokemon Mansion** housing the **Secret Key**, **Mt. Moon Old Fossil** revivable at the **Cinnabar Fossil Lab** into 1 random fossil (`Omanyte`, `Kabuto`, or `Aerodactyl` Lv.30), and **Cinnabar Gym** against **Blaine** awarding the **Volcano Badge** and **TM38 Fire Blast**.
- **Sevii Islands (Islands 1-3, 12 Maps — Unlocked from Cinnabar after Blaine):**
  - **One Island Hub:** Pokemon Center with Nurse Joy, Celio, Bill, Poke Mart, and PC.
  - **Kindle Road, Ember Spa & Mt. Ember (6 Maps):** Multi-part coastal climb, **Ember Spa** free team heal, **2 official Team Rocket Grunts** at Mt. Ember's base, volcanic staircase ascent, and capturable **2x HP Boss Moltres (Lv.50)** at the summit.
  - **Two Island — Cape Brink:** Waterfall climb to the **Ultimate Move Tutor** teaching `Frenzy Plant`, `Blast Burn`, and `Hydro Cannon` (150 Power) to Venusaur, Charizard, or Blastoise.
  - **Three Island — Kanto Biker Gang, Bond Bridge & Berry Forest (5 Maps):** Defeat the **4 Kanto Bikers & Cue Ball Paxton** blocking Three Island Town, cross Bond Bridge and deep Berry Forest, defeat/capture **Boss Hypno (Lv.30)**, and rescue **Lostelle** (`Moon Stone` + `Ultra Ball x3`).
- **Viridian Gym (8th Badge), Route 23 & Victory Road (1F-3F):** Unlocked with 7 Badges; defeat **Giovanni** for the **Earth Badge** and **TM26 Earthquake**, march through **Route 23** and multi-floor **Victory Road** to reach **Indigo Plateau** (added to the **Kanto Fly Map**, with **Full Restore** in the Indigo Poke Mart).
- **Pokemon League — Elite Four, Champion Blue & Hall of Fame:**
  - Authentic 5-stage continuous gauntlet against **Lorelei**, **Bruno**, **Agatha**, **Lance**, and **Champion Blue** (dynamic FireRed starter team up to Lv.63 with official Full Restores).
  - Faithful League rules: `HM02 Fly` disabled inside, no retreating/replaying between chambers (Menu remains available between rooms to heal/reorder), and losing at any point — including on Champion Blue — resets the entire League back to **Lorelei**.
  - **Hall of Fame** induction screen with Professor Oak showcasing your Champion team and unlocking **Level Cap Lv.100** (8-badge Level Cap stays at **Lv.63** until the League is cleared).

### New Systems, Quality of Life, and Polish

- **Dedicated `HMs` Bag Pocket (5-Pocket Bag):** Separated `ITEMS`, `KEY ITEMS`, `POKE BALLS`, `TMs`, and `HMs` with automatic save migration for existing saves.
- **Master Ball Confirmation Popup:** Pauses combat and prompts with the target's name and level (defaulting to `NO`) before throwing your Master Ball.
- **Non-Linear Mid-Game Gym Badges:** Individual badge flags allow challenging Erika, Koga, Sabrina, and Blaine in any order, faithful to FireRed.
- **Rebalanced Shiny Rates & Boss Arena Rules:** `1/1024` Shiny odds for common wilds, `1/256` for starters, trades, gifts, and Bosses; zero wild encounters in all Boss arenas (`Zapdos`, `Articuno`, `Moltres`, `Marowak`, `Hypno`); `145 reachable Gen-1 species` with full shiny sprite coverage.

## Update - Version 0.6

### Nuzlocke Mode, Global Achievements, Nicknaming, Spanish Localization & All Official Trades

- **Built-in Nuzlocke Mode (`MENU -> OPTION`):**
  - Enabling Nuzlocke prompts for confirmation (defaulting to `NO`), cleanly resets the active save (preserving global Achievements and Options), and starts a Nuzlocke run with a badge on Oak's Lab and the Trainer Card.
  - Locks `LEVEL CAP = ON` and `BATTLE STYLE = SET` (disabling mid-battle sidebar reordering), enforces **1 capture per route/zone** (with live `NUZ 1` / `NUZ 0` HUD indicator), and enables **permadeath** (Revives blocked; fainted Pokemon are buried on Center heal with held items safely returned to the Bag).
  - If your entire team faints on a route, triggers a **Hall-of-Fame-style Memorial Game Over screen** showcasing your fallen squad and run stats, automatically wiping the save while keeping all Achievements.
  - Can be turned OFF anytime without resetting your save.
- **24 Global Persistent Achievements (`MENU -> TROPHIES / CONQUISTAS / LOGROS`):**
  - Stored globally in `pokemon_rtd_achievements.ini` so they persist across save resets and Nuzlocke wipeouts, with automatic retroactive sync for existing saves.
  - Features tiered official **Poke Ball badges** by difficulty: **Poke Ball** (First Catch, Gyms 1-3, Pokedex 15, NPC Trade), **Great Ball** (Gyms 4-6, Pokedex 50, Fossil Revive, Sevii Hero), **Ultra Ball** (Gyms 7-8, Kanto Champion, Pokedex 100, Articuno, Zapdos, Moltres, First Shiny), and **Master Ball** (Nuzlocke Champion, Tactical Master [Level Cap + SET], Pokedex 151/151, Mewtwo).
  - Live sliding notification banner whenever an achievement unlocks.
- **Pokemon Nicknaming (`MENU -> POKEMON -> RENAME`):**
  - HTML5-safe FireRed-style Naming Screen supporting both physical keyboard typing (`A-Z`, `0-9`, `Space`, `Backspace`, `Enter`, `ESC`) and a clickable on-screen GBA letter grid (up to 10 characters; clearing restores the species name).
  - Nicknames persist in saves and display across the Sidebar, Party, Summary, PC Box, Trades, Move Tutors, and Hall of Fame.
- **Reset Save Option (`MENU -> OPTION -> RESET SAVE`):**
  - Confirmation popup (default `NO`) with reliable Windows + HTML5/itch.io save wiping that preserves global Achievements and Options.
- **Full Latin American Spanish Support (`ENGLISH` / `PORTUGUÊS` / `ESPAÑOL`):**
  - Added Spanish glyphs (`Ñ`, `ñ`, `¡`, `¿`, `Ü`, `ü`) directly into both GBA pixel fonts (`spr_font_gba` and `spr_font_gba_2x`) and translated the entire UI, 6-page tutorial, menus, Pokedex, achievements, items, Gyms, NPCs, and League into natural Latin American Spanish.
- **All 9 Official FireRed In-Game NPC Trades (`149/151 Reachable Species`):**
  - Added the 6 remaining official trades in nearby Pokemon Centers: **Jynx** (Cerulean), **Lickitung** (Fuchsia), **Nidorina** (Vermilion), and **Tangela**, **Seel**, & **Electrode** (Cinnabar), leaving only Mewtwo and Mew for the upcoming Post-Game.

## How Can I Support the Project?

### Make a Donation

If you enjoy the project and would like to support its development, you can make a voluntary donation through PayPal.

Any amount is welcome and helps encourage the continued development of the project.

![qr code](qr-code.jpeg)

### Spread the Word

Another way to support the project without spending anything is by sharing it with your friends.

If you know someone who enjoys Pokemon, 2D games, or game development, consider sharing this repository with them.

Giving the repository a star on GitHub is also a great way to help increase its visibility.

---

Developed by Bruno Valcarenghi.

*This is just the beginning. There is much more to come.*
