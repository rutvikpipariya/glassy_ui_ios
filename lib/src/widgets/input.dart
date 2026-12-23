import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../native_component.dart';
import '../native_pickers.dart';
import 'glassy_view.dart';

/// Reads, sets, clears or focuses a [GlassTextField] or [GlassSearchBar].
///
/// ```dart
/// final name = GlassTextFieldController(text: 'Sam');
///
/// GlassTextField(controller: name);
///
/// save(name.text);  // read what the user typed
/// name.text = '';   // or change it
/// ```
class GlassTextFieldController {
  /// Creates a controller; pass it to one text field or search bar.
  ///
  /// With a [text] (it may be empty) the controller owns the text: the field
  /// starts with it and keeps what was typed when a list scrolls it away.
  GlassTextFieldController({String? text})
    : _owned = text != null,
      _fallback = TextEditingController(text: text);

  NativeComponentController? _native;
  final TextEditingController _fallback;
  final _focus = FocusNode();
  bool _owned;

  /// The current text. Setting it does not call `onChanged`.
  String get text => _fallback.text;

  set text(String value) {
    _owned = true;
    _fallback.text = value;
    _native?.send('setText', value);
  }

  /// Whether the field is being edited.
  bool get hasFocus => _focus.hasFocus;

  /// Moves to the next field. iOS ends editing before it reports the return
  /// key, so this field may have to be the current one again first.
  void _next() {
    if (!_focus.hasFocus) _focus.requestFocus();
    _focus.nextFocus();
  }

  void _typed(String value) {
    if (value != _fallback.text) _fallback.text = value;
  }

  /// Clears the text (and reports `''` through `onChanged`).
  Future<void> clear() async {
    _fallback.clear();
    await _native?.send('clear');
  }

  /// Shows the keyboard.
  Future<void> focus() async => _focus.requestFocus();

  /// Hides the keyboard.
  Future<void> unfocus() async => _focus.unfocus();

  /// Releases the fallback resources.
  void dispose() {
    _fallback.dispose();
    _focus.dispose();
  }
}

/// Connects a native field to Flutter's focus, so `unfocus()`, moving to the
/// next field and scrolling above the keyboard work as with a `TextField`.
class _NativeFocus extends StatefulWidget {
  const _NativeFocus({
    super.key,
    required this.controller,
    required this.builder,
  });

  final GlassTextFieldController controller;
  final Widget Function(ValueChanged<NativeEvent> onEvent) builder;

  @override
  State<_NativeFocus> createState() => _NativeFocusState();
}

class _NativeFocusState extends State<_NativeFocus>
    with WidgetsBindingObserver {
  bool _nativeFocused = false;

  void _onEvent(NativeEvent event) {
    if (event.isChange) widget.controller._typed(event.stringValue ?? '');
    if (event.name != 'focus') return;
    final focused = _nativeFocused = event.boolValue ?? false;
    final node = widget.controller._focus;
    if (focused) {
      if (!node.hasFocus) node.requestFocus();
      _scrollAboveKeyboard();
    } else if (node.hasFocus && node.enclosingScope?.focusedChild == node) {
      // Not when Flutter is already moving on to another field.
      node.unfocus();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Follows the keyboard while it opens: iOS closes it again if the field
  /// leaves the visible area.
  @override
  void didChangeMetrics() {
    if (_nativeFocused) _scrollAboveKeyboard();
  }

  void _scrollAboveKeyboard() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_nativeFocused) return;
      Scrollable.ensureVisible(context, alignmentPolicy: .keepVisibleAtEnd);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!isNativePlatform) return widget.builder(_onEvent);
    return Focus(
      focusNode: widget.controller._focus,
      descendantsAreTraversable: false,
      onFocusChange: (focused) {
        if (focused == _nativeFocused) return;
        // A Flutter text field takes the keyboard over by itself; closing it
        // here would close it for that field too.
        final next = FocusManager.instance.primaryFocus?.context;
        if (!focused &&
            next?.findAncestorWidgetOfExactType<EditableText>() != null) {
          return;
        }
        widget.controller._native?.send(focused ? 'focus' : 'unfocus');
      },
      child: widget.builder(_onEvent),
    );
  }
}

/// Keyboard shown by a [GlassTextField].
enum GlassKeyboardType {
  /// Regular text.
  text,

  /// Email address.
  email,

  /// Decimal number pad.
  number,

  /// Phone pad.
  phone,

  /// URL.
  url,
}

/// A native text field in a glass rounded rectangle: single line, secure
/// ([obscureText]) or [multiline]. Falls back to a Material `TextField`.
///
/// ```dart
/// GlassTextField(
///   placeholder: 'Email',
///   keyboardType: GlassKeyboardType.email,
///   onChanged: (text) => email = text,
///   onSubmitted: (_) => submit(),
/// )
/// ```
class GlassTextField extends StatefulWidget {
  /// Creates a text field.
  const GlassTextField({
    super.key,
    this.placeholder,
    this.initialValue,
    this.onChanged,
    this.onSubmitted,
    this.controller,
    this.obscureText = false,
    this.multiline = false,
    this.keyboardType = .text,
    this.enabled = true,
    this.width,
    this.height,
    this.style,
    this.fallback,
    this.autofocus = false,
    this.textInputAction,
  });

  /// Hint shown while empty.
  final String? placeholder;

  /// Text when the field appears.
  final String? initialValue;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the user presses return.
  final ValueChanged<String>? onSubmitted;

  /// Reads or sets the text, and shows or hides the keyboard.
  final GlassTextFieldController? controller;

  /// Hide the text (passwords).
  final bool obscureText;

  /// Grow to several lines.
  final bool multiline;

  /// Keyboard layout.
  final GlassKeyboardType keyboardType;

  /// Whether the field can be edited; disabled fields are dimmed.
  final bool enabled;

  /// Width of the native view; defaults to the available width.
  final double? width;

  /// Height of the native view; defaults to 52 (120 when [multiline]).
  final double? height;

  /// Appearance. `cornerRadius` shapes the glass.
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to a Material `TextField`.
  final Widget? fallback;

  /// Shows the keyboard as soon as the field appears.
  final bool autofocus;

  /// Return key of the keyboard, e.g. [TextInputAction.next], which also moves
  /// to the next field. `null` keeps the system's.
  final TextInputAction? textInputAction;

  @override
  State<GlassTextField> createState() => _GlassTextFieldState();
}

class _GlassTextFieldState extends State<GlassTextField> {
  late final _ownController = widget.controller == null
      ? GlassTextFieldController()
      : null;

  GlassTextFieldController get _controller =>
      widget.controller ?? _ownController!;

  /// Text the native field starts with; later changes are sent as commands.
  late final String _startText = _controller.text;

  @override
  void initState() {
    super.initState();
    if (!_controller._owned) {
      _controller._fallback.text = widget.initialValue ?? '';
    }
  }

  @override
  void dispose() {
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = widget.textInputAction;
    return _NativeFocus(
      key: ObjectKey(_controller),
      controller: _controller,
      builder: (onNativeEvent) => GlassyView(
        id: 'glassy-text-field',
        gestureRecognizers: widget.multiline ? allGestures : const {},
        width: widget.width,
        height: widget.height ?? (widget.multiline ? 120 : 52),
        fitWidth: 260,
        enabled: widget.enabled,
        style: widget.style,
        fallback:
            widget.fallback ??
            fitFallback(
              260,
              TextField(
                autofocus: widget.autofocus,
                textInputAction: action,
                controller: _controller._fallback,
                focusNode: _controller._focus,
                enabled: widget.enabled,
                obscureText: widget.obscureText,
                maxLines: widget.multiline ? null : 1,
                minLines: widget.multiline ? 3 : null,
                keyboardType: switch (widget.keyboardType) {
                  .email => TextInputType.emailAddress,
                  .number => const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  .phone => TextInputType.phone,
                  .url => TextInputType.url,
                  .text =>
                    widget.multiline
                        ? TextInputType.multiline
                        : TextInputType.text,
                },
                decoration: InputDecoration(
                  hintText: widget.placeholder,
                  border: const OutlineInputBorder(),
                ),
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
              ),
            ),
        config: NativeComponentConfig(
          placeholder: widget.placeholder,
          value: _controller._owned ? _startText : widget.initialValue,
          extra: {
            'secure': widget.obscureText,
            'multiline': widget.multiline,
            'keyboard': widget.keyboardType.name,
            if (widget.autofocus) 'autofocus': true,
            'returnKey': ?action?.name,
          },
        ),
        onCreated: (native) {
          _controller._native = native;
          // Text or focus set before the native view existed.
          if (_controller._owned && _controller.text != _startText) {
            native.send('setText', _controller.text);
          }
          if (_controller.hasFocus) native.send('focus');
        },
        onEvent: (event) {
          onNativeEvent(event);
          final text = event.stringValue ?? '';
          if (event.isChange) widget.onChanged?.call(text);
          if (event.name == 'submit') {
            widget.onSubmitted?.call(text);
            if (action == .next) _controller._next();
          }
        },
      ),
    );
  }
}

/// A glass search capsule with a clear button.
/// Falls back to a Material `SearchBar`.
///
/// ```dart
/// GlassSearchBar(
///   placeholder: 'Search photos',
///   onChanged: (query) => setState(() => this.query = query),
/// )
/// ```
class GlassSearchBar extends StatefulWidget {
  /// Creates a search bar.
  const GlassSearchBar({
    super.key,
    this.placeholder = 'Search',
    this.onChanged,
    this.onSubmitted,
    this.controller,
    this.width,
    this.height = 50,
    this.style,
    this.fallback,
    this.autofocus = false,
  });

  /// Hint shown while empty.
  final String placeholder;

  /// Called on every edit (and with `''` when cleared).
  final ValueChanged<String>? onChanged;

  /// Called when the user presses search.
  final ValueChanged<String>? onSubmitted;

  /// Reads or sets the text, and shows or hides the keyboard.
  final GlassTextFieldController? controller;

  /// Width of the native view; defaults to the available width.
  final double? width;

  /// Height of the native view.
  final double height;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to a Material `SearchBar`.
  final Widget? fallback;

  /// Shows the keyboard as soon as the search bar appears.
  final bool autofocus;

  @override
  State<GlassSearchBar> createState() => _GlassSearchBarState();
}

class _GlassSearchBarState extends State<GlassSearchBar> {
  late final _ownController = widget.controller == null
      ? GlassTextFieldController()
      : null;

  GlassTextFieldController get _controller =>
      widget.controller ?? _ownController!;

  /// Text the native field starts with; later changes are sent as commands.
  late final String _startText = _controller.text;

  @override
  void dispose() {
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _NativeFocus(
      key: ObjectKey(_controller),
      controller: _controller,
      builder: (onNativeEvent) => GlassyView(
        id: 'glassy-search-bar',
        width: widget.width,
        fitWidth: 260,
        height: widget.height,
        style: widget.style,
        fallback:
            widget.fallback ??
            fitFallback(
              260,
              SearchBar(
                controller: _controller._fallback,
                focusNode: _controller._focus,
                hintText: widget.placeholder,
                leading: const Icon(Icons.search),
                autoFocus: widget.autofocus,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
              ),
            ),
        config: NativeComponentConfig(
          placeholder: widget.placeholder,
          value: _controller._owned ? _startText : null,
          extra: {if (widget.autofocus) 'autofocus': true},
        ),
        onCreated: (native) {
          _controller._native = native;
          // Text or focus set before the native view existed.
          if (_controller._owned && _controller.text != _startText) {
            native.send('setText', _controller.text);
          }
          if (_controller.hasFocus) native.send('focus');
        },
        onEvent: (event) {
          onNativeEvent(event);
          final text = event.stringValue ?? '';
          if (event.isChange) widget.onChanged?.call(text);
          if (event.name == 'submit') widget.onSubmitted?.call(text);
        },
      ),
    );
  }
}

/// What a [GlassDatePicker] picks.
enum GlassDatePickerMode {
  /// Calendar date.
  date,

  /// Hour and minute.
  time,

  /// Both.
  dateAndTime,
}

/// How a [GlassDatePicker] looks.
enum GlassDatePickerStyle {
  /// A tappable field that opens a popover.
  compact,

  /// Spinning wheels.
  wheel,

  /// An inline calendar.
  graphical,
}

/// A native date and/or time picker. Falls back to a button that opens the
/// Material date or time picker.
///
/// ```dart
/// GlassDatePicker(
///   value: date,
///   style: GlassDatePickerStyle.graphical,
///   onChanged: (d) => setState(() => date = d),
/// )
/// ```
class GlassDatePicker extends StatelessWidget {
  /// Creates a date picker.
  const GlassDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.mode = .date,
    this.style = .compact,
    this.label,
    this.firstDate,
    this.lastDate,
    this.width,
    this.height,
    this.nativeStyle,
    this.fallback,
  });

  /// Selected date.
  final DateTime value;

  /// Called with the new date; `null` disables it.
  final ValueChanged<DateTime>? onChanged;

  /// Date, time or both.
  final GlassDatePickerMode mode;

  /// Compact field, wheels or calendar.
  final GlassDatePickerStyle style;

  /// Text in front of a compact picker.
  final String? label;

  /// Earliest selectable date.
  final DateTime? firstDate;

  /// Latest selectable date.
  final DateTime? lastDate;

  /// Width of the native view; defaults to the available width.
  final double? width;

  /// Height of the native view; defaults to fit [style].
  final double? height;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? nativeStyle;

  /// Shown on platforms other than iOS. Defaults to a Material picker button.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    return GlassyView(
      id: 'glassy-date-picker',
      enabled: onChanged != null,
      fitWidth: style == .compact ? textWidth(context, label) + 160 : 320,
      gestureRecognizers: style == .compact ? const {} : allGestures,
      width: width,
      height:
          height ??
          switch (style) {
            .compact => 44,
            .wheel => 216,
            .graphical => 380,
          },
      style: nativeStyle,
      fallback: fallback ?? _MaterialDateButton(picker: this),
      config: NativeComponentConfig(
        title: label,
        value: value,
        extra: {
          'mode': mode.name,
          'style': style.name,
          if (firstDate != null) 'minDate': firstDate,
          if (lastDate != null) 'maxDate': lastDate,
        },
      ),
      onEvent: (event) {
        if (event.dateValue case final date? when event.isChange) {
          onChanged?.call(date);
        }
      },
    );
  }
}

class _MaterialDateButton extends StatelessWidget {
  const _MaterialDateButton({required this.picker});

  final GlassDatePicker picker;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final value = picker.value;
    final time = TimeOfDay.fromDateTime(value);
    final text = switch (picker.mode) {
      .date => localizations.formatMediumDate(value),
      .time => localizations.formatTimeOfDay(time),
      .dateAndTime =>
        '${localizations.formatMediumDate(value)} ${localizations.formatTimeOfDay(time)}',
    };

    Future<void> pick() async {
      final result = await showMaterialDateTime(
        context,
        initial: value,
        mode: picker.mode,
        firstDate: picker.firstDate,
        lastDate: picker.lastDate,
      );
      if (result != null) picker.onChanged?.call(result);
    }

    final button = OutlinedButton(
      onPressed: picker.onChanged == null ? null : pick,
      child: Text(text),
    );
    if (picker.label == null) return button;
    return fitFallback(
      textWidth(context, picker.label) + textWidth(context, text) + 80,
      Row(
        children: [
          Expanded(child: Text(picker.label!)),
          button,
        ],
      ),
    );
  }
}

/// A native wheel picker. Falls back to a `CupertinoPicker`.
///
/// ```dart
/// GlassWheelPicker(
///   items: const [NativeItem(title: 'Small'), NativeItem(title: 'Large')],
///   selectedIndex: size,
///   onChanged: (i) => setState(() => size = i),
/// )
/// ```
class GlassWheelPicker extends StatelessWidget {
  /// Creates a wheel picker.
  const GlassWheelPicker({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.width,
    this.height = 180,
    this.style,
    this.fallback,
  });

  /// Options.
  final List<NativeItem> items;

  /// Index of the selected option.
  final int selectedIndex;

  /// Called with the index of the option the wheel settles on; `null` disables it.
  final ValueChanged<int>? onChanged;

  /// Width of the native view; defaults to the available width.
  final double? width;

  /// Height of the native view.
  final double height;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to a `CupertinoPicker`.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    debugCheckIndex('GlassWheelPicker', selectedIndex, items.length);
    return GlassyView(
      id: 'glassy-wheel-picker',
      gestureRecognizers: allGestures,
      width: width,
      height: height,
      enabled: onChanged != null,
      style: style,
      fallback:
          fallback ??
          fitFallback(
            200,
            SizedBox(
              height: height,
              child: CupertinoPicker(
                itemExtent: 36,
                scrollController: FixedExtentScrollController(
                  initialItem: selectedIndex,
                ),
                onSelectedItemChanged: onChanged,
                children: [
                  for (final item in items) Center(child: Text(item.title)),
                ],
              ),
            ),
          ),
      config: NativeComponentConfig(
        items: indexedItems(items),
        value: '$selectedIndex',
      ),
      onEvent: (event) {
        final index = indexOf(event);
        if (event.isChange && index != null) onChanged?.call(index);
      },
    );
  }
}

/// A native color well that opens the system color picker, optionally with a
/// [label]. iOS only: [fallback] defaults to nothing.
///
/// ```dart
/// GlassColorPicker(
///   label: 'Accent',
///   value: accent,
///   onChanged: (c) => setState(() => accent = c),
/// )
/// ```
class GlassColorPicker extends StatelessWidget {
  /// Creates a color picker.
  const GlassColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.supportsOpacity = true,
    this.width,
    this.height = 44,
    this.style,
    this.fallback,
  });

  /// Selected color.
  final Color value;

  /// Called with the new color; `null` disables it.
  final ValueChanged<Color>? onChanged;

  /// Text in front of the color well (the row then fills the width).
  final String? label;

  /// Offer an opacity slider.
  final bool supportsOpacity;

  /// Width of the native view; defaults to 44 without a label, otherwise the
  /// available width.
  final double? width;

  /// Height of the native view.
  final double height;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  /// Shown on platforms other than iOS.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    return GlassyView(
      id: 'glassy-color-picker',
      width: width ?? (label == null ? 44 : null),
      height: height,
      fitWidth: textWidth(context, label) + 60,
      enabled: onChanged != null,
      style: style,
      fallback: fallback ?? _MaterialColorButton(picker: this),
      config: NativeComponentConfig(
        title: label,
        value: value,
        extra: {'supportsOpacity': supportsOpacity},
      ),
      onEvent: (event) {
        if (event.intValue case final argb? when event.isChange) {
          onChanged?.call(Color(argb));
        }
      },
    );
  }
}

class _MaterialColorButton extends StatelessWidget {
  const _MaterialColorButton({required this.picker});

  final GlassColorPicker picker;

  @override
  Widget build(BuildContext context) {
    final onChanged = picker.onChanged;
    Future<void> pick() async {
      final color = await showDialog<Color>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(picker.label ?? 'Color'),
          content: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final color in [
                ...Colors.primaries,
                Colors.grey,
                Colors.black,
              ])
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.pop(context, color),
                  child: CircleAvatar(backgroundColor: color, radius: 18),
                ),
            ],
          ),
        ),
      );
      if (color != null) onChanged?.call(color);
    }

    final swatch = IconButton(
      onPressed: onChanged == null ? null : pick,
      icon: CircleAvatar(backgroundColor: picker.value, radius: 14),
    );
    if (picker.label == null) return swatch;
    return fitFallback(
      textWidth(context, picker.label) + 80,
      Row(
        children: [
          Expanded(child: Text(picker.label!)),
          swatch,
        ],
      ),
    );
  }
}
