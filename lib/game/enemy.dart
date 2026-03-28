import 'dart:math';
import '../utils/constants.dart';
import 'game_map.dart';

/// Base class for all enemies
class Enemy {
  double x;
  double y;
  double angle;
  int health;
  int maxHealth;
  double speed;
  int contactDamage;
  int projectileDamage;
  double attackCooldown;
  double attackRange;
  double _attackTimer;
  double radius;
  EnemyState state;
  double stateTimer;
  double deathTimer;
  bool canShoot;
  int scoreValue;
  String typeName;
  bool hasLineOfSight;
  double detectionRange;
  double visionAngle;

  // Investigation: last known player position
  double _lastKnownX = 0;
  double _lastKnownY = 0;
  double _investigateTimer = 0;

  // Patrol
  double _patrolAngle = 0;
  double _patrolTimer = 0;

  static final _rng = Random();

  Enemy({
    required this.x,
    required this.y,
    required this.health,
    required this.speed,
    required this.contactDamage,
    this.projectileDamage = 0,
    this.attackCooldown = 1.0,
    this.attackRange = GameConstants.enemyAttackRange,
    this.radius = 12.0,
    this.canShoot = false,
    this.scoreValue = 100,
    this.typeName = 'Enemy',
    this.angle = 0,
    this.detectionRange = GameConstants.enemyDetectionRange,
    this.visionAngle = GameConstants.enemyVisionAngle,
  })  : maxHealth = health,
        _attackTimer = 0,
        state = EnemyState.patrolling,
        stateTimer = 0,
        deathTimer = 0,
        hasLineOfSight = false {
    _patrolAngle = _rng.nextDouble() * 2 * pi;
    _patrolTimer = 1.0 + _rng.nextDouble() * 2.0;
  }

  bool get isDead => state == EnemyState.dead;
  bool get isDying => state == EnemyState.dying;
  bool get isActive => state != EnemyState.dead;
  bool get canAttack => _attackTimer <= 0;
  double get healthPercent => health / maxHealth;

  void update(double dt, double playerX, double playerY, GameMap map) {
    if (isDead) return;

    _attackTimer -= dt;
    if (_attackTimer < 0) _attackTimer = 0;

    if (isDying) {
      deathTimer -= dt;
      if (deathTimer <= 0) state = EnemyState.dead;
      return;
    }

    if (state == EnemyState.hurt) {
      stateTimer -= dt;
      if (stateTimer <= 0) {
        // After being hurt, investigate last known pos if we lost sight
        state = hasLineOfSight ? EnemyState.chasing : EnemyState.investigating;
      }
      return;
    }

    // Distance and angle to player
    final double dx = playerX - x;
    final double dy = playerY - y;
    final double distance = sqrt(dx * dx + dy * dy);
    final double angleToPlayer = atan2(dy, dx);
    double angleDiff = (angleToPlayer - angle).remainder(2 * pi);
    if (angleDiff > pi) angleDiff -= 2 * pi;
    if (angleDiff < -pi) angleDiff += 2 * pi;

    // Line-of-sight check within detection cone
    if (distance <= detectionRange && distance > 0) {
      if (angleDiff.abs() <= visionAngle / 2 || distance < 55) {
        hasLineOfSight = _checkLineOfSight(x, y, playerX, playerY, map);
      } else {
        hasLineOfSight = false;
      }
    } else {
      hasLineOfSight = false;
    }

    if (hasLineOfSight) {
      _lastKnownX = playerX;
      _lastKnownY = playerY;
      _investigateTimer = GameConstants.enemyInvestigateTime;
      angle = atan2(dy, dx);

      final double stopDistance = canShoot
          ? (attackRange + radius) * 1.5
          : (radius + GameConstants.playerRadius - 2.0);

      if (distance <= stopDistance) {
        state = EnemyState.attacking;
      } else {
        state = EnemyState.chasing;
        x += cos(angle) * speed * dt;
        y += sin(angle) * speed * dt;
      }
    } else if (state == EnemyState.chasing || state == EnemyState.attacking) {
      // Lost sight — switch to investigating
      _investigateTimer = GameConstants.enemyInvestigateTime;
      state = EnemyState.investigating;
    } else if (state == EnemyState.investigating) {
      _investigateTimer -= dt;
      if (_investigateTimer <= 0) {
        state = EnemyState.patrolling;
        _patrolTimer = 0; // pick new patrol angle immediately
      } else {
        // Move toward last known position
        final double idx = _lastKnownX - x;
        final double idy = _lastKnownY - y;
        final double idist = sqrt(idx * idx + idy * idy);
        if (idist > 20) {
          angle = atan2(idy, idx);
          final double nx = x + cos(angle) * speed * 0.6 * dt;
          final double ny = y + sin(angle) * speed * 0.6 * dt;
          final int col = (nx / GameConstants.tileSize).floor();
          final int row = (ny / GameConstants.tileSize).floor();
          if (!map.isSolid(col, row)) {
            x = nx;
            y = ny;
          } else {
            _investigateTimer = 0; // give up if wall is in the way
          }
        } else {
          _investigateTimer = 0;
        }
      }
    } else {
      // Patrolling
      _patrol(dt, map);
    }
  }

  void _patrol(double dt, GameMap map) {
    state = EnemyState.patrolling;
    _patrolTimer -= dt;
    if (_patrolTimer <= 0) {
      _patrolTimer = 2.0 + _rng.nextDouble() * 3.0;
      // Pick an angle that doesn't immediately face a wall
      for (int i = 0; i < 8; i++) {
        final double testAngle = _rng.nextDouble() * 2 * pi;
        final double tx = x + cos(testAngle) * 60;
        final double ty = y + sin(testAngle) * 60;
        if (_checkLineOfSight(x, y, tx, ty, map)) {
          _patrolAngle = testAngle;
          break;
        }
      }
    }

    angle = _patrolAngle;
    final double nx = x + cos(_patrolAngle) * speed * 0.35 * dt;
    final double ny = y + sin(_patrolAngle) * speed * 0.35 * dt;
    final int col = (nx / GameConstants.tileSize).floor();
    final int row = (ny / GameConstants.tileSize).floor();

    if (!map.isSolid(col, row)) {
      x = nx;
      y = ny;
    } else {
      _patrolAngle = (_patrolAngle + pi + (_rng.nextDouble() - 0.5)).remainder(2 * pi);
      _patrolTimer = 0.5;
    }
  }

  bool _checkLineOfSight(double x1, double y1, double x2, double y2, GameMap map) {
    final double dx = x2 - x1;
    final double dy = y2 - y1;
    final double dist = sqrt(dx * dx + dy * dy);
    final int steps = (dist / 10).ceil();
    if (steps == 0) return true;

    for (int i = 0; i <= steps; i++) {
      final double t = i / steps;
      final int col = ((x1 + dx * t) / GameConstants.tileSize).floor();
      final int row = ((y1 + dy * t) / GameConstants.tileSize).floor();
      if (col < 0 || col >= map.width || row < 0 || row >= map.height) return false;
      if (map.isSolid(col, row)) return false;
    }
    return true;
  }

  void takeDamage(int amount, {double? playerX, double? playerY}) {
    if (isDead || isDying) return;
    health -= amount;
    if (health <= 0) {
      health = 0;
      state = EnemyState.dying;
      deathTimer = 0.5;
    } else {
      state = EnemyState.hurt;
      stateTimer = 0.2;
      // Auto-investigate/chase when shot
      if (playerX != null && playerY != null) {
        _lastKnownX = playerX;
        _lastKnownY = playerY;
        _investigateTimer = GameConstants.enemyInvestigateTime;
        state = EnemyState.investigating;
      }
    }
  }

  void resetAttackTimer() => _attackTimer = attackCooldown;

  bool shouldShoot(double playerX, double playerY) {
    if (!canShoot || !canAttack || isDead || isDying) return false;
    if (!hasLineOfSight) return false;
    final double dx = playerX - x;
    final double dy = playerY - y;
    final double dist = sqrt(dx * dx + dy * dy);
    return dist <= detectionRange * 0.9;
  }
}
