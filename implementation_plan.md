# DOOM 2D Improvements - Implementation Plan

This plan details the changes required to fulfill your requests regarding gameplay, visuals, and puzzles without using external game engines.

## Proposed Changes

### 1. Enemy AI & Vision Cone
#### [MODIFY] `lib/utils/constants.dart`
- Add properties for vision cone angles (e.g., `enemyVisionAngle`).
#### [MODIFY] `lib/game/enemy.dart`
- Update `_checkLineOfSight` and distance checks to also evaluate the angle between the enemy's facing direction (`angle`) and the player's position.
- Improve patrol logic (`EnemyState.idle`) so enemies pick a valid spot and walk towards it rather than randomly updating their position and possibly getting stuck.
#### [MODIFY] `lib/game/enemy_types.dart`
- Add specific `detectionRange` and `visionAngle` attributes to each enemy class. Give `TriangleEnemy` a significantly longer detection range but narrower cone to mimic a sniper.

### 2. Player Field of View (Fog of War)
#### [MODIFY] `lib/game/player.dart`
- Define a FOV constant for the player (e.g., 90 or 120 degrees) and a visible range.
#### [MODIFY] `lib/rendering/game_renderer.dart`
- In the `paint` method, draw a dark overlay over the entire screen.
- Use a `BlendMode.dstOut` (or a `RadialGradient` mask) to carve out a visible cone originating from the player coordinates in the direction of `player.angle`, allowing the player to see only what's in front of them. The rest of the map will be obscured.

### 3. Puzzles and Colored Keys
#### [MODIFY] `lib/utils/constants.dart` // `lib/game/game_map.dart` // `lib/game/game_engine.dart`
- **Keys:** Separate `TileType.keyPickup` and `TileType.lockedDoor` into `redKey`, `blueKey`, `greenKey`, and `redDoor`, `blueDoor`, `greenDoor`.
- **Switches & Pressure Plates:** Implement new `TileType` values for `switchOn`, `switchOff`, and `pressurePlate`.
- Modify `_handlePickup` and door logic in `game_engine.dart` to check for the correct key colors. Update `Player` to track `Map<String, int> keys` instead of a generic `int keys`. Add logic to evaluate switches (for timed doors or multiple-switch puzzles).

### 4. Skins and Aesthetics
#### [MODIFY] `lib/rendering/sprite_painter.dart`
- **Hostages ("Personas"):** Replace the geometric hostage drawing with a simplified humanoid figure composed of distinct shapes (head, torso, arms chained or tied).
- **Enemies ("Delincuentes"):** Modify the drawing logic for Circle/Triangle/Square enemies so they resemble mobsters or criminals (e.g., adding bandanas, hats, specific colors, and guns) using purely Flutter `Canvas` operations since no external engines/assets are used.

### 5. Map Redesign
#### [MODIFY] `lib/game/levels.dart`
- Expand grid dimensions (e.g., 40x30 or more to accommodate mazes).
- Design new labyrinthine layouts incorporating closed hostage rooms, colored doors matching specific keys, and switch clusters for puzzle-solving.

## User Review Required

> [!IMPORTANT]
> **Skins / Graphics limitation:** Since we are using pure Flutter Canvas (`SpritePainter`), "skins" meaning "people and criminals" will be hand-drawn using basic vector shapes (circles, lines, curves). They will be abstract-retro styled rather than detailed pixel-art sprites. Are you okay with the stylized humanoid approach for enemies and hostages?

> [!WARNING]
> **Fog of War mechanics:** Should the obscurement be fully black (complete darkness outside of FOV) or transluscent (you can still see the walls faintly)?

## Open Questions
- For the custom puzzles: Would you like the pressure weight puzzle to require pushing boxes? (If so, we'd need to create a new `PushableBox` entity type and collision logic. Otherwise, you just step on it).
- What should the player's vision distance be? Should we limit it to the same size as the screen, or something tighter to enhance the horror/maze feel?

## Verification Plan
1. Launch game and verify triangle enemies see further.
2. Verify player cannot see behind them (FOV active).
3. Test picking up a colored key opens only the matching colored door.
4. Visually verify the updated skins in-game.
