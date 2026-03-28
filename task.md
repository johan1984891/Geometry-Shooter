# DOOM 2D Improvements - Task Tracker

- `[ ]` **1. Enemy AI & Vision**
  - `[ ]` Define vision cone variables in `constants.dart`
  - `[ ]` Update `enemy_types.dart` properties (especially TriangleEnemy)
  - `[ ]` Implement cone logic in `enemy.dart`
  - `[ ]` Improve patrol logic to avoid getting stuck

- `[ ]` **2. Player FOV (Fog of War)**
  - `[ ]` Implement Fog of War rendering in `game_renderer.dart`

- `[ ]` **3. Puzzles & Mechanics**
  - `[ ]` Add colored keys and doors to `TileType` and `PickupType`
  - `[ ]` Add Switch and SwitchDoor tiles to `TileType`
  - `[ ]` Update `game_map.dart` for new tiles
  - `[ ]` Update `player.dart` for colored keys inventory
  - `[ ]` Implement interaction logic (doors/switches) in `game_engine.dart`

- `[ ]` **4. Skins and Aesthetics**
  - `[ ]` Draw "hostages/people" in `sprite_painter.dart`
  - `[ ]` Draw "criminal/mobster" enemies in `sprite_painter.dart`
  - `[ ]` Draw new pickups/tiles in `sprite_painter.dart` / `game_renderer.dart`

- `[ ]` **5. Map Redesign**
  - `[ ]` Expand map size in `constants.dart`
  - `[ ]` Recreate Level 1 as a tutorial maze for vision/doors
  - `[ ]` Recreate Level 2 with more puzzles and criminals
  - `[ ]` Recreate Level 3 with complex puzzles and hostage rescue rooms
