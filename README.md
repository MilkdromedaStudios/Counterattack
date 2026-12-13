<div align="center">

<img src="docs/branding/readme-hero.webp" alt="The Ultimate Showdown: legends collide. One arena. One champion." width="100%">

<h1>
<img src="docs/branding/readme-icon.webp" alt="" width="44" align="absmiddle">&nbsp;
THE ULTIMATE SHOWDOWN
</h1>

**Legends collide. One arena. One champion.**

A fast-paced Roblox free-for-all arena fighter. Choose your fighter, master their moves, and outlast the chaos.

[![Platform: Roblox](https://img.shields.io/badge/PLATFORM-ROBLOX-161b22?style=for-the-badge&logo=roblox&logoColor=white)](https://www.roblox.com/)
[![Language: Luau](https://img.shields.io/badge/LANGUAGE-LUAU-2563eb?style=for-the-badge&logo=lua&logoColor=white)](https://luau.org/)
[![Rojo](https://img.shields.io/badge/TOOLCHAIN-ROJO-e34b4b?style=for-the-badge)](https://rojo.space/)
[![Status: Development](https://img.shields.io/badge/STATUS-IN_DEVELOPMENT-7c3aed?style=for-the-badge)](SHOWDOWN.md)

<sub><b><a href="#the-arena">GAMEPLAY</a> &nbsp;·&nbsp; <a href="#game-modes">GAME MODES</a> &nbsp;·&nbsp; <a href="#fighter-roster">ROSTER</a> &nbsp;·&nbsp; <a href="#artwork">ARTWORK</a> &nbsp;·&nbsp; <a href="#development-setup">SETUP</a> &nbsp;·&nbsp; <a href="#credits">CREDITS</a></b></sub>

<br>

<img src="docs/branding/readme-divider.png" alt="" width="100%">

</div>

## The arena

No survivor class. Fight everyone in free-for-all modes or cooperate with your side in Team Showdown.

<table align="center">
<tr>
<td align="center" width="200"><h3>68</h3><b>FIGHTER MODULES</b><br><sub>Abilities and styles galore</sub></td>
<td align="center" width="200"><h3>6</h3><b>ROTATING MODES</b><br><sub>A new challenge each round</sub></td>
<td align="center" width="200"><h3>80</h3><b>FIGHTER ROUNDS</b><br><sub>AI fills quiet servers</sub></td>
<td align="center" width="200"><h3>3.75×</h3><b>COMBAT DAMAGE</b><br><sub>Fast, high-impact fights</sub></td>
</tr>
</table>

- **Last fighter standing.** Enter the arena together, battle through elimination rounds, and return to the lobby for the next showdown.
- **Distinct combat kits.** Mix close-range attacks, beams, dashes, defensive moves, utility and special abilities.
- **AI opponents.** Bots roam, choose targets, fight each other, and fill empty slots toward an 80-fighter round.
- **Counterattack.** Every fighter can press C to deflect incoming hits back at the attacker (3-second cooldown).
- **Shrinking arena.** A storm wall closes in every round, so nobody can hide.
- **Unlockable fighters and cosmetics.** Earn in-game currency, buy characters and emotes, and equip them in the shop or inventory.
- **Arena events.** Dynamic weather, killstreak bonuses, dramatic effects and round announcements.
- **Balanced mobility.** Flight and other movement abilities have restrictions so escaping is a tactical choice.

> **Development status:** Gameplay systems are implemented in source. Complete Roblox Studio multiplayer, model, and performance testing remains necessary.

<img src="docs/branding/readme-divider.png" alt="" width="100%">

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

<img src="docs/branding/readme-divider.png" alt="" width="100%">

## Fighter roster

Five free starter fighters give new players a choice of playstyles.

<div align="center">

![Nullex Voyd: free](https://img.shields.io/badge/NULLEX_VOYD-FREE-22c55e?style=for-the-badge&labelColor=161b22)
![Bacon Hair: free](https://img.shields.io/badge/BACON_HAIR-FREE-22c55e?style=for-the-badge&labelColor=161b22)
![Steve: free](https://img.shields.io/badge/STEVE-FREE-22c55e?style=for-the-badge&labelColor=161b22)
![Batman: free](https://img.shields.io/badge/BATMAN-FREE-22c55e?style=for-the-badge&labelColor=161b22)
![Jackie Chan: free](https://img.shields.io/badge/JACKIE_CHAN-FREE-22c55e?style=for-the-badge&labelColor=161b22)

</div>

Other public fighters are unlockable using in-game currency; developer and owner-only entries are restricted. The repository contains 68 fighter modules in total, not necessarily 68 publicly playable characters.

[Browse all fighter modules](src/ReplicatedStorage/Characters/Killers) · [Roster and combat details](SHOWDOWN.md)

<img src="docs/branding/readme-divider.png" alt="" width="100%">

## Development setup

**Tools:** Roblox Studio, Rojo, Rokit and Wally for package builds.

Clone the repository:

```bash
git clone https://github.com/MilkdromedaStudios/Counterattack.git
cd Counterattack
```

Back up the existing Studio place before connecting Rojo, then serve and connect with the Studio Rojo plugin:

```bash
rojo serve
```

This one project brings in everything the game needs from the repo: all 68 fighter modules, their R6 models, emotes, and the Showdown scripts and UI. Anything else already in your place is left alone.

Plain `rojo serve` uses `default.project.json`, which points at `showdown-scripts.project.json`. To sync only the character models, run `rojo serve models.project.json`. Use the [Showdown guide](SHOWDOWN.md) for the current workflow and [setup notes](COUNTERATTACK_SETUP.md) for background.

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
rojo build -o /tmp/showdown-rigs.rbxl
python3 tools/verify-rigs.py /tmp/showdown-rigs.rbxl
```

Studio server command-bar smoke tests are in [tools](tools/). Test every mode, fighter purchase, bot round, ability, reconnect, and round transition before publishing.

<img src="docs/branding/readme-divider.png" alt="" width="100%">

## Artwork

The cinematic icon and thumbnail use a dark cosmic-arena motif, metallic typography and ember, violet and electric-blue accents. The artwork is a generated promotional illustration, not an in-game screenshot. Scalable SVG brand marks are also available.

<table>
<tr>
<td align="center" width="28%"><a href="docs/branding/game-icon.jpg"><img src="docs/branding/readme-icon.webp" alt="Cinematic game icon" width="180"></a><br><b>Cinematic icon</b><br><sub>512 × 512 · JPEG</sub></td>
<td align="center"><a href="docs/branding/game-thumbnail.jpg"><img src="docs/branding/readme-hero.webp" alt="Cinematic game thumbnail" width="100%"></a><br><b>Cinematic thumbnail</b><br><sub>1280 × 720 · JPEG</sub></td>
</tr>
<tr>
<td align="center" width="28%"><a href="docs/branding/icon.svg"><img src="docs/branding/readme-vector-icon.webp" alt="Vector TUS emblem" width="180"></a><br><b>Vector emblem</b><br><sub>512 × 512 · SVG</sub></td>
<td align="center"><a href="docs/branding/thumbnail.svg"><img src="docs/branding/readme-vector-banner.webp" alt="Vector widescreen banner" width="100%"></a><br><b>Vector banner</b><br><sub>1280 × 720 · SVG</sub></td>
</tr>
</table>

Click any tile for the full-size file. [All branding files](docs/branding/) · [Artwork notes](docs/branding/README.md)

<img src="docs/branding/readme-divider.png" alt="" width="100%">

## Credits

Developed by **Milkdromeda Studios**. Built on the **Dysymmetrical** engine by **CodeBots Studio (Dyscarn)**.

[Original engine](https://github.com/CodeBotsStudio/Dysymmetrical) · [License](LICENSE)

The game includes references to third-party fictional characters and public figures. Their respective names and properties belong to their owners. No affiliation or endorsement is implied; this notice is not a grant of third-party rights.

<div align="center">

<img src="docs/branding/readme-divider.png" alt="" width="100%">

<br>

<img src="docs/branding/readme-icon.webp" alt="" width="64">

**THE ULTIMATE SHOWDOWN**  
*Enter the arena. Survive the chaos.*

[Issues](https://github.com/MilkdromedaStudios/Counterattack/issues) · [Pull requests](https://github.com/MilkdromedaStudios/Counterattack/pulls) · [Source](src/)

</div>
