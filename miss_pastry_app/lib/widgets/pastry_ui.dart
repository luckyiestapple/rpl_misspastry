import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// AppBar seragam untuk seluruh halaman Miss Pastry (dashboard maupun sub-halaman).
class PastryAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final bool showBrandIcon;
  final Widget? leading;
  final List<Widget>? actions;

  const PastryAppBar({
    super.key,
    required this.title,
    required this.subtitle,
    this.showBrandIcon = false,
    this.leading,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);
    final effectiveLeading = leading ??
        (canPop
            ? IconButton(
                tooltip: 'Kembali',
                icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
                onPressed: () => Navigator.maybePop(context),
              )
            : null);

    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: effectiveLeading,
      titleSpacing: (showBrandIcon && effectiveLeading == null) ? 16 : 4,
      title: Row(
        children: [
          if (showBrandIcon) ...[
            const MissPastryLogo(size: 38, showText: false),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: title == 'Miss Pastry'
                      ? AppTheme.logoScript(
                          fontSize: 17,
                          color: AppColors.logoInk,
                        )
                      : const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textBrown,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: actions,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: AppColors.border,
        ),
      ),
    );
  }
}

/// Kartu hero bergaya bakery artisanal dengan gradasi hangat yang tetap selaras dengan tema Figma.
class PastryHeroBanner extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget? trailing;
  final List<Color>? gradientColors;

  const PastryHeroBanner({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.icon = Icons.bakery_dining,
    this.trailing,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors ??
        const [
          AppColors.primary,
          AppColors.espresso,
        ];
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -24,
            top: -24,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            right: 22,
            bottom: -30,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.logoCream.withValues(alpha: 0.18),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          eyebrow.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            letterSpacing: 1.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        title,
                        style: AppTheme.editorialDisplay(
                          fontSize: 20,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                trailing ??
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Icon(icon, size: 28, color: Colors.white),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PastrySectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const PastrySectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textBrown,
                  ),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Logo resmi Miss Pastry "Rumah kue" sesuai identitas merek owner:
/// lingkaran cream hangat (#F5DFB5) dengan ilustrasi pie mengepul dan tipografi brush script.
class MissPastryLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const MissPastryLogo({
    super.key,
    this.size = 136,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.logoCream,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: 0.45),
          width: showText ? 2 : 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.logoInk.withValues(alpha: 0.12),
            blurRadius: showText ? 16 : 6,
            offset: Offset(0, showText ? 6 : 2),
          ),
        ],
      ),
      child: showText
          ? Padding(
              padding: EdgeInsets.symmetric(
                horizontal: size * 0.08,
                vertical: size * 0.11,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: size * 0.44,
                    height: size * 0.34,
                    child: CustomPaint(
                      painter: _MissPastryPiePainter(
                        color: AppColors.logoInk,
                        strokeWidth: size * 0.017,
                      ),
                    ),
                  ),
                  SizedBox(height: size * 0.02),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Miss Pastry',
                      style: AppTheme.logoScript(
                        fontSize: size * 0.165,
                        color: AppColors.logoInk,
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0.32, 0),
                    child: Text(
                      'Rumah kue',
                      style: TextStyle(
                        fontSize: size * 0.082,
                        fontWeight: FontWeight.w700,
                        color: AppColors.logoInk,
                        height: 0.95,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : Center(
              child: SizedBox(
                width: size * 0.64,
                height: size * 0.56,
                child: CustomPaint(
                  painter: _MissPastryPiePainter(
                    color: AppColors.logoInk,
                    strokeWidth: (size * 0.045).clamp(1.2, 2.2),
                  ),
                ),
              ),
            ),
    );
  }
}

class _MissPastryPiePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const _MissPastryPiePainter({
    required this.color,
    this.strokeWidth = 2.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // 3 garis uap hangat bergelombang di atas pie
    for (final xRatio in [0.39, 0.50, 0.61]) {
      final sx = w * xRatio;
      final steam = Path()
        ..moveTo(sx, h * 0.32)
        ..cubicTo(
          sx - w * 0.04,
          h * 0.23,
          sx + w * 0.04,
          h * 0.15,
          sx,
          h * 0.05,
        );
      canvas.drawPath(steam, paint);
    }

    // Kubah atas pie
    final dome = Path()
      ..moveTo(w * 0.16, h * 0.62)
      ..quadraticBezierTo(w * 0.50, h * 0.31, w * 0.84, h * 0.62);
    canvas.drawPath(dome, paint);

    // 3 garis ventilasi kecil di kubah pie
    for (final vx in [0.43, 0.50, 0.57]) {
      canvas.drawLine(
        Offset(w * vx, h * 0.52),
        Offset(w * (vx + 0.03), h * 0.47),
        paint,
      );
    }

    // Pinggiran pastry bergelombang (scalloped rim)
    final rim = Path()
      ..moveTo(w * 0.12, h * 0.64)
      ..quadraticBezierTo(w * 0.16, h * 0.57, w * 0.25, h * 0.64)
      ..quadraticBezierTo(w * 0.34, h * 0.72, w * 0.44, h * 0.66)
      ..quadraticBezierTo(w * 0.52, h * 0.72, w * 0.62, h * 0.65)
      ..quadraticBezierTo(w * 0.72, h * 0.71, w * 0.80, h * 0.64)
      ..quadraticBezierTo(w * 0.86, h * 0.58, w * 0.88, h * 0.64)
      ..quadraticBezierTo(w * 0.88, h * 0.72, w * 0.81, h * 0.73);
    canvas.drawPath(rim, paint);

    // Pinggiran kiri penutup ke mangkuk pie
    final leftLip = Path()
      ..moveTo(w * 0.12, h * 0.64)
      ..quadraticBezierTo(w * 0.10, h * 0.71, w * 0.18, h * 0.73);
    canvas.drawPath(leftLip, paint);

    // Mangkuk / loyang pie di bagian bawah
    final dish = Path()
      ..moveTo(w * 0.18, h * 0.73)
      ..lineTo(w * 0.26, h * 0.88)
      ..quadraticBezierTo(w * 0.28, h * 0.92, w * 0.34, h * 0.92)
      ..lineTo(w * 0.66, h * 0.92)
      ..quadraticBezierTo(w * 0.72, h * 0.92, w * 0.74, h * 0.88)
      ..lineTo(w * 0.82, h * 0.73);
    canvas.drawPath(dish, paint);
  }

  @override
  bool shouldRepaint(covariant _MissPastryPiePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}
