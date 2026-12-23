import 'package:material_ui/material_ui.dart';

import '../config.dart';
import 'glassy_view.dart';
import 'material_fallback.dart';

/// A glass button that opens a native iOS menu.
///
/// Items support roles and nested `children` (submenus). Without a [title]
/// and with [showChevron] off it is a circular icon button, e.g. an overflow
/// (`ellipsis`) menu. Falls back to a Material `MenuAnchor`.
///
/// ```dart
/// GlassMenuButton(
///   title: 'Sort',
///   items: const [NativeItem(title: 'Name'), NativeItem(title: 'Date')],
///   onSelected: (id) => debugPrint(id),
/// )
/// ```
class GlassMenuButton extends StatelessWidget {
  /// Creates a glass menu button.
  const GlassMenuButton({
    super.key,
    required this.items,
    required this.onSelected,
    this.title,
    this.icon,
    this.showChevron = true,
    this.prominent = true,
    this.width,
    this.height = 52,
    this.style,
    this.fallback,
  });

  /// Menu entries.
  final List<NativeItem> items;

  /// Called with the id of the chosen entry (`NativeItem.id`, or its title); `null` disables it.
  final ValueChanged<String>? onSelected;

  /// Button text.
  final String? title;

  /// Optional leading icon.
  final NativeImage? icon;

  /// Show a chevron after the title.
  final bool showChevron;

  /// Filled (`.glassProminent`) instead of clear glass.
  final bool prominent;

  /// Width of the native view; defaults to fit the title and icon.
  final double? width;

  /// Height of the native view.
  final double height;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to a Material `MenuAnchor`.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final iconOnly = title == null && !showChevron;
    return GlassyView(
      id: 'glassy-menu-button',
      width:
          width ??
          (iconOnly
              ? height
              : textWidth(context, title) +
                    (icon == null ? 0 : 28) +
                    (showChevron ? 24 : 0) +
                    48),
      height: height,
      enabled: onSelected != null,
      style: style,
      fallback: fallback ?? _materialMenu(),
      config: NativeComponentConfig(
        title: title,
        image: icon,
        items: items,
        extra: {'prominent': prominent, 'chevron': showChevron},
      ),
      onEvent: (event) {
        if (event.stringValue case final id? when event.isSelect) {
          onSelected?.call(id);
        }
      },
    );
  }

  Widget _materialMenu() {
    List<Widget> entries(List<NativeItem> items) => [
      for (final item in items)
        if (item.children.isEmpty)
          MenuItemButton(
            leadingIcon: item.icon == null
                ? null
                : materialImage(item.icon, size: 20),
            onPressed: item.enabled && onSelected != null
                ? () => onSelected!(item.id ?? item.title)
                : null,
            child: Text(item.title),
          )
        else
          SubmenuButton(
            menuChildren: entries(item.children),
            child: Text(item.title),
          ),
    ];
    return MenuAnchor(
      menuChildren: entries(items),
      builder: (context, controller, child) {
        final toggle = onSelected == null
            ? null
            : () => controller.isOpen ? controller.close() : controller.open();
        if (title == null) {
          return IconButton(
            onPressed: toggle,
            icon: materialImage(icon, orElse: Icons.more_horiz),
          );
        }
        final label = Text(title!);
        const chevron = Icon(Icons.arrow_drop_down);
        return prominent
            ? FilledButton.icon(onPressed: toggle, icon: chevron, label: label)
            : OutlinedButton.icon(
                onPressed: toggle,
                icon: chevron,
                label: label,
              );
      },
    );
  }
}

/// A pop-up button that shows the current choice and opens a native picker
/// menu (`Menu` + `Picker`). Falls back to a Material `DropdownButton`.
///
/// ```dart
/// GlassPopupButton(
///   label: 'Repeat',
///   items: const [NativeItem(title: 'Never'), NativeItem(title: 'Daily')],
///   selectedIndex: repeat,
///   onChanged: (i) => setState(() => repeat = i),
/// )
/// ```
///
/// Pass a [child] to keep your own Flutter widget (a form field, a card) and
/// open the native menu when it is tapped. On iOS an invisible native button
/// covers the child; elsewhere the child opens a Material `PopupMenuButton`.
///
/// ```dart
/// GlassPopupButton(
///   items: NativeItem.texts(eventTypes),
///   selectedIndex: selected,
///   onChanged: (i) => setState(() => selected = i),
///   child: MyDropdownField(value: selected == null ? null : eventTypes[selected!]),
/// )
/// ```
class GlassPopupButton extends StatelessWidget {
  /// Creates a pop-up button.
  const GlassPopupButton({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.label,
    this.width,
    this.height = 50,
    this.style,
    this.fallback,
    this.placeholder,
    this.child,
  });

  /// Options.
  final List<NativeItem> items;

  /// Index of the selected option, or `null` for none: the button then shows
  /// [placeholder].
  final int? selectedIndex;

  /// Called with the index of the chosen option; `null` disables it.
  final ValueChanged<int>? onChanged;

  /// Optional label in front of the button (the row then fills the width).
  final String? label;

  /// Width of the native view; defaults to the available width.
  final double? width;

  /// Height of the native view.
  final double height;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to a `DropdownButton`.
  final Widget? fallback;

  /// Text shown while [selectedIndex] is `null`.
  final String? placeholder;

  /// Your own widget to show instead of the native button. Tapping it opens
  /// the native menu on iOS and a Material `PopupMenuButton` elsewhere.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final selectedIndex = this.selectedIndex;
    if (selectedIndex != null) {
      debugCheckIndex('GlassPopupButton', selectedIndex, items.length);
    }
    final onChanged = this.onChanged;
    final child = this.child;
    if (child != null) return _overlay(context, child, onChanged);
    final dropdown = DropdownButton<int>(
      value: selectedIndex,
      hint: placeholder == null ? null : Text(placeholder!),
      onChanged: onChanged == null
          ? null
          : (index) => index != null ? onChanged(index) : null,
      items: [
        for (var i = 0; i < items.length; i++)
          DropdownMenuItem(value: i, child: Text(items[i].title)),
      ],
    );
    final fitWidth =
        textWidth(context, label) +
        items.fold<double>(
          0,
          (widest, item) => widest > textWidth(context, item.title)
              ? widest
              : textWidth(context, item.title),
        ) +
        80;
    return GlassyView(
      id: 'glassy-popup-button',
      controlled: true,
      width: width,
      height: height,
      fitWidth: fitWidth,
      enabled: onChanged != null,
      style: style,
      fallback:
          fallback ??
          (label == null
              ? dropdown
              : fitFallback(
                  fitWidth + 24,
                  Row(
                    children: [
                      Expanded(child: Text(label!)),
                      dropdown,
                    ],
                  ),
                )),
      config: NativeComponentConfig(
        title: label,
        placeholder: placeholder,
        items: indexedItems(items),
        value: selectedIndex == null ? null : '$selectedIndex',
      ),
      onEvent: (event) {
        final index = indexOf(event);
        if (event.isChange && index != null) onChanged?.call(index);
      },
    );
  }

  Widget _overlay(
    BuildContext context,
    Widget child,
    ValueChanged<int>? onChanged,
  ) {
    if (!isNativePlatform) {
      return fallback ??
          PopupMenuButton<int>(
            enabled: onChanged != null,
            initialValue: selectedIndex,
            onSelected: onChanged,
            itemBuilder: (_) => [
              for (var i = 0; i < items.length; i++)
                PopupMenuItem(value: i, child: Text(items[i].title)),
            ],
            child: child,
          );
    }
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: GlassyView(
            id: 'glassy-popup-button',
            controlled: true,
            enabled: onChanged != null,
            style: style,
            fallback: fallback,
            config: NativeComponentConfig(
              placeholder: placeholder,
              items: indexedItems(items),
              value: selectedIndex == null ? null : '$selectedIndex',
              extra: const {'overlay': true},
            ),
            onEvent: (event) {
              final index = indexOf(event);
              if (event.isChange && index != null) onChanged?.call(index);
            },
          ),
        ),
      ],
    );
  }
}
