# The Ultimate Showdown roster update

29 additional fighters plus the existing Superman. New characters use the fighter economy described below, the existing inventory equip flow, and server-side Ability/CombatUtils hooks. Existing roster and mechanics are retained. Models are original stylized R6 geometry with welded props, not downloaded assets. They reuse engine R6 locomotion; attack-specific procedural Motor6D poses animate the actual models. Bespoke uploaded animation assets are not included. All stats are initial balance values, not playtest-validated.

## Studio sync

1. Back up your existing place. Run `rojo serve default.project.json` to sync only models, then disconnect.
2. Run `rojo serve showdown-scripts.project.json` to sync only new character modules, shared combat and portrait modules, GameMode, loading script and existing shop/inventory updates, preserving untracked Studio instances. Disconnect afterward.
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

Every successful round randomly chooses one of five modes; the immediately preceding mode is excluded. The mode is announced at the start, and the timer HUD shows its name. Classic, Mystery, Glass Cannon and Ability Frenzy retain the last-survivor win condition. Blitz ends after 90 seconds or when one fighter remains; at timeout, the highest remaining health percentage wins, with ties drawing. Mystery uses available original Showdown rigs and never changes saved equipment. Glass Cannon starts everyone at 45% normal maximum health. Ability Frenzy multiplies cooldowns by 0.6, independently of kill perks. Set GameMode.Config.RandomModes=false to restore Classic only. Existing weather, maps, rewards and lobby behavior are unchanged.

Run the scripts overlay again to update RoundManager, Time UI and Ability. Test all five modes in a multi-client Studio session; also test ties, aborted starts, disconnects, original modes and rapid repeated attacks. Runtime testing is not available here.

Mode picker smoke test: paste `tools/test-showdown-modes.luau` into the Studio server command bar during a test session. This exercises the actual seeded picker 500 times and checks all five configurations. The test is supplied but has not been run here.

## Fighter-only economy

Exactly five public fighters are free: Nullex Voyd, Bacon Hair, Steve, Batman and Jackie Chan. Every other public fighter requires in-game currency; original paid prices remain, and the new Showdown fighters are priced according to their base health (2,000–6,000). Existing legitimate purchases are preserved. If a saved selection is no longer free and has no recorded purchase, it falls back to a starter. Mystery Fighters can temporarily assign a paid character for that round only without granting ownership. Developer/owner-only fighters remain restricted.

The shop and inventory contain Fighters and Emotes only. Commander, his skin, and his model were removed from the active source tree; the registry rejects survivor content. Empty legacy save slots are kept for compatibility. The golden-copy archive is unchanged. Do not disable GameMode.Enabled to switch to the retired classic survivor gameplay. In existing Studio places, delete any leftover Commander model/module and survivor skin manually if desired; the selective overlay does not delete unknown Studio assets.
