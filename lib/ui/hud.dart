import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../game/game_engine.dart';
import '../game/player.dart';

/// HUD overlay showing health, ammo, score, level info, colored keys, rescues
class HudOverlay extends StatelessWidget {
  final GameEngine engine;

  const HudOverlay({super.key, required this.engine});

  @override
  Widget build(BuildContext context) {
    final player = engine.player;

    return Positioned.fill(
      child: IgnorePointer(
        child: SafeArea(
          child: Stack(
            children: [
              // ── Bottom HUD bar ─────────────────────────────────────────────
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  height: 70,
                  decoration: const BoxDecoration(
                    color: DoomColors.hudBackground,
                    border: Border(
                      top: BorderSide(color: DoomColors.hudBorder, width: 2),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(
                      children: [
                        _buildHealthSection(player),
                        const Spacer(),
                        _buildWeaponSection(player),
                        const Spacer(),
                        _buildColorKeysSection(player),
                        const Spacer(),
                        _buildHostageSection(player),
                        const Spacer(),
                        _buildLevelInfo(),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Enemies counter (top left) ─────────────────────────────────
              Positioned(
                left: 10,
                top: 10,
                child: _buildTopBadge(
                  icon: Icons.dangerous,
                  iconColor: DoomColors.healthRed,
                  label: '${engine.enemiesRemaining}',
                ),
              ),

              // ── Rescue warning (top center, when not all saved) ────────────
              if (engine.hostagesRemaining > 0)
                Positioned(
                  top: 10,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.shade700, width: 1.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.person_search, color: Colors.orange, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'RESCATAR: ${engine.hostagesRemaining}',
                            style: const TextStyle(
                              color: Colors.orange,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // ── Exit blocked warning ───────────────────────────────────────
              if (engine.enemiesRemaining == 0 && engine.hostagesRemaining == 0)
                Positioned(
                  top: 10,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: DoomColors.exitColor.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: DoomColors.exitColor, width: 1.5),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.exit_to_app, color: DoomColors.exitColor, size: 16),
                          SizedBox(width: 6),
                          Text(
                            '¡SALIDA HABILITADA!',
                            style: TextStyle(
                              color: DoomColors.exitColor,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBadge({
    required IconData icon,
    required Color iconColor,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: DoomColors.hudBackground,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: DoomColors.hudBorder, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 16),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  color: DoomColors.textWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace')),
        ],
      ),
    );
  }

  Widget _buildHealthSection(Player player) {
    final double pct = player.health / player.maxHealth;
    final Color hc = pct > 0.6
        ? DoomColors.healthGreen
        : pct > 0.3
            ? DoomColors.healthYellow
            : DoomColors.healthRed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(children: [
          Icon(Icons.favorite, color: hc, size: 18),
          const SizedBox(width: 5),
          Text('${player.health}',
              style: TextStyle(
                  color: hc, fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
        ]),
        const SizedBox(height: 4),
        SizedBox(
          width: 90,
          height: 6,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: Colors.black54,
              valueColor: AlwaysStoppedAnimation(hc),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeaponSection(Player player) {
    String name;
    Color wc;
    int ammo;

    switch (player.currentWeapon) {
      case WeaponType.pistol:
        name = 'PISTOL'; wc = DoomColors.bulletPlayer; ammo = -1; break;
      case WeaponType.shotgun:
        name = 'SHOTGUN'; wc = DoomColors.bulletPlayer;
        ammo = player.ammo[WeaponType.shotgun] ?? 0; break;
      case WeaponType.plasmaRifle:
        name = 'PLASMA'; wc = DoomColors.plasma;
        ammo = player.ammo[WeaponType.plasmaRifle] ?? 0; break;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(name,
            style: TextStyle(
                color: wc, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
        const SizedBox(height: 2),
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.local_fire_department, color: DoomColors.ammoColor, size: 16),
          const SizedBox(width: 3),
          Text(ammo == -1 ? '∞' : '$ammo',
              style: const TextStyle(
                  color: DoomColors.ammoColor, fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
        ]),
      ],
    );
  }

  /// Shows three key slots: red, blue, green
  Widget _buildColorKeysSection(Player player) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('LLAVES',
            style: TextStyle(color: DoomColors.textGray, fontSize: 9, fontFamily: 'monospace')),
        const SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _keyChip(player.colorKeys[KeyColor.red] ?? 0, DoomColors.keyRed),
            const SizedBox(width: 4),
            _keyChip(player.colorKeys[KeyColor.blue] ?? 0, DoomColors.keyBlue),
            const SizedBox(width: 4),
            _keyChip(player.colorKeys[KeyColor.green] ?? 0, DoomColors.keyGreen),
          ],
        ),
      ],
    );
  }

  Widget _keyChip(int count, Color color) {
    final bool has = count > 0;
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: has ? color.withOpacity(0.25) : Colors.black26,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: has ? color : color.withOpacity(0.3), width: 1.5),
      ),
      child: Center(
        child: Text(
          has ? '$count' : '—',
          style: TextStyle(
            color: has ? color : color.withOpacity(0.3),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ),
    );
  }

  Widget _buildHostageSection(Player player) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('RESCATE',
            style: TextStyle(color: DoomColors.textGray, fontSize: 9, fontFamily: 'monospace')),
        const SizedBox(height: 2),
        Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.emoji_people, color: DoomColors.hostageColor, size: 16),
          const SizedBox(width: 4),
          Text('${player.hostagesRescued}',
              style: const TextStyle(
                  color: DoomColors.hostageColor, fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
        ]),
      ],
    );
  }

  Widget _buildLevelInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: DoomColors.hudBorder),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('NIVEL',
            style: TextStyle(color: DoomColors.textGray, fontSize: 9, fontFamily: 'monospace')),
        Text('${engine.currentLevel + 1}',
            style: const TextStyle(
                color: DoomColors.textWhite, fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
      ]),
    );
  }
}
