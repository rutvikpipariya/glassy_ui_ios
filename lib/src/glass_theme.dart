import 'package:flutter/widgets.dart';

import 'config.dart';

/// Sets the default [NativeStyle] of every `Glass…` widget and
/// [NativeComponent] below it, so you style your app once.
///
/// A widget's own `style` still wins field by field. Without a tint here,
/// `Glass…` widgets use the app's `Theme` primary color.
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => GlassTheme(
///     style: const NativeStyle(
///       tintColor: Colors.teal,
///       fontDesign: NativeFontDesign.rounded,
///     ),
///     child: child!,
///   ),
///   home: const HomePage(),
/// )
/// ```
class GlassTheme extends InheritedWidget {
  /// Applies [style] to the widgets in [child].
  const GlassTheme({super.key, required this.style, required super.child});

  /// The default style.
  final NativeStyle style;

  /// The nearest [GlassTheme] style, or `null` if there is none.
  static NativeStyle? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassTheme>()?.style;

  @override
  bool updateShouldNotify(GlassTheme oldWidget) => style != oldWidget.style;
}
