import '../utils/constants.dart';
import 'enemy.dart';
import 'enemy_types.dart';
import 'pickup.dart';

/// Represents a tile-based game map
class GameMap {
  final int width;
  final int height;
  final List<List<TileType>> tiles;

  double playerSpawnX = 0;
  double playerSpawnY = 0;
  List<Enemy> enemies = [];
  List<Pickup> pickups = [];
  double exitX = 0;
  double exitY = 0;

  /// Fog of war: tiles the player has discovered
  Set<int> exploredTiles = {};

  /// Tiles currently visible this frame (updated by VisibilitySystem)
  Set<int> currentlyVisibleTiles = {};

  GameMap({
    required this.width,
    required this.height,
    required this.tiles,
  });

  TileType getTile(int col, int row) {
    if (col < 0 || col >= width || row < 0 || row >= height) {
      return TileType.wall;
    }
    return tiles[row][col];
  }

  void setTile(int col, int row, TileType tile) {
    if (col >= 0 && col < width && row >= 0 && row < height) {
      tiles[row][col] = tile;
    }
  }

  bool isWall(int col, int row) => getTile(col, row) == TileType.wall;

  bool isSolid(int col, int row) {
    final t = getTile(col, row);
    return t == TileType.wall ||
        t == TileType.lockedDoor ||
        t == TileType.lockedDoorRed ||
        t == TileType.lockedDoorBlue ||
        t == TileType.lockedDoorGreen ||
        t == TileType.timedDoor ||
        t == TileType.switchDoor;
  }

  bool isDoor(int col, int row) {
    final t = getTile(col, row);
    return t == TileType.door ||
        t == TileType.lockedDoor ||
        t == TileType.lockedDoorRed ||
        t == TileType.lockedDoorBlue ||
        t == TileType.lockedDoorGreen;
  }

  bool isLockedDoor(int col, int row) {
    final t = getTile(col, row);
    return t == TileType.lockedDoor ||
        t == TileType.lockedDoorRed ||
        t == TileType.lockedDoorBlue ||
        t == TileType.lockedDoorGreen;
  }

  /// Returns the key color required for a locked door, or null if not locked.
  KeyColor? requiredKeyColor(int col, int row) {
    switch (getTile(col, row)) {
      case TileType.lockedDoor:
      case TileType.lockedDoorRed:
        return KeyColor.red;
      case TileType.lockedDoorBlue:
        return KeyColor.blue;
      case TileType.lockedDoorGreen:
        return KeyColor.green;
      default:
        return null;
    }
  }

  void openDoor(int col, int row) => setTile(col, row, TileType.empty);

  bool isExplored(int col, int row) =>
      exploredTiles.contains(row * width + col);

  bool isCurrentlyVisible(int col, int row) =>
      currentlyVisibleTiles.contains(row * width + col);

  /// Initialize entities from map data
  void spawnEntities() {
    enemies.clear();
    pickups.clear();
    exploredTiles.clear();
    currentlyVisibleTiles.clear();

    for (int row = 0; row < height; row++) {
      for (int col = 0; col < width; col++) {
        final double cx = col * GameConstants.tileSize + GameConstants.tileSize / 2;
        final double cy = row * GameConstants.tileSize + GameConstants.tileSize / 2;

        switch (tiles[row][col]) {
          case TileType.playerSpawn:
            playerSpawnX = cx;
            playerSpawnY = cy;
            tiles[row][col] = TileType.empty;
            break;
          case TileType.enemySpawnCircle:
            enemies.add(CircleEnemy(x: cx, y: cy));
            tiles[row][col] = TileType.empty;
            break;
          case TileType.enemySpawnTriangle:
            enemies.add(TriangleEnemy(x: cx, y: cy));
            tiles[row][col] = TileType.empty;
            break;
          case TileType.enemySpawnSquare:
            enemies.add(SquareEnemy(x: cx, y: cy));
            tiles[row][col] = TileType.empty;
            break;
          case TileType.healthPickup:
            pickups.add(Pickup(x: cx, y: cy, type: PickupType.health));
            tiles[row][col] = TileType.empty;
            break;
          case TileType.ammoPickup:
            pickups.add(Pickup(x: cx, y: cy, type: PickupType.ammo));
            tiles[row][col] = TileType.empty;
            break;
          case TileType.weaponPickup:
            pickups.add(Pickup(x: cx, y: cy, type: PickupType.shotgunPickup));
            tiles[row][col] = TileType.empty;
            break;
          case TileType.plasmaRiflePickup:
            pickups.add(Pickup(x: cx, y: cy, type: PickupType.plasmaRiflePickup));
            tiles[row][col] = TileType.empty;
            break;
          case TileType.keyPickup:
            pickups.add(Pickup(x: cx, y: cy, type: PickupType.key));
            tiles[row][col] = TileType.empty;
            break;
          case TileType.keyRedPickup:
            pickups.add(Pickup(x: cx, y: cy, type: PickupType.keyRed));
            tiles[row][col] = TileType.empty;
            break;
          case TileType.keyBluePickup:
            pickups.add(Pickup(x: cx, y: cy, type: PickupType.keyBlue));
            tiles[row][col] = TileType.empty;
            break;
          case TileType.keyGreenPickup:
            pickups.add(Pickup(x: cx, y: cy, type: PickupType.keyGreen));
            tiles[row][col] = TileType.empty;
            break;
          case TileType.hostage:
            pickups.add(Pickup(x: cx, y: cy, type: PickupType.hostage));
            tiles[row][col] = TileType.empty;
            break;
          case TileType.exitTile:
            exitX = cx;
            exitY = cy;
            break;
          default:
            break;
        }
      }
    }
  }

  double get pixelWidth => width * GameConstants.tileSize;
  double get pixelHeight => height * GameConstants.tileSize;
}
