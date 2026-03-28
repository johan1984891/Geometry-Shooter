import 'dart:math';
import 'dart:ui';
import '../utils/constants.dart';
import 'game_map.dart';

/// Computes the player's visibility polygon (FOV) using ray-casting.
/// Also tracks which tiles have been explored (fog of war).
class VisibilitySystem {
  /// Cast rays in the player FOV cone and return world-space polygon points.
  /// The polygon starts and ends at the player position.
  static List<Offset> computeVisibilityPolygon({
    required double playerX,
    required double playerY,
    required double playerAngle,
    required double fovAngle,
    required double maxRange,
    required GameMap map,
  }) {
    final List<Offset> polygon = [Offset(playerX, playerY)];
    final int numRays = GameConstants.fovRayCount;
    final double halfFov = fovAngle / 2;

    for (int i = 0; i <= numRays; i++) {
      final double rayAngle =
          (playerAngle - halfFov) + (fovAngle * i / numRays);
      polygon.add(_castRay(playerX, playerY, rayAngle, maxRange, map));
    }
    return polygon;
  }

  /// Cast a single ray; returns the world-space hit point.
  static Offset _castRay(
      double ox, double oy, double angle, double maxRange, GameMap map) {
    final double dx = cos(angle);
    final double dy = sin(angle);
    const double step = GameConstants.tileSize * 0.35;
    double dist = 0;

    while (dist < maxRange) {
      dist += step;
      if (dist > maxRange) dist = maxRange;

      final double px = ox + dx * dist;
      final double py = oy + dy * dist;
      final int col = (px / GameConstants.tileSize).floor();
      final int row = (py / GameConstants.tileSize).floor();

      if (col < 0 ||
          col >= map.width ||
          row < 0 ||
          row >= map.height ||
          map.isSolid(col, row)) {
        // Step back slightly for cleaner polygon edge
        final double backDist = (dist - step * 0.5).clamp(0, maxRange);
        return Offset(ox + dx * backDist, oy + dy * backDist);
      }
    }
    return Offset(ox + dx * maxRange, oy + dy * maxRange);
  }

  /// Returns the set of tile indices (row*width+col) currently visible.
  /// Also updates map.exploredTiles with newly discovered tiles.
  static Set<int> updateVisibleTiles({
    required double playerX,
    required double playerY,
    required double playerAngle,
    required double fovAngle,
    required double maxRange,
    required GameMap map,
  }) {
    final Set<int> visible = {};
    final int numRays = GameConstants.fovRayCount * 2;
    final double halfFov = fovAngle / 2;

    // Always mark player's own tile
    final int pCol = (playerX / GameConstants.tileSize).floor();
    final int pRow = (playerY / GameConstants.tileSize).floor();
    visible.add(pRow * map.width + pCol);

    for (int i = 0; i <= numRays; i++) {
      final double rayAngle =
          (playerAngle - halfFov) + (fovAngle * i / numRays);
      final double dx = cos(rayAngle);
      final double dy = sin(rayAngle);
      const double step = GameConstants.tileSize * 0.35;
      double dist = 0;

      while (dist < maxRange) {
        dist += step;
        if (dist > maxRange) dist = maxRange;
        final double px = playerX + dx * dist;
        final double py = playerY + dy * dist;
        final int col = (px / GameConstants.tileSize).floor();
        final int row = (py / GameConstants.tileSize).floor();
        if (col < 0 || col >= map.width || row < 0 || row >= map.height) break;
        visible.add(row * map.width + col);
        if (map.isSolid(col, row)) break;
      }
    }

    // Persist to explored set (fog of war)
    map.exploredTiles.addAll(visible);
    return visible;
  }
}
