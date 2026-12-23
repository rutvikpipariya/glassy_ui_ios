import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../glass_theme.dart';
import '../native_component.dart';

/// Whether the native views are available on this platform.
bool get isNativePlatform => defaultTargetPlatform == .iOS;

/// Shared host for the `Glass…` widgets: shows the native control on iOS, at
/// a fixed size, with the app's [Theme] filled into [style]; shows [fallback]
/// everywhere else.
class GlassyView extends StatefulWidget {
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
    this.controlled = false,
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

  /// Whether the native control must always show `config.value`, like
  /// Flutter's own controls: if the app rebuilds without accepting a change,
  /// the control goes back.
  final bool controlled;

  @override
  State<GlassyView> createState() => _GlassyViewState();
}

class _GlassyViewState extends State<GlassyView> {
  NativeComponentController? _native;

  /// Value the user chose that the app has not answered yet.
  Object? _pending;

  @override
  void didUpdateWidget(GlassyView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final pending = _pending;
    if (pending == null) return;
    _pending = null;
    if (widget.config.value == pending) return;
    // After this frame, so the native side already has the new config.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _native?.send('resync');
    });
  }

  void _onEvent(NativeEvent event) {
    if (widget.controlled && event.isChange) _pending = event.value;
    widget.onEvent?.call(event);
  }

  @override
  Widget build(BuildContext context) {
    if (!isNativePlatform) return widget.fallback ?? const SizedBox.shrink();
    return FitBox(
      id: widget.id,
      width: widget.width,
      height: widget.height,
      fitWidth: widget.fitWidth,
      fitHeight: widget.fitHeight,
      child: NativeComponent.custom(
        id: widget.id,
        config: widget.config.copyWith(
          style: themedStyle(context, widget.style),
          enabled: widget.enabled && widget.config.enabled,
        ),
        onEvent: widget.enabled ? _onEvent : null,
        onCreated: (native) {
          _native = native;
          widget.onCreated?.call(native);
        },
        gestureRecognizers: widget.gestureRecognizers,
      ),
    );
  }
}

/// Sizes a native view, which can't measure itself. Unlike a `LayoutBuilder`
/// it also answers intrinsic size queries, so the widgets work inside
/// `IntrinsicHeight`, `IntrinsicWidth`, `Table` and dialogs.
class FitBox extends SingleChildRenderObjectWidget {
  /// Creates the box; [id] names the widget in debug tips.
  const FitBox({
    super.key,
    required this.id,
    required this.width,
    required this.height,
    this.fitWidth,
    this.fitHeight,
    required super.child,
  });

  /// Name used in debug tips.
  final String id;

  /// Fixed width; `null` takes the available width.
  final double? width;

  /// Fixed height; `null` takes the available height.
  final double? height;

  /// Width when the parent allows any width; `null` guesses 200 and says so.
  final double? fitWidth;

  /// Height when the parent allows any height; `null` guesses 200 and says so.
  final double? fitHeight;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderFitBox(this);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderFitBox renderObject,
  ) => renderObject.box = this;
}

/// Render object of [FitBox].
class RenderFitBox extends RenderProxyBox {
  /// Creates the render object.
  RenderFitBox(this._box);

  FitBox _box;

  /// The current configuration.
  // ignore: avoid_setters_without_getters
  set box(FitBox value) {
    final old = _box;
    _box = value;
    if (old.width != value.width ||
        old.height != value.height ||
        old.fitWidth != value.fitWidth ||
        old.fitHeight != value.fitHeight) {
      markNeedsLayout();
    }
  }

  double get _fitWidth => _box.fitWidth ?? 200;
  double get _fitHeight => _box.fitHeight ?? 200;
  double get _width => _box.width ?? _fitWidth;
  double get _height => _box.height ?? _fitHeight;

  Size _sizeFor(BoxConstraints constraints) => constraints.constrain(
    Size(
      _box.width ??
          (constraints.hasBoundedWidth ? constraints.maxWidth : _fitWidth),
      _box.height ??
          (constraints.hasBoundedHeight ? constraints.maxHeight : _fitHeight),
    ),
  );

  @override
  double computeMinIntrinsicWidth(double height) => _width;

  @override
  double computeMaxIntrinsicWidth(double height) => _width;

  @override
  double computeMinIntrinsicHeight(double width) => _height;

  @override
  double computeMaxIntrinsicHeight(double width) => _height;

  @override
  Size computeDryLayout(BoxConstraints constraints) => _sizeFor(constraints);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  void performLayout() {
    if (_box.width == null &&
        _box.fitWidth == null &&
        !constraints.hasBoundedWidth) {
      _hint(_box.id, 'width', _fitWidth, 'Row or a horizontal list');
    }
    if (_box.height == null &&
        _box.fitHeight == null &&
        !constraints.hasBoundedHeight) {
      _hint(_box.id, 'height', _fitHeight, 'Column or a ListView');
    }
    size = _sizeFor(constraints);
    child?.layout(BoxConstraints.tight(size));
  }
}

/// Gives a Material fallback that fills its parent a width to fill when the
/// parent allows any width (a `Row`), where it would otherwise fail.
Widget fitFallback(double width, Widget child) =>
    LimitedBox(maxWidth: width, child: child);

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
