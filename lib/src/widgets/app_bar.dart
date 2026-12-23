import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'buttons.dart';
import 'glassy_view.dart';

/// A clear app bar whose buttons float as glass, as on iOS 26 and later.
///
/// It adds a [GlassBackButton] (or a [GlassCloseButton] on a full-screen
/// dialog) when there is a page to go back to. Set
/// `Scaffold.extendBodyBehindAppBar` to let content scroll under it. Falls
/// back to a Material `AppBar`.
///
/// ```dart
/// Scaffold(
///   extendBodyBehindAppBar: true,
///   appBar: GlassAppBar(
///     title: const Text('Library'),
///     actions: [
///       GlassIconButton(
///         icon: const NativeImage.symbol('plus'),
///         semanticLabel: 'Add',
///         onPressed: add,
///       ),
///     ],
///   ),
/// )
/// ```
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Creates a clear app bar.
  const GlassAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.centerTitle = true,
    this.backgroundColor,
    this.foregroundColor,
    this.height = 56,
    this.bottom,
    this.edgeFade = true,
  });

  /// Title, usually a [Text].
  final Widget? title;

  /// Button at the start; replaces the automatic back button.
  final Widget? leading;

  /// Buttons at the end, usually [GlassIconButton]s.
  final List<Widget> actions;

  /// Add a back or close button when there is a page to go back to.
  final bool automaticallyImplyLeading;

  /// Center the [title].
  final bool centerTitle;

  /// Background; clear on iOS and the theme's elsewhere by default.
  final Color? backgroundColor;

  /// Color of the title and of icons drawn by Flutter.
  final Color? foregroundColor;

  /// Height without [bottom] and the status bar.
  final double height;

  /// Optional widget below the bar, such as a search bar.
  final PreferredSizeWidget? bottom;

  /// Fade content that scrolls under the bar into the page color, so the
  /// title stays readable. iOS only, and only without a [backgroundColor].
  final bool edgeFade;

  @override
  Size get preferredSize =>
      .fromHeight(height + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    final theme = Theme.of(context);
    final clear = isNativePlatform && backgroundColor == null;
    final page = theme.scaffoldBackgroundColor;
    var start = leading;
    if (start == null &&
        isNativePlatform &&
        automaticallyImplyLeading &&
        (route?.impliesAppBarDismissal ?? false)) {
      start = route is PageRoute && route.fullscreenDialog
          ? const GlassCloseButton()
          : const GlassBackButton();
    }
    return AppBar(
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: start == null ? null : Center(child: start),
      leadingWidth: 68,
      title: title,
      centerTitle: centerTitle,
      actions: [
        for (final action in actions) ...[
          Center(child: action),
          const SizedBox(width: 8),
        ],
        if (actions.isNotEmpty) const SizedBox(width: 4),
      ],
      toolbarHeight: height,
      bottom: bottom,
      backgroundColor: clear ? Colors.transparent : backgroundColor,
      // AppBar guesses the status bar color from its background, which says
      // nothing when the background is clear.
      systemOverlayStyle: !clear
          ? null
          : theme.brightness == .dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      flexibleSpace: !clear || !edgeFade
          ? null
          : IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: .topCenter,
                    end: .bottomCenter,
                    colors: [
                      page.withValues(alpha: 0.95),
                      page.withValues(alpha: 0.8),
                      page.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.6, 1],
                  ),
                ),
                child: const SizedBox.expand(),
              ),
            ),
      foregroundColor: foregroundColor,
      elevation: isNativePlatform ? 0 : null,
      scrolledUnderElevation: isNativePlatform ? 0 : null,
    );
  }
}
