import 'package:flutter/material.dart';

class ZikirmatikDevice extends StatelessWidget {
  final int style; // 1: Yuvarlak, 2: Oval, 3: Üstü Kalın Altı İnce Tally, 4: Kalp
  final Color bodyColor;
  final int count;
  final int target;
  final bool isMini;
  final bool isDark;
  final VoidCallback? onCountTap;
  final VoidCallback? onResetTap;
  final Animation<double>? countBtnScale;
  final Animation<double>? resetBtnScale;

  const ZikirmatikDevice({
    super.key,
    required this.style,
    required this.bodyColor,
    required this.count,
    this.target = 0,
    this.isMini = false,
    this.isDark = false,
    this.onCountTap,
    this.onResetTap,
    this.countBtnScale,
    this.resetBtnScale,
  });

  @override
  Widget build(BuildContext context) {
    if (isMini) {
      return SizedBox(
        width: 48,
        height: 56,
        child: FittedBox(
          fit: BoxFit.contain,
          child: _buildDevice(context, miniMode: true),
        ),
      );
    }
    return _buildDevice(context, miniMode: false);
  }

  Widget _buildDevice(BuildContext context, {required bool miniMode}) {
    switch (style) {
      case 1:
        return _buildStyle1Circle(context, miniMode);
      case 3:
        return _buildStyle3TaperedTally(context, miniMode);
      case 4:
        return _buildStyle4Heart(context, miniMode);
      case 2:
      default:
        return _buildStyle2ModernOval(context, miniMode);
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // STİL 1: Sade Minimalist Yuvarlak
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildStyle1Circle(BuildContext context, bool miniMode) {
    final double progress = target > 0 ? (count / target).clamp(0.0, 1.0) : 0.0;
    final bool isCompleted = target > 0 && count >= target;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: miniMode ? null : onCountTap,
          child: ScaleTransition(
            scale: countBtnScale ?? const AlwaysStoppedAnimation(1.0),
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: bodyColor.withValues(alpha: isDark ? 0.15 : 0.1),
                border: Border.all(
                  color: bodyColor.withValues(alpha: 0.4),
                  width: 3.5,
                ),
                boxShadow: miniMode
                    ? null
                    : [
                        BoxShadow(
                          color: bodyColor.withValues(alpha: isDark ? 0.25 : 0.2),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (target > 0)
                    SizedBox(
                      width: 226,
                      height: 226,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 6,
                        backgroundColor: bodyColor.withValues(alpha: 0.12),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isCompleted ? const Color(0xFF00BFA6) : bodyColor,
                        ),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 62,
                          fontWeight: FontWeight.w300,
                          letterSpacing: -2,
                          color: isDark ? Colors.white : const Color(0xFF1E1E2A),
                        ),
                      ),
                      if (target > 0)
                        Text(
                          '$count / $target',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: bodyColor,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (!miniMode && onResetTap != null) ...[
          const SizedBox(height: 14),
          GestureDetector(
            onTap: onResetTap,
            child: ScaleTransition(
              scale: resetBtnScale ?? const AlwaysStoppedAnimation(1.0),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.05),
                ),
                child: Icon(
                  Icons.refresh_rounded,
                  size: 20,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // STİL 2: Modern Oval Parmak Zikirmatik
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildStyle2ModernOval(BuildContext context, bool miniMode) {
    final countStr = count.toString().padLeft(5, '0');

    return Container(
      width: 250,
      height: 295,
      decoration: BoxDecoration(
        color: bodyColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(60),
          topRight: Radius.circular(60),
          bottomLeft: Radius.circular(75),
          bottomRight: Radius.circular(75),
        ),
        boxShadow: miniMode
            ? null
            : [
                BoxShadow(
                  color: bodyColor.withValues(alpha: isDark ? 0.35 : 0.28),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF14141A) : const Color(0xFF1A1C24),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(42),
            topRight: Radius.circular(42),
            bottomLeft: Radius.circular(55),
            bottomRight: Radius.circular(55),
          ),
          border: Border.all(
            color: Colors.black.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Modern Monokrom LCD Ekran
            Container(
              height: 66,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF222530) : const Color(0xFFE2E6EE),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? const Color(0xFF2E3240) : const Color(0xFFCCD1DE),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Stack(
                alignment: Alignment.centerRight,
                children: [
                  Text(
                    '88888',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 4,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.black.withValues(alpha: 0.06),
                    ),
                  ),
                  Text(
                    countStr,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                      color: isDark ? Colors.white : const Color(0xFF181A22),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Sol Küçük Buton (Reset)
            Row(
              children: [
                GestureDetector(
                  onTap: miniMode ? null : onResetTap,
                  child: ScaleTransition(
                    scale: resetBtnScale ?? const AlwaysStoppedAnimation(1.0),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: bodyColor,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.refresh_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const Spacer(),

            // Büyük Sayma Butonu
            GestureDetector(
              onTap: miniMode ? null : onCountTap,
              child: ScaleTransition(
                scale: countBtnScale ?? const AlwaysStoppedAnimation(1.0),
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: bodyColor,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.35),
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 66,
                      height: 66,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.1),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // STİL 3: Klasik Tally Sayaç (Görseldeki gibi: YUKARISI KALIN / ALTI İNCE)
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildStyle3TaperedTally(BuildContext context, bool miniMode) {
    final countStr = count.toString().padLeft(5, '0');

    return CustomPaint(
      painter: _TaperedTallyBodyPainter(
        bodyColor: bodyColor,
        shadowColor: isDark ? Colors.black54 : Colors.black26,
        hasShadow: !miniMode,
      ),
      child: Container(
        width: 250,
        height: 300,
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
        child: Column(
          children: [
            // Üst Geniş Koyu Ekran Alanı
            Container(
              height: 80,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF14161E),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.black.withValues(alpha: 0.5),
                  width: 2,
                ),
              ),
              padding: const EdgeInsets.all(7),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF222634) : const Color(0xFFE4E8F0),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    Text(
                      '88888',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 4,
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.black.withValues(alpha: 0.06),
                      ),
                    ),
                    Text(
                      countStr,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                        color: isDark ? Colors.white : const Color(0xFF161822),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Sağ Üst Çapraz Metalik Minik Reset Butonu
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: miniMode ? null : onResetTap,
                  child: ScaleTransition(
                    scale: resetBtnScale ?? const AlwaysStoppedAnimation(1.0),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFFFFFFF),
                            Color(0xFFD4D8E0),
                            Color(0xFFA0A5B2),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.refresh_rounded,
                          size: 14,
                          color: Color(0xFF333842),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ),

            const Spacer(),

            // Alt Kısımda Parlak Gümüş / Metalik Büyük Buton
            GestureDetector(
              onTap: miniMode ? null : onCountTap,
              child: ScaleTransition(
                scale: countBtnScale ?? const AlwaysStoppedAnimation(1.0),
                child: Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      center: Alignment(-0.2, -0.2),
                      colors: [
                        Color(0xFFFFFFFF),
                        Color(0xFFE6E9F0),
                        Color(0xFFB0B5C2),
                        Color(0xFF888E9E),
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.8),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const RadialGradient(
                          center: Alignment(0.2, 0.2),
                          colors: [
                            Color(0xFFD6DAE4),
                            Color(0xFFAEB4C4),
                            Color(0xFF8A90A0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // STİL 4: Sevimli Kalp Zikirmatik (Heart Shape)
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildStyle4Heart(BuildContext context, bool miniMode) {
    final countStr = count.toString().padLeft(5, '0');

    return CustomPaint(
      painter: _HeartBodyPainter(
        bodyColor: bodyColor,
        shadowColor: isDark ? Colors.black54 : Colors.black26,
        hasShadow: !miniMode,
      ),
      child: Container(
        width: 270,
        height: 270,
        padding: const EdgeInsets.fromLTRB(26, 32, 26, 20),
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Kalbin Üst Tarafındaki Kavisli Ekran
            Container(
              height: 58,
              width: 170,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B1D28) : const Color(0xFF1E212B),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF262B3A) : const Color(0xFFE6EAF2),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  countStr,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                    color: isDark ? Colors.white : const Color(0xFF161822),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Sol / Sağ Mini Reset Butonu
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: miniMode ? null : onResetTap,
                  child: ScaleTransition(
                    scale: resetBtnScale ?? const AlwaysStoppedAnimation(1.0),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.25),
                        border: Border.all(color: Colors.white70, width: 1),
                      ),
                      child: const Center(
                        child: Icon(Icons.refresh_rounded, size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const Spacer(),

            // Kalbin Merkezindeki Büyük Sayma Butonu
            GestureDetector(
              onTap: miniMode ? null : onCountTap,
              child: ScaleTransition(
                scale: countBtnScale ?? const AlwaysStoppedAnimation(1.0),
                child: Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.25),
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.favorite_rounded,
                      size: 38,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STİL 3 İÇİN ÖZEL ÇİZİCİ: Üstü Geniş / Altı İnce Konik Ergonomik Gövde
// ─────────────────────────────────────────────────────────────────────────────
class _TaperedTallyBodyPainter extends CustomPainter {
  final Color bodyColor;
  final Color shadowColor;
  final bool hasShadow;

  _TaperedTallyBodyPainter({
    required this.bodyColor,
    required this.shadowColor,
    required this.hasShadow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Üst geniş (~w), alt dar (~0.76 * w) ergonomik tally gövdesi
    final path = Path();
    path.moveTo(w * 0.22, 0);
    // Üst kenar kavisi
    path.lineTo(w * 0.78, 0);
    path.quadraticBezierTo(w, 0, w, h * 0.22);
    // Sağ kenar daralma kavisi (üstten alta daralan ergonomik bel)
    path.cubicTo(w * 0.98, h * 0.45, w * 0.88, h * 0.75, w * 0.84, h * 0.85);
    // Alt sağ köşe
    path.quadraticBezierTo(w * 0.82, h, w * 0.60, h);
    // Alt kenar
    path.lineTo(w * 0.40, h);
    // Alt sol köşe
    path.quadraticBezierTo(w * 0.18, h, w * 0.16, h * 0.85);
    // Sol kenar daralma kavisi
    path.cubicTo(w * 0.12, h * 0.75, w * 0.02, h * 0.45, 0, h * 0.22);
    // Sol üst köşe
    path.quadraticBezierTo(0, 0, w * 0.22, 0);
    path.close();

    if (hasShadow) {
      final shadowPaint = Paint()
        ..color = shadowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
      canvas.drawPath(path.shift(const Offset(0, 8)), shadowPaint);
    }

    // Gövde dolgusu
    final bodyPaint = Paint()
      ..color = bodyColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, bodyPaint);

    // İnce kenar çizgisi (vurgu)
    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _TaperedTallyBodyPainter oldDelegate) =>
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.shadowColor != shadowColor ||
      oldDelegate.hasShadow != hasShadow;
}

// ─────────────────────────────────────────────────────────────────────────────
// STİL 4 İÇİN ÖZEL ÇİZİCİ: Kalp Şekilli Gövde
// ─────────────────────────────────────────────────────────────────────────────
class _HeartBodyPainter extends CustomPainter {
  final Color bodyColor;
  final Color shadowColor;
  final bool hasShadow;

  _HeartBodyPainter({
    required this.bodyColor,
    required this.shadowColor,
    required this.hasShadow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path();
    path.moveTo(w * 0.5, h * 0.24);
    // Sol lob
    path.cubicTo(w * 0.42, 0, 0, 0, 0, h * 0.38);
    path.cubicTo(0, h * 0.65, w * 0.32, h * 0.85, w * 0.5, h);
    // Sağ lob
    path.cubicTo(w * 0.68, h * 0.85, w, h * 0.65, w, h * 0.38);
    path.cubicTo(w, 0, w * 0.58, 0, w * 0.5, h * 0.24);
    path.close();

    if (hasShadow) {
      final shadowPaint = Paint()
        ..color = shadowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
      canvas.drawPath(path.shift(const Offset(0, 8)), shadowPaint);
    }

    final bodyPaint = Paint()
      ..color = bodyColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, bodyPaint);

    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _HeartBodyPainter oldDelegate) =>
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.shadowColor != shadowColor ||
      oldDelegate.hasShadow != hasShadow;
}
