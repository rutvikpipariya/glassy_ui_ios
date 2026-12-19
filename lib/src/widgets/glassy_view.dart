import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../glass_theme.dart';
import '../native_component.dart';

/// Whether the native views are available on this platform.
bool get isNativePlatform => defaultTargetPlatform == .iOS;

/// Shared host for the `Glass…` widgets: shows the native control on iOS, at
/// a fixed size, with the app's [Theme] filled into [style]; shows [fallback]
/// everywhere else.
class GlassyView extends StatelessWidget {
  /// Creates the host for the native component registered as [id].
  const GlassyView({
    super.key,
    required this.id,
    required this.config,
    required this.fallback,
    this.style,
    this.width,
    this.height,
    this.fitWidth,
    this.fitHeight,
    this.enabled = true,
    this.onEvent,
    this.onCreated,
    this.gestureRecognizers = const {},
  });

  /// Native component id (`glassy-…`).
  final String id;

  /// Content; its style is replaced by the themed [style].
  final NativeComponentConfig config;

  /// Shown on platforms other than iOS.
  final Widget? fallback;

  /// Appearance before theming.
  final NativeStyle? style;

  /// Fixed width; `null` takes the available width.
  final double? width;

  /// Fixed height; `null` takes the available height.
  final double? height;

  /// Width used when [width] is `null` and the parent gives unlimited width
  /// (a `Row`, a horizontal list). Defaults to 200.
  final double? fitWidth;

  /// Height used when [height] is `null` and the parent gives unlimited
  /// height (a `Column`, a `ListView`). Defaults to 200.
  final double? fitHeight;

  /// Whether the control accepts touches; disabled controls are dimmed.
  final bool enabled;

  /// Events from the native control.
  final ValueChanged<NativeEvent>? onEvent;

  /// Called once the native view exists.
  final ValueChanged<NativeComponentController>? onCreated;

  /// Gestures the native view claims. Empty by default: it gets taps, while
  /// drags still scroll a surrounding Flutter list.
  final Set<Factory<OneSequenceGestureRecognizer>> gestureRecognizers;

  @override
  Widget build(BuildContext context) {
    if (!isNativePlatform) return fallback ?? const SizedBox.shrink();
    final view = NativeComponent.custom(
      id: id,
      config: config.copyWith(
        style: themedStyle(context, style),
        enabled: enabled && config.enabled,
      ),
      onEvent: enabled ? onEvent : null,
      onCreated: onCreated,
      gestureRecognizers: gestureRecognizers,
    );
    if (width != null && height != null) {
      return SizedBox(width: width, height: height, child: view);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        var w = width;
        var h = height;
        if (w == null && !constraints.hasBoundedWidth) {
          w = fitWidth ?? 200;
          _hint(id, 'width', w, 'Row or a horizontal list');
        }
        if (h == null && !constraints.hasBoundedHeight) {
          h = fitHeight ?? 200;
          _hint(id, 'height', h, 'Column or a ListView');
        }
        return SizedBox(width: w, height: h, child: view);
      },
    );
  }
}

final _hinted = <String>{};

void _hint(String id, String side, double size, String parent) {
  if (!kDebugMode || !_hinted.add('$id-$side')) return;
  debugPrint(
    'glassy_ui_ios: "$id" has no $side and is inside a $parent, which '
    'allows any $side. Using ${size.round()}. Pass `$side:` to choose one, '
    'or wrap the widget in Expanded / SizedBox.',
  );
}

/// Width of [text] in the iOS body font (17 pt), scaled like the app's text.
double textWidth(BuildContext context, String? text, {double fontSize = 17}) {
  if (text == null || text.isEmpty) return 0;
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(fontSize: fontSize, fontWeight: .w500),
    ),
    textDirection: .ltr,
    textScaler: MediaQuery.maybeTextScalerOf(context) ?? .noScaling,
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width.ceilToDouble();
}

/// Asserts in debug mode that [index] points into [items], with a message
/// that says how to fix it.
void debugCheckIndex(String widget, int index, int length) {
  assert(
    length > 0,
    '$widget needs at least one item. Pass items: NativeItem.texts([...]).',
  );
  assert(
    index >= 0 && index < length,
    '$widget: selectedIndex is $index, but there are only $length items '
    '(valid indexes are 0 to ${length - 1}).',
  );
}

/// Asserts in debug mode that [min] is below [max].
void debugCheckRange(String widget, double min, double max) {
  assert(min < max, '$widget: min ($min) must be smaller than max ($max).');
}

/// Gives every drag to the native view (wheels, calendars).
final allGestures = <Factory<OneSequenceGestureRecognizer>>{
  Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
};

/// Gives horizontal drags to the native view (sliders).
final horizontalDrags = <Factory<OneSequenceGestureRecognizer>>{
  Factory<OneSequenceGestureRecognizer>(HorizontalDragGestureRecognizer.new),
};

/// Fills in what a native view cannot read from Flutter: the app's
/// brightness (glass would otherwise guess from the empty view behind it) and
/// the theme's primary color as the tint.
NativeStyle themedStyle(BuildContext context, NativeStyle? style) {
  final theme = Theme.of(context);
  final base = (style ?? const NativeStyle()).merge(GlassTheme.of(context));
  return base.copyWith(
    tintColor: base.tintColor ?? theme.colorScheme.primary,
    colorScheme:
        base.colorScheme ??
        (theme.brightness == .dark
            ? NativeColorScheme.dark
            : NativeColorScheme.light),
    boldText: base.boldText ?? MediaQuery.maybeBoldTextOf(context),
  );
}

/// [items] with their index as id, so selections map back to an index even
/// when titles repeat.
List<NativeItem> indexedItems(List<NativeItem> items) => [
  for (var i = 0; i < items.length; i++)
    NativeItem(
      id: '$i',
      title: items[i].title,
      subtitle: items[i].subtitle,
      image: items[i].image,
      symbol: items[i].symbol,
      role: items[i].role,
      badge: items[i].badge,
      selected: items[i].selected,
      enabled: items[i].enabled,
      children: items[i].children,
    ),
];

/// Index sent back by a control built from [indexedItems].
int? indexOf(NativeEvent event) =>
    event.value is String ? .tryParse(event.value as String) : null;
