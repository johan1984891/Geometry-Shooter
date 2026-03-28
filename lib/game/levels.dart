import '../utils/constants.dart';
import 'game_map.dart';
import 'switch_system.dart';
import 'enemy.dart';
import 'enemy_types.dart';

class Levels {
  static GameMap getLevel(int index) {
    switch (index) {
      case 0: return _level1();
      case 1: return _level2();
      case 2: return _level3();
      default: return _level1();
    }
  }

  static SwitchSystem buildSwitchSystem(int index, GameMap map) {
    final sys = SwitchSystem(map);
    
    List<int> find(TileType t) {
      List<int> res = [];
      for (int r = 0; r < map.height; r++) {
        for (int c = 0; c < map.width; c++) {
          if (map.getTile(c, r) == t) {
            res.add(SwitchSystem.pos(c, r, map.width));
          }
        }
      }
      return res;
    }

    switch (index) {
      case 1:
        // Level 2: Secuencias y Trampas
        sys.addGroup(SwitchGroup(
          switchPositions: [SwitchSystem.pos(7, 8, map.width)],
          doorPositions: [],
          onTrapActivated: () {
            map.enemies.add(CircleEnemy(
               x: 9 * 32.0, 
               y: 11 * 32.0,
            )..state = EnemyState.chasing); 
          }
        ));

        // Sequence
        sys.addGroup(SwitchGroup(
          switchPositions: [
            SwitchSystem.pos(37, 14, map.width),
            SwitchSystem.pos(4, 21, map.width),
            SwitchSystem.pos(36, 24, map.width),
          ],
          doorPositions: [
            SwitchSystem.pos(12, 17, map.width),
            SwitchSystem.pos(12, 18, map.width),
            SwitchSystem.pos(12, 19, map.width),
          ],
          requireOrder: true,
        ));
        break;
      case 2:
        // Level 3: Trampas y Puertas Temporales combinadas
        // Trampa 1
        sys.addGroup(SwitchGroup(
          switchPositions: [SwitchSystem.pos(3, 1, map.width)],
          doorPositions: [],
          onTrapActivated: () {
            map.enemies.add(SquareEnemy(
               x: 5 * 32.0, 
               y: 3 * 32.0,
            )..state = EnemyState.chasing); 
          }
        ));
        // Trampa 2
        sys.addGroup(SwitchGroup(
          switchPositions: [SwitchSystem.pos(16, 5, map.width)],
          doorPositions: [],
          onTrapActivated: () {
            map.enemies.add(TriangleEnemy(
               x: 18 * 32.0, 
               y: 7 * 32.0,
            )..state = EnemyState.chasing); 
          }
        ));
        // Timed Door
        sys.addGroup(SwitchGroup(
          switchPositions: [SwitchSystem.pos(4, 21, map.width)],
          doorPositions: [SwitchSystem.pos(27, 21, map.width)],
          isTimed: true,
        ));
        break;
      default:
        break;
    }
    return sys;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // CHARACTER MAPPING
  // W: Wall        R: Red Door    r: Red Key      c: Circle Enemy   H: Health
  // .: Empty       B: Blue Door   b: Blue Key     t: Triangle En.   A: Ammo
  // D: Door        G: Green Door  g: Green Key    s: Square Enemy   M: Wpn (Shotgun)
  // X: Exit        F: Timed Door  V: Hostage (Vic)
  // P: Player      Y: Switch Door S: Switch Off
  // ─────────────────────────────────────────────────────────────────────────

  static TileType _charToTile(String c) {
    switch (c) {
      case 'W': case 'w': return TileType.wall;
      case 'D': return TileType.door;
      case 'R': return TileType.lockedDoorRed;
      case 'B': return TileType.lockedDoorBlue;
      case 'G': return TileType.lockedDoorGreen;
      case 'r': return TileType.keyRedPickup;
      case 'b': return TileType.keyBluePickup;
      case 'g': return TileType.keyGreenPickup;
      case 'H': return TileType.healthPickup;
      case 'A': return TileType.ammoPickup;
      case 'M': return TileType.weaponPickup;
      case 'm': return TileType.plasmaRiflePickup;
      case 'c': return TileType.enemySpawnCircle;
      case 't': return TileType.enemySpawnTriangle;
      case 's': return TileType.enemySpawnSquare;
      case 'V': return TileType.hostage;
      case 'S': return TileType.switchOff;
      case 'F': return TileType.timedDoor;
      case 'Y': return TileType.switchDoor;
      case 'P': return TileType.playerSpawn;
      case 'X': case 'x': return TileType.exitTile;
      case '.': default:  return TileType.empty;
    }
  }

  static List<TileType> row(String rStr) {
    return rStr.split('').map((c) => _charToTile(c)).toList();
  }

  // ─────────────────────────────────────────────────────────────────────────
  /// Level 1 — "Entrada" (40×30)
  /// Introducción. 1 rehén, 1 llave roja.
  // ─────────────────────────────────────────────────────────────────────────
  static GameMap _level1() {
    final t = <List<TileType>>[
      // 0123456789012345678901234567890123456789
      row('WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW'),
      row('W.P........W................H.c........W'),
      row('W..........W.......WWWWWWWWWWWWWWWW....W'),
      row('WWWWWWWW...W.......W......b.......W....W'),
      row('W..........W.......W..............W....W'),
      row('W...c......WWWWW...W..............W....W'),
      row('W..................D...c.....A....W....W'),
      row('W...WWWWWWWWWWWW...WWWWWWWWWWWWWWWW....W'),
      row('W...W..........W.......................W'),
      row('W...W...c......W...DWWWWWWWWWWWWWWWW...W'),
      row('W...W..........W...W...............W...W'),
      row('W...W...r......W...W...............W...W'),
      row('W...WWWWDDWWWWWW...W...............W...W'),
      row('W..................W...............W...W'),
      row('W.H..............WWWWWWWWWWWWW...WWW...W'),
      row('W................W...........W.........W'),
      row('WWWWWWWWWWWWW.WWWW...........W...W...c.W'),
      row('W...........W....H...........W...W.....W'),
      row('W...c.......D.........t......W...W.....W'),
      row('W...........W................W...W.....W'),
      row('WWWWWWWWWWWWW.WWWWWWWWWWWWWW.W...WWWW.WW'),
      row('W...............c..............A.......W'),
      row('W...H..................................W'),
      row('W...............WWWWWWWWWWWW...WWWWWWWWW'),
      row('WWWWWWWW.WWWWWWWW..........c.....H.....W'),
      row('W...g.........W......V......WWWWWWWWWWWW'),
      row('W.............W.............R..B..G..X.W'),
      row('W...t.........W.............WWWWWWWWWWWW'),
      row('W.................c.........W..........W'),
      row('WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW'),
    ];
    return _buildMap(t);
  }

  // ─────────────────────────────────────────────────────────────────────────
  /// Level 2 — "Corredores" (40×30)
  /// Puzzle Secuencial, Trampas, 2 rehenes.
  // ─────────────────────────────────────────────────────────────────────────
  static GameMap _level2() {
    final t = <List<TileType>>[
      // 0123456789012345678901234567890123456789
      row('WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW'),
      row('W.P........W...............WWW.........W'),
      row('W..........W.......WWWWWW..B.W..M...V..W'),
      row('WWWWWWWW...W.......W....W..W.W.........W'),
      row('W..........W.......W.WW.W..W.WWWWWWW.WWW'),
      row('W...c......WWWWW...W.WW.W..W.......W...W'),
      row('W...H..............W....W..WWWWWWW.W...W'),
      row('W...WWWWWWWWWWWW...WWWWWW........W.W...W'),
      row('W...W..S....b..W.................W.W...W'),
      row('W...W..........W...DWWWWWWWWWWWWWW.W...W'),
      row('W...W..........W...W...............W...W'),
      row('W...W..........W...W...WWWWWWWWWWWWW...W'),
      row('W...WWWWDDWWWWWW...W...W...........W...W'),
      row('W..................W...W...c.......W...W'),
      row('W.A..............WWW...W...........W.S.W'),
      row('W................W.....W...........W...W'),
      row('WWWWWWWWWWWWW.WWWW.....WWWWWWWWWWWWW...W'),
      row('W...........Y.W.H......................W'),
      row('W...V.......Y.W.......t...........c....W'),
      row('W...........Y.W........................W'),
      row('WWWWWWWWWWWWW.WWWWWWWWWWWWWW.W...WWWWWWW'),
      row('W...S...........c.............A........W'),
      row('W......................................W'),
      row('W...............WWWWWWWWWWWWW...WWWWWWWW'),
      row('WWWWWWWW.WWWWWWWW.........H.W.......S..W'),
      row('W...r.........W.............W..........W'),
      row('W...t.........W.............R..c...X...W'),
      row('W.............W.............WWWWWWWWWWWW'),
      row('W.................c.........W..........W'),
      row('WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW'),
    ];
    return _buildMap(t);
  }

  // ─────────────────────────────────────────────────────────────────────────
  /// Level 3 — "Infierno" (40×30)
  /// 3 llaves, 3 rehenes, switches combinados, trampas duras.
  // ─────────────────────────────────────────────────────────────────────────
  static GameMap _level3() {
    final t = <List<TileType>>[
      // 0123456789012345678901234567890123456789
      row('WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW'),
      row('W..S....W........c.......W.......P.....W'),
      row('W...V...W...WWWWWWWWWW...W.............W'),
      row('W.......R...W....H...W...WWWW.WWWWWW.WWW'),
      row('W...s...W...W........W...W...........t.W'),
      row('WWWWWWWWWWWWW...S....W...D.............W'),
      row('W...........WWWWWW...W...W........A....W'),
      row('W................W...W...W...c...H.....W'),
      row('W...r............W..GWWWWW.............W'),
      row('W.............V..W...............A.....W'),
      row('W...c....WWWWWWWWW.......WWWWWWWWWWW..WW'),
      row('W........W.......W.......W.....W.......W'),
      row('W...t....W.......W.......W..V..W.......W'),
      row('W........W...M...W...c...W.....W...b...W'),
      row('WWWWW.WWWW.......W.......WW.B.WW.......W'),
      row('W........W.......WWWWWWWWW.....W...s...W'),
      row('W........W...............D.....W.......W'),
      row('W........WWWWWWW.WWWWWWWWW.....WWWWWWWWW'),
      row('W...........W..........W...............W'),
      row('WWWWWWWWWW..W..........W.........H.....W'),
      row('W........W..W...t......W...............W'),
      row('W...S....W..W..........W...F...WWWWWWWWW'),
      row('W........W..W..........WWWW...WW.......W'),
      row('WWWWWW.WWW..WWWWWWWWWWWW......W........W'),
      row('W...........W..........W...c..W........W'),
      row('W...c.......W....XX....W......W........W'),
      row('W...........W....XX....WWWWWWWW..WWWWWWW'),
      row('W...s.......W..........W...........M...W'),
      row('W...........W....g.....W...............W'),
      row('WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW'),
    ];
    return _buildMap(t);
  }

  // ─────────────────────────────────────────────────────────────────────────

  static GameMap _buildMap(List<List<TileType>> t) {
    _fixSize(t, 40, 30);
    final map = GameMap(width: 40, height: 30, tiles: t);
    map.spawnEntities();
    _setExit(map, t);
    return map;
  }

  static void _fixSize(List<List<TileType>> tiles, int w, int h) {
    while (tiles.length < h) {
      tiles.add(List.filled(w, TileType.wall));
    }
    for (int i = 0; i < tiles.length; i++) {
      while (tiles[i].length < w) tiles[i].add(TileType.wall);
      if (tiles[i].length > w) tiles[i] = tiles[i].sublist(0, w);
    }
  }

  static void _setExit(GameMap map, List<List<TileType>> tiles) {
    for (int row = 0; row < tiles.length; row++) {
      for (int col = 0; col < tiles[row].length; col++) {
        if (tiles[row][col] == TileType.exitTile) {
          map.exitX = col * GameConstants.tileSize + GameConstants.tileSize / 2;
          map.exitY = row * GameConstants.tileSize + GameConstants.tileSize / 2;
        }
      }
    }
  }
}
