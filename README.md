# Pokemon Reverse Tower Defense

An independent 2D Reverse Tower Defense fan game inspired by Pokemon FireRed, built with GameMaker Studio 2 for HTML5 (itch.io).

![Bulbasaur](docs/gifs/bulbasaur.gif) ![Charmander](docs/gifs/charmander.gif) ![Squirtle](docs/gifs/squirtle.gif)

## About the Project

Pokemon Reverse Tower Defense is an independent fan-made project that reimagines the classic Kanto journey from Pokemon FireRed in a Reverse Tower Defense format.

Instead of placing static towers, your team of Pokemon marches in formation along authentic FireRed routes, attacking wild Pokemon and defending trainers positioned along the way. Wild Pokemon can be weakened and captured directly on the map, while route trainers and Gym Leaders block your path until defeated.

Development is being carried out in stages, progressing city by city through Kanto. This first playable release covers the opening journey from Pallet Town all the way through Pewter City and the first Gym Battle against Brock.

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
