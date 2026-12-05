import 'package:material_ui/material_ui.dart';

import '../config.dart';
import 'glassy_view.dart';
import 'material_fallback.dart';

/// A floating glass tab bar for `Scaffold.bottomNavigationBar`.
///
/// Only the bar is native; your pages stay Flutter widgets. Set
/// `Scaffold.extendBody: true` so the pages scroll under the glass.
///
/// ```dart
/// Scaffold(
///   extendBody: true,
///   body: pages[index],
///   bottomNavigationBar: GlassTabBar(
///     items: const [
///       NativeItem.symbol('Home', 'house.fill'),
///       NativeItem.symbol('Profile', 'person.crop.circle.fill', badge: '2'),
///     ],
///     selectedIndex: index,
///     onChanged: (i) => setState(() => index = i),
///   ),
/// );
/// ```
class GlassTabBar extends StatelessWidget {
  /// Creates a glass tab bar.
  const GlassTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.expandable = false,
    this.safeArea = true,
    this.height = 64,
    this.style,
    this.fallback,
  });

  /// Tabs: title, SF Symbol and optional `badge`.
  final List<NativeItem> items;

  /// Index of the selected tab.
  final int selectedIndex;

  /// Called with the index of the tab the user tapped.
  final ValueChanged<int> onChanged;

  /// Show only the selected tab's title; the others are icons.
  final bool expandable;

  /// Pad the bar above the home indicator. Turn off when the bar is not at
  /// the bottom of the screen.
  final bool safeArea;

  /// Height of the bar, excluding the bottom safe area.
  final double height;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to a Material
  /// `NavigationBar` with the same tabs, icons and badges.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    debugCheckIndex('GlassTabBar', selectedIndex, items.length);
    if (!isNativePlatform) {
      return fallback ??
          NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: onChanged,
            destinations: [
              for (final item in items)
                NavigationDestination(
                  label: item.title,
                  icon: Badge(
                    isLabelVisible: item.badge != null,
                    label: item.badge == null ? null : Text(item.badge!),
                    child: materialImage(item.icon),
                  ),
                ),
            ],
          );
    }
    return SafeArea(
      top: false,
      bottom: safeArea,
      child: GlassyView(
        id: 'glassy-tab-bar',
        height: height,
        style: style,
        fallback: fallback,
        config: NativeComponentConfig(
          items: indexedItems(items),
          value: '$selectedIndex',
          extra: {'expandable': expandable},
        ),
        onEvent: (event) {
          final index = indexOf(event);
          if (event.isChange && index != null) onChanged(index);
        },
      ),
    );
  }
}

/// A floating glass capsule of buttons: toolbars, button groups, photo actions.
///
/// Items with an icon show the icon (their title is the VoiceOver label);
/// items without one show their title. `NativeItemRole.destructive` is red.
///
/// ```dart
/// GlassToolbar(
///   items: const [
///     NativeItem.symbol('Share', 'square.and.arrow.up'),
///     NativeItem.symbol('Favorite', 'heart'),
///     NativeItem.symbol('Delete', 'trash', role: NativeItemRole.destructive),
///   ],
///   onPressed: (index) => debugPrint('$index'),
/// )
/// ```
class GlassToolbar extends StatelessWidget {
  /// Creates a glass toolbar.
  const GlassToolbar({
    super.key,
    required this.items,
    required this.onPressed,
    this.width,
    this.height = 56,
    this.style,
    this.fallback,
  });

  /// Buttons.
  final List<NativeItem> items;

  /// Called with the index of the tapped button.
  final ValueChanged<int> onPressed;

  /// Width of the native view; defaults to the available width.
  final double? width;

  /// Height of the native view.
  final double height;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to a row of Material icon
  /// and text buttons.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return GlassyView(
      id: 'glassy-toolbar',
      width: width,
      height: height,
      fitWidth: items.fold<double>(
        12,
        (sum, item) =>
            sum +
            (item.icon != null ? 48 : textWidth(context, item.title) + 28),
      ),
      style: style,
      fallback:
          fallback ??
          Card(
            shape: const StadiumBorder(),
            child: Row(
              mainAxisSize: .min,
              children: [
                for (var i = 0; i < items.length; i++)
                  if (items[i].icon != null)
                    IconButton(
                      tooltip: items[i].title,
                      color: items[i].role == .destructive ? error : null,
                      onPressed: items[i].enabled ? () => onPressed(i) : null,
                      icon: materialImage(items[i].icon),
                    )
                  else
                    TextButton(
                      onPressed: items[i].enabled ? () => onPressed(i) : null,
                      child: Text(items[i].title),
                    ),
              ],
            ),
          ),
      config: NativeComponentConfig(items: indexedItems(items)),
      onEvent: (event) {
        final index = indexOf(event);
        if (event.isTap && index != null) onPressed(index);
      },
    );
  }
}
