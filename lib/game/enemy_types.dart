import 'enemy.dart';
import '../utils/constants.dart';

/// Fast, low-health melee enemy (Tracker)
class CircleEnemy extends Enemy {
  CircleEnemy({required double x, required double y})
      : super(
          x: x,
          y: y,
          health: 40,
          speed: 110.0,
          contactDamage: 10,
          projectileDamage: 0,
          attackCooldown: 1.0,
          radius: 12.0,
          canShoot: false,
          scoreValue: 100,
          typeName: 'Circle',
        );
}

/// Medium, ranged shooter enemy
class TriangleEnemy extends Enemy {
  TriangleEnemy({required double x, required double y})
      : super(
          x: x,
          y: y,
          health: 70,
          speed: 60.0,
          contactDamage: 5,
          projectileDamage: 15,
          attackCooldown: 1.8,
          attackRange: GameConstants.sniperAttackRange,
          radius: 14.0,
          canShoot: true,
          scoreValue: 200,
          typeName: 'Triangle',
          detectionRange: GameConstants.triangleDetectionRange,
          visionAngle: GameConstants.triangleVisionAngle,
        );
}

/// Slow, high-health tank enemy
class SquareEnemy extends Enemy {
  SquareEnemy({required double x, required double y})
      : super(
          x: x,
          y: y,
          health: 150,
          speed: 40.0,
          contactDamage: 25,
          projectileDamage: 0,
          attackCooldown: 1.5,
          radius: 16.0,
          canShoot: false,
          scoreValue: 300,
          typeName: 'Square',
        );
}
