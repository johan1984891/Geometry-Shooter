import 'dart:math';
import '../utils/constants.dart';

/// Represents the player character in the game
class Player {
  double x;
  double y;
  double angle; // Direction the player is facing in radians
  int health;
  int maxHealth;
  int score;
  int hostagesRescued;
  bool isInvulnerable;
  double invulnerabilityTimer;
  double damageFlashTimer;

  // Movement input from joystick
  double moveX = 0;
  double moveY = 0;
  double aimAngle = 0;
  bool isShooting = false;

  // Current weapon
  WeaponType currentWeapon;
  Map<WeaponType, int> ammo;
  Map<WeaponType, bool> weaponsOwned;

  // Color-keyed key system
  Map<KeyColor, int> colorKeys;

  Player({
    required this.x,
    required this.y,
    this.angle = 0,
    this.health = GameConstants.playerMaxHealth,
    this.maxHealth = GameConstants.playerMaxHealth,
    this.score = 0,
    this.hostagesRescued = 0,
    this.isInvulnerable = false,
    this.invulnerabilityTimer = 0,
    this.damageFlashTimer = 0,
    this.currentWeapon = WeaponType.pistol,
  })  : ammo = {
          WeaponType.pistol: 50,
          WeaponType.shotgun: 0,
          WeaponType.plasmaRifle: 0,
        },
        weaponsOwned = {
          WeaponType.pistol: true,
          WeaponType.shotgun: false,
          WeaponType.plasmaRifle: false,
        },
        colorKeys = {
          KeyColor.red: 0,
          KeyColor.blue: 0,
          KeyColor.green: 0,
        };

  double get radius => GameConstants.playerRadius;
  bool get isDead => health <= 0;
  bool get isShowingDamageFlash => damageFlashTimer > 0;

  // Legacy: total keys (red count for backward compat)
  int get keys => colorKeys[KeyColor.red] ?? 0;

  void update(double dt) {
    if (moveX != 0 || moveY != 0) {
      final double speed = GameConstants.playerSpeed;
      x += moveX * speed * dt;
      y += moveY * speed * dt;
      angle = atan2(moveY, moveX);
    }

    if (isInvulnerable) {
      invulnerabilityTimer -= dt;
      if (invulnerabilityTimer <= 0) {
        isInvulnerable = false;
        invulnerabilityTimer = 0;
      }
    }

    if (damageFlashTimer > 0) {
      damageFlashTimer -= dt;
      if (damageFlashTimer < 0) damageFlashTimer = 0;
    }
  }

  void takeDamage(int amount) {
    if (isInvulnerable || isDead) return;
    health -= amount;
    if (health < 0) health = 0;
    isInvulnerable = true;
    invulnerabilityTimer = GameConstants.playerInvulnerabilityTime;
    damageFlashTimer = 0.3;
  }

  void heal(int amount) {
    health += amount;
    if (health > maxHealth) health = maxHealth;
  }

  void addAmmoForWeapon(WeaponType weapon, int amount) {
    ammo[weapon] = (ammo[weapon] ?? 0) + amount;
  }

  void pickupWeapon(WeaponType weapon) {
    weaponsOwned[weapon] = true;
    switch (weapon) {
      case WeaponType.shotgun:
        addAmmoForWeapon(WeaponType.shotgun, 8);
        break;
      case WeaponType.plasmaRifle:
        addAmmoForWeapon(WeaponType.plasmaRifle, 30);
        break;
      default:
        break;
    }
    currentWeapon = weapon;
  }

  void switchWeapon() {
    final List<WeaponType> owned =
        WeaponType.values.where((w) => weaponsOwned[w] == true).toList();
    if (owned.length <= 1) return;
    int idx = owned.indexOf(currentWeapon);
    currentWeapon = owned[(idx + 1) % owned.length];
  }

  bool hasAmmo() {
    if (currentWeapon == WeaponType.pistol) return true;
    return (ammo[currentWeapon] ?? 0) > 0;
  }

  void consumeAmmo(int amount) {
    if (currentWeapon == WeaponType.pistol) return;
    ammo[currentWeapon] = ((ammo[currentWeapon] ?? 0) - amount).clamp(0, 999);
  }

  // --- Color key methods ---
  void addKey(KeyColor color) {
    colorKeys[color] = (colorKeys[color] ?? 0) + 1;
  }

  bool hasKey(KeyColor color) => (colorKeys[color] ?? 0) > 0;

  bool useKey(KeyColor color) {
    if (hasKey(color)) {
      colorKeys[color] = colorKeys[color]! - 1;
      return true;
    }
    return false;
  }

  void reset(double spawnX, double spawnY) {
    x = spawnX;
    y = spawnY;
    angle = 0;
    health = maxHealth;
    isInvulnerable = false;
    invulnerabilityTimer = 0;
    damageFlashTimer = 0;
    moveX = 0;
    moveY = 0;
    isShooting = false;
    hostagesRescued = 0;
    currentWeapon = WeaponType.pistol;
    colorKeys = {KeyColor.red: 0, KeyColor.blue: 0, KeyColor.green: 0};
    ammo = {
      WeaponType.pistol: 50,
      WeaponType.shotgun: 0,
      WeaponType.plasmaRifle: 0,
    };
    weaponsOwned = {
      WeaponType.pistol: true,
      WeaponType.shotgun: false,
      WeaponType.plasmaRifle: false,
    };
  }

  void fullReset(double spawnX, double spawnY) {
    reset(spawnX, spawnY);
    score = 0;
  }
}
