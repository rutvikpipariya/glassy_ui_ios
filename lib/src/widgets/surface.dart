import 'package:material_ui/material_ui.dart';

import '../config.dart';
import 'glassy_view.dart';

/// Puts native glass behind any Flutter widget.
///
/// The surface takes the size of its [child] plus [padding]. The child stays
/// a Flutter widget, so it can hold anything, including buttons. Falls back
/// to a rounded Material surface.
///
/// Each surface is a platform view: use a few per screen, not one per row of
/// a long list.
///
/// ```dart
/// GlassSurface(
///   padding: const EdgeInsets.all(20),
///   onTap: openPlayer,
///   child: const Text('Now playing'),
/// )
/// ```
class GlassSurface extends StatelessWidget {
  /// Creates a glass surface behind [child].
  const GlassSurface({
    super.key,
    required this.child,
    this.padding = const .all(16),
    this.cornerRadius = 24,
    this.capsule = false,
    this.tint,
    this.onTap,
    this.style,
    this.fallback,
  });

  /// Content, drawn by Flutter on top of the glass.
  final Widget child;

  /// Space between the edge of the glass and [child].
  final EdgeInsetsGeometry padding;

  /// Corner radius of the glass. Ignored when [capsule] is true.
  final double cornerRadius;

  /// Fully round ends. With a square child this is a circle.
  final bool capsule;

  /// Color mixed into the glass; short for `NativeStyle.glassTint`.
  final Color? tint;

  /// Called when the surface is tapped.
  final VoidCallback? onTap;

  /// Appearance, for example `NativeStyle(glass: NativeGlass.clear)`.
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to a Material surface with
  /// the same [child], [padding], shape and [onTap].
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    if (!isNativePlatform) {
      final colors = Theme.of(context).colorScheme;
      return fallback ??
          Material(
            color: tint == null
                ? colors.surfaceContainerHigh
                : .alphaBlend(
                    tint!.withValues(alpha: 0.35),
                    colors.surfaceContainerHigh,
                  ),
            shape: capsule
                ? const StadiumBorder()
                : RoundedRectangleBorder(borderRadius: .circular(cornerRadius)),
            clipBehavior: .antiAlias,
            child: onTap == null
                ? content
                : InkWell(onTap: onTap, child: content),
          );
    }
    final surface = Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: GlassyView(
                id: 'glassy-surface',
                style: (style ?? const NativeStyle()).copyWith(glassTint: tint),
                fallback: null,
                config: NativeComponentConfig(
                  extra: {'capsule': capsule, 'radius': cornerRadius},
                ),
              ),
            ),
          ),
        ),
        content,
      ],
    );
    if (onTap == null) return surface;
    return Semantics(
      button: true,
      child: GestureDetector(behavior: .opaque, onTap: onTap, child: surface),
    );
  }
}
