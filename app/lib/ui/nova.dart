import 'package:material_ui/material_ui.dart';

/// NOVA VPN's visual identity: Liquid Glass on a midnight navy ground.
///
/// Dark glass panels with controlled transparency, a subtle top
/// reflection, soft corners and natural shadows. The palette is
/// Midnight Black, Glass Navy, Electric Blue, Ice Cyan and Violet.
/// Purely visual: no behavior lives here.
abstract final class NovaColors {
  /// Midnight Black: the app's ground.
  static const midnight = Color(0xFF080D18);

  /// Glass Navy: the panels' base.
  static const glassNavy = Color(0xFF151E30);

  /// Electric Blue: the primary action and the connected glow.
  static const electricBlue = Color(0xFF258BFF);

  /// Ice Cyan: the accent for connected states and highlights.
  static const iceCyan = Color(0xFF65C7FF);

  /// Violet: the secondary accent (upload, soft lights).
  static const violet = Color(0xFF9B8CFF);

  /// Primary text on the midnight ground.
  static const textPrimary = Color(0xFFF2F8FF);

  /// Secondary text on the midnight ground.
  static const textMuted = Color(0xFF9FB3C8);

  /// The glass border's hue; its alpha comes from the scheme.
  static const borderHue = Color(0xFF65C7FF);
}

/// A Liquid Glass decoration for [scheme]: the glass navy fill with a
/// faint diagonal sheen, a hairline ice border and a soft shadow.
/// [dark] picks the shadow's weight; on a light ground the fill is the
/// scheme's surface instead, so the panel stays readable.
BoxDecoration novaGlassDecoration(
  ColorScheme scheme, {
  required bool dark,
  double radius = 20,
}) => BoxDecoration(
  borderRadius: BorderRadius.circular(radius),
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.white.withValues(alpha: dark ? 0.055 : 0.35),
      Colors.white.withValues(alpha: 0),
      Colors.black.withValues(alpha: dark ? 0.14 : 0.03),
    ],
    stops: const [0, 0.42, 1],
  ),
  color: dark ? NovaColors.glassNavy.withValues(alpha: 0.78) : scheme.surface,
  border: Border.all(
    color: dark
        ? NovaColors.borderHue.withValues(alpha: 0.18)
        : scheme.outlineVariant,
  ),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withValues(alpha: dark ? 0.32 : 0.10),
      blurRadius: dark ? 24 : 16,
      offset: const Offset(0, 8),
    ),
  ],
);

/// A frosted glass panel: [novaGlassDecoration] with a hairline
/// reflection along its top edge, and an ink ripple when [onTap] is set.
/// The layout is the child's own; this only dresses it.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 20,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final content = Stack(
      children: [
        Padding(padding: padding, child: child),
        // The reflection: a fading light along the top edge.
        PositionedDirectional(
          start: radius,
          end: radius,
          top: 0,
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withValues(alpha: 0),
                  Colors.white.withValues(alpha: dark ? 0.16 : 0.5),
                  Colors.white.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
    final borderRadius = BorderRadius.circular(radius);
    // Always provide a Material ancestor: rows inside a card use ListTile
    // and InkWell, even when the card itself is not tappable. Keep the
    // Material inside the clip so ink remains visible, while the outer
    // decoration retains the glass shadow beyond the rounded corners.
    return DecoratedBox(
      decoration: novaGlassDecoration(
        theme.colorScheme,
        dark: dark,
        radius: radius,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Material(
          type: MaterialType.transparency,
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          child: onTap == null
              ? content
              : InkWell(onTap: onTap, child: content),
        ),
      ),
    );
  }
}

/// The NOVA ground behind a page: a midnight gradient with two soft
/// lights, electric blue above and violet below, and [child] over them.
/// Light mode keeps the same accents on a pale ground. The lights are
/// static; nothing here animates.
class NovaBackground extends StatelessWidget {
  const NovaBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF0E1830), NovaColors.midnight]
              : const [Color(0xFFEAF2FF), Color(0xFFF7FAFD)],
        ),
      ),
      child: Stack(
        children: [
          if (dark) ...[
            Positioned(
              top: -160,
              left: -120,
              child: _NovaGlow(color: NovaColors.electricBlue, size: 420),
            ),
            Positioned(
              bottom: -140,
              right: -120,
              child: _NovaGlow(color: NovaColors.violet, size: 380),
            ),
          ],
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _NovaGlow extends StatelessWidget {
  const _NovaGlow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [color.withValues(alpha: 0.16), color.withValues(alpha: 0)],
      ),
    ),
  );
}
