import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'native_dialog.dart' show missingContext;
import 'widgets/glassy_view.dart' show themedStyle;
import 'widgets/input.dart';

const _channel = MethodChannel('glassy_ui_ios/system');

bool get _isIOS => defaultTargetPlatform == .iOS;

String? _colorScheme(BuildContext? context) => context == null
    ? null
    : Theme.of(context).brightness == .dark
    ? 'dark'
    : 'light';

Color? _tint(Color? tintColor, BuildContext? context) =>
    tintColor ??
    (context == null ? null : Theme.of(context).colorScheme.primary);

/// The themed style, so native text follows `GlassTheme` and the app's
/// `MediaQuery.boldText`.
Map<String, Object?>? _style(BuildContext? context) =>
    context == null ? null : themedStyle(context, null).toMap();

/// How a [NativeDatePicker] sheet shows its picker.
enum NativeDatePickerStyle {
  /// An inline calendar (dates) or wheels (time only).
  graphical,

  /// Spinning wheels.
  wheel,
}

/// A native date and/or time picker in a sheet, with Cancel and Done.
abstract final class NativeDatePicker {
  /// Presents the picker and returns the chosen date, or `null` when
  /// cancelled.
  ///
  /// Falls back to the Material date and time pickers when given a
  /// [context]; without one it returns `null` on other platforms.
  ///
  /// The sheet opens at full height for the calendar and half height for
  /// wheels. Pass `fitContent: true` to size it to the picker instead.
  ///
  /// ```dart
  /// final date = await NativeDatePicker.show(
  ///   context: context,
  ///   initialDate: DateTime.now(),
  ///   mode: GlassDatePickerMode.dateAndTime,
  ///   title: 'Remind me',
  /// );
  /// ```
  static Future<DateTime?> show({
    DateTime? initialDate,
    GlassDatePickerMode mode = .date,
    NativeDatePickerStyle style = .graphical,
    DateTime? firstDate,
    DateTime? lastDate,
    String? title,
    String confirmLabel = 'Done',
    String cancelLabel = 'Cancel',
    Color? tintColor,
    bool fitContent = false,
    BuildContext? context,
  }) async {
    final initial = initialDate ?? DateTime.now();
    if (_isIOS) {
      final iso = await _channel.invokeMethod<String>('showDatePicker', {
        'colorScheme': _colorScheme(context),
        'textStyle': _style(context),
        'value': initial.toUtc().toIso8601String(),
        'minDate': firstDate?.toUtc().toIso8601String(),
        'maxDate': lastDate?.toUtc().toIso8601String(),
        'mode': mode.name,
        'style': style.name,
        'title': title,
        'confirm': confirmLabel,
        'cancel': cancelLabel,
        'tintColor': _tint(tintColor, context)?.toARGB32(),
        if (fitContent) 'fitContent': true,
      });
      return iso == null ? null : DateTime.tryParse(iso)?.toLocal();
    }
    if (context == null) return missingContext(null);
    return showMaterialDateTime(
      context,
      initial: initial,
      mode: mode,
      firstDate: firstDate,
      lastDate: lastDate,
    );
  }
}

/// The native color picker (`UIColorPickerViewController`).
abstract final class NativeColorPicker {
  /// Presents the color picker and returns the color selected when it is
  /// closed, or `null` if none was chosen. Returns `null` on platforms other
  /// than iOS.
  ///
  /// ```dart
  /// final color = await NativeColorPicker.show(
  ///   initialColor: accent,
  ///   title: 'Accent color',
  /// );
  /// ```
  static Future<Color?> show({
    Color? initialColor,
    bool supportsOpacity = true,
    String? title,
    BuildContext? context,
  }) async {
    if (!_isIOS) return null;
    final argb = await _channel.invokeMethod<int>('showColorPicker', {
      'colorScheme': _colorScheme(context),
      'textStyle': _style(context),
      'value': initialColor?.toARGB32(),
      'supportsOpacity': supportsOpacity,
      'title': title,
    });
    return argb == null ? null : Color(argb);
  }
}

/// Picks a date and/or time with the Material pickers, keeping the parts of
/// [initial] that [mode] does not pick. Returns `null` when cancelled.
Future<DateTime?> showMaterialDateTime(
  BuildContext context, {
  required DateTime initial,
  GlassDatePickerMode mode = .date,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  var result = initial;
  if (mode != .time) {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate ?? DateTime(1900),
      lastDate: lastDate ?? DateTime(2100),
    );
    if (date == null) return null;
    result = DateTime(
      date.year,
      date.month,
      date.day,
      initial.hour,
      initial.minute,
    );
  }
  if (mode != .date) {
    if (!context.mounted) return null;
    final picked = await showTimePicker(
      context: context,
      initialTime: .fromDateTime(initial),
    );
    if (picked == null) return null;
    result = DateTime(
      result.year,
      result.month,
      result.day,
      picked.hour,
      picked.minute,
    );
  }
  return result;
}
