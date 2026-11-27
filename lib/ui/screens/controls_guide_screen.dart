import 'package:flutter/material.dart';

import '../app_theme.dart';

class ControlsGuideScreen extends StatelessWidget {
  const ControlsGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF140C47), Color(0xFF2B1C75)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  children: [
                    IconButton.filled(
                      key: const Key('controls_back'),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white24,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'İDARƏETMƏ VƏ YENİLİKLƏR',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: const [
                    _InfoCard(
                      title: 'Windows Klaviatura İdarəetməsi',
                      color: AppColors.cyanNeon,
                      rows: [
                        ('← / →  və ya  A / D', 'Sola / Sağa hərəkət'),
                        ('Space / ↑ / W', 'Tullanma (uzun basdıqda daha hündür)'),
                        ('Shift / J / X', 'Sürətli qaçış & Alov Topu (Fire Mario)'),
                        ('E / K', 'Hava Atılması (Air Dash) — yeni mexanika!'),
                        ('↓ / S', 'Əyilmək və ya Havada Ground Pound zərbəsi'),
                        ('P / Esc', 'Fasilə (Pause)'),
                        ('M  /  F11', 'Səsi aç-bağla / Tam Ekran'),
                      ],
                    ),
                    SizedBox(height: 16),
                    _InfoCard(
                      title: 'Android & iOS Multi-Touch İdarəetmə',
                      color: AppColors.coinGold,
                      rows: [
                        ('Sol Oxlar (◀ ▼ ▶)', 'Barmağı sürüşdürərək rahat yönləndirmə'),
                        ('JUMP Düyməsi', 'Tullanma (dəyişkən hündürlük)'),
                        ('FIRE / RUN Düyməsi', 'Sürətli qaçış və Alov Topu atışı'),
                        ('DASH Düyməsi', 'Havada sürətli üfüqi sıçrayış'),
                      ],
                    ),
                    SizedBox(height: 16),
                    _InfoCard(
                      title: 'Oyuna Əlavə Edilən Yeniliklər',
                      color: AppColors.berryPink,
                      rows: [
                        ('Air Dash', 'Havada bir dəfə ani atılma; düşmənə toxunduqda yenilənir'),
                        ('Combo Fever', 'Ardıcıl düşmən məhvi x2–x5 xal bonusu verir'),
                        ('Ground Pound', 'Havada ↓ basaraq yerə güclü zərbə endirin'),
                        ('Checkpoints', 'Hər səviyyənin ortasında bayraq yaddaş nöqtəsi'),
                        ('Boss Fight (1-3)', 'King Koopa Rex üzərində qələbə çalın!'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final Color color;
  final List<(String, String)> rows;

  const _InfoCard({
    required this.title,
    required this.color,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardSurface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.7), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          for (final (keyText, desc) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: color.withValues(alpha: 0.5)),
                    ),
                    child: Text(
                      keyText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        desc,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
