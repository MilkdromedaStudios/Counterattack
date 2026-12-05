<div align="center">

<img src="docs/branding/game-thumbnail.jpg" alt="The Ultimate Showdown — Legends collide. One arena. One champion." width="100%">

<br>

<img src="docs/branding/game-icon.jpg" alt="TUS game emblem" width="110">

# THE ULTIMATE SHOWDOWN

**Legends collide. One arena. One champion.**

A fast-paced Roblox free-for-all arena fighter. Choose your fighter, master their moves, and outlast the chaos.

[![Platform: Roblox](https://img.shields.io/badge/PLATFORM-ROBLOX-161b22?style=for-the-badge&logo=roblox&logoColor=white)](https://www.roblox.com/)
[![Language: Luau](https://img.shields.io/badge/LANGUAGE-LUAU-2563eb?style=for-the-badge&logo=lua&logoColor=white)](https://luau.org/)
[![Rojo](https://img.shields.io/badge/TOOLCHAIN-ROJO-e34b4b?style=for-the-badge)](https://rojo.space/)
[![Status: Development](https://img.shields.io/badge/STATUS-IN_DEVELOPMENT-7c3aed?style=for-the-badge)](SHOWDOWN.md)

[Gameplay](#the-arena) · [Game modes](#game-modes) · [Fighter roster](#fighter-roster) · [Setup](#development-setup) · [Credits](#credits)

</div>

---

## The arena

No survivor class. Fight everyone in free-for-all modes or cooperate with your side in Team Showdown.

| **68 fighter modules** | **6 rotating modes** | **20-fighter target** | **3× combat damage** |
|:---:|:---:|:---:|:---:|
| A varied roster of abilities and styles | A new challenge each round | AI fills quiet servers | Fast, high-impact fights |

- **Last fighter standing.** Enter the arena together, battle through elimination rounds, and return to the lobby for the next showdown.
- **Distinct combat kits.** Mix close-range attacks, beams, dashes, defensive moves, utility and special abilities.
- **AI opponents.** Bots roam, choose targets, fight each other, and fill empty slots toward a 20-fighter round.
- **Unlockable fighters and cosmetics.** Earn in-game currency, buy characters and emotes, and equip them in the shop or inventory.
- **Arena events.** Dynamic weather, killstreak bonuses, dramatic effects and round announcements.
- **Balanced mobility.** Flight and other movement abilities have restrictions so escaping is a tactical choice.

> **Development status:** Gameplay systems are implemented in source. Complete Roblox Studio multiplayer, model, and performance testing remains necessary.

## Game modes

A mode is selected at random each round, with no immediate repeats.

| Mode | Rules |
|---|---|
| **Classic Showdown** | Outlast all the other fighters. |
| **Blitz** | A 90-second battle. Last fighter standing wins; otherwise compare remaining health percentages at timeout. |
| **Mystery Fighters** | A temporary random Showdown fighter for the round. Saved equipment and purchases are unchanged. |
| **Glass Cannon** | Fight with 45% of your usual maximum health. |
| **Ability Frenzy** | Ability cooldowns are 40% shorter. |
| **Team Showdown** | Red vs Blue. Balanced human and AI teams; shared combat blocks friendly fire. Eliminate the other team, or lead on survivors at the 180-second timeout. |

## Fighter roster

Five free starter fighters give new players a choice of playstyles.

| Starter | Access |
|---|---|
| Nullex Voyd | Free |
| Bacon Hair | Free |
| Steve | Free |
| Batman | Free |
| Jackie Chan | Free |

Other public fighters are unlockable using in-game currency; developer and owner-only entries are restricted. The repository contains 68 fighter modules in total, not necessarily 68 publicly playable characters.

[Browse all fighter modules](src/ReplicatedStorage/Characters/Killers) · [Roster and combat details](SHOWDOWN.md)

## Development setup

**Tools:** Roblox Studio, Rojo, Rokit and Wally for package builds.

Clone the repository:

```bash
git clone https://github.com/MilkdromedaStudios/Counterattack.git
cd Counterattack
```

Back up the existing Studio place before connecting Rojo. Sync models first:

```bash
rojo serve default.project.json
```

Connect via the Studio Rojo plugin, then disconnect before using the selective script overlay:

```bash
rojo serve showdown-scripts.project.json
```

The default project maps character models only. The script overlay is separate and preserves unknown Studio instances where configured. Use the [Showdown guide](SHOWDOWN.md) for the current workflow and [setup notes](COUNTERATTACK_SETUP.md) for background.

### Project structure

| Path | Purpose |
|---|---|
| `src/ReplicatedStorage/Characters/Killers/` | Fighter definitions and ability kits |
| `src/ReplicatedStorage/Assets/Characters/Killer/` | R6 fighter models |
| `src/ReplicatedStorage/Modules/GameMode.luau` | Mode rules, timings, damage scaling and bot settings |
| `src/ServerScriptService/Managers/` | Round management, bot AI and player data |
| `src/StarterPlayerScripts/UI/` | Shop, inventory, HUD and menus |
| `tools/` | Rig tools and source checks |
| `docs/branding/` | Repository art and visual identity |

### Checks

Run the available source checks and rig tools locally:

```bash
python3 tools/test-showdown.py
rojo build default.project.json -o /tmp/showdown-rigs.rbxl
python3 tools/verify-rigs.py /tmp/showdown-rigs.rbxl
```

Studio server command-bar smoke tests are in [tools](tools/). Test every mode, fighter purchase, bot round, ability, reconnect, and round transition before publishing.

## Artwork

The cinematic icon and thumbnail use a dark cosmic-arena motif, metallic typography and ember, violet and electric-blue accents. The artwork is a generated promotional illustration, not an in-game screenshot. Scalable SVG brand marks are also available.

[Branding files](docs/branding/) · [Artwork notes](docs/branding/README.md)

## Credits

Developed by **Milkdromeda Studios**. Built on the **Dysymmetrical** engine by **CodeBots Studio (Dyscarn)**.

[Original engine](https://github.com/CodeBotsStudio/Dysymmetrical) · [License](LICENSE)

The game includes references to third-party fictional characters and public figures. Their respective names and properties belong to their owners. No affiliation or endorsement is implied; this notice is not a grant of third-party rights.

---

<div align="center">

**THE ULTIMATE SHOWDOWN**  
*Enter the arena. Survive the chaos.*

[Issues](https://github.com/MilkdromedaStudios/Counterattack/issues) · [Pull requests](https://github.com/MilkdromedaStudios/Counterattack/pulls) · [Source](src/)

</div>
