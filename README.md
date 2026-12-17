# Glowstead: Enchanted Farm
Original playable Android/desktop farming game with an isometric 3D world, chibi mage farmer, dynamic lighting, glowing crops, enemies and a resource economy.

## Play
Tap a plot to plant, tap again to water, then harvest when ripe. Sell stock, unlock seeds by gaining levels, upgrade tools, storage and land. Tap a monster to attack. Rest to recover energy. The level system continues past level 100; the ten themed region names and enemy/XP difficulty scale with progress. This first version uses a shared world layout, not 100 hand-built maps.

Secret menu: Settings → tap Version 1.1.0 seven times → AI Autopilot. Choose strategy. The AI scores available jobs, handles watering, harvest, sales, resting, and upgrades.

## Build
Godot 4.8 stable. Run `python3 get_assets.py` first to fetch the CC0 player GLB and generate original audio. Then import project, run main scene or export Android debug preset (Android SDK and debug keystore required).
The renderer is Godot Mobile (Vulkan); graphics quality, MSAA, bloom, particle amount and FPS presets can be changed in Settings.

## Assets
Mage character: KayKit Adventurers Character Pack 1.0, Kay Lousberg, CC0. https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0
World geometry, gameplay, and procedural soundtrack/chime: created for Glowstead.

## Zoom update (v1.1.0)
Pinch two fingers apart/together, use + or −, or scroll the mouse wheel. Tap the zoom multiplier to reset to 1×. The camera follows the player smoothly at closer zoom. Zoom preference autosaves. This debug build has a distinct Android package ID so it can be installed beside v1.0 without deleting its save data.
