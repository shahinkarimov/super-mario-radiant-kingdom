import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/game_engine.dart';
import '../models/entities.dart';
import '../models/game_types.dart';
import '../models/level_data.dart';

class GamePainter extends CustomPainter {
  final GameEngine engine;

  GamePainter({required this.engine}) : super(repaint: engine);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double scale = size.height / engine.camera.viewHeight;
    final double t = engine.elapsedTime;
    final LevelTheme theme = engine.level.theme;

    // 1. Sky Background (full canvas)
    _drawSkyBackground(canvas, size, theme, t);

    // 2. Transform into world space
    canvas.save();
    canvas.scale(scale, scale);
    canvas.translate(
      -engine.camera.x + engine.camera.offsetX,
      -engine.camera.y + engine.camera.offsetY,
    );

    // 3. Parallax Hills & Clouds
    _drawParallaxScenery(canvas, theme, t);

    // 4. Checkpoint & Goal Flagpole + Castle
    _drawCheckpoint(canvas, t);
    _drawGoalFlagAndCastle(canvas, theme, t);

    // 5. Visible Tiles
    _drawVisibleTiles(canvas, theme, t);

    // 6. Moving Platforms & Springs
    _drawPlatforms(canvas, theme);
    _drawSprings(canvas);

    // 7. Fire Bars & Hazards
    _drawFireBars(canvas, t);

    // 8. Items (Coins, Mushrooms, Fire Flowers, Starman)
    _drawItems(canvas, t);

    // 9. Enemies
    _drawEnemies(canvas, t);

    // 10. Hammer Projectiles
    _drawHammerProjectiles(canvas, t);

    // 11. Detailed Mario + Dash Afterimages
    _drawPlayer(canvas, t);

    // 12. Fireballs, Particles & Floating Score Popups
    _drawFireballs(canvas, t);
    _drawParticles(canvas);
    _drawFloatingTexts(canvas);

    // 13. Water ambient overlay & bubbles
    if (engine.level.variant == LevelVariant.water) {
      _drawWaterOverlay(canvas, t);
    }

    canvas.restore();
  }

  void _drawSkyBackground(
      Canvas canvas, Size size, LevelTheme theme, double t) {
    final Rect full = Offset.zero & size;
    final Paint skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [theme.skyTop, theme.skyBottom],
      ).createShader(full);
    canvas.drawRect(full, skyPaint);

    if (engine.level.variant == LevelVariant.water) {
      // Underwater sun rays
      final Paint rayPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.cyanAccent.withValues(alpha: 0.15),
            Colors.transparent,
          ],
        ).createShader(full);
      for (int i = 0; i < 5; i++) {
        final double x = (size.width * 0.2 * i + math.sin(t * 0.5 + i) * 30);
        final Path ray = Path()
          ..moveTo(x, 0)
          ..lineTo(x + 40, 0)
          ..lineTo(x + 120, size.height)
          ..lineTo(x + 60, size.height)
          ..close();
        canvas.drawPath(ray, rayPaint);
      }
      return;
    }

    // Glowing sun / moon orb
    if (engine.level.variant != LevelVariant.underground) {
      final Offset orbPos = Offset(size.width * 0.82, size.height * 0.18);
      final Paint glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            theme.accentGlow.withValues(alpha: 0.75),
            theme.accentGlow.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: orbPos, radius: 110));
      canvas.drawCircle(orbPos, 110, glowPaint);
      canvas.drawCircle(
        orbPos,
        34,
        Paint()..color = theme.accentGlow,
      );
    }

    if (theme.hasStars) {
      final Paint starPaint = Paint()..color = Colors.white;
      for (int i = 0; i < 36; i++) {
        final double sx = ((i * 197 + 41) % 1000) / 1000.0 * size.width;
        final double sy = ((i * 113 + 23) % 550) / 1000.0 * size.height;
        final double twinkle = 0.4 + 0.6 * (0.5 + 0.5 * math.sin(t * 3 + i));
        starPaint.color = Colors.white.withValues(alpha: twinkle);
        canvas.drawCircle(Offset(sx, sy), (i % 3 == 0) ? 2.4 : 1.5, starPaint);
      }
    }

    if (theme.hasAurora) {
      final Path aurora = Path();
      aurora.moveTo(0, size.height * 0.28);
      for (double x = 0; x <= size.width; x += 32) {
        final double y = size.height * 0.24 +
            math.sin(x * 0.012 + t * 1.1) * 24 +
            math.cos(x * 0.006 - t * 0.7) * 14;
        aurora.lineTo(x, y);
      }
      aurora.lineTo(size.width, size.height * 0.45);
      aurora.lineTo(0, size.height * 0.45);
      aurora.close();
      canvas.drawPath(
        aurora,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF00F5D4).withValues(alpha: 0.35),
              const Color(0xFFFF4D8D).withValues(alpha: 0.0),
            ],
          ).createShader(full),
      );
    }
  }

  void _drawParallaxScenery(Canvas canvas, LevelTheme theme, double t) {
    if (engine.level.variant == LevelVariant.underground ||
        engine.level.variant == LevelVariant.castle) {
      return;
    }

    final double camX = engine.camera.x;
    final double viewW = engine.camera.viewWidth;
    final double groundY = 14 * GamePhysics.tileSize;

    // Fluffy bright clouds
    final double cloudStart = ((camX * 0.75) / 260).floor() * 260.0;
    for (double x = cloudStart - 260; x < camX + viewW + 260; x += 260) {
      final double cx = x + camX * 0.25 + math.sin(t * 0.3 + x) * 6;
      final double cy = 72 + ((x.abs().toInt() % 3) * 32);
      _drawCloud(canvas, cx, cy);
    }

    // Far rolling hills
    final Paint farPaint = Paint()..color = theme.farHill.withValues(alpha: 0.7);
    final double farStart = ((camX * 0.6) / 280).floor() * 280.0;
    for (double x = farStart - 280; x < camX + viewW + 280; x += 280) {
      final double hx = x + camX * 0.4;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(hx + 120, groundY + 18), width: 250, height: 190),
        farPaint,
      );
    }

    // Near vibrant hills & bushes
    final Paint nearPaint = Paint()..color = theme.nearHill;
    final Paint hillHighlight = Paint()
      ..color = Colors.white.withValues(alpha: 0.2);
    final double nearStart = ((camX * 0.35) / 220).floor() * 220.0;
    for (double x = nearStart - 220; x < camX + viewW + 220; x += 220) {
      final double hx = x + camX * 0.65;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(hx + 90, groundY + 12), width: 170, height: 120),
        nearPaint,
      );
      canvas.drawCircle(Offset(hx + 72, groundY - 22), 14, hillHighlight);
    }
  }

  void _drawCloud(Canvas canvas, double x, double y) {
    final Paint p = Paint()..color = Colors.white.withValues(alpha: 0.94);
    final Paint shadow = Paint()..color = const Color(0xFFD6F4FF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y + 10, 76, 26), const Radius.circular(13)),
      shadow,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y + 6, 76, 26), const Radius.circular(13)),
      p,
    );
    canvas.drawCircle(Offset(x + 22, y + 8), 16, p);
    canvas.drawCircle(Offset(x + 44, y + 4), 20, p);
    canvas.drawCircle(Offset(x + 62, y + 10), 13, p);
  }

  void _drawVisibleTiles(Canvas canvas, LevelTheme theme, double t) {
    const double ts = GamePhysics.tileSize;
    final int startCol =
        (engine.camera.x / ts).floor().clamp(0, engine.level.cols - 1);
    final int endCol = ((engine.camera.x + engine.camera.viewWidth) / ts)
        .ceil()
        .clamp(0, engine.level.cols - 1);

    for (int row = 0; row < LevelBuilder.rows; row++) {
      for (int col = startCol; col <= endCol; col++) {
        final TileType tile = engine.grid[row][col];
        if (tile == TileType.empty) continue;

        double bumpY = 0;
        for (final b in engine.tileBumps) {
          if (b.col == col && b.row == row) {
            bumpY = b.yOffset;
            break;
          }
        }

        final Rect r = Rect.fromLTWH(col * ts, row * ts + bumpY, ts, ts);
        _drawTile(canvas, tile, r, row, col, theme, t);
      }
    }
  }

  void _drawTile(Canvas canvas, TileType tile, Rect r, int row, int col,
      LevelTheme theme, double t) {
    switch (tile) {
      case TileType.ground:
        final bool isTop =
            row == 0 || engine.grid[row - 1][col] != TileType.ground;
        canvas.drawRect(r, Paint()..color = theme.groundBody);
        canvas.drawCircle(
            Offset(r.left + 9, r.top + 18),
            3.2,
            Paint()..color = Colors.black.withValues(alpha: 0.14));
        canvas.drawCircle(
            Offset(r.left + 23, r.top + 24),
            2.6,
            Paint()..color = Colors.white.withValues(alpha: 0.14));
        if (isTop) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(r.left, r.top, r.width, 10),
                const Radius.circular(3)),
            Paint()..color = theme.groundTop,
          );
          canvas.drawRect(
            Rect.fromLTWH(r.left, r.top, r.width, 3.5),
            Paint()..color = Colors.white.withValues(alpha: 0.35),
          );
        }

      case TileType.brick:
      case TileType.undergroundBrick:
      case TileType.castleStone:
        final Color mainColor = tile == TileType.undergroundBrick
            ? const Color(0xFF00757D)
            : (tile == TileType.castleStone
                ? const Color(0xFF5A5A66)
                : theme.brickColor);
        final Color hiColor = tile == TileType.undergroundBrick
            ? const Color(0xFF00ADB5)
            : (tile == TileType.castleStone
                ? const Color(0xFF888896)
                : theme.brickHighlight);

        canvas.drawRRect(
          RRect.fromRectAndRadius(r.deflate(0.5), const Radius.circular(3)),
          Paint()..color = mainColor,
        );
        canvas.drawRect(
          Rect.fromLTWH(r.left + 1, r.top + 1, r.width - 2, 4),
          Paint()..color = hiColor,
        );
        final Paint mortar = Paint()
          ..color = Colors.black.withValues(alpha: 0.45)
          ..strokeWidth = 1.6;
        canvas.drawLine(
            Offset(r.left, r.top + 16), Offset(r.right, r.top + 16), mortar);
        canvas.drawLine(
            Offset(r.left + 16, r.top), Offset(r.left + 16, r.top + 16), mortar);
        canvas.drawLine(Offset(r.left + 8, r.top + 16),
            Offset(r.left + 8, r.bottom), mortar);
        canvas.drawLine(Offset(r.left + 24, r.top + 16),
            Offset(r.left + 24, r.bottom), mortar);

      case TileType.questionCoin:
      case TileType.questionPower:
      case TileType.questionStar:
      case TileType.questionOneUp:
        final double pulse = 0.5 + 0.5 * math.sin(t * 6.0);
        final Color base = Color.lerp(
            theme.questionColor, const Color(0xFFFFF59D), pulse * 0.35)!;
        canvas.drawRRect(
          RRect.fromRectAndRadius(r.deflate(0.5), const Radius.circular(5)),
          Paint()..color = base,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(r.deflate(1.5), const Radius.circular(4)),
          Paint()
            ..color = const Color(0xFFB36200)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        final Paint rivet = Paint()..color = const Color(0xFF994D00);
        for (final o in [
          Offset(r.left + 5, r.top + 5),
          Offset(r.right - 5, r.top + 5),
          Offset(r.left + 5, r.bottom - 5),
          Offset(r.right - 5, r.bottom - 5),
        ]) {
          canvas.drawCircle(o, 1.6, rivet);
        }
        final tp = TextPainter(
          text: const TextSpan(
            text: '?',
            style: TextStyle(
              color: Color(0xFF6B2D00),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
            canvas, Offset(r.center.dx - tp.width / 2, r.center.dy - tp.height / 2));

      case TileType.usedBlock:
        canvas.drawRRect(
          RRect.fromRectAndRadius(r.deflate(0.5), const Radius.circular(4)),
          Paint()..color = const Color(0xFF7B6E68),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(r.deflate(2), const Radius.circular(3)),
          Paint()
            ..color = const Color(0xFF4F443F)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );

      case TileType.hardStone:
        canvas.drawRRect(
          RRect.fromRectAndRadius(r.deflate(0.5), const Radius.circular(3)),
          Paint()..color = const Color(0xFF8E9AAF),
        );
        canvas.drawRect(
          Rect.fromLTWH(r.left + 2, r.top + 2, r.width - 4, 5),
          Paint()..color = const Color(0xFFEDF2F4).withValues(alpha: 0.65),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(r.deflate(1), const Radius.circular(3)),
          Paint()
            ..color = const Color(0xFF2B2D42).withValues(alpha: 0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );

      case TileType.crystalBlock:
        canvas.drawRRect(
          RRect.fromRectAndRadius(r.deflate(0.5), const Radius.circular(5)),
          Paint()
            ..shader = LinearGradient(
              colors: const [Color(0xFF00F5D4), Color(0xFF4CC9F0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(r),
        );
        canvas.drawLine(
          Offset(r.left + 5, r.top + 6),
          Offset(r.right - 8, r.top + 6),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.85)
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );

      case TileType.cloudPlatform:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(r.left, r.top + 4, r.width, 24),
            const Radius.circular(12),
          ),
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(Offset(r.left + 8, r.top + 8), 10, Paint()..color = Colors.white);
        canvas.drawCircle(Offset(r.right - 8, r.top + 8), 10, Paint()..color = Colors.white);

      case TileType.bridge:
      case TileType.bowserBridge:
        final Color brColor = tile == TileType.bowserBridge
            ? const Color(0xFF755B46)
            : const Color(0xFFFF9F1C);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(r.left, r.top, r.width, 14),
            const Radius.circular(4),
          ),
          Paint()..color = brColor,
        );
        canvas.drawRect(
          Rect.fromLTWH(r.left + 2, r.top + 2, r.width - 4, 3),
          Paint()..color = const Color(0xFFFFE66D),
        );
        // Chain links
        canvas.drawCircle(Offset(r.left + 6, r.top + 7), 2.5, Paint()..color = Colors.black45);
        canvas.drawCircle(Offset(r.right - 6, r.top + 7), 2.5, Paint()..color = Colors.black45);

      case TileType.axe:
        // Glowing Golden Axe to drop Bowser's bridge!
        final double glow = 0.6 + 0.4 * math.sin(t * 8);
        canvas.drawCircle(
          Offset(r.center.dx, r.center.dy),
          16,
          Paint()..color = Colors.amber.withValues(alpha: glow * 0.4),
        );
        // Wooden handle
        canvas.drawLine(
          Offset(r.left + 6, r.bottom - 4),
          Offset(r.right - 8, r.top + 6),
          Paint()
            ..color = const Color(0xFF8D5B28)
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round,
        );
        // Golden axe head
        final Path blade = Path()
          ..moveTo(r.right - 10, r.top + 4)
          ..lineTo(r.right - 2, r.top + 2)
          ..lineTo(r.right - 4, r.top + 16)
          ..lineTo(r.right - 14, r.top + 12)
          ..close();
        canvas.drawPath(blade, Paint()..color = const Color(0xFFFFD700));

      case TileType.coral:
        // Decorative sea coral
        final Path coral = Path()
          ..moveTo(r.center.dx - 8, r.bottom)
          ..lineTo(r.center.dx - 12, r.top + 8)
          ..lineTo(r.center.dx - 6, r.top + 12)
          ..lineTo(r.center.dx, r.top + 4)
          ..lineTo(r.center.dx + 6, r.top + 12)
          ..lineTo(r.center.dx + 12, r.top + 8)
          ..lineTo(r.center.dx + 8, r.bottom)
          ..close();
        canvas.drawPath(coral, Paint()..color = const Color(0xFFFF4081));

      case TileType.waterBlock:
        canvas.drawRect(
          r,
          Paint()..color = const Color(0xFF00BCD4).withValues(alpha: 0.35),
        );

      case TileType.pipeTopLeft:
      case TileType.pipeTopRight:
      case TileType.pipeBodyLeft:
      case TileType.pipeBodyRight:
        final bool isTopPipe =
            tile == TileType.pipeTopLeft || tile == TileType.pipeTopRight;
        final bool isLeft =
            tile == TileType.pipeTopLeft || tile == TileType.pipeBodyLeft;
        final Rect pipeRect = isTopPipe
            ? Rect.fromLTWH(
                isLeft ? r.left - 3 : r.left, r.top, r.width + 3, r.height)
            : r;
        canvas.drawRect(pipeRect, Paint()..color = theme.pipeMain);
        if (isLeft) {
          canvas.drawRect(
            Rect.fromLTWH(pipeRect.left + 5, pipeRect.top, 7, pipeRect.height),
            Paint()..color = theme.pipeHighlight,
          );
        } else {
          canvas.drawRect(
            Rect.fromLTWH(pipeRect.right - 8, pipeRect.top, 8, pipeRect.height),
            Paint()..color = Colors.black.withValues(alpha: 0.22),
          );
        }
        canvas.drawRect(
          pipeRect,
          Paint()
            ..color = const Color(0xFF0A4D22)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );

      case TileType.lava:
        final double wave = math.sin(t * 5 + col * 0.9) * 3.5;
        final Rect lavaBody =
            Rect.fromLTWH(r.left, r.top + 4 + wave, r.width + 1, r.height);
        canvas.drawRect(
          lavaBody,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFD166), Color(0xFFFF4D00), Color(0xFFD90429)],
            ).createShader(r),
        );

      case TileType.empty:
        break;
    }
  }

  void _drawPlatforms(Canvas canvas, LevelTheme theme) {
    for (final p in engine.platforms) {
      final RRect rr =
          RRect.fromRectAndRadius(p.rect, const Radius.circular(6));
      canvas.drawRRect(
        rr,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFFFBE0B), Color(0xFFFB5607)],
          ).createShader(p.rect),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(p.x + 4, p.y + 3, p.width - 8, 4),
          const Radius.circular(2),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.65),
      );
    }
  }

  void _drawSprings(Canvas canvas) {
    for (final s in engine.springs) {
      final double squash = s.compressTimer > 0 ? 6.0 : 0.0;
      final Rect base =
          Rect.fromLTWH(s.x + 2, s.y + s.height - 6, s.width - 4, 6);
      canvas.drawRect(base, Paint()..color = const Color(0xFF4A4E69));
      canvas.drawRect(
        Rect.fromLTWH(s.x + 8, s.y + 6 + squash, s.width - 16, s.height - 10 - squash * 0.5),
        Paint()..color = const Color(0xFFFFD60A),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(s.x, s.y + squash, s.width, 8),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFFFF2A54),
      );
    }
  }

  void _drawFireBars(Canvas canvas, double t) {
    for (final fb in engine.fireBars) {
      // Draw center pivot stone
      canvas.drawRect(
        Rect.fromCenter(center: Offset(fb.centerX, fb.centerY), width: 14, height: 14),
        Paint()..color = const Color(0xFF555555),
      );
      // Draw orbiting fireballs
      final double segLen = fb.length / fb.ballCount;
      for (int i = 1; i <= fb.ballCount; i++) {
        final double dist = i * segLen;
        final double bx = fb.centerX + math.cos(fb.angle) * dist;
        final double by = fb.centerY + math.sin(fb.angle) * dist;
        canvas.drawCircle(Offset(bx, by), 7, Paint()..color = const Color(0xFFFF3D00));
        canvas.drawCircle(Offset(bx, by), 4, Paint()..color = const Color(0xFFFFD60A));
        canvas.drawCircle(Offset(bx, by), 1.5, Paint()..color = Colors.white);
      }
    }
  }

  void _drawCheckpoint(Canvas canvas, double t) {
    final double cx = engine.level.checkpointX;
    final double cy = engine.level.checkpointY + 64;
    canvas.drawRect(
      Rect.fromLTWH(cx + 6, cy - 68, 5, 68),
      Paint()..color = const Color(0xFFE0E1DD),
    );
    canvas.drawCircle(
      Offset(cx + 8.5, cy - 70),
      6,
      Paint()
        ..color = engine.checkpointReached
            ? const Color(0xFF00F5D4)
            : const Color(0xFFFFD60A),
    );
    final double flagY = engine.checkpointReached ? cy - 66 : cy - 36;
    final Color flagColor = engine.checkpointReached
        ? const Color(0xFF00F5D4)
        : const Color(0xFFFF5D8F);
    final Path banner = Path()
      ..moveTo(cx + 11, flagY)
      ..lineTo(cx + 38, flagY + 10 + math.sin(t * 7) * 2)
      ..lineTo(cx + 11, flagY + 20)
      ..close();
    canvas.drawPath(banner, Paint()..color = flagColor);
  }

  void _drawGoalFlagAndCastle(Canvas canvas, LevelTheme theme, double t) {
    final double fx = engine.level.flagX;
    final double topY = engine.level.flagTopY;
    final double groundY = 14 * GamePhysics.tileSize;

    final double castleX = fx + 46;
    final double castleY = groundY - 124;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(castleX, castleY + 34, 96, 90),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFCED4DA),
    );
    for (int i = 0; i < 4; i++) {
      canvas.drawRect(
        Rect.fromLTWH(castleX + i * 26, castleY + 20, 18, 16),
        Paint()..color = const Color(0xFFADB5BD),
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(castleX + 26, castleY, 44, 34),
      Paint()..color = const Color(0xFFE9ECEF),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(castleX + 34, groundY - 46, 28, 46),
        const Radius.circular(14),
      ),
      Paint()..color = const Color(0xFF2B2D42),
    );

    canvas.drawRect(
      Rect.fromLTWH(fx, topY, 6, groundY - topY - 32),
      Paint()..color = const Color(0xFFF8F9FA),
    );
    canvas.drawCircle(
      Offset(fx + 3, topY - 4),
      8,
      Paint()..color = const Color(0xFFFFD60A),
    );

    final double slideOffset = engine.flagSlideProgress * (groundY - topY - 76);
    final double flagY = topY + 6 + slideOffset;
    final Path flag = Path()
      ..moveTo(fx + 6, flagY)
      ..lineTo(fx + 46, flagY + 14 + math.sin(t * 8) * 2.5)
      ..lineTo(fx + 6, flagY + 28)
      ..close();
    canvas.drawPath(
      flag,
      Paint()
        ..color = (engine.level.hasBoss && !engine.bossDefeated)
            ? const Color(0xFF6C757D)
            : const Color(0xFFFF2A54),
    );
  }

  void _drawItems(Canvas canvas, double t) {
    for (final item in engine.items) {
      if (item.collected) continue;
      final double drawY = item.y + item.emergeOffset;
      final double cx = item.x + item.width / 2;
      final double cy = drawY + item.height / 2;

      switch (item.type) {
        case ItemType.coin:
          final double spin = (0.35 + 0.65 * math.cos(t * 6.5 + item.x * 0.05).abs());
          final double bob = item.floatingCoin ? math.sin(t * 4 + item.x * 0.04) * 3 : 0;
          final Rect cr = Rect.fromCenter(
            center: Offset(cx, cy + bob),
            width: 18 * spin,
            height: 22,
          );
          canvas.drawOval(cr, Paint()..color = const Color(0xFFFFD60A));
          canvas.drawOval(
            cr.deflate(2.5),
            Paint()
              ..color = const Color(0xFFFFF3B0)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );

        case ItemType.mushroom:
        case ItemType.oneUp:
          final Color capColor = item.type == ItemType.oneUp
              ? const Color(0xFF28E04A)
              : const Color(0xFFFF2A54);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(cx - 7, drawY + 11, 14, 13),
              const Radius.circular(4),
            ),
            Paint()..color = const Color(0xFFFFE5B4),
          );
          canvas.drawArc(
            Rect.fromLTWH(item.x, drawY, item.width, 20),
            math.pi,
            math.pi,
            true,
            Paint()..color = capColor,
          );
          canvas.drawCircle(Offset(cx, drawY + 7), 4, Paint()..color = Colors.white);
          canvas.drawCircle(Offset(cx - 7, drawY + 10), 2.5, Paint()..color = Colors.white);
          canvas.drawCircle(Offset(cx + 7, drawY + 10), 2.5, Paint()..color = Colors.white);

        case ItemType.fireFlower:
          canvas.drawRect(
            Rect.fromLTWH(cx - 2, drawY + 12, 4, 12),
            Paint()..color = const Color(0xFF28E04A),
          );
          final Color outer = (t * 8).floor().isEven
              ? const Color(0xFFFF5400)
              : const Color(0xFFFFBD00);
          canvas.drawOval(
            Rect.fromCenter(center: Offset(cx, drawY + 9), width: 22, height: 15),
            Paint()..color = outer,
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset(cx, drawY + 9), width: 13, height: 9),
            Paint()..color = Colors.white,
          );

        case ItemType.starman:
          final double pulse = 1.0 + 0.1 * math.sin(t * 10);
          final Color starColor = HSVColor.fromAHSV(
            1.0,
            (t * 240) % 360,
            0.9,
            1.0,
          ).toColor();
          canvas.save();
          canvas.translate(cx, cy);
          canvas.scale(pulse, pulse);
          final Path star = Path();
          for (int i = 0; i < 10; i++) {
            final double r = i.isEven ? 13.0 : 5.5;
            final double a = -math.pi / 2 + i * math.pi / 5;
            final Offset pt = Offset(math.cos(a) * r, math.sin(a) * r);
            if (i == 0) {
              star.moveTo(pt.dx, pt.dy);
            } else {
              star.lineTo(pt.dx, pt.dy);
            }
          }
          star.close();
          canvas.drawPath(star, Paint()..color = starColor);
          canvas.restore();
      }
    }
  }

  void _drawHammerProjectiles(Canvas canvas, double t) {
    for (final h in engine.hammerProjectiles) {
      if (!h.active) continue;
      canvas.save();
      canvas.translate(h.x, h.y);
      canvas.rotate(h.animTimer);
      // Hammer head
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-6, -10, 12, 7),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFF757575),
      );
      // Hammer handle
      canvas.drawRect(
        const Rect.fromLTWH(-2, -3, 4, 12),
        Paint()..color = const Color(0xFF8D6E63),
      );
      canvas.restore();
    }
  }

  void _drawEnemies(Canvas canvas, double t) {
    for (final e in engine.enemies) {
      if (!e.alive) continue;

      if (e.type == EnemyType.goomba) {
        _drawGoomba(canvas, e);
      } else if (e.type == EnemyType.koopaGreen || e.type == EnemyType.koopaRed) {
        _drawKoopa(canvas, e);
      } else if (e.type == EnemyType.koopaParatroopa) {
        _drawKoopaParatroopa(canvas, e, t);
      } else if (e.type == EnemyType.buzzyBeetle) {
        _drawBuzzyBeetle(canvas, e);
      } else if (e.type == EnemyType.hammerBro) {
        _drawHammerBro(canvas, e);
      } else if (e.type == EnemyType.lakitu) {
        _drawLakitu(canvas, e, t);
      } else if (e.type == EnemyType.blooper) {
        _drawBlooper(canvas, e);
      } else if (e.type == EnemyType.cheepCheep) {
        _drawCheepCheep(canvas, e);
      } else if (e.type == EnemyType.bulletBill) {
        _drawBulletBill(canvas, e);
      } else if (e.type == EnemyType.piranha) {
        _drawPiranha(canvas, e, t);
      } else if (e.type == EnemyType.spiny) {
        _drawSpiny(canvas, e);
      } else if (e.type == EnemyType.podoboo) {
        _drawPodoboo(canvas, e, t);
      } else if (e.type == EnemyType.bossRex || e.type == EnemyType.bowser) {
        _drawBowser(canvas, e, t);
      }
    }
  }

  void _drawGoomba(Canvas canvas, EnemyEntity e) {
    if (e.squished) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(e.x, e.y + e.height - 8, e.width, 8),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFF9E471E),
      );
      return;
    }
    // Cap
    canvas.drawArc(
      Rect.fromLTWH(e.x - 2, e.y, e.width + 4, 22),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFFB54516),
    );
    // Face
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(e.x + 3, e.y + 11, e.width - 6, 12),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFFD4A9),
    );
    // Angry eyebrows
    final Paint browPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.0;
    canvas.drawLine(Offset(e.x + 6, e.y + 13), Offset(e.x + 11, e.y + 15), browPaint);
    canvas.drawLine(Offset(e.x + 22, e.y + 13), Offset(e.x + 17, e.y + 15), browPaint);
    // White eye background + pupils
    canvas.drawOval(Rect.fromLTWH(e.x + 7, e.y + 14, 4, 6), Paint()..color = Colors.white);
    canvas.drawOval(Rect.fromLTWH(e.x + 17, e.y + 14, 4, 6), Paint()..color = Colors.white);
    canvas.drawCircle(Offset(e.x + 9, e.y + 17), 1.6, Paint()..color = Colors.black);
    canvas.drawCircle(Offset(e.x + 19, e.y + 17), 1.6, Paint()..color = Colors.black);
    // Cute teeth poking up
    canvas.drawRect(Rect.fromLTWH(e.x + 9, e.y + 20, 2, 2.5), Paint()..color = Colors.white);
    canvas.drawRect(Rect.fromLTWH(e.x + 17, e.y + 20, 2, 2.5), Paint()..color = Colors.white);
    // Feet
    final double step = math.sin(e.animTimer * 12) * 3;
    canvas.drawOval(
      Rect.fromLTWH(e.x + 2 + step, e.y + e.height - 6, 11, 6),
      Paint()..color = const Color(0xFF3A1D0E),
    );
    canvas.drawOval(
      Rect.fromLTWH(e.x + 15 - step, e.y + e.height - 6, 11, 6),
      Paint()..color = const Color(0xFF3A1D0E),
    );
  }

  void _drawKoopa(Canvas canvas, EnemyEntity e) {
    final Color shellColor = e.type == EnemyType.koopaRed
        ? const Color(0xFFFF2A54)
        : const Color(0xFF00C853);
    if (e.isShell) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(e.x, e.y + e.height - 24, e.width, 24),
          const Radius.circular(10),
        ),
        Paint()..color = shellColor,
      );
      canvas.drawLine(
        Offset(e.x + 5, e.y + e.height - 12),
        Offset(e.x + e.width - 5, e.y + e.height - 12),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85)
          ..strokeWidth = 3,
      );
    } else {
      // Shell body with white border
      canvas.drawOval(
        Rect.fromLTWH(e.x + 2, e.y + 10, e.width - 4, 22),
        Paint()..color = shellColor,
      );
      canvas.drawOval(
        Rect.fromLTWH(e.x + 4, e.y + 12, e.width - 8, 18),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      // Head with beak
      final double headX = e.vx >= 0 ? e.x + e.width - 12 : e.x;
      canvas.drawCircle(
        Offset(headX + 6, e.y + 8),
        8,
        Paint()..color = const Color(0xFFFFD54F),
      );
      // Eye & pupil
      canvas.drawCircle(
        Offset(headX + (e.vx >= 0 ? 8 : 4), e.y + 7),
        2.5,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(headX + (e.vx >= 0 ? 8 : 4), e.y + 7),
        1.5,
        Paint()..color = Colors.black,
      );
      // Feet
      final double step = math.sin(e.animTimer * 10) * 3;
      canvas.drawOval(
        Rect.fromLTWH(e.x + 4 + step, e.y + e.height - 6, 9, 6),
        Paint()..color = const Color(0xFFFFB703),
      );
      canvas.drawOval(
        Rect.fromLTWH(e.x + 15 - step, e.y + e.height - 6, 9, 6),
        Paint()..color = const Color(0xFFFFB703),
      );
    }
  }

  void _drawKoopaParatroopa(Canvas canvas, EnemyEntity e, double t) {
    _drawKoopa(canvas, e);
    if (e.hasWings) {
      // Fluttering wings
      final double flap = math.sin(t * 18) * 4;
      final Path wing = Path()
        ..moveTo(e.x + 8, e.y + 10)
        ..lineTo(e.x - 4, e.y + flap)
        ..lineTo(e.x + 2, e.y + 16)
        ..close();
      canvas.drawPath(wing, Paint()..color = Colors.white);
      canvas.drawPath(wing, Paint()..color = Colors.black26..style = PaintingStyle.stroke);
    }
  }

  void _drawBuzzyBeetle(Canvas canvas, EnemyEntity e) {
    if (e.isShell) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(e.x, e.y + e.height - 20, e.width, 20),
          const Radius.circular(8),
        ),
        Paint()..color = const Color(0xFF1E3A8A),
      );
    } else {
      // Hard obsidian shell
      canvas.drawArc(
        Rect.fromLTWH(e.x, e.y + 6, e.width, 22),
        math.pi,
        math.pi,
        true,
        Paint()..color = const Color(0xFF1E3A8A),
      );
      // Small yellow eyes peeking out
      canvas.drawCircle(Offset(e.x + 5, e.y + 19), 2, Paint()..color = const Color(0xFFFFD600));
      // Feet
      canvas.drawOval(Rect.fromLTWH(e.x + 3, e.y + e.height - 5, 8, 5), Paint()..color = const Color(0xFF0F172A));
      canvas.drawOval(Rect.fromLTWH(e.x + 17, e.y + e.height - 5, 8, 5), Paint()..color = const Color(0xFF0F172A));
    }
  }

  void _drawHammerBro(Canvas canvas, EnemyEntity e) {
    // Green helmet
    canvas.drawArc(
      Rect.fromLTWH(e.x + 3, e.y, e.width - 6, 16),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFF2E7D32),
    );
    // Face & beak
    canvas.drawOval(Rect.fromLTWH(e.x + 4, e.y + 8, e.width - 8, 12), Paint()..color = const Color(0xFFFFD54F));
    canvas.drawCircle(Offset(e.x + 9, e.y + 11), 1.8, Paint()..color = Colors.black);
    // Shell on back
    canvas.drawOval(Rect.fromLTWH(e.x + 2, e.y + 15, e.width - 4, 15), Paint()..color = const Color(0xFF1565C0));
    // Raised hammer in hand
    canvas.drawRect(Rect.fromLTWH(e.x + e.width - 4, e.y + 4, 7, 5), Paint()..color = Colors.grey);
    canvas.drawRect(Rect.fromLTWH(e.x + e.width - 2, e.y + 9, 3, 7), Paint()..color = const Color(0xFF8D6E63));
  }

  void _drawLakitu(Canvas canvas, EnemyEntity e, double t) {
    // Cute smiling cloud base
    canvas.drawCircle(Offset(e.x + 6, e.y + 18), 10, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(e.x + 14, e.y + 14), 12, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(e.x + 22, e.y + 18), 10, Paint()..color = Colors.white);
    // Cloud smile
    final Paint smile = Paint()..color = Colors.black45..style = PaintingStyle.stroke..strokeWidth = 1.5;
    canvas.drawArc(Rect.fromLTWH(e.x + 8, e.y + 14, 12, 8), 0, math.pi, false, smile);
    // Lakitu peeking out
    canvas.drawCircle(Offset(e.x + 14, e.y + 6), 7, Paint()..color = const Color(0xFFFFD54F));
    // Thick black goggles with white shine
    canvas.drawRect(Rect.fromLTWH(e.x + 9, e.y + 4, 10, 4), Paint()..color = Colors.black);
    canvas.drawCircle(Offset(e.x + 11, e.y + 6), 1.5, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(e.x + 17, e.y + 6), 1.5, Paint()..color = Colors.white);
  }

  void _drawBlooper(Canvas canvas, EnemyEntity e) {
    // Ghostly white squid
    final Path squid = Path()
      ..moveTo(e.x + e.width / 2, e.y)
      ..lineTo(e.x + e.width, e.y + 18)
      ..lineTo(e.x + e.width - 4, e.y + e.height)
      ..lineTo(e.x + e.width / 2 + 2, e.y + 22)
      ..lineTo(e.x + e.width / 2 - 2, e.y + 22)
      ..lineTo(e.x + 4, e.y + e.height)
      ..lineTo(e.x, e.y + 18)
      ..close();
    canvas.drawPath(squid, Paint()..color = Colors.white);
    // Big dark eyes with white pupils
    canvas.drawOval(Rect.fromLTWH(e.x + 6, e.y + 12, 5, 7), Paint()..color = Colors.black);
    canvas.drawOval(Rect.fromLTWH(e.x + 17, e.y + 12, 5, 7), Paint()..color = Colors.black);
    canvas.drawCircle(Offset(e.x + 8, e.y + 15), 1.5, Paint()..color = Colors.cyanAccent);
    canvas.drawCircle(Offset(e.x + 19, e.y + 15), 1.5, Paint()..color = Colors.cyanAccent);
  }

  void _drawCheepCheep(Canvas canvas, EnemyEntity e) {
    // Bright red fish body
    canvas.drawOval(Rect.fromLTWH(e.x, e.y, e.width, e.height), Paint()..color = const Color(0xFFF44336));
    // White belly
    canvas.drawArc(Rect.fromLTWH(e.x + 2, e.y + 6, e.width - 4, e.height - 8), 0, math.pi, true, Paint()..color = Colors.white);
    // Yellow tail fin & wing fin
    canvas.drawOval(Rect.fromLTWH(e.x + 6, e.y + 6, 8, 12), Paint()..color = const Color(0xFFFFEB3B));
    // Cartoon fish eye
    final double eyeX = e.vx >= 0 ? e.x + e.width - 8 : e.x + 4;
    canvas.drawCircle(Offset(eyeX, e.y + 8), 4, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(eyeX, e.y + 8), 2, Paint()..color = Colors.black);
  }

  void _drawBulletBill(Canvas canvas, EnemyEntity e) {
    // Black torpedo body
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(e.x, e.y + 4, e.width, e.height - 8), const Radius.circular(10)),
      Paint()..color = const Color(0xFF1F2937),
    );
    // Menacing white eye
    canvas.drawCircle(Offset(e.x + 8, e.y + 12), 3.5, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(e.x + 7, e.y + 12), 2, Paint()..color = Colors.black);
    // White fist
    canvas.drawCircle(Offset(e.x + 18, e.y + 16), 3, Paint()..color = Colors.white);
  }

  void _drawPiranha(Canvas canvas, EnemyEntity e, double t) {
    canvas.drawRect(
      Rect.fromLTWH(e.x + 10, e.y + 16, 8, e.height - 16),
      Paint()..color = const Color(0xFF19C94A),
    );
    canvas.drawOval(
      Rect.fromLTWH(e.x, e.y, e.width, 22),
      Paint()..color = const Color(0xFFFF1E56),
    );
    canvas.drawCircle(Offset(e.x + 8, e.y + 8), 3, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(e.x + 20, e.y + 10), 2.5, Paint()..color = Colors.white);
    final double mouth = 2 + (math.sin(t * 10).abs() * 5);
    canvas.drawRect(
      Rect.fromLTWH(e.x + 5, e.y + 2, e.width - 10, mouth),
      Paint()..color = Colors.white,
    );
  }

  void _drawSpiny(Canvas canvas, EnemyEntity e) {
    canvas.drawArc(
      Rect.fromLTWH(e.x, e.y + 6, e.width, 22),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFFE63946),
    );
    final Path spikes = Path()
      ..moveTo(e.x + 6, e.y + 8)
      ..lineTo(e.x + 10, e.y)
      ..lineTo(e.x + 14, e.y + 8)
      ..lineTo(e.x + 18, e.y)
      ..lineTo(e.x + 22, e.y + 8);
    canvas.drawPath(spikes, Paint()..color = const Color(0xFFFFEA59));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(e.x + 2, e.y + 17, e.width - 4, 10),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFFD166),
    );
  }

  void _drawPodoboo(Canvas canvas, EnemyEntity e, double t) {
    // Leaping fireball flame
    final Path flame = Path()
      ..moveTo(e.x + e.width / 2, e.y)
      ..quadraticBezierTo(e.x + e.width, e.y + 16, e.x + e.width / 2, e.y + e.height)
      ..quadraticBezierTo(e.x, e.y + 16, e.x + e.width / 2, e.y)
      ..close();
    canvas.drawPath(flame, Paint()..color = const Color(0xFFFF3D00));
    canvas.drawCircle(Offset(e.x + e.width / 2, e.y + 12), 6, Paint()..color = const Color(0xFFFFEA00));
  }

  void _drawBowser(Canvas canvas, EnemyEntity e, double t) {
    final bool flash = e.hitFlashTimer > 0 && (t * 20).floor().isEven;
    final Color shellColor = flash ? Colors.white : const Color(0xFF2E7D32);
    final Color bodyColor = flash ? Colors.white : const Color(0xFFFFB300);

    // Spiked green shell
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(e.x + 4, e.y + 12, e.width - 8, e.height - 16),
        const Radius.circular(16),
      ),
      Paint()..color = shellColor,
    );
    // White shell spikes
    for (int i = 0; i < 4; i++) {
      canvas.drawCircle(Offset(e.x + 12 + i * 8, e.y + 16), 3, Paint()..color = Colors.white);
    }
    // Orange/yellow belly
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(e.x + 8, e.y + 20, e.width - 16, e.height - 24),
        const Radius.circular(10),
      ),
      Paint()..color = bodyColor,
    );
    // Red fiery hair/mane & horns
    final Path horns = Path()
      ..moveTo(e.x + 10, e.y + 10)
      ..lineTo(e.x + 6, e.y)
      ..lineTo(e.x + 18, e.y + 8)
      ..lineTo(e.x + 28, e.y - 2)
      ..lineTo(e.x + 36, e.y + 10)
      ..close();
    canvas.drawPath(horns, Paint()..color = const Color(0xFFFF1744));
    // Glowing eyes
    final double eyeX = e.vx >= 0 ? e.x + 34 : e.x + 16;
    canvas.drawCircle(Offset(eyeX, e.y + 22), 4, Paint()..color = const Color(0xFFFF1744));
    canvas.drawCircle(Offset(eyeX, e.y + 22), 1.5, Paint()..color = Colors.white);
    // Claws & feet
    canvas.drawCircle(Offset(e.x + 8, e.y + e.height - 4), 6, Paint()..color = bodyColor);
    canvas.drawCircle(Offset(e.x + e.width - 8, e.y + e.height - 4), 6, Paint()..color = bodyColor);

    // HP Bar above Bowser
    final double barW = 54.0;
    final double hpRatio = (e.hp / e.maxHp).clamp(0.0, 1.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(e.x - 3, e.y - 18, barW, 8),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.75),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(e.x - 2, e.y - 17, (barW - 2) * hpRatio, 6),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFF1744),
    );
  }

  // ==========================================
  // DETAILED MARIO SPRITE RENDERING
  // ==========================================
  void _drawPlayer(Canvas canvas, double t) {
    final p = engine.player;

    for (final a in p.afterimages) {
      final double alpha = (a.life / 0.18).clamp(0.0, 1.0) * 0.55;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(a.x, a.y, a.width, a.height),
          const Radius.circular(6),
        ),
        Paint()..color = a.color.withValues(alpha: alpha),
      );
    }

    if (p.invulnerableTimer > 0 &&
        p.starTimer <= 0 &&
        (t * 18).floor().isEven) {
      return;
    }

    final bool isFire = p.power == PowerState.fire;
    final bool isStar = p.starTimer > 0;
    final bool isSmall = p.power == PowerState.small;

    // Original vibrant SMB colors
    final Color capShirtColor = isStar
        ? HSVColor.fromAHSV(1.0, (t * 420) % 360, 0.9, 1.0).toColor()
        : (isFire ? Colors.white : const Color(0xFFE52521));
    final Color overallsColor = isStar
        ? HSVColor.fromAHSV(1.0, ((t * 420) + 180) % 360, 0.9, 1.0).toColor()
        : (isFire ? const Color(0xFFE52521) : const Color(0xFF049CD8));
    const Color skinColor = Color(0xFFFBB034);
    const Color shoeColor = Color(0xFF6B2F0A);
    const Color hairMustacheColor = Color(0xFF381806);

    final double cx = p.x + p.width / 2;
    final double bottom = p.y + p.height;

    canvas.save();
    canvas.translate(cx, bottom);
    canvas.scale(p.facing * p.squashX, p.squashY);
    canvas.translate(-p.width / 2, -p.height);

    final double w = p.width;
    final double h = p.height;

    // Stride animation
    final double stride = p.onGround ? math.sin(p.walkAnimTimer * 10) * 4 : 3.5;
    final double armSwing = p.onGround ? math.sin(p.walkAnimTimer * 10) * 5 : (p.vy < 0 ? -6 : 3);

    // 1. Back Arm with White Glove
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.1 - armSwing * 0.4, h * 0.45, 6, h * 0.25),
        const Radius.circular(3),
      ),
      Paint()..color = capShirtColor,
    );
    canvas.drawCircle(
      Offset(w * 0.12 - armSwing * 0.4, h * 0.72),
      isSmall ? 3.5 : 4.5,
      Paint()..color = Colors.white,
    );

    // 2. Overalls & Torso
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.15, h * 0.44, w * 0.7, h * 0.42),
        const Radius.circular(5),
      ),
      Paint()..color = overallsColor,
    );
    // Red Shirt Sleeves & Collar
    canvas.drawRect(
      Rect.fromLTWH(w * 0.28, h * 0.42, w * 0.44, 4),
      Paint()..color = capShirtColor,
    );
    // Yellow Buttons
    canvas.drawCircle(Offset(w * 0.32, h * 0.54), 2.2, Paint()..color = const Color(0xFFFFD600));
    canvas.drawCircle(Offset(w * 0.68, h * 0.54), 2.2, Paint()..color = const Color(0xFFFFD600));

    // 3. Shoes (Left & Right)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2 + stride, h - 7, 10, 7),
        const Radius.circular(3.5),
      ),
      Paint()..color = shoeColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w - 12 - stride, h - 7, 10, 7),
        const Radius.circular(3.5),
      ),
      Paint()..color = shoeColor,
    );

    // 4. Head & Face
    final double headTop = isSmall ? 2 : h * 0.12;
    final double headH = isSmall ? h * 0.52 : h * 0.38;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.16, headTop, w * 0.68, headH),
        const Radius.circular(6),
      ),
      Paint()..color = skinColor,
    );

    // Ear & Hair
    canvas.drawCircle(Offset(w * 0.2, headTop + headH * 0.5), 3, Paint()..color = skinColor);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, headTop + 2, 5, headH * 0.6),
        const Radius.circular(2),
      ),
      Paint()..color = hairMustacheColor,
    );

    // Expressive White Eye & Pupil
    final double eyeX = w * 0.62;
    final double eyeY = headTop + headH * 0.32;
    canvas.drawOval(Rect.fromLTWH(eyeX, eyeY, 4.5, 6), Paint()..color = Colors.white);
    canvas.drawCircle(Offset(eyeX + 2.4, eyeY + 3.2), 1.8, Paint()..color = Colors.black);
    canvas.drawCircle(Offset(eyeX + 2.8, eyeY + 2.2), 0.8, Paint()..color = Colors.white); // Reflection

    // Protruding round Nose
    canvas.drawCircle(Offset(w * 0.84, headTop + headH * 0.44), isSmall ? 3.5 : 4.5, Paint()..color = skinColor);

    // Handlebar Mustache
    final Path mustache = Path()
      ..moveTo(w * 0.42, headTop + headH * 0.62)
      ..quadraticBezierTo(w * 0.72, headTop + headH * 0.56, w * 0.94, headTop + headH * 0.62)
      ..lineTo(w * 0.88, headTop + headH * 0.76)
      ..quadraticBezierTo(w * 0.66, headTop + headH * 0.72, w * 0.44, headTop + headH * 0.74)
      ..close();
    canvas.drawPath(mustache, Paint()..color = hairMustacheColor);

    // 5. Cap & Visor
    final double capH = isSmall ? h * 0.26 : h * 0.22;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.1, 0, w * 0.76, capH),
        const Radius.circular(7),
      ),
      Paint()..color = capShirtColor,
    );
    // Visor extending forward
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.5, capH * 0.55, w * 0.52, 4.5),
        const Radius.circular(2),
      ),
      Paint()..color = capShirtColor,
    );

    // White 'M' Crest on Cap
    canvas.drawCircle(Offset(w * 0.52, capH * 0.44), isSmall ? 3.2 : 4.2, Paint()..color = Colors.white);
    final tp = TextPainter(
      text: TextSpan(
        text: 'M',
        style: TextStyle(
          color: const Color(0xFFE52521),
          fontSize: isSmall ? 6 : 7.5,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(w * 0.52 - tp.width / 2, capH * 0.44 - tp.height / 2));

    // 6. Front Arm with White Glove
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.6 + armSwing * 0.4, h * 0.46, 6, h * 0.24),
        const Radius.circular(3),
      ),
      Paint()..color = capShirtColor,
    );
    canvas.drawCircle(
      Offset(w * 0.64 + armSwing * 0.4, h * 0.72),
      isSmall ? 3.5 : 4.5,
      Paint()..color = Colors.white,
    );

    canvas.restore();
  }

  void _drawWaterOverlay(Canvas canvas, double t) {
    // Rising air bubbles in water level
    final Paint bubblePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (int i = 0; i < 24; i++) {
      final double bx = ((i * 137 + t * 25) % (engine.camera.viewWidth + 60)) + engine.camera.x;
      final double by = (GamePhysics.worldHeight - ((i * 67 + t * 45) % GamePhysics.worldHeight));
      canvas.drawCircle(Offset(bx, by), 2.5 + (i % 3), bubblePaint);
    }
  }

  void _drawFireballs(Canvas canvas, double t) {
    for (final f in engine.fireballs) {
      if (!f.active) continue;
      final Color outer =
          f.fromBoss ? const Color(0xFFFF0055) : const Color(0xFFFF7B00);
      canvas.drawCircle(
        Offset(f.x, f.y),
        f.radius + 3,
        Paint()..color = outer.withValues(alpha: 0.35),
      );
      canvas.drawCircle(Offset(f.x, f.y), f.radius, Paint()..color = outer);
      canvas.drawCircle(
        Offset(f.x, f.y),
        f.radius * 0.5,
        Paint()..color = const Color(0xFFFFF3B0),
      );
    }
  }

  void _drawParticles(Canvas canvas) {
    for (final p in engine.particles) {
      final double alpha = (p.life / p.maxLife).clamp(0.0, 1.0);
      final Paint paint = Paint()..color = p.color.withValues(alpha: alpha);
      if (p.square) {
        canvas.drawRect(
          Rect.fromCenter(
              center: Offset(p.x, p.y), width: p.size, height: p.size),
          paint,
        );
      } else {
        canvas.drawCircle(Offset(p.x, p.y), p.size * 0.5, paint);
      }
    }
  }

  void _drawFloatingTexts(Canvas canvas) {
    for (final ft in engine.floatingTexts) {
      final double alpha = (ft.life / ft.maxLife).clamp(0.0, 1.0);
      final tp = TextPainter(
        text: TextSpan(
          text: ft.text,
          style: TextStyle(
            color: ft.color.withValues(alpha: alpha),
            fontSize: 13,
            fontWeight: FontWeight.w900,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: alpha * 0.8),
                offset: const Offset(1, 1),
                blurRadius: 2,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(ft.x - tp.width / 2, ft.y));
    }
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) => true;
}
