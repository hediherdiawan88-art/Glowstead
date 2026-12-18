# Glowstead: Enchanted Farm
Original playable Android/desktop farming game with an isometric 3D world, chibi mage farmer, dynamic lighting, glowing crops, enemies and a resource economy.

## Play
Tap a plot to plant, tap again to water, then harvest when ripe. Sell stock, unlock seeds by gaining levels, upgrade tools, storage and land. Tap a monster to attack. Rest to recover energy. The level system continues past level 100; the ten themed region names and enemy/XP difficulty scale with progress. This first version uses a shared world layout, not 100 hand-built maps.

Secret menu: Settings → tap Version 1.3.0 seven times → AI Autopilot. Choose strategy. The AI scores available jobs, handles watering, harvest, sales, resting, and upgrades.

## Build
Godot 4.8 stable. Run `python3 get_assets.py` first to fetch the CC0 hero GLBs and generate original audio and character portraits. Then import project, run main scene or export Android debug preset (Android SDK and debug keystore required).
The renderer is Godot Mobile (Vulkan); graphics quality, MSAA, bloom, particle amount and FPS presets can be changed in Settings.

## Assets
Mage character: KayKit Adventurers Character Pack 1.0, Kay Lousberg, CC0. https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0
World geometry, gameplay, and procedural soundtrack/chime: created for Glowstead.

## Zoom update (v1.1.0)
Pinch two fingers apart/together, use + or −, or scroll the mouse wheel. Tap the zoom multiplier to reset to 1×. The camera follows the player smoothly at closer zoom. Zoom preference autosaves. This debug build has a distinct Android package ID so it can be installed beside v1.0 without deleting its save data.

## Living Farm (v1.2.0)
- Drag: KAMERA pans the view; Drag: GERAK moves the player. Pinch and zoom buttons remain. IKUTI CHIBI recenters; double-tap the character to follow.
- Tap a monster to approach and attack repeatedly. Seven monster types, randomized enemy strength and movement, elite/boss, health bar, critical damage, slash particles, attack/death sounds and randomized loot.
- Random crates with five rarities, coins, crystals, fertilizer and chances to hatch the Mini Dragon. Max six crates at once.
- Five roaming farm animals with care rewards. Dragon follows the player and helps attack. Tap water to fish.
- Activities: skill upgrades, fertilizer crafting, dragon egg and decorative lanterns. Random merchant, invasions, rainfall/automatic watering and meteor crate events.
- Photo mode, animated ripples, crop wind, rain, lightning, and up to one hour of offline crop growth. AI handles loot, health, animal care and skills.
- This APK uses the same Android package and private local debug signing key as the playable v1.1 Zoom build, so the local build can update v1.1 without uninstalling. CI uses an independent debug key.
- Models for animals, monsters and crates are original procedural low-poly 3D geometry; the chibi player remains KayKit CC0.

## Enchanted Kingdom (v1.3.0)
Six heroes (five KayKit CC0 models and original Luna), animated expression portraits, six equipped weapons with upgrades and elements, nine roaming animals, Moonlight Pond fishing with a timing challenge and 30 collectible fish, rod upgrades and two estate expansions increasing the total from 30 to 54 plots. AI can fish. Legacy save migration preserves original plot order and existing progress; saves use temporary files and a backup. Run the smoke test after importing assets. The local APK retains the v1.2 package and signing key; generic CI builds do not share this private key.

## Living Village (v1.4.0)
Original village world with twelve named visiting NPCs (up to three concurrent), friendships, quests, greetings, gifts and watering assistance. A dedicated creative garden provides ten decoration models in five color variants, with grid placement, move, rotate and refund. Fifteen functioning workshop types have buildable miniature buildings, resource recipes, timed production and sales. Nine existing animals plus six adoptable kinds, max 18 animals, individual names, feeding, care, health, happiness and breeding. Four seasons change terrain, foliage, snow, event goals and soundtrack; each season lasts five three-minute play days. Forty crops, forty collectible fish, twenty monster variants, daily variable-price market orders and a coin-only NPC auction. Ultra+ graphics, original seasonal/combat music and footsteps, additional AI strategies. Existing character selection, fishing, combat, plots and saves stay compatible.
Both smoke tests use isolated data on a development machine; use a separate XDG_DATA_HOME if running locally. The local signed APK updates v1.1–v1.3; generic CI artifacts use a different private debug key and cannot update the delivered APK.

## Beyond the Valley (v1.5.0)
Six original, procedurally built expedition regions with traversable heightfield terrain, river channels, animated water, waterfalls, bridges, landscape props and distinct palettes. Regional streaming: only one expedition scene is created at a time, with farm nodes hidden and watered crops/production continuing offscreen. Tap to walk using AStar bridge routing, or drag to move; rotate isometric camera, zoom, minimap with fog of war, and fast return portal. Gather timber, ore, exotic seed unlocks, river fish, treasure and relics; tame three mounts, adopt wild animals, solve a three-rune sequence, battle regional guardians to unlock the next map. Explorer AI gathers resources, camps, or returns to the farm. Expedition progress persists; on relaunch the player starts safely at the farm. The landscape is stylized, not a seamless photorealistic open world. Local APK keeps the previous package and signing key; CI's separately signed APK cannot update the delivered app.

## Fairytale Trails (v1.6.0)
- Seventh playable hero, Bramble: animated general-purpose CC0 Quaternius Ultimate Platformer Pack model, approximately 2.5 world units tall including ears. Original portrait; idle/run/walk/duck/punch/wave animation mapping. All six existing heroes and saved choices remain available; Bramble is the default on a fresh save.
- Larger existing rigged characters, acceleration ramp, smooth turn, speed-matched run animation, reduced artificial body bounce, closer starting expedition camera with directional look-ahead. Tap/drag, panning, rotation and zoom remain.
- Independently licensed Quaternius nature models (trees, fruit trees, bushes, grass, rocks), seasonal foliage, and a revised flowing-water shader. Original Glowstead farm and all six expedition layouts remain.
- References: Godot-Templates/Godot2.5D (MIT; separate Quaternius asset pack CC0; pinned snapshot), GPTmadeit/ashfall (camera damping and mobile visual budget ideas only; no license found at root), seehiong/the-jade-crypt (MIT; water motion and camera design ideas only). No game levels, story, proprietary characters or original code from the referenced games are copied. Assets are downloaded by get_assets.py; the original CC0 attribution is retained in assets/QUATERNIUS-LICENSE.txt.
- Tests cover previous save migrations and the new animated rig, motion, assets and expedition traversal. Android GPU/device visual quality still needs on-device validation.

## Wildfire Arena (v1.7.0)
- Three individually collapsible HUD groups: status, right menu and bottom action/minimap; compact HP remains visible. Expedition combat controls: attack nearest, area burst (8s cooldown), dodge (2.2s cooldown) and healing (food required).
- Twelve original monster variants (including giant scarlet-eyed rooster, goat, boar, wolf, golem, slime, spider, drake and wraith), plus independent CC0 bee/hornet models. Random elites, larger guardians, bounded local respawns and rising wave difficulty. Telegraph rings, health bars, critical damage numbers, limited attackers and recovery on kill make combat challenging but beatable. Existing region layouts and optional gathering remain. AI prioritizes fighting.
- Independent CC0 Quaternius coin asset, visual coin burst and guaranteed credited reward; no coin loss on returning home. Original luminous rings, impact sparks, short point-light flashes, camera shake, layered combat audio. Quality budgets limit effects and enemy count.
- Android CI artifacts use a disposable debug key. The public signing utility is uploaded separately so the APK can be signed locally with the user's existing key without uploading it.
