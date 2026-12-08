# The Ultimate Showdown roster update

29 additional fighters plus the existing Superman. New characters use the fighter economy described below, the existing inventory equip flow, and server-side Ability/CombatUtils hooks. Existing roster and mechanics are retained. Models are original stylized R6 geometry with welded props, not downloaded assets. They reuse engine R6 locomotion; attack-specific procedural Motor6D poses animate the actual models. Bespoke uploaded animation assets are not included. All stats are initial balance values, not playtest-validated.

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

A round that starts with fewer than 50 fighters is topped up with AI bots, so a lone player still drops into a 50-fighter brawl (49 bots). One player is now enough to start a round. Bots are random Showdown fighters from the roster with a rig, labelled `[BOT]` over their heads. They use the same moves, poses and visuals as players.

How they behave:
- Everyone is an enemy, so bots fight each other as much as they fight you.
- Each bot looks for the fight that suits it: the nearest visible fighter, then whoever just hit it, then anyone who's already hurt.
- Only a couple of bots will chase the same fighter, and players count as slightly further away than they are. Players aren't the thing every bot walks towards.
- Each bot has its own personality: aggression, when it runs, preferred range, aim and reaction time.
- Fighting: brawlers close in and ranged fighters keep their distance. They circle, switch direction and hop, and pick the move that fits the distance.
- Hurt bots run, heal or go stealthy, and turn and fight if cornered.
- With nobody in sight, bots roam between spawn points.
- Bots pathfind around walls and jump when stuck.

Rounds and rewards:
- If every player is out, the round ends and nobody gets the win.
- A bot knocked out by a player pays a small reward (`Bots.KillReward`) and counts towards that player's killstreak.
- Bots never touch save data.

Keeping 50 fighters cheap on the server:
- Bots are capped at `Bots.MaxBots` (60), whatever `FillTo` says.
- All bots share a pathfinding budget of `Bots.PathfindsPerSecond` (15). Bots that miss a slot keep their old path or walk straight.
- Bots decide a little less often in a crowd: about 4 decisions a second at 50 bots, against 6 at 20 (`Bots.ThinkCrowd`).
- Target picking counts "bots already on this fighter" once per frame instead of once per bot per candidate.
- Bots sharing a spawn point are spread out to clear spots with floor under them, so they don't spawn inside each other.

Tuning is in `GameMode.Config.Bots`. It covers fill size, health, damage, speed and cooldown scales, skill, and how much bots avoid piling onto one target or onto players. Set `Bots.Enabled = false` to turn bots off.

The code is in `ServerScriptService.Managers.BotManager`. It hooks into RoundManager at round start, at the intro thaw, in the win check and at round end. Bot moves run through `ShowdownCharacter.Perform`, the same code player abilities use.

Status effects (slow, blind, guard, speed) only exist for players, so they don't affect bots, and bots skip guard and speed moves. Not tested in Studio yet. Check a solo round with 49 bots, a few multi-player rounds, bot pathing on each map, and server performance (the Developer Console's server heartbeat should stay near 60/s). If the server struggles, lower `Bots.FillTo`.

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
The arena uses a 3× positive combat damage multiplier (`GameMode.Config.CombatDamageScale`). Player hits, bot hits and Burning, Electrified and Irradiated damage ticks use the shared scale once. Existing defenses, health, cooldowns, healing and bot damage modifiers are retained. The shop and inventory mark character descriptions as base damage values. Environmental hazards, scripted instant kills, structures and bespoke damage paths that bypass these shared functions are not retuned by this change. Execution animation thresholds retain their prior behavior. Playtest all modes (especially Glass Cannon and Frenzy) before further tuning.

## Team Showdown (Red vs Blue)
The sixth random mode is a 180-second team elimination match. Successful human spawns are shuffled and split as evenly as possible; bots fill the smaller side until the target count is reached (25v25 when 50 fighters spawn). Same-team shared hitboxes, direct player damage, radius targeting, shared zones and bot moves are blocked. Teams have red/blue outlines, a timer HUD with live counts, and a local team label. Defeated players spectate; members of the winning team receive win rewards even if defeated earlier, while losing participants receive participation rewards. If both teams survive the timer, more surviving fighters wins; equal counts compare the sum of remaining health fractions, then draw if tied. Team data is per-round only; other modes retain free-for-all targeting. Raw damage or effects in legacy bespoke scripts that bypass shared helpers need individual playtesting. Environmental hazards remain neutral. This mode uses custom round attributes rather than Roblox Teams service to preserve the original role system. Run `tools/test-showdown-modes.luau` and test allied hits, bots, timer ties, disconnects, rewards and transition to FFA in Studio.

## Anti-cheat

`ServerScriptService.Security.AntiFly` kicks a player who stays off the ground for 10 seconds. It's started for every character by PlayerManager, and the overlay now syncs it.

What it no longer mistakes for flying:
- **Tall rigs standing on the floor.** The ground check used to reach half the model's height plus 1.25 studs below the root. That stopped short of Enderman's feet, because his root is 7.5 studs up on long legs, so he was kicked for "flying" while standing still. It now reaches from the root to the bottom of the character's own model, plus 1.5 studs, which fits every rig.
- **Flight abilities.** Tails' flight (up to 20 seconds), Superman's flight and landing, Yoshi's hover and Knuckles' glide are allowed while their ability attribute is set. Any ability can set the `AntiFlyExempt` attribute on the character for the same effect.
- **Falling, gliding down, being flung, sitting, anchored intros, and dead characters.**

AntiTP and AntiNoclip exist in the same folder but nothing starts them. Not tested in Studio yet. Check Enderman standing still for 15 seconds, a full Tails flight, and a Superman flight.
