import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../native_component.dart';
import '../native_dialog.dart';
import '../native_system.dart';
import 'glassy_view.dart';
import 'material_fallback.dart';

/// Opens a native menu from any Flutter widget.
///
/// Tapping [child] opens the menu. Give it an [onTap] and the tap is yours:
/// the menu then opens on a long press, like a context menu. Falls back to a
/// Material popup menu. Before iOS 17.4 the choices open as an action sheet.
///
/// ```dart
/// GlassMenuAnchor(
///   items: const [
///     NativeItem.symbol('Share', 'square.and.arrow.up'),
///     NativeItem.symbol('Delete', 'trash', role: NativeItemRole.destructive),
///   ],
///   onTap: openPhoto,
///   onSelected: (choice) => debugPrint(choice),
///   child: Image.asset('assets/photo.jpg'),
/// )
/// ```
class GlassMenuAnchor extends StatefulWidget {
  /// Creates a menu around [child].
  const GlassMenuAnchor({
    super.key,
    required this.child,
    required this.items,
    required this.onSelected,
    this.onTap,
    this.enabled = true,
    this.style,
  });

  /// The widget that opens the menu.
  final Widget child;

  /// Menu entries. Entries with `children` open a submenu.
  final List<NativeItem> items;

  /// Called with the id (or title) of the chosen entry.
  final ValueChanged<String> onSelected;

  /// Called on tap. When set, the menu opens on a long press instead.
  final VoidCallback? onTap;

  /// Whether the menu can open. [onTap] keeps working when it can't.
  final bool enabled;

  /// Appearance of the native menu.
  final NativeStyle? style;

  @override
  State<GlassMenuAnchor> createState() => _GlassMenuAnchorState();
}

class _GlassMenuAnchorState extends State<GlassMenuAnchor> {
  NativeComponentController? _native;

  Future<void> _open() async {
    if (isNativePlatform) {
      if (widget.onTap != null) unawaited(NativeSystem.haptic(.medium));
      await _native?.send('open');
      return;
    }
    final box = context.findRenderObject()! as RenderBox;
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final choice = await showMenu<String>(
      context: context,
      position: .fromRect(
        box.localToGlobal(.zero, ancestor: overlay) & box.size,
        Offset.zero & overlay.size,
      ),
      items: materialMenuEntries(widget.items),
    );
    if (choice != null && mounted) widget.onSelected(choice);
  }

  static List<NativeItem> _leaves(List<NativeItem> items) => [
    for (final item in items)
      if (item.children.isEmpty) item else ..._leaves(item.children),
  ];

  Future<void> _openSheet() async {
    final choice = await NativeDialog.actionSheet(
      actions: [
        ..._leaves(widget.items).where((item) => item.enabled),
        const NativeItem(id: _cancel, title: 'Cancel', role: .cancel),
      ],
      context: context,
    );
    if (choice != null && choice != _cancel && mounted) {
      widget.onSelected(choice);
    }
  }

  static const _cancel = 'glassy-cancel';

  @override
  Widget build(BuildContext context) {
    final open = widget.enabled ? _open : null;
    return GestureDetector(
      behavior: .opaque,
      onTap: widget.onTap ?? open,
      onLongPress: widget.onTap == null ? null : open,
      child: !isNativePlatform
          ? widget.child
          : Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: GlassyView(
                        id: 'glassy-menu-anchor',
                        style: widget.style,
                        fallback: null,
                        config: NativeComponentConfig(items: widget.items),
                        onCreated: (controller) => _native = controller,
                        onEvent: (event) {
                          final id = event.stringValue;
                          if (event.isSelect && id != null) {
                            widget.onSelected(id);
                          }
                          if (event.name == 'unsupported') _openSheet();
                        },
                      ),
                    ),
                  ),
                ),
                widget.child,
              ],
            ),
    );
  }
}
