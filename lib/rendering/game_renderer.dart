import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart' hide Color;
import 'package:flutter/material.dart' show Colors;
import '../utils/constants.dart';
import '../game/game_engine.dart';
import '../game/game_map.dart';
import '../game/player.dart';
import '../game/enemy.dart';
import '../game/enemy_types.dart';
import '../game/projectile.dart';
import '../game/visibility.dart';
import 'sprite_painter.dart';
import 'effects.dart';

/// Main game renderer using CustomPainter
class GameRenderer extends CustomPainter {
  final GameEngine engine;
  final double time;

  GameRenderer({required this.engine, required this.time});

  @override
  void paint(Canvas canvas, Size size) {
    final player = engine.player;
    final map = engine.currentMap;

    // Camera centered on player
    double camX = player.x - size.width / 2;
    double camY = player.y - size.height / 2;
    camX = camX.clamp(0, (map.pixelWidth - size.width).clamp(0, double.infinity));
    camY = camY.clamp(0, (map.pixelHeight - size.height).clamp(0, double.infinity));

    canvas.save();

    // Background
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()..color = DoomColors.floor);

    // Camera transform
    canvas.translate(-camX, -camY);

    final int startCol = (camX / GameConstants.tileSize).floor() - 1;
    final int endCol = ((camX + size.width) / GameConstants.tileSize).floor() + 1;
    final int startRow = (camY / GameConstants.tileSize).floor() - 1;
    final int endRow = ((camY + size.height) / GameConstants.tileSize).floor() + 1;
    final int sc = startCol.clamp(0, map.width - 1);
    final int ec = endCol.clamp(0, map.width - 1);
    final int sr = startRow.clamp(0, map.height - 1);
    final int er = endRow.clamp(0, map.height - 1);

    // 1. Draw floor (only explored tiles visible)
    _drawFloor(canvas, map, sc, ec, sr, er);

    // 2. Exit tile
    final bool allDead = engine.enemiesRemaining == 0;
    final bool exitEnabled = allDead && engine.hostagesRemaining == 0;
    EffectsRenderer.drawExitTile(canvas, map.exitX, map.exitY, time, exitEnabled);

    // 3. Walls, doors, switches
    _drawWalls(canvas, map, sc, ec, sr, er);

    // 4. Pickups
    for (var pickup in map.pickups) {
      if (!pickup.isActive) continue;
      if (!_isVisible(map, pickup.x, pickup.y)) continue;
      SpritePainter.drawPickup(canvas, pickup.x, pickup.y, pickup.type, pickup.bobTimer);
    }

    // 5. Enemies (only if visible)
    for (var enemy in map.enemies) {
      if (!enemy.isActive) continue;
      if (!_isVisible(map, enemy.x, enemy.y)) continue;
      if (enemy is CircleEnemy) {
        SpritePainter.drawCircleEnemy(canvas, enemy.x, enemy.y, enemy.angle, enemy.healthPercent, enemy.state);
      } else if (enemy is TriangleEnemy) {
        SpritePainter.drawTriangleEnemy(canvas, enemy.x, enemy.y, enemy.angle, enemy.healthPercent, enemy.state);
      } else if (enemy is SquareEnemy) {
        SpritePainter.drawSquareEnemy(canvas, enemy.x, enemy.y, enemy.angle, enemy.healthPercent, enemy.state);
      }
    }

    // 6. Projectiles
    for (var proj in engine.projectiles) {
      if (!proj.isActive) continue;
      SpritePainter.drawProjectile(canvas, proj.x, proj.y, proj.isPlayerBullet, proj.weaponType);
    }

    // 7. Particles
    EffectsRenderer.drawParticles(canvas, engine.particles);

    // 8. Player
    SpritePainter.drawPlayer(canvas, player.x, player.y, player.angle, player.isInvulnerable, time);

    // 9. FOV shadow overlay (fog of war)
    _drawFogOfWar(canvas, player, map, camX, camY, size);

    canvas.restore();

    // 10. Screen-space effects
    EffectsRenderer.drawDamageFlash(canvas, size, player.damageFlashTimer);

    // 11. Minimap
    _drawMinimap(canvas, size, map, player);
  }

  // ── Floor ─────────────────────────────────────────────────────────────────
  void _drawFloor(Canvas canvas, GameMap map, int sc, int ec, int sr, int er) {
    final double ts = GameConstants.tileSize;
    final p1 = Paint()..color = DoomColors.floor;
    final p2 = Paint()..color = DoomColors.floorAlt;

    for (int row = sr; row <= er; row++) {
      for (int col = sc; col <= ec; col++) {
        if (!map.isExplored(col, row)) continue; // hidden tiles = full black
        final Paint p = (row + col) % 2 == 0 ? p1 : p2;
        canvas.drawRect(Rect.fromLTWH(col * ts, row * ts, ts, ts), p);
      }
    }
  }

  // ── Walls + Doors + Switches ───────────────────────────────────────────────
  void _drawWalls(Canvas canvas, GameMap map, int sc, int ec, int sr, int er) {
    final double ts = GameConstants.tileSize;

    for (int row = sr; row <= er; row++) {
      for (int col = sc; col <= ec; col++) {
        if (!map.isExplored(col, row)) {
          // Unexplored = full black tile
          canvas.drawRect(Rect.fromLTWH(col * ts, row * ts, ts, ts),
              Paint()..color = const Color(0xFF000000));
          continue;
        }

        final TileType tile = map.getTile(col, row);
        final double tx = col * ts;
        final double ty = row * ts;

        switch (tile) {
          case TileType.wall:
            _drawWallTile(canvas, tx, ty, ts, col, row);
            break;
          case TileType.door:
            _drawDoorTile(canvas, tx, ty, ts, null);
            break;
          case TileType.lockedDoor:
          case TileType.lockedDoorRed:
            _drawDoorTile(canvas, tx, ty, ts, KeyColor.red);
            break;
          case TileType.lockedDoorBlue:
            _drawDoorTile(canvas, tx, ty, ts, KeyColor.blue);
            break;
          case TileType.lockedDoorGreen:
            _drawDoorTile(canvas, tx, ty, ts, KeyColor.green);
            break;
          case TileType.timedDoor:
            _drawTimedDoor(canvas, tx, ty, ts);
            break;
          case TileType.switchOff:
            _drawSwitch(canvas, tx, ty, ts, false);
            break;
          case TileType.switchOn:
            _drawSwitch(canvas, tx, ty, ts, true);
            break;
          default:
            break;
        }
      }
    }
  }

  void _drawWallTile(Canvas canvas, double x, double y, double s, int col, int row) {
    canvas.drawRect(Rect.fromLTWH(x, y, s, s), Paint()..color = DoomColors.wallBrown);
    final d = Paint()..color = DoomColors.wallDark..style = PaintingStyle.stroke..strokeWidth = 1;
    canvas.drawLine(Offset(x, y + s / 2), Offset(x + s, y + s / 2), d);
    final double offset = (row % 2 == 0) ? s / 2 : 0;
    canvas.drawLine(Offset(x + s / 4 + offset, y), Offset(x + s / 4 + offset, y + s / 2), d);
    canvas.drawLine(Offset(x + 3 * s / 4 + offset, y), Offset(x + 3 * s / 4 + offset, y + s / 2), d);
    canvas.drawLine(Offset(x, y + 1), Offset(x + s, y + 1),
        Paint()..color = DoomColors.wallLight.withOpacity(0.3)..strokeWidth = 2);
    canvas.drawLine(Offset(x, y + s - 1), Offset(x + s, y + s - 1),
        Paint()..color = Colors.black.withOpacity(0.3)..strokeWidth = 2);
  }

  void _drawDoorTile(Canvas canvas, double x, double y, double s, KeyColor? keyColor) {
    Color color;
    if (keyColor == null) {
      color = DoomColors.doorColor;
    } else {
      switch (keyColor) {
        case KeyColor.red:   color = DoomColors.doorLockedRed; break;
        case KeyColor.blue:  color = DoomColors.doorLockedBlue; break;
        case KeyColor.green: color = DoomColors.doorLockedGreen; break;
      }
    }
    canvas.drawRect(Rect.fromLTWH(x + 4, y + 2, s - 8, s - 4), Paint()..color = color);
    canvas.drawRect(Rect.fromLTWH(x + 4, y + 2, s - 8, s - 4),
        Paint()..color = DoomColors.wallLight..style = PaintingStyle.stroke..strokeWidth = 2);
    canvas.drawCircle(Offset(x + s * 0.7, y + s / 2), 3,
        Paint()..color = Colors.yellow.withOpacity(0.8));
    if (keyColor != null) {
      // Small lock icon
      canvas.drawRect(Rect.fromLTWH(x + s / 2 - 4, y + s / 2 - 4, 8, 8),
          Paint()..color = color.withOpacity(0.7)..style = PaintingStyle.fill);
      canvas.drawCircle(Offset(x + s / 2, y + s / 2 - 3), 3,
          Paint()..color = Colors.white.withOpacity(0.9)..style = PaintingStyle.stroke..strokeWidth = 1.5);
    }
  }

  void _drawTimedDoor(Canvas canvas, double x, double y, double s) {
    canvas.drawRect(Rect.fromLTWH(x + 4, y + 2, s - 8, s - 4),
        Paint()..color = DoomColors.timedDoorColor.withOpacity(0.8));
    canvas.drawRect(Rect.fromLTWH(x + 4, y + 2, s - 8, s - 4),
        Paint()..color = DoomColors.timedDoorColor..style = PaintingStyle.stroke..strokeWidth = 2);
    _drawTextInTile(canvas, 'T', x + s / 2, y + s / 2, DoomColors.timedDoorColor, 14);
  }

  void _drawSwitch(Canvas canvas, double x, double y, double s, bool on) {
    final Color col = on ? DoomColors.switchOnColor : DoomColors.switchOffColor;
    canvas.drawRect(Rect.fromLTWH(x + s * 0.25, y + s * 0.2, s * 0.5, s * 0.6),
        Paint()..color = col.withOpacity(0.2)..style = PaintingStyle.fill);
    canvas.drawRect(Rect.fromLTWH(x + s * 0.25, y + s * 0.2, s * 0.5, s * 0.6),
        Paint()..color = col..style = PaintingStyle.stroke..strokeWidth = 2.5);

    // Lever
    final lx = x + s / 2;
    final ly = y + s * (on ? 0.35 : 0.65);
    canvas.drawLine(Offset(lx, y + s / 2), Offset(lx, ly),
        Paint()..color = col..strokeWidth = 3..style = PaintingStyle.stroke..strokeCap = StrokeCap.round);
    canvas.drawCircle(Offset(lx, ly), 4, Paint()..color = col);
  }

  // ── FOV Shadow / Fog of War ────────────────────────────────────────────────
  void _drawFogOfWar(Canvas canvas, Player player, GameMap map,
      double camX, double camY, Size size) {
    // Compute FOV polygon
    final List<Offset> fovPoly = VisibilitySystem.computeVisibilityPolygon(
      playerX: player.x,
      playerY: player.y,
      playerAngle: player.angle,
      fovAngle: GameConstants.playerVisionAngle,
      maxRange: GameConstants.playerVisionRange,
      map: map,
    );

    // Outer rect covers everything in camera space
    final Rect worldRect = Rect.fromLTWH(
        camX - 10, camY - 10, size.width + 20, size.height + 20);

    // Build evenOdd path: world rect minus FOV polygon = shadowed area
    final Path shadowPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(worldRect)
      ..addPolygon(fovPoly, true);

    canvas.drawPath(shadowPath,
        Paint()..color = const Color(0xD0000000)); // 82% opacity outside FOV
  }

  // ── Minimap ────────────────────────────────────────────────────────────────
  void _drawMinimap(Canvas canvas, Size size, GameMap map, Player player) {
    const double mmScale = 3.0;
    final double mmWidth = map.width * mmScale;
    final double mmHeight = map.height * mmScale;
    final double mmX = size.width - mmWidth - 10;
    const double mmY = 10.0;

    // Background
    canvas.drawRect(Rect.fromLTWH(mmX - 2, mmY - 2, mmWidth + 4, mmHeight + 4),
        Paint()..color = Colors.black.withOpacity(0.7));
    canvas.drawRect(Rect.fromLTWH(mmX - 2, mmY - 2, mmWidth + 4, mmHeight + 4),
        Paint()..color = DoomColors.hudBorder..style = PaintingStyle.stroke..strokeWidth = 1);

    // Only draw explored tiles
    final wallPaint = Paint()..color = DoomColors.wallBrown.withOpacity(0.85);
    final doorPaint = Paint()..color = DoomColors.doorColor.withOpacity(0.85);
    final floorPaint = Paint()..color = const Color(0xFF2A2A3A);

    for (int row = 0; row < map.height; row++) {
      for (int col = 0; col < map.width; col++) {
        if (!map.isExplored(col, row)) continue; // fog of war
        final Rect r = Rect.fromLTWH(
            mmX + col * mmScale, mmY + row * mmScale, mmScale, mmScale);
        final TileType tile = map.getTile(col, row);
        if (tile == TileType.wall) {
          canvas.drawRect(r, wallPaint);
        } else if (map.isDoor(col, row) || map.isLockedDoor(col, row)) {
          canvas.drawRect(r, doorPaint);
        } else {
          canvas.drawRect(r, floorPaint);
        }
      }
    }

    // Exit
    final double exitCol = map.exitX / GameConstants.tileSize;
    final double exitRow = map.exitY / GameConstants.tileSize;
    canvas.drawCircle(
        Offset(mmX + exitCol * mmScale, mmY + exitRow * mmScale), 2,
        Paint()..color = DoomColors.exitColor);

    // Enemies (visible on minimap only if currently visible to player)
    for (var enemy in map.enemies) {
      if (!enemy.isActive) continue;
      if (!_isVisible(map, enemy.x, enemy.y)) continue;
      canvas.drawCircle(
          Offset(mmX + (enemy.x / GameConstants.tileSize) * mmScale,
              mmY + (enemy.y / GameConstants.tileSize) * mmScale),
          1.5,
          Paint()..color = DoomColors.healthRed);
    }

    // Player dot
    canvas.drawCircle(
        Offset(mmX + (player.x / GameConstants.tileSize) * mmScale,
            mmY + (player.y / GameConstants.tileSize) * mmScale),
        2.5,
        Paint()..color = DoomColors.playerBody);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  bool _isVisible(GameMap map, double wx, double wy) {
    final int col = (wx / GameConstants.tileSize).floor();
    final int row = (wy / GameConstants.tileSize).floor();
    return map.isCurrentlyVisible(col, row);
  }

  void _drawTextInTile(Canvas canvas, String text, double cx, double cy,
      Color color, double fontSize) {
    final tp = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.bold)),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
