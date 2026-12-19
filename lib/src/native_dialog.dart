import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'config.dart';
import 'widgets/glassy_view.dart' show themedStyle;

const _channel = MethodChannel('glassy_ui_ios/system');

bool get _isIOS => defaultTargetPlatform == .iOS;

/// Returns [result]. Called off iOS when no `context:` was passed, so
/// nothing can be shown; in debug mode it also prints how to fix it.
T missingContext<T>(T result) {
  if (kDebugMode) {
    debugPrint(
      'glassy_ui_ios: a dialog, sheet, toast or picker was called without '
      '`context:` on ${defaultTargetPlatform.name}, so nothing is shown. '
      'Pass `context: context` to show the Material version.',
    );
  }
  return result;
}

String _idOf(NativeItem item) => item.id ?? item.title;

/// The app's light/dark mode, so native UI matches it rather than the system.
String? _colorScheme(BuildContext? context) => context == null
    ? null
    : Theme.of(context).brightness == .dark
    ? 'dark'
    : 'light';

/// The themed style, so native text follows `GlassTheme` and the app's
/// `MediaQuery.boldText`.
Map<String, Object?>? _style(BuildContext? context) =>
    context == null ? null : themedStyle(context, null).toMap();

/// Native `UIAlertController` alerts, action sheets and prompts.
///
/// Pass a [BuildContext] to get the Material equivalent on other platforms;
/// without one these return `null` there.
abstract final class NativeDialog {
  /// Shows a native alert and returns the id of the tapped action
  /// (`NativeItem.id`, or its title).
  ///
  /// [actions] default to a single "OK". Roles map to alert action styles
  /// (`destructive` is red, `cancel` is bold).
  ///
  /// ```dart
  /// final choice = await NativeDialog.alert(
  ///   title: 'Delete photo?',
  ///   message: 'This cannot be undone.',
  ///   actions: const [
  ///     NativeItem(title: 'Delete', role: NativeItemRole.destructive),
  ///     NativeItem(title: 'Cancel', role: NativeItemRole.cancel),
  ///   ],
  /// );
  /// ```
  static Future<String?> alert({
    String? title,
    String? message,
    List<NativeItem> actions = const [],
    BuildContext? context,
  }) async {
    if (_isIOS) return _show('alert', title, message, actions, context);
    if (context == null) return missingContext(null);
    final buttons = actions.isEmpty ? const [NativeItem(title: 'OK')] : actions;
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: title == null ? null : Text(title),
        content: message == null ? null : Text(message),
        actions: [
          for (final action in buttons)
            TextButton(
              onPressed: action.enabled
                  ? () => Navigator.pop(context, _idOf(action))
                  : null,
              style: action.role == .destructive
                  ? TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    )
                  : null,
              child: Text(action.title),
            ),
        ],
      ),
    );
  }

  /// Asks a yes/no question and returns `true` only when the user taps
  /// [confirmLabel]. The simplest way to double-check before an action.
  ///
  /// Set [destructive] for actions that delete or can't be undone; the
  /// button is then red.
  ///
  /// ```dart
  /// if (await NativeDialog.confirm(
  ///   title: 'Log out?',
  ///   confirmLabel: 'Log out',
  ///   context: context,
  /// )) {
  ///   logOut();
  /// }
  /// ```
  static Future<bool> confirm({
    required String title,
    String? message,
    String confirmLabel = 'OK',
    String cancelLabel = 'Cancel',
    bool destructive = false,
    BuildContext? context,
  }) async {
    final choice = await alert(
      title: title,
      message: message,
      actions: [
        NativeItem(
          id: 'confirm',
          title: confirmLabel,
          role: destructive ? .destructive : .normal,
        ),
        NativeItem(id: 'cancel', title: cancelLabel, role: .cancel),
      ],
      context: context,
    );
    return choice == 'confirm';
  }

  /// Shows a native action sheet. See [alert] for [actions] and the result.
  /// Falls back to a Material bottom sheet when given a [context].
  static Future<String?> actionSheet({
    String? title,
    String? message,
    List<NativeItem> actions = const [],
    BuildContext? context,
  }) async {
    if (_isIOS) {
      return _show('actionSheet', title, message, actions, context);
    }
    if (context == null) return missingContext(null);
    return NativeSheet._material(context, title, message, actions);
  }

  /// Shows an alert with a text field and returns the entered text, or
  /// `null` when cancelled.
  ///
  /// ```dart
  /// final name = await NativeDialog.prompt(
  ///   title: 'Rename',
  ///   placeholder: 'Name',
  ///   initialValue: file.name,
  /// );
  /// ```
  static Future<String?> prompt({
    String? title,
    String? message,
    String? placeholder,
    String? initialValue,
    bool obscureText = false,
    String confirmLabel = 'OK',
    String cancelLabel = 'Cancel',
    BuildContext? context,
  }) async {
    if (_isIOS) {
      return _channel.invokeMethod<String>('showPrompt', {
        'colorScheme': _colorScheme(context),
        'textStyle': _style(context),
        'title': title,
        'message': message,
        'placeholder': placeholder,
        'value': initialValue,
        'secure': obscureText,
        'confirm': confirmLabel,
        'cancel': cancelLabel,
      });
    }
    if (context == null) return missingContext(null);
    final controller = TextEditingController(text: initialValue);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: title == null ? null : Text(title),
        content: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          children: [
            if (message != null) Text(message),
            TextField(
              controller: controller,
              autofocus: true,
              obscureText: obscureText,
              decoration: InputDecoration(hintText: placeholder),
              onSubmitted: (text) => Navigator.pop(context, text),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  static Future<String?> _show(
    String style,
    String? title,
    String? message,
    List<NativeItem> actions,
    BuildContext? context,
  ) => _channel.invokeMethod<String>('showAlert', {
    'style': style,
    'colorScheme': _colorScheme(context),
    'textStyle': _style(context),
    'title': title,
    'message': message,
    'actions': actions.map((action) => action.toMap()).toList(),
  });
}

/// Height a [NativeSheet] can rest at.
enum NativeSheetDetent {
  /// About half the screen.
  medium,

  /// Full height.
  large,
}

/// A native sheet listing options.
abstract final class NativeSheet {
  /// Presents a sheet with a [title], an optional [message] and [items]
  /// (icon, title, subtitle, role). Returns the id of the tapped item, or
  /// `null` when the sheet is dismissed.
  ///
  /// Falls back to a Material bottom sheet when given a [context].
  ///
  /// ```dart
  /// final id = await NativeSheet.show(
  ///   title: 'Share to',
  ///   items: const [
  ///     NativeItem.symbol('Messages', 'message.fill'),
  ///     NativeItem.symbol('Mail', 'envelope.fill'),
  ///   ],
  /// );
  /// ```
  static Future<String?> show({
    String? title,
    String? message,
    required List<NativeItem> items,
    List<NativeSheetDetent> detents = const [.medium, .large],
    Color? tintColor,
    BuildContext? context,
  }) async {
    if (_isIOS) {
      return _channel.invokeMethod<String>('showSheet', {
        'colorScheme': _colorScheme(context),
        'textStyle': _style(context),
        'title': title,
        'message': message,
        'items': items.map((item) => item.toMap()).toList(),
        'detents': detents.map((detent) => detent.name).toList(),
        'tintColor':
            (tintColor ??
                    (context == null
                        ? null
                        : Theme.of(context).colorScheme.primary))
                ?.toARGB32(),
      });
    }
    if (context == null) return missingContext(null);
    return _material(context, title, message, items);
  }

  static Future<String?> _material(
    BuildContext context,
    String? title,
    String? message,
    List<NativeItem> items,
  ) => showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          if (title != null)
            ListTile(
              title: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          if (message != null) ListTile(subtitle: Text(message)),
          for (final item in items)
            ListTile(
              enabled: item.enabled,
              title: Text(
                item.title,
                style: item.role == .destructive
                    ? TextStyle(color: Theme.of(context).colorScheme.error)
                    : null,
              ),
              subtitle: item.subtitle == null ? null : Text(item.subtitle!),
              onTap: () => Navigator.pop(context, _idOf(item)),
            ),
        ],
      ),
    ),
  );
}

/// Where a [NativeToast] appears.
enum NativeToastPosition {
  /// Below the status bar.
  top,

  /// Above the home indicator.
  bottom,
}

/// A glass capsule toast over the whole app. Touches pass through it.
abstract final class NativeToast {
  /// Shows [message] with an optional SF Symbol [icon] for [duration].
  /// Completes when the toast is gone.
  ///
  /// Falls back to a `SnackBar` when given a [context].
  ///
  /// ```dart
  /// NativeToast.show('Copied to clipboard', icon: 'doc.on.doc.fill');
  /// ```
  static Future<void> show(
    String message, {
    String? icon = 'checkmark.circle.fill',
    NativeToastPosition position = .top,
    Duration duration = const Duration(milliseconds: 2200),
    Color? tintColor,
    BuildContext? context,
  }) async {
    if (_isIOS) {
      await _channel.invokeMethod<void>('showToast', {
        'colorScheme': _colorScheme(context),
        'textStyle': _style(context),
        'message': message,
        'symbol': icon,
        'position': position.name,
        'duration': duration.inMilliseconds / 1000,
        'tintColor': tintColor?.toARGB32(),
      });
      return;
    }
    if (context == null) return missingContext(null);
    await ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message), duration: duration))
        .closed;
  }

  /// A green check toast, e.g. "Saved".
  ///
  /// ```dart
  /// NativeToast.success('Saved', context: context);
  /// ```
  static Future<void> success(
    String message, {
    NativeToastPosition position = .top,
    BuildContext? context,
  }) => show(message, position: position, context: context);

  /// A red error toast, e.g. "No internet connection".
  ///
  /// ```dart
  /// NativeToast.error('No internet connection', context: context);
  /// ```
  static Future<void> error(
    String message, {
    NativeToastPosition position = .top,
    BuildContext? context,
  }) => show(
    message,
    icon: 'xmark.octagon.fill',
    tintColor: const Color(0xFFFF3B30),
    position: position,
    context: context,
  );

  /// A blue information toast, e.g. "Pull down to refresh".
  ///
  /// ```dart
  /// NativeToast.info('Pull down to refresh', context: context);
  /// ```
  static Future<void> info(
    String message, {
    NativeToastPosition position = .top,
    BuildContext? context,
  }) => show(
    message,
    icon: 'info.circle.fill',
    tintColor: const Color(0xFF007AFF),
    position: position,
    context: context,
  );
}

/// The native share sheet (`UIActivityViewController`).
abstract final class NativeShare {
  /// Shares [text], a [url] and/or local [files] (absolute paths, e.g. from
  /// `path_provider`). Returns whether the user completed an action; `false`
  /// on platforms other than iOS.
  ///
  /// ```dart
  /// NativeShare.share(text: 'Check this out', url: 'https://pub.dev');
  /// NativeShare.share(files: [pdf.path]);
  /// ```
  static Future<bool> share({
    String? text,
    String? url,
    List<String> files = const [],
  }) async {
    if (!_isIOS) return false;
    return await _channel.invokeMethod<bool>('share', {
          'text': text,
          'url': url,
          'files': files,
        }) ??
        false;
  }
}
