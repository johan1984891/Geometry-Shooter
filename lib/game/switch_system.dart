import '../utils/constants.dart';
import 'game_map.dart';

/// A group of switches that collectively control one or more doors.
class SwitchGroup {
  /// Tile positions encoded as (row * mapWidth + col).
  final List<int> switchPositions;

  /// Door tile positions to open/close.
  final List<int> doorPositions;

  /// If true, doors close automatically after [timedDoorDuration] seconds.
  final bool isTimed;
  
  /// If true, the switches must be activated in the EXACT order defined in [switchPositions].
  final bool requireOrder;
  
  /// If provided, this is a trap lever. When activated, it runs this logic (e.g. spawns enemies).
  final void Function()? onTrapActivated;

  bool doorsOpen = false;
  double timerRemaining = 0;
  int currentSequenceIndex = 0;

  SwitchGroup({
    required this.switchPositions,
    required this.doorPositions,
    this.isTimed = false,
    this.requireOrder = false,
    this.onTrapActivated,
  });
}

/// Manages all switch/puzzle logic for a level.
class SwitchSystem {
  final GameMap map;
  final List<SwitchGroup> groups;

  SwitchSystem(this.map) : groups = [];

  void addGroup(SwitchGroup group) => groups.add(group);

  /// Call when the player steps onto a switchOff tile.
  /// Returns true if it triggered a trap.
  bool activateSwitch(int col, int row) {
    bool trapTriggered = false;
    final pos = row * map.width + col;

    if (map.getTile(col, row) == TileType.switchOff) {
      map.setTile(col, row, TileType.switchOn);
      
      // Evaluate all groups
      for (final group in groups) {
        if (group.doorsOpen) continue;

        if (group.onTrapActivated != null && group.switchPositions.contains(pos)) {
          // It's a trap
          group.onTrapActivated!();
          trapTriggered = true;
          continue;
        }

        if (group.requireOrder && group.switchPositions.contains(pos)) {
          // Ordered lever logic
          if (pos == group.switchPositions[group.currentSequenceIndex]) {
            group.currentSequenceIndex++;
            if (group.currentSequenceIndex >= group.switchPositions.length) {
              _openSequenceDoors(group);
            }
          } else {
            // Failed sequence, reset all switches in this group
            for (final p in group.switchPositions) {
              map.setTile(p % map.width, p ~/ map.width, TileType.switchOff);
            }
            group.currentSequenceIndex = 0;
            // Podríamos emitir un sonido de error aquí, pero lo delegaremos a que las luces se apagan
          }
        } else if (!group.requireOrder) {
          // Standard check all
          final allOn = group.switchPositions.every((p) {
            final c = p % map.width;
            final r = p ~/ map.width;
            return map.getTile(c, r) == TileType.switchOn;
          });

          if (allOn) {
            _openSequenceDoors(group);
          }
        }
      }
    }
    return trapTriggered;
  }

  void _openSequenceDoors(SwitchGroup group) {
    group.doorsOpen = true;
    for (final p in group.doorPositions) {
      map.setTile(p % map.width, p ~/ map.width, TileType.empty);
    }
    if (group.isTimed) {
      group.timerRemaining = GameConstants.timedDoorDuration;
    }
  }

  void _closeDoors(SwitchGroup group) {
    for (final pos in group.doorPositions) {
      // Revert to switchDoor or timedDoor based on map config? 
      // Si era timed, reverimos a timedDoor. Si no, a switchDoor?
      map.setTile(pos % map.width, pos ~/ map.width, TileType.timedDoor);
    }
    for (final pos in group.switchPositions) {
      map.setTile(pos % map.width, pos ~/ map.width, TileType.switchOff);
    }
    group.doorsOpen = false;
    group.currentSequenceIndex = 0;
  }

  void update(double dt) {
    for (final group in groups) {
      if (group.isTimed && group.doorsOpen) {
        group.timerRemaining -= dt;
        if (group.timerRemaining <= 0) {
          _closeDoors(group);
        }
      }
    }
  }

  /// Helper: encode a tile position
  static int pos(int col, int row, int mapWidth) => row * mapWidth + col;
}
