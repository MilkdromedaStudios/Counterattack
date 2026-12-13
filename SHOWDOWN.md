# The Ultimate Showdown roster update

29 additional fighters plus the existing Superman. New characters use the fighter economy described below, the existing inventory equip flow, and server-side Ability/CombatUtils hooks. Existing roster and mechanics are retained. Models are Creator Store models, audited and baked to R6 (see Fighter models below). They reuse engine R6 locomotion; attack-specific procedural Motor6D poses animate the actual models. Bespoke uploaded animation assets are not included. All stats are initial balance values, not playtest-validated.

## Studio sync

1. Back up your existing place.
2. Run `rojo serve` and connect from Studio. `default.project.json` points at `showdown-scripts.project.json`, which syncs every fighter module in `src/ReplicatedStorage/Characters/Killers` (all 68, plus any added later), every rig in `src/ReplicatedStorage/Assets/Characters`, the emotes, the shared combat and portrait modules, GameMode, the loading script and the shop/inventory updates. Untracked Studio instances are preserved. Disconnect afterward. To sync only the character models, run `rojo serve models.project.json`.
3. Set the published experience title and thumbnail in Creator Dashboard; this repo cannot change those settings or baked images. Verify the old logo is hidden on the loading screen.
4. Open the existing shop, equip free fighters directly from the shop or inventory. Start a two-client Studio test. Check all all input slots, each ability's cooldown and damage, spawn protection, parry, wall blocking, effects, death, respawn, weather and Classic Showdown mode. Compare time-to-defeat and adjust stats as needed.

## Roster

- Godzilla: Bite, Tail Sweep, Atomic Breath, Titan Hide
- Batman: Martial Arts, Batgrenade, Gun, Batmobile, Stealth
- Shaq: Shaq-Fu, Power Dunk, Screen Block, Fast Break
- Aaron Carter: Quick Punch, Rhythm Combo, Sidestep, Comeback
- Abraham Lincoln: Machete, AK-47, Pole Vault, Return Swing
- Optimus Prime: Steel Fist, Energon Charge, Rescue Pulse, Armor Lock
- Jackie Chan: Palm Strike, Acrobatic Kick, Deflect, Flurry
- Indiana Jones: Whip, Sidearm, Whip Trip, Adventure Roll
- Chuck Norris: Roundhouse Kick, Super Kick, Martial Focus, Roundhouse Storm
- Gandalf the Grey: Staff Strike, Grey Lightning, Protective Circle, Wizard's Command
- Gandalf the White: White Staff, White Light, Renewal, Radiant Wave
- Mr. Rogers: Gentle Strike, Neighborhood Calm, Kindness, Champion's Moment
- Robocop: Servo Punch, Built-in Blaster, Target Lock, Cyber Armor
- Terminator: Steel Grip, Integrated Weapon, Targeting Scan, Repair Protocol
- Captain Kirk: Starfleet Strike, Phaser, Tactical Advance, Command Focus
- Darth Vader: Lightsaber, Force Push, Force Grip, Force Pull
- Lo-Pan: Sorcerous Strike, Spirit Bolt, Binding Hex, Mystic Veil
- Bill S. Preston: Power Chord, Amplifier Wave, Excellent Rhythm, Encore
- Theodore Logan: Riff Strike, Sonic Riff, Duo Momentum, Encore Wave
- Spock: Vulcan Strike, Nerve Pinch, Logical Focus, Vulcan Rush
- The Rock: Wrestling Strike, Rock Bottom, People's Elbow, Ring Toughness
- Doc Ock: Tentacle Jab, Mechanical Grab, Arm Sweep, Tentacle Vault
- Hulk Hogan: Big Boot, Leg Drop, Ring Rush, Hulk Up
- Black Knight: Sword, Armored Lunge, Sword Arc, Armor Brace
- Benito Mussolini: Basic Strike, Brace, Quick Step, Counter
- Blue Meanie: Meanie Punch, Blue Pulse, Confusion, Blue Dash
- Cowboy Curtis: Cowboy Strike, Lasso, Trail Sprint, Rodeo Rush
- Jambi the Genie: Magic Touch, Wish Bolt, Healing Wish, Genie Flash
- Care Bears: Bear Hug, Care Bear Stare, Rainbow Wave, Care Shield
- Superman: existing implementation retained.

## Validation status

Source generation checks validate the roster shape and positive cooldowns. Run Rojo build and `tools/verify-rigs.py` locally; Studio multiplayer playtesting is required. No licensed custom assets or published animation IDs were invented. The historical dictator's depiction uses no political symbols or ideology.

## Random game modes

Every successful round randomly chooses one of six modes; the immediately preceding mode is excluded. The mode is announced at the start, and the timer HUD shows its name. Classic, Mystery, Glass Cannon and Ability Frenzy retain the last-survivor win condition. Blitz ends after 90 seconds or when one fighter remains; at timeout, the highest remaining health percentage wins, with ties drawing. Mystery uses available original Showdown rigs and never changes saved equipment. Glass Cannon starts everyone at 45% normal maximum health. Ability Frenzy multiplies cooldowns by 0.6, independently of kill perks. Set GameMode.Config.RandomModes=false to restore Classic only. Existing weather, maps, rewards and lobby behavior are unchanged.

Run the scripts overlay again to update RoundManager, Time UI and Ability. Test all six modes in a multi-client Studio session; also test ties, aborted starts, disconnects, original modes and rapid repeated attacks. Runtime testing is not available here.

Mode picker smoke test: paste `tools/test-showdown-modes.luau` into the Studio server command bar during a test session. This exercises the actual seeded picker 500 times and checks all six configurations. The test is supplied but has not been run here.

## Fighter-only economy

Exactly five public fighters are free: Nullex Voyd, Bacon Hair, Steve, Batman and Jackie Chan. Every other public fighter requires in-game currency; original paid prices remain, and the new Showdown fighters are priced according to their base health (2,000–6,000). Existing legitimate purchases are preserved. If a saved selection is no longer free and has no recorded purchase, it falls back to a starter. Mystery Fighters can temporarily assign a paid character for that round only without granting ownership. Developer/owner-only fighters remain restricted.

The shop and inventory contain Fighters and Emotes only. Commander, his skin, and his model were removed from the active source tree; the registry rejects survivor content. Empty legacy save slots are kept for compatibility. The golden-copy archive is unchanged. Do not disable GameMode.Enabled to switch to the retired classic survivor gameplay. In existing Studio places, delete any leftover Commander model/module and survivor skin manually if desired; the selective overlay does not delete unknown Studio assets.

## Bots

A round that starts with fewer than 80 fighters is topped up with AI bots, so a lone player still drops into an 80-fighter brawl (79 bots). One player is now enough to start a round. Bots are random Showdown fighters from the roster with a rig, labelled `[BOT]` over their heads. They use the same moves, poses and visuals as players.

How they behave:
- Everyone is an enemy, so bots fight each other as much as they fight you.
- Each bot looks for the fight that suits it: the nearest visible fighter, then whoever just hit it, then anyone who's already hurt.
- Only a couple of bots will chase the same fighter, and players count as slightly further away than they are. Players aren't the thing every bot walks towards.
- Each bot has its own personality: aggression, when it runs, preferred range, aim and reaction time.
- Fighting: brawlers close in and ranged fighters keep their distance. They circle, switch direction and hop, and pick the move that fits the distance.
- Hurt bots run, heal or go stealthy, and turn and fight if cornered.
- With nobody in sight, bots roam between spawn points.
- Bots pathfind around walls and jump when stuck.
- Bots caught outside the shrinking arena head back inside first, still swinging at whoever is in the way.
- Bots use Counterattack too: often right after taking a hit, sometimes when their target is in their face (`Bots.CounterChance`, scaled by `Bots.Skill`).

Rounds and rewards:
- If every player is out, the round ends and nobody gets the win.
- A bot knocked out by a player pays a small reward (`Bots.KillReward`) and counts towards that player's killstreak.
- Bots never touch save data.

Keeping 80 fighters cheap on the server:
- Bots are capped at `Bots.MaxBots` (90), whatever `FillTo` says.
- All bots share a pathfinding budget of `Bots.PathfindsPerSecond` (20). Bots that miss a slot keep their old path or walk straight.
- Bots decide a little less often in a crowd: about 3.5 decisions a second at 80 bots, against 6 at 25 (`Bots.ThinkCrowd`).
- Target picking counts "bots already on this fighter" once per frame instead of once per bot per candidate.
- Bots sharing a spawn point are spread out to clear spots with floor under them, so they don't spawn inside each other.

Tuning is in `GameMode.Config.Bots`. It covers fill size, health, damage, speed and cooldown scales, skill, and how much bots avoid piling onto one target or onto players. Set `Bots.Enabled = false` to turn bots off.

The code is in `ServerScriptService.Managers.BotManager`. It hooks into RoundManager at round start, at the intro thaw, in the win check and at round end. Bot moves run through `ShowdownCharacter.Perform`, the same code player abilities use.

Status effects (slow, blind, guard, speed) only exist for players, so they don't affect bots, and bots skip guard and speed moves. Not tested in Studio yet. Check a solo round with 79 bots, a few multi-player rounds, bot pathing on each map, and server performance (the Developer Console's server heartbeat should stay near 60/s). If the server struggles, lower `Bots.FillTo`.

## Emotes

Six emotes with effects are in the shop next to T-Pose (`ReplicatedStorage.Assets.Emotes`):

| Emote | Price | Animation | Effects |
|---|---|---|---|
| Laugh It Off | 300 | laugh | "HA!", "LOL" text popping out, sparkles, tears of joy |
| Victory Lap | 400 | cheer | confetti bursts, gold sparkle ring, gold glow |
| Spotlight | 500 | point | light beam from above, lit floor spot, stars, "!" over your head |
| Disco Fever | 600 | dance | spinning mirror ball over your head, colour-cycling light and floor, rainbow sparkles |
| Power Aura | 700 | dance 2 | flame aura, embers, pulsing shockwave rings, orange glow |
| Storm Caller | 800 | dance 3 | storm cloud overhead, lightning striking around you with flashes and sparks, static |

They use Roblox's own R6 animations and APM library music, so there's nothing to upload. Particles use Roblox's built-in textures.

Effects come from `ReplicatedStorage.Modules.EmoteFX`. An emote's `Behaviour` builds them on the server, so everyone sees them, and `OnStop` clears them. Everything goes in an `EmoteFX` folder under the HumanoidRootPart, so dying or respawning cleans up too. Wave, cheer, point and laugh are one-shot animations, so `EmoteFX.LoopTrack` loops them on the client for as long as the emote plays. To make another emote, copy one of these modules and change `Config`, the IDs and the `EmoteFX.Start` block. The shop and inventory pick new modules up from the folder.

`RemoteHandler.InitEmote` now gives each player their own copy of an emote. Before, every player shared one emote table, so equipping an emote made it stop working for whoever had equipped it before.

Not tested in Studio yet. Check each emote's look and sound, that effects stop when you move or cancel, and that two players can use the same emote at once.

## Superman flight balance
Flight is a short mobility burst: up to 6 seconds, 42 studs/sec, 140 studs from takeoff, 12 studs above terrain and 8 studs above launch altitude. Full fuel and actual ground contact required; minimum 8-second relaunch delay after landing. All attacks and Super Speed are blocked until landing. Stun, Grounded, missing floor, fuel exhaustion, death or a second press terminate flight. Test the toggle, landing, wall/roof collision, effects and client camera in Studio. The limits are server-driven gameplay rules, not a guarantee against client physics exploits.

## Faster combat
The arena uses a 3.75× positive combat damage multiplier (`GameMode.Config.CombatDamageScale`, up from 3×). Player hits, bot hits and Burning, Electrified and Irradiated damage ticks use the shared scale once. Every ability cooldown is also multiplied by `GameMode.Config.CooldownScale` (0.7, so 30% shorter), on top of the round mode's own scale; Ability Frenzy is now 0.42×. Bots' extra cooldown penalty dropped from 1.35× to 1.1×. The round intro is 2 seconds (was 3), spawn protection 3 seconds (was 5), and the open-arena respawn wait 1 second (was 3). Existing defenses, health, healing and bot damage modifiers are retained. `tools/test-combat-damage.luau` checks the new numbers. The shop and inventory mark character descriptions as base damage values. Environmental hazards, scripted instant kills, structures and bespoke damage paths that bypass these shared functions are not retuned by this change. Execution animation thresholds retain their prior behavior. Playtest all modes (especially Glass Cannon and Frenzy) before further tuning.

## Team Showdown (Red vs Blue)
The sixth random mode is a 180-second team elimination match. Successful human spawns are shuffled and split as evenly as possible; bots fill the smaller side until the target count is reached (25v25 when 50 fighters spawn). Same-team shared hitboxes, direct player damage, radius targeting, shared zones and bot moves are blocked. Teams have red/blue outlines, a timer HUD with live counts, and a local team label. Defeated players spectate; members of the winning team receive win rewards even if defeated earlier, while losing participants receive participation rewards. If both teams survive the timer, more surviving fighters wins; equal counts compare the sum of remaining health fractions, then draw if tied. Team data is per-round only; other modes retain free-for-all targeting. Raw damage or effects in legacy bespoke scripts that bypass shared helpers need individual playtesting. Environmental hazards remain neutral. This mode uses custom round attributes rather than Roblox Teams service to preserve the original role system. Run `tools/test-showdown-modes.luau` and test allied hits, bots, timer ties, disconnects, rewards and transition to FFA in Studio.

## Counterattack (every fighter)

Every character has the same extra move: **Counterattack**. Press **C** (gamepad **X**, or tap the round COUNTER button on the right of the screen). For 0.55 seconds every hit aimed at you is deflected back: the attacker takes the damage (and a knockback) instead of you, and you get the kill credit if it finishes them. It has a 3-second cooldown, drawn on the button.

- It works for all 68 fighters and the bots, whatever their kit, because it sits in the shared damage code: `CommonFunctions.DamagePlayer` (every player hit) and BotManager's `BotHit` (every bot hit) ask `Modules.Counterattack.TryReflect` before any damage lands.
- The reflected damage goes straight to the attacker, not back through the damage code, so two fighters countering each other can't bounce a hit forever.
- Spawn protection and ForceFields still block reflected damage; the hit is deflected either way.
- Damage that doesn't come from an attacker (the storm, status-effect ticks) can't be countered.

Code: `ReplicatedStorage.Modules.Counterattack` (settings at the top: `Cooldown`, `Window`, `ReflectScale`, keys), `ServerScriptService.RemoteHandler.Counterattack` (the remote) and `StarterPlayerScripts.UI.CounterattackButton` (key binding and button). Not tested in Studio yet. Check countering a melee hit, a beam, a bot's hit, two players countering each other, and the button on mobile.

## Shrinking arena

Every round, 20 seconds after FIGHT!, a purple storm wall starts closing in on the middle of the map. It shrinks over 2 minutes to a 22-stud ring and then stays there. Anyone outside it, players and bots, loses 5% of their max health every second, rising to 15% by the time it has fully closed. The ring starts just outside every spawn point and fighter, so nobody starts in the storm. The arena feed announces it.

Tuning is in `GameMode.Config.Storm` (`Delay`, `ShrinkTime`, `FinalRadius`, `StartPadding`, `DamagePercent`, `LateMultiplier`, `Color`; `Enabled = false` turns it off). The code is `ServerScriptService.Managers.ArenaStorm`; RoundManager starts it when the intro ends and stops it when the round is torn down. The ring is also on `workspace` as the `StormCenter` and `StormRadius` attributes. Not tested in Studio yet. Check that the ring is centred on each map, and the damage near the edge.

## Verity

Verity's kit is now Verdict (M1), Confession (Q), Mirrorstep (E), **Knowledge** (R), **Monster Mode** (F) and the Witness passive.
- **Knowledge** (24 s cooldown): every fighter in the arena is revealed to Verity for 7 seconds, and the closest 3 it can see within 70 studs are Marked for 8 seconds, ready for Mirrorstep and Verdict.
- **Monster Mode** (50 s cooldown, 9 s): Verity grows to 1.35× size, heals 15% of its health, and gets Speed II, Resistance II, 30% more damage, and slashes that stack Fragile. Its aura is shown to everyone while it lasts. It replaces The Reckoning, which did the Speed and Fragile part of this.

## Fighter models

The 29 Showdown fighters used to be rigs built from code. They now use Creator Store models, and NullexVoyd and Hollowmark have models for the first time. Every download was audited with `tools/inspect-rbxm.py`. All installed rigs are script-free, and `tools/bake-rigs.py` turned each into a classic R6 rig that loads as-is.

| Fighter | Asset | Model (creator) | Notes |
|---|---|---|---|
| AaronCarter | 94748769 | Aaron Carter (castlevania25000) | ragdoll scripts stripped |
| AbrahamLincoln | 102042011871199 | Ohma_AbrahamLincoln_Verified (Necrograce) | |
| BenitoMussolini | 329099542 | Dictator (Dellkiller123) | stand-in: Roblox filters the name, so no model is titled after him; hat-giver script stripped |
| Batman | 11202833925 | Batman Model (RealEarthy) | |
| BillPreston | 91985386 | Bill & Ted (castlevania25000) | Bill's half of the two-rig model; ragdoll scripts stripped |
| BlackKnight | 11817213737 | The Black Knight (tmnddy) | R15 converted to R6 |
| BlueMeanie | 123128903473363 | Meanie Rig (CookieGawd24) | no usable Blue Meanie rig on the store |
| CaptainKirk | 56682934 | 2265 Starfleet Command Tunic Officer (NitroBlaster96) | |
| CareBears | 139924978561832 | Care Bear (codytherooster) | single mesh on an invisible R6 skeleton |
| ChuckNorris | 12284434 | Chuck Norris (Mirza16498) | |
| CowboyCurtis | 12698991789 | Cowboy Skin (spn_chivved) | generic cowboy |
| DarthVader | 9688842069 | Vader R6 Rig (CUFFLR) | |
| DocOck | 8368997144 | Doctor Octopus (Comic) NPC (ItzzKevinRBLX) | |
| GandalfGrey | 928612520 | Gandalf (Paceyx) | |
| GandalfWhite | 928612520 | Gandalf (Paceyx) | same model as Grey: no clean White rig |
| Godzilla | 3478766008 | Godzilla animation R6 (moji146omggogo) | |
| Hollowmark | 135481612556256 | shadow-wraith-the-silent-blade (vSwordd) | single mesh on an invisible R6 skeleton |
| HulkHogan | 28222777 | Hulk Hogan (evan515) | 2008-era file: embedded face replaced with the stock face |
| IndianaJones | 27247660 | Indiana Jones (hamburgerwaow) | nested rig unwrapped |
| JackieChan | 142382691 | Jackie Chan Wheels on Meals model. (TheInkRoom) | |
| Jambi | 8678975108 | jambi anims (robloxxysjob) | R15 converted to R6 |
| LoPan | 91984966 | Lo Pan (castlevania25000) | ragdoll scripts stripped |
| MrRogers | 90473929 | Mr Rogers (KireiZX6) | stray second Humanoid removed |
| NullexVoyd | 126008610296311 | Purple Demonic Sentinel (LouBrawlerStars) | R15 converted to R6 |
| OptimusPrime | 12040102595 | Optimus Prime RIG (JTDigerOfficial) | |
| Robocop | 5018048719 | ROBOCOP (madformerspro) | |
| Shaq | 156059924 | Shaquille O' Neal (Unusual_Dean) | |
| Spock | 56682992 | 2265 Starfleet ScienceTunic Officer (NitroBlaster96) | |
| Terminator | 128219691000498 | Terminator Rig (JeremyhaB0) | |
| TheodoreLogan | 91985386 | Bill & Ted (castlevania25000) | Ted's half of the two-rig model; ragdoll scripts stripped |
| TheRock | 8585519087 | Bean Man (TheRock) (erseanjohn_STRUCID) | |

Roblox filters "Mussolini" as a search term, so BenitoMussolini uses 329099542 "Dictator" (officer's cap, grey uniform with medals, moustache, sabre). Its `Hair` part held a classic hat-giver script that hands a copy of the hair to anyone who touches it; nothing malicious, but it was stripped. Roblox's community rules prohibit depicting real extremist figures, so this fighter is a moderation risk for a public game.

The castlevania25000 models shipped an old public ragdoll kit (5 scripts each). The audit found nothing malicious: no `require(id)`, HttpService, loadstring or obfuscation. They were still removed, because one copies itself into every player's character from `Players.ChildAdded` and another unparents the Humanoid on death.

`tools/fetch-rigs.py --replace` searched for replacements for existing rigs. `bake-rigs.py` gained `NESTED_RIGS` (which rig to keep from a multi-rig download), `STRIP_SCRIPTS`, wrapping a Model that holds a single part, and a clean-up pass for 2008-era XML that Rojo can't read. Not tested in Studio yet. Check each fighter's look, scale and walk, especially the single-mesh ones (Care Bears, Hollowmark) and the R15 conversions.

## Anti-cheat

`ServerScriptService.Security.AntiFly` kicks a player who stays off the ground for 10 seconds. It's started for every character by PlayerManager, and the overlay now syncs it.

What it no longer mistakes for flying:
- **Tall rigs standing on the floor.** The ground check used to reach half the model's height plus 1.25 studs below the root. That stopped short of Enderman's feet, because his root is 7.5 studs up on long legs, so he was kicked for "flying" while standing still. It now reaches from the root to the bottom of the character's own model, plus 1.5 studs, which fits every rig.
- **Flight abilities.** Tails' flight (up to 20 seconds), Superman's flight and landing, Yoshi's hover and Knuckles' glide are allowed while their ability attribute is set. Any ability can set the `AntiFlyExempt` attribute on the character for the same effect.
- **Falling, gliding down, being flung, sitting, anchored intros, and dead characters.**

AntiTP and AntiNoclip exist in the same folder but nothing starts them. Not tested in Studio yet. Check Enderman standing still for 15 seconds, a full Tails flight, and a Superman flight.
