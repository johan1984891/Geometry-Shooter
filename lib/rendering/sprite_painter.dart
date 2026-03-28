import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../game/enemy.dart';

/// Procedural sprite drawing for all game entities
class SpritePainter {
  // ─── Player (police/rescue officer) ──────────────────────────────────────
  static void drawPlayer(
      Canvas canvas, double x, double y, double angle, bool invulnerable, double time) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle);

    if (invulnerable && (time * 10).floor() % 2 == 0) {
      canvas.restore();
      return;
    }

    // Body (vest)
    final bodyPaint = Paint()..color = const Color(0xFF2E7D32)..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, 10, bodyPaint);

    // Armor vest highlight
    final vestPaint = Paint()..color = const Color(0xFF1B5E20)..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(-6, -5, 12, 10), vestPaint);

    // Badge (yellow star)
    final badgePaint = Paint()..color = const Color(0xFFFFD600)..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(-1, -1), 3, badgePaint);

    // Helmet
    final helmetPaint = Paint()..color = const Color(0xFF37474F)..style = PaintingStyle.fill;
    canvas.drawOval(Rect.fromLTWH(-7, -12, 14, 9), helmetPaint);

    // Gun barrel
    final gunPaint = Paint()..color = DoomColors.playerGun..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(8, -2, 11, 4), gunPaint);
    canvas.drawRect(Rect.fromLTWH(17, -2.5, 3, 5), Paint()..color = const Color(0xFF424242));

    canvas.restore();
  }

  // ─── Circle Enemy — Fast Thug (hoodie criminal) ───────────────────────────
  static void drawCircleEnemy(Canvas canvas, double x, double y, double angle,
      double healthPercent, EnemyState state) {
    canvas.save();
    canvas.translate(x, y);

    if (state == EnemyState.dying) {
      canvas.drawCircle(Offset.zero, 8,
          Paint()..color = DoomColors.circleBody.withOpacity(0.4));
      canvas.restore();
      return;
    }
    if (state == EnemyState.hurt) {
      canvas.drawCircle(Offset.zero, 13, Paint()..color = Colors.white);
      canvas.restore();
      return;
    }

    // Glow
    canvas.drawCircle(Offset.zero, 15,
        Paint()
          ..color = DoomColors.circleBody.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));

    // Body (dark hoodie)
    canvas.drawCircle(Offset.zero, 12,
        Paint()..color = const Color(0xFF880E4F)..style = PaintingStyle.fill);
    canvas.drawCircle(Offset.zero, 12,
        Paint()
          ..color = DoomColors.circleBody
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);

    // Hoodie hood (dark arc on top)
    canvas.drawArc(Rect.fromLTWH(-10, -13, 20, 14), pi, pi, true,
        Paint()..color = const Color(0xFF4A0020)..style = PaintingStyle.fill);

    // Eyes (white, menacing)
    canvas.save();
    canvas.rotate(angle);
    canvas.drawCircle(const Offset(6, -3), 3,
        Paint()..color = Colors.white..style = PaintingStyle.fill);
    canvas.drawCircle(const Offset(6, 3), 3,
        Paint()..color = Colors.white..style = PaintingStyle.fill);
    canvas.drawCircle(const Offset(7, -3), 1.5,
        Paint()..color = Colors.red..style = PaintingStyle.fill);
    canvas.drawCircle(const Offset(7, 3), 1.5,
        Paint()..color = Colors.red..style = PaintingStyle.fill);
    // Knife/weapon hint
    canvas.drawRect(Rect.fromLTWH(10, -1.5, 8, 3),
        Paint()..color = const Color(0xFF90A4AE));
    canvas.restore();

    if (healthPercent < 1.0) _drawHealthBar(canvas, healthPercent, 12);
    canvas.restore();
  }

  // ─── Triangle Enemy — Sniper Criminal ────────────────────────────────────
  static void drawTriangleEnemy(Canvas canvas, double x, double y, double angle,
      double healthPercent, EnemyState state) {
    canvas.save();
    canvas.translate(x, y);

    if (state == EnemyState.dying) {
      canvas.drawCircle(Offset.zero, 10,
          Paint()..color = DoomColors.triangleBody.withOpacity(0.4));
      canvas.restore();
      return;
    }
    if (state == EnemyState.hurt) {
      canvas.drawCircle(Offset.zero, 16, Paint()..color = Colors.white);
      canvas.restore();
      return;
    }

    canvas.save();
    canvas.rotate(angle);

    // Glow
    final glowPath = Path()..moveTo(16, 0)..lineTo(-8, -13)..lineTo(-8, 13)..close();
    canvas.drawPath(glowPath,
        Paint()
          ..color = DoomColors.triangleBody.withOpacity(0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));

    // Body (dark teal/gray criminal uniform)
    final bodyPath = Path()..moveTo(16, 0)..lineTo(-8, -13)..lineTo(-8, 13)..close();
    canvas.drawPath(bodyPath,
        Paint()..color = const Color(0xFF00363A)..style = PaintingStyle.fill);
    canvas.drawPath(bodyPath,
        Paint()
          ..color = DoomColors.triangleBody
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5);

    // Sniper scope / eye
    canvas.drawCircle(const Offset(6, 0), 4,
        Paint()..color = const Color(0xFFFF1744)..style = PaintingStyle.fill);
    canvas.drawCircle(const Offset(6, 0), 2,
        Paint()..color = Colors.white..style = PaintingStyle.fill);

    // Long rifle barrel
    canvas.drawRect(Rect.fromLTWH(14, -1.5, 14, 3),
        Paint()..color = const Color(0xFF263238));
    canvas.drawRect(Rect.fromLTWH(27, -2.5, 4, 5),
        Paint()..color = const Color(0xFF78909C));

    canvas.restore();
    if (healthPercent < 1.0) _drawHealthBar(canvas, healthPercent, 16);
    canvas.restore();
  }

  // ─── Square Enemy — Armored Enforcer ─────────────────────────────────────
  static void drawSquareEnemy(Canvas canvas, double x, double y, double angle,
      double healthPercent, EnemyState state) {
    canvas.save();
    canvas.translate(x, y);

    if (state == EnemyState.dying) {
      canvas.drawRect(Rect.fromLTWH(-10, -10, 20, 20),
          Paint()..color = DoomColors.squareBody.withOpacity(0.4));
      canvas.restore();
      return;
    }
    if (state == EnemyState.hurt) {
      canvas.drawRect(Rect.fromLTWH(-16, -16, 32, 32),
          Paint()..color = Colors.white);
      canvas.restore();
      return;
    }

    canvas.save();
    canvas.rotate(angle);

    // Outer glow
    canvas.drawRect(Rect.fromLTWH(-16, -16, 32, 32),
        Paint()
          ..color = DoomColors.squareBody.withOpacity(0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));

    // Armor plating (dark orange/brown)
    canvas.drawRect(Rect.fromLTWH(-14, -14, 28, 28),
        Paint()..color = const Color(0xFF4E2600)..style = PaintingStyle.fill);
    canvas.drawRect(Rect.fromLTWH(-14, -14, 28, 28),
        Paint()
          ..color = DoomColors.squareBody
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);

    // Chest plate
    canvas.drawRect(Rect.fromLTWH(-9, -9, 18, 18),
        Paint()..color = const Color(0xFF7E3800)..style = PaintingStyle.fill);

    // Visor / face slit
    canvas.drawRect(Rect.fromLTWH(2, -4, 11, 8),
        Paint()..color = const Color(0xFFFF6D00)..style = PaintingStyle.fill);
    canvas.drawRect(Rect.fromLTWH(2, -1.5, 11, 3),
        Paint()..color = const Color(0xFFFF3D00).withOpacity(0.8));

    // Shoulder pads
    canvas.drawRect(Rect.fromLTWH(-14, -16, 6, 10),
        Paint()..color = DoomColors.squareBody..style = PaintingStyle.fill);
    canvas.drawRect(Rect.fromLTWH(8, -16, 6, 10),
        Paint()..color = DoomColors.squareBody..style = PaintingStyle.fill);

    canvas.restore();
    if (healthPercent < 1.0) _drawHealthBar(canvas, healthPercent, 18);
    canvas.restore();
  }

  // ─── Health bar ───────────────────────────────────────────────────────────
  static void _drawHealthBar(Canvas canvas, double percent, double entityRadius) {
    final double bw = entityRadius * 2;
    const double bh = 3;
    final double by = -(entityRadius + 8);

    canvas.drawRect(Rect.fromLTWH(-bw / 2, by, bw, bh),
        Paint()..color = Colors.black.withOpacity(0.7));

    final Color hc = percent > 0.6
        ? DoomColors.healthGreen
        : percent > 0.3
            ? DoomColors.healthYellow
            : DoomColors.healthRed;

    canvas.drawRect(Rect.fromLTWH(-bw / 2, by, bw * percent, bh),
        Paint()..color = hc);
  }

  // ─── Projectile ───────────────────────────────────────────────────────────
  static void drawProjectile(
      Canvas canvas, double x, double y, bool isPlayerBullet, WeaponType weaponType) {
    Color color;
    double size;

    if (!isPlayerBullet) {
      color = DoomColors.bulletEnemy;
      size = 5;
    } else {
      switch (weaponType) {
        case WeaponType.pistol:
          color = DoomColors.bulletPlayer;
          size = 4;
          break;
        case WeaponType.shotgun:
          color = DoomColors.bulletPlayer;
          size = 3;
          break;
        case WeaponType.plasmaRifle:
          color = DoomColors.plasma;
          size = 6;
          break;
      }
    }

    canvas.drawCircle(Offset(x, y), size + 3,
        Paint()
          ..color = color.withOpacity(0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    canvas.drawCircle(Offset(x, y), size, Paint()..color = color);
    canvas.drawCircle(Offset(x, y), size * 0.4, Paint()..color = Colors.white);
  }

  // ─── Pickup ───────────────────────────────────────────────────────────────
  static void drawPickup(
      Canvas canvas, double x, double y, PickupType type, double bobOffset) {
    final double drawY = y + sin(bobOffset) * 3;

    switch (type) {
      case PickupType.hostage:
        _drawHostagePerson(canvas, x, drawY);
        return;
      case PickupType.keyRed:
      case PickupType.key:
        _drawKey(canvas, x, drawY, DoomColors.keyRed);
        return;
      case PickupType.keyBlue:
        _drawKey(canvas, x, drawY, DoomColors.keyBlue);
        return;
      case PickupType.keyGreen:
        _drawKey(canvas, x, drawY, DoomColors.keyGreen);
        return;
      default:
        break;
    }

    Color color;
    String letter;
    switch (type) {
      case PickupType.health:
        color = DoomColors.healthPickup; letter = '+'; break;
      case PickupType.ammo:
        color = DoomColors.ammoPickup; letter = 'A'; break;
      case PickupType.shotgunPickup:
        color = DoomColors.weaponPickup; letter = 'S'; break;
      case PickupType.plasmaRiflePickup:
        color = DoomColors.weaponPickup; letter = 'P'; break;
      default:
        color = Colors.white; letter = '?';
    }

    canvas.drawCircle(Offset(x, drawY), 14,
        Paint()
          ..color = color.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawCircle(Offset(x, drawY), 10,
        Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2);
    canvas.drawCircle(Offset(x, drawY), 10,
        Paint()..color = color.withOpacity(0.25)..style = PaintingStyle.fill);
    _drawText(canvas, letter, x, drawY, color, 12);
  }

  /// Hostage drawn as a stick-figure person with arms raised
  static void _drawHostagePerson(Canvas canvas, double x, double y) {
    const Color skin = Color(0xFFFFCC80);
    const Color shirt = Color(0xFF42A5F5);

    // Glow
    canvas.drawCircle(Offset(x, y), 16,
        Paint()
          ..color = DoomColors.hostageColor.withOpacity(0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));

    // Head
    canvas.drawCircle(Offset(x, y - 10), 5,
        Paint()..color = skin..style = PaintingStyle.fill);
    // Hair
    canvas.drawArc(Rect.fromLTWH(x - 5, y - 16, 10, 8), pi, pi, false,
        Paint()..color = const Color(0xFF5D4037)..style = PaintingStyle.fill);

    // Body (shirt)
    canvas.drawRect(Rect.fromLTWH(x - 4, y - 5, 8, 10),
        Paint()..color = shirt..style = PaintingStyle.fill);

    // Arms raised (in distress)
    final armPaint = Paint()..color = skin..strokeWidth = 2.5..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x - 4, y - 2), Offset(x - 10, y - 9), armPaint);
    canvas.drawLine(Offset(x + 4, y - 2), Offset(x + 10, y - 9), armPaint);

    // Legs
    final legPaint = Paint()..color = const Color(0xFF1565C0)..strokeWidth = 3..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x - 2, y + 5), Offset(x - 4, y + 13), legPaint);
    canvas.drawLine(Offset(x + 2, y + 5), Offset(x + 4, y + 13), legPaint);

    // Exclamation mark (!)
    _drawText(canvas, '!', x + 11, y - 12, DoomColors.hostageColor, 14);
  }

  /// Colored key drawing
  static void _drawKey(Canvas canvas, double x, double y, Color color) {
    canvas.drawCircle(Offset(x, y), 14,
        Paint()
          ..color = color.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    // Key head (circle)
    canvas.drawCircle(Offset(x - 3, y), 6,
        Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2.5);
    // Key shaft
    canvas.drawRect(Rect.fromLTWH(x, y - 1.5, 9, 3),
        Paint()..color = color..style = PaintingStyle.fill);
    // Teeth
    canvas.drawRect(Rect.fromLTWH(x + 5, y + 1.5, 2.5, 4),
        Paint()..color = color..style = PaintingStyle.fill);
    canvas.drawRect(Rect.fromLTWH(x + 8, y + 1.5, 2.5, 3),
        Paint()..color = color..style = PaintingStyle.fill);
  }

  static void _drawText(Canvas canvas, String text, double x, double y, Color color, double fontSize) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.bold)),
      textDirection: ui.TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
  }
}
