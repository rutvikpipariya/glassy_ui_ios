import 'package:material_ui/material_ui.dart';

import '../config.dart';
import 'glassy_view.dart';
import 'material_fallback.dart';

/// Fine-tunes a [GlassTabBar]. Every value is optional; what you leave out
/// keeps its default look.
@immutable
class GlassTabBarStyle {
  /// Creates a tab bar style.
  const GlassTabBarStyle({
    this.selectedColor,
    this.unselectedColor,
    this.indicatorColor,
    this.badgeColor,
    this.iconSize,
    this.labelSize,
    this.showLabels = true,
  });

  /// Icon and title of the selected tab. Defaults to the tint color.
  final Color? selectedColor;

  /// Icon and title of the other tabs.
  final Color? unselectedColor;

  /// Shape behind the selected tab. Use a transparent color to hide it.
  final Color? indicatorColor;

  /// Background of badges. Defaults to red.
  final Color? badgeColor;

  /// Icon size in points. Defaults to 20 on iOS.
  final double? iconSize;

  /// Title size in points. Defaults to a small system text style.
  final double? labelSize;

  /// Show titles under the icons. Screen readers always get the titles.
  final bool showLabels;

  Map<String, Object?> _toExtra() => {
    if (selectedColor != null) 'selectedColor': selectedColor!.toARGB32(),
    if (unselectedColor != null) 'unselectedColor': unselectedColor!.toARGB32(),
    if (indicatorColor != null) 'indicatorColor': indicatorColor!.toARGB32(),
    if (badgeColor != null) 'badgeColor': badgeColor!.toARGB32(),
    if (iconSize != null) 'iconSize': iconSize,
    if (labelSize != null) 'labelSize': labelSize,
    if (!showLabels) 'showLabels': false,
  };

  NavigationBarThemeData _material(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Color? color(Set<WidgetState> states) =>
        states.contains(WidgetState.selected) ? selectedColor : unselectedColor;
    return NavigationBarTheme.of(context).copyWith(
      indicatorColor: indicatorColor,
      labelBehavior: showLabels ? null : .alwaysHide,
      iconTheme: selectedColor == null && unselectedColor == null
          ? null
          : .resolveWith(
              (states) => IconThemeData(
                color: color(states) ?? colors.onSurfaceVariant,
              ),
            ),
      labelTextStyle:
          selectedColor == null && unselectedColor == null && labelSize == null
          ? null
          : .resolveWith(
              (states) => TextStyle(
                fontSize: labelSize ?? 12,
                fontWeight: .w500,
                color: color(states) ?? colors.onSurfaceVariant,
              ),
            ),
    );
  }
}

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
    this.minimized = false,
    this.onExpand,
    this.action,
    this.onAction,
    this.barStyle,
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
  /// `NavigationBar` with the same tabs, icons and badges, and [action] as
  /// its last entry.
  final Widget? fallback;

  /// Shrink the bar to a circle with the selected tab's icon, as iOS does
  /// while scrolling down. `GlassTabScaffold` does this for you. iOS only.
  final bool minimized;

  /// Called when the user taps the [minimized] bar; set [minimized] back to
  /// `false` here.
  final VoidCallback? onExpand;

  /// Separate round glass button beside the bar, for example search or add.
  /// It is a button, not a tab, so it is never selected.
  final NativeItem? action;

  /// Called when [action] is tapped.
  final VoidCallback? onAction;

  /// Colors and sizes of the tabs.
  final GlassTabBarStyle? barStyle;

  @override
  Widget build(BuildContext context) {
    debugCheckIndex('GlassTabBar', selectedIndex, items.length);
    final action = this.action;
    final barStyle = this.barStyle;
    if (!isNativePlatform) {
      if (fallback != null) return fallback!;
      final bar = fitFallback(
        96.0 * (items.length + (action == null ? 0 : 1)),
        NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (i) =>
              i == items.length ? onAction?.call() : onChanged(i),
          destinations: [
            for (final item in [...items, ?action])
              NavigationDestination(
                label: item.title,
                icon: Badge(
                  isLabelVisible: item.badge != null,
                  backgroundColor: barStyle?.badgeColor,
                  label: item.badge == null ? null : Text(item.badge!),
                  child: materialImage(
                    item.icon,
                    size: barStyle?.iconSize ?? 24,
                  ),
                ),
                selectedIcon: item.selectedSymbol == null
                    ? null
                    : Badge(
                        isLabelVisible: item.badge != null,
                        backgroundColor: barStyle?.badgeColor,
                        label: item.badge == null ? null : Text(item.badge!),
                        child: materialImage(
                          .symbol(item.selectedSymbol!),
                          size: barStyle?.iconSize ?? 24,
                        ),
                      ),
              ),
          ],
        ),
      );
      return barStyle == null
          ? bar
          : NavigationBarTheme(data: barStyle._material(context), child: bar);
    }
    return SafeArea(
      top: false,
      bottom: safeArea,
      child: GlassyView(
        id: 'glassy-tab-bar',
        controlled: true,
        height: height,
        style: style,
        fallback: fallback,
        config: NativeComponentConfig(
          items: indexedItems(items),
          value: '$selectedIndex',
          extra: {
            'expandable': expandable,
            ...?barStyle?._toExtra(),
            if (items.any((item) => item.selectedSymbol != null))
              'selectedSymbols': [
                for (final item in items) item.selectedSymbol ?? '',
              ],
            if (minimized) 'minimized': true,
            if (minimized || action != null) 'barHeight': height,
            if (action != null) ...{
              'actionTitle': action.title,
              'actionSymbol': action.icon?.symbolName ?? 'plus',
            },
          },
        ),
        onEvent: (event) {
          final index = indexOf(event);
          if (event.isChange && index != null) onChanged(index);
          if (event.name == 'expand') onExpand?.call();
          if (event.name == 'action') onAction?.call();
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
            clipBehavior: .antiAlias,
            child: SingleChildScrollView(
              scrollDirection: .horizontal,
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
          ),
      config: NativeComponentConfig(items: indexedItems(items)),
      onEvent: (event) {
        final index = indexOf(event);
        if (event.isTap && index != null) onPressed(index);
      },
    );
  }
}
