import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'component_type.dart';
import 'config.dart';
import 'glass_theme.dart';

/// A callback delivered from the native component.
@immutable
class NativeEvent {
  /// Creates an event. [time] defaults to now.
  NativeEvent({
    required this.component,
    required this.name,
    this.value,
    DateTime? time,
  }) : time = time ?? DateTime.now();

  /// Component id that emitted the event.
  final String component;

  /// Event name, e.g. `change`, `select`, `tap`, `presented`.
  final String name;

  /// Payload: `null`, `bool`, `num`, `String`, `List` or `Map`.
  final Object? value;

  /// When the event arrived in Dart.
  final DateTime time;

  /// [value] as a `bool`, or `null` if it is not one. Switches, checkboxes
  /// and toggles send `change(bool)`.
  bool? get boolValue => value is bool ? value as bool : null;

  /// [value] as a `double`, or `null` if it is not a number. Sliders,
  /// steppers and progress send `change(double)`.
  double? get doubleValue => value is num ? (value as num).toDouble() : null;

  /// [value] as an `int`, or `null` if it is not a number.
  int? get intValue => value is num ? (value as num).toInt() : null;

  /// [value] as a `String`, or `null` if it is not one. Menus, tabs and
  /// pickers send the chosen item id.
  String? get stringValue => value is String ? value as String : null;

  /// [value] as a `DateTime` (local time), or `null` if it is not a date.
  /// Date pickers send ISO-8601 text.
  DateTime? get dateValue =>
      value is String ? DateTime.tryParse(value as String)?.toLocal() : null;

  /// [value] as a map, or `null` if it is not one.
  Map<String, Object?>? get mapValue =>
      value is Map ? Map<String, Object?>.from(value as Map) : null;

  /// [value] as a list, or `null` if it is not one.
  List<Object?>? get listValue =>
      value is List ? List<Object?>.from(value as List) : null;

  /// Whether this is a `tap` event (buttons, rows, toolbar items).
  bool get isTap => name == 'tap';

  /// Whether this is a `change` event (controls and pickers).
  bool get isChange => name == 'change';

  /// Whether this is a `select` event (menus, lists).
  bool get isSelect => name == 'select';

  @override
  String toString() => 'NativeEvent($component.$name: $value)';
}

/// Controls one embedded native component.
///
/// Obtain it from [NativeComponent.onCreated], which fires once the native
/// view exists. Calls after the widget is disposed are ignored.
class NativeComponentController {
  NativeComponentController._(this._channel);

  final MethodChannel _channel;
  final _events = StreamController<NativeEvent>.broadcast();
  bool _disposed = false;

  /// Every event emitted by the native component.
  Stream<NativeEvent> get events => _events.stream;

  /// Performs the component's primary action (present, toggle, next…).
  /// See [NativeComponentType.triggerLabel].
  Future<void> trigger([Object? arguments]) => send('trigger', arguments);

  /// Restores the component's initial state where supported.
  Future<void> reset() => send('reset');

  /// Sends a named command. Custom components receive it in `onNativeCommand`.
  Future<void> send(String name, [Object? arguments]) async {
    if (_disposed) return;
    await _channel.invokeMethod<void>('command', {
      'name': name,
      'arguments': encodeNativeValue(arguments),
    });
  }

  /// Replaces the configuration. [NativeComponent] calls this automatically
  /// when its `config` changes.
  Future<void> update(NativeComponentConfig config) async {
    if (_disposed) return;
    await _channel.invokeMethod<void>('update', config.toMap());
  }

  void _dispose() {
    _disposed = true;
    _channel.setMethodCallHandler(null);
    _events.close();
  }
}

/// Embeds a native SwiftUI / UIKit component (iOS only).
///
/// ```dart
/// NativeComponent(
///   type: NativeComponentType.glassButton,
///   config: NativeComponentConfig(
///     title: 'Continue',
///     image: NativeImage.symbol('arrow.right'),
///     style: NativeStyle(tintColor: Colors.teal, cornerRadius: 20),
///   ),
///   onEvent: (event) => debugPrint('$event'),
/// )
/// ```
///
/// Changing [config] updates the native view in place, without recreating it.
///
/// It fills the space its parent gives it. Inside a `Column` or `ListView`,
/// which allow any height, it uses 400 points; wrap it in a `SizedBox` or
/// `Expanded` to choose. A [GlassTheme] above it supplies default styling.
class NativeComponent extends StatefulWidget {
  /// Shows a built-in component.
  NativeComponent({
    super.key,
    required NativeComponentType type,
    this.config = const NativeComponentConfig(),
    this.onEvent,
    this.onCreated,
    this.gestureRecognizers,
    this.fallback,
  }) : componentId = type.id;

  /// Shows a component registered from Swift with
  /// `NativeComponentRegistry.register(MyView.self)`.
  const NativeComponent.custom({
    super.key,
    required String id,
    this.config = const NativeComponentConfig(),
    this.onEvent,
    this.onCreated,
    this.gestureRecognizers,
    this.fallback,
  }) : componentId = id;

  /// Native identifier of the component.
  final String componentId;

  /// Content and appearance; changes are applied to the native view live.
  final NativeComponentConfig config;

  /// Called for every event the native component emits.
  final ValueChanged<NativeEvent>? onEvent;

  /// Called once the native view exists.
  final ValueChanged<NativeComponentController>? onCreated;

  /// Gestures the native view should win. Defaults to all gestures, which suits
  /// full-screen components; pass an empty set inside Flutter scroll views.
  final Set<Factory<OneSequenceGestureRecognizer>>? gestureRecognizers;

  /// Shown on platforms other than iOS.
  final Widget? fallback;

  /// The platform view type registered by the plugin.
  static const viewType = 'glassy_ui_ios/view';

  @override
  State<NativeComponent> createState() => _NativeComponentState();
}

class _NativeComponentState extends State<NativeComponent> {
  NativeComponentController? _controller;
  NativeComponentConfig? _source;
  NativeStyle? _theme;
  NativeComponentConfig? _sent;
  bool _hinted = false;

  @override
  void dispose() {
    _controller?._dispose();
    super.dispose();
  }

  void _onPlatformViewCreated(int id) {
    final controller = NativeComponentController._(
      MethodChannel('glassy_ui_ios/view_$id'),
    );
    controller._channel.setMethodCallHandler((call) async {
      if (call.method != 'onEvent') return;
      final args = Map<String, Object?>.from(call.arguments as Map);
      final event = NativeEvent(
        component: args['component'] as String? ?? widget.componentId,
        name: args['event'] as String? ?? '',
        value: args['value'],
      );
      if (!controller._events.isClosed) controller._events.add(event);
      widget.onEvent?.call(event);
    });
    _controller = controller;
    widget.onCreated?.call(controller);
  }

  NativeComponentConfig _themed(BuildContext context) {
    final theme = GlassTheme.of(context);
    final sent = _sent;
    if (sent != null &&
        identical(widget.config, _source) &&
        identical(theme, _theme)) {
      return sent;
    }
    final config = theme == null
        ? widget.config
        : widget.config.copyWith(style: widget.config.style.merge(theme));
    if (sent != null) _controller?.update(config);
    _source = widget.config;
    _theme = theme;
    return _sent = config;
  }

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != .iOS) {
      return widget.fallback ??
          Center(
            child: Padding(
              padding: const .all(16),
              child: Text(
                '"${widget.componentId}" is an iOS component. '
                'Pass fallback: to show something here on other platforms.',
                textAlign: .center,
              ),
            ),
          );
    }
    final config = _themed(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final view = _platformView(config);
        if (constraints.hasBoundedWidth && constraints.hasBoundedHeight) {
          return view;
        }
        if (kDebugMode && !_hinted) {
          _hinted = true;
          debugPrint(
            'glassy_ui_ios: NativeComponent "${widget.componentId}" is inside '
            'a widget that allows any size (Column, ListView, Row). Using '
            '400 points. Wrap it in SizedBox(height: …) or Expanded to choose.',
          );
        }
        return SizedBox(
          width: constraints.hasBoundedWidth ? null : 400,
          height: constraints.hasBoundedHeight ? null : 400,
          child: view,
        );
      },
    );
  }

  Widget _platformView(NativeComponentConfig config) {
    return UiKitView(
      viewType: NativeComponent.viewType,
      creationParams: {'id': widget.componentId, 'config': config.toMap()},
      creationParamsCodec: const StandardMessageCodec(),
      gestureRecognizers:
          widget.gestureRecognizers ??
          <Factory<OneSequenceGestureRecognizer>>{
            Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
          },
      onPlatformViewCreated: _onPlatformViewCreated,
    );
  }
}
