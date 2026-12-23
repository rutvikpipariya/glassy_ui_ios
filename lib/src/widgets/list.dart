import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import 'glassy_view.dart';
import 'material_fallback.dart';

/// A native inset grouped list, like the Settings app: sections of rows with
/// an icon, title, subtitle and chevron, all drawn by SwiftUI. It scrolls
/// itself: put it in `Expanded` to fill the screen. Inside a `Column` or
/// `ListView` it is as tall as its rows. Falls back to Material cards of
/// `ListTile`s.
///
/// Each section is a [NativeItem.section]: a header (empty for none) and its
/// rows. A row's
/// [NativeItem.tintColor] colors its icon; [NativeItemRole.destructive] makes
/// it red without a chevron.
///
/// ```dart
/// GlassList(
///   sections: const [
///     NativeItem.section('Account', [
///       NativeItem.symbol('My Profile', 'person', id: 'profile',
///           subtitle: 'Manage your details'),
///       NativeItem.symbol('About Us', 'info.circle', id: 'about'),
///     ]),
///     NativeItem.section('', [
///       NativeItem.symbol('Log Out', 'rectangle.portrait.and.arrow.right',
///           id: 'logout', role: NativeItemRole.destructive),
///     ]),
///   ],
///   onSelected: (row) => debugPrint(row.id),
/// )
/// ```
class GlassList extends StatelessWidget {
  /// Creates a grouped list.
  const GlassList({
    super.key,
    required this.sections,
    required this.onSelected,
    this.showChevron = true,
    this.width,
    this.height,
    this.style,
    this.fallback,
  });

  /// Sections; their [NativeItem.children] are the rows.
  final List<NativeItem> sections;

  /// Called with the tapped row, as given in [sections]; `null` disables the
  /// list.
  final ValueChanged<NativeItem>? onSelected;

  /// Shows a disclosure chevron on rows that are not destructive.
  final bool showChevron;

  /// Width of the native view; defaults to the available width.
  final double? width;

  /// Height of the native view; defaults to the available height.
  final double? height;

  /// Appearance. `surfaceColor` is the row background, `backgroundColor` the
  /// list background (transparent by default), `padding` the side margins.
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to Material cards.
  final Widget? fallback;

  static final _verticalDrags = <Factory<OneSequenceGestureRecognizer>>{
    Factory<OneSequenceGestureRecognizer>(VerticalDragGestureRecognizer.new),
  };

  @override
  Widget build(BuildContext context) {
    final onSelected = this.onSelected;
    final rows = {
      for (final (s, section) in sections.indexed)
        for (final (r, row) in section.children.indexed) '$s.$r': row,
    };
    final native = [
      for (final (s, section) in sections.indexed)
        NativeItem(
          id: 's$s',
          title: section.title,
          children: [
            for (final (r, row) in section.children.indexed)
              _withId(row, '$s.$r'),
          ],
        ),
    ];
    final fitHeight =
        sections.length * 56.0 +
        sections.fold<int>(0, (n, s) => n + s.children.length) * 64.0;
    return GlassyView(
      id: 'glassy-list',
      width: width,
      height: height,
      fitWidth: 320,
      fitHeight: fitHeight,
      enabled: onSelected != null,
      style: style,
      gestureRecognizers: _verticalDrags,
      fallback:
          fallback ??
          FitBox(
            id: 'glassy-list',
            width: width,
            height: height,
            fitWidth: 320,
            fitHeight: fitHeight,
            child: _materialList(context),
          ),
      config: NativeComponentConfig(
        items: native,
        extra: {if (!showChevron) 'chevron': false},
      ),
      onEvent: (event) {
        final row = rows[event.value];
        if (event.isSelect && row != null) onSelected?.call(row);
      },
    );
  }

  static NativeItem _withId(NativeItem row, String id) => NativeItem(
    id: id,
    title: row.title,
    subtitle: row.subtitle,
    image: row.icon,
    role: row.role,
    badge: row.badge,
    enabled: row.enabled,
    tintColor: row.tintColor,
  );

  Widget _materialList(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const .all(16),
      children: [
        for (final section in sections) ...[
          if (section.title.isNotEmpty)
            Padding(
              padding: const .fromLTRB(16, 8, 16, 8),
              child: Text(section.title, style: theme.textTheme.labelLarge),
            ),
          Card(
            margin: const .only(bottom: 16),
            clipBehavior: .antiAlias,
            child: Column(
              children: [
                for (final row in section.children) _materialRow(theme, row),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _materialRow(ThemeData theme, NativeItem row) {
    final destructive = row.role == .destructive;
    final color =
        row.tintColor ??
        (destructive ? theme.colorScheme.error : theme.colorScheme.primary);
    final onSelected = this.onSelected;
    return ListTile(
      enabled: row.enabled && onSelected != null,
      leading: row.icon == null
          ? null
          : Icon(materialIcon(row.icon), color: color),
      title: Text(
        row.title,
        style: destructive ? TextStyle(color: color) : null,
      ),
      subtitle: row.subtitle == null ? null : Text(row.subtitle!),
      trailing: showChevron && !destructive
          ? const Icon(Icons.chevron_right)
          : null,
      onTap: onSelected == null ? null : () => onSelected(row),
    );
  }
}
