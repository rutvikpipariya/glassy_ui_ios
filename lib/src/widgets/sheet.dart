import 'package:material_ui/material_ui.dart';

import '../config.dart';
import 'glassy_view.dart';
import 'surface.dart';

/// A glass bottom sheet that holds your own Flutter widgets.
///
/// For a simple list of choices, `NativeSheet.show` is shorter.
abstract final class GlassSheet {
  /// Shows the widgets from [builder] in a sheet and returns what was passed
  /// to `Navigator.pop`, or `null` when the user dismissed it.
  ///
  /// The sheet is as tall as its content, up to [maxHeightFactor] of the
  /// screen, and moves above the keyboard. Put long content in a scroll view.
  /// Falls back to a Material bottom sheet.
  ///
  /// ```dart
  /// final saved = await GlassSheet.show<bool>(
  ///   context: context,
  ///   builder: (context) => FilterForm(
  ///     onSave: () => Navigator.pop(context, true),
  ///   ),
  /// );
  /// ```
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    EdgeInsetsGeometry padding = const .fromLTRB(20, 8, 20, 20),
    double cornerRadius = 36,
    double maxHeightFactor = 0.9,
    Color? tint,
    Color? barrierColor,
    NativeStyle? style,
    bool showHandle = true,
    bool isDismissible = true,
    bool enableDrag = true,
    bool useRootNavigator = false,
  }) {
    assert(maxHeightFactor > 0 && maxHeightFactor <= 1);
    final native = isNativePlatform;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      useRootNavigator: useRootNavigator,
      showDragHandle: !native && showHandle,
      barrierColor: barrierColor ?? (native ? Colors.black26 : null),
      backgroundColor: native ? Colors.transparent : null,
      elevation: native ? 0 : null,
      constraints: BoxConstraints(
        maxWidth: 640,
        maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor,
      ),
      builder: (context) {
        final keyboard = MediaQuery.viewInsetsOf(context).bottom;
        if (!native) {
          return SafeArea(
            child: Padding(
              padding: .only(bottom: keyboard),
              child: Padding(padding: padding, child: builder(context)),
            ),
          );
        }
        return Padding(
          padding: .fromLTRB(8, 0, 8, keyboard + 8),
          child: GlassSurface(
            padding: .zero,
            cornerRadius: cornerRadius,
            tint: tint,
            style: style,
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              children: [
                if (showHandle)
                  Center(
                    child: Container(
                      width: 36,
                      height: 5,
                      margin: const .only(top: 8, bottom: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.onSurface
                            .withValues(alpha: 0.3),
                        borderRadius: .circular(3),
                      ),
                    ),
                  ),
                Flexible(
                  child: Padding(padding: padding, child: builder(context)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
