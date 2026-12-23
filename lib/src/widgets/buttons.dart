import 'package:material_ui/material_ui.dart';

import '../config.dart';
import 'glassy_view.dart';
import 'material_fallback.dart';

/// A glass button with a label and/or icon.
///
/// Set [onPressed] to `null` to disable it. Falls back to a Material
/// `FilledButton` (prominent) or `OutlinedButton`.
///
/// ```dart
/// GlassButton(
///   label: 'Continue',
///   icon: const NativeImage.symbol('arrow.right'),
///   prominent: true,
///   onPressed: next,
/// )
/// ```
class GlassButton extends StatelessWidget {
  /// Creates a glass button.
  const GlassButton({
    super.key,
    required this.onPressed,
    this.label,
    this.icon,
    this.prominent = false,
    this.size,
    this.width,
    this.height = 50,
    this.style,
    this.fallback,
    this.loading = false,
    this.iconAtEnd = false,
    this.foregroundColor,
    this.cornerRadius,
  }) : assert(label != null || icon != null);

  /// Called when the button is tapped; `null` disables the button.
  final VoidCallback? onPressed;

  /// Button text.
  final String? label;

  /// Optional icon, usually an SF Symbol.
  final NativeImage? icon;

  /// Filled (`.glassProminent`) instead of clear glass.
  final bool prominent;

  /// Native control size; defaults to regular.
  final NativeControlSize? size;

  /// Width of the native view; defaults to the available width, or to fit
  /// the label inside a `Row`.
  final double? width;

  /// Height of the native view.
  final double height;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to a Material button.
  final Widget? fallback;

  /// Show a spinner instead of the content and ignore taps. The button keeps
  /// its size, so nothing around it moves.
  final bool loading;

  /// Put [icon] after [label] instead of before it.
  final bool iconAtEnd;

  /// Color of the label and icon.
  final Color? foregroundColor;

  /// Corner radius; `null` keeps the system shape.
  final double? cornerRadius;

  @override
  Widget build(BuildContext context) {
    final onPressed = loading ? null : this.onPressed;
    final child = loading
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : icon == null
        ? Text(label ?? '')
        : label == null
        ? materialImage(icon, size: 20)
        : Row(
            mainAxisSize: .min,
            children: [
              if (!iconAtEnd) materialImage(icon, size: 18),
              if (!iconAtEnd) const SizedBox(width: 8),
              Text(label!),
              if (iconAtEnd) const SizedBox(width: 8),
              if (iconAtEnd) materialImage(icon, size: 18),
            ],
          );
    return GlassyView(
      id: 'glassy-button',
      width: width,
      height: height,
      fitWidth: textWidth(context, label) + (icon == null ? 40 : 66),
      enabled: this.onPressed != null,
      style: (style ?? const NativeStyle()).copyWith(controlSize: size),
      fallback:
          fallback ??
          (prominent
              ? FilledButton(
                  onPressed: onPressed,
                  style: _shape(FilledButton.styleFrom),
                  child: child,
                )
              : OutlinedButton(
                  onPressed: onPressed,
                  style: _shape(OutlinedButton.styleFrom),
                  child: child,
                )),
      config: NativeComponentConfig(
        title: label,
        image: icon,
        extra: {
          'prominent': prominent,
          if (loading) 'loading': true,
          if (iconAtEnd) 'iconAtEnd': true,
          if (foregroundColor != null)
            'foregroundColor': foregroundColor!.toARGB32(),
          'cornerRadius': ?cornerRadius,
        },
      ),
      onEvent: (event) {
        if (event.isTap) onPressed?.call();
      },
    );
  }

  ButtonStyle? _shape(
    ButtonStyle Function({Color? foregroundColor, OutlinedBorder? shape})
    styleFrom,
  ) => foregroundColor == null && cornerRadius == null
      ? null
      : styleFrom(
          foregroundColor: foregroundColor,
          shape: cornerRadius == null
              ? null
              : RoundedRectangleBorder(borderRadius: .circular(cornerRadius!)),
        );
}

/// A circular glass icon button, e.g. for `AppBar.actions`. Set [onPressed]
/// to `null` to disable it. Falls back to a Material `IconButton`.
///
/// ```dart
/// GlassIconButton(
///   icon: const NativeImage.symbol('person.crop.circle'),
///   semanticLabel: 'Profile',
///   onPressed: openProfile,
/// )
/// ```
class GlassIconButton extends StatelessWidget {
  /// Creates a glass icon button.
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.size = 44,
    this.iconSize = 18,
    this.prominent = false,
    this.style,
    this.fallback,
    this.iconColor,
  });

  /// Icon, usually an SF Symbol.
  final NativeImage icon;

  /// Called when the button is tapped; `null` disables the button.
  final VoidCallback? onPressed;

  /// VoiceOver label (and tooltip on other platforms).
  final String? semanticLabel;

  /// Width and height of the tappable area.
  final double size;

  /// Point size of the icon.
  final double iconSize;

  /// Filled (`.glassProminent`) instead of clear glass.
  final bool prominent;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to an `IconButton`.
  final Widget? fallback;

  /// Color of the icon. `null` keeps the button style's color: the tint on
  /// glass, white on prominent glass.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final iconWidget = materialImage(icon, size: iconSize + 4);
    return GlassyView(
      id: 'glassy-icon-button',
      width: size,
      height: size,
      enabled: onPressed != null,
      style: style,
      fallback:
          fallback ??
          (prominent
              ? IconButton.filled(
                  onPressed: onPressed,
                  tooltip: semanticLabel,
                  icon: iconWidget,
                )
              : IconButton(
                  onPressed: onPressed,
                  tooltip: semanticLabel,
                  icon: iconWidget,
                )),
      config: NativeComponentConfig(
        image: icon,
        extra: {
          'prominent': prominent,
          'iconSize': iconSize,
          'iconColor': ?iconColor,
          if (semanticLabel != null) 'label': semanticLabel,
        },
      ),
      onEvent: (event) {
        if (event.isTap) onPressed?.call();
      },
    );
  }
}

/// A glass back button (`chevron.backward`). Pops the current route unless
/// [onPressed] is given. Falls back to a Material `BackButton`.
class GlassBackButton extends StatelessWidget {
  /// Creates a glass back button.
  const GlassBackButton({super.key, this.onPressed, this.style});

  /// Called when tapped; defaults to `Navigator.maybePop`.
  final VoidCallback? onPressed;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  @override
  Widget build(BuildContext context) {
    void back() =>
        onPressed != null ? onPressed!() : Navigator.maybePop(context);
    return GlassIconButton(
      icon: const .symbol('chevron.backward'),
      semanticLabel: 'Back',
      onPressed: back,
      style: style,
      fallback: BackButton(onPressed: back),
    );
  }
}

/// A glass close button (`xmark`). Pops the current route unless
/// [onPressed] is given. Falls back to a Material `CloseButton`.
class GlassCloseButton extends StatelessWidget {
  /// Creates a glass close button.
  const GlassCloseButton({super.key, this.onPressed, this.style});

  /// Called when tapped; defaults to `Navigator.maybePop`.
  final VoidCallback? onPressed;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  @override
  Widget build(BuildContext context) {
    void close() =>
        onPressed != null ? onPressed!() : Navigator.maybePop(context);
    return GlassIconButton(
      icon: const .symbol('xmark'),
      semanticLabel: 'Close',
      onPressed: close,
      style: style,
      fallback: CloseButton(onPressed: close),
    );
  }
}

/// A tinted glass floating action button for `Scaffold.floatingActionButton`.
///
/// Give it [actions] and it expands into a column of labelled glass actions
/// instead of calling [onPressed].
///
/// ```dart
/// GlassFloatingActionButton(
///   actions: const [
///     NativeItem.symbol('Photo', 'photo'),
///     NativeItem.symbol('Note', 'note.text'),
///   ],
///   onActionSelected: (index) => create(index),
/// )
/// ```
class GlassFloatingActionButton extends StatefulWidget {
  /// Creates a glass floating action button.
  const GlassFloatingActionButton({
    super.key,
    this.icon = const .symbol('plus'),
    this.onPressed,
    this.actions = const [],
    this.onActionSelected,
    this.semanticLabel,
    this.style,
    this.fallback,
  });

  /// Icon of the main button.
  final NativeImage icon;

  /// Called when tapped (only without [actions]).
  final VoidCallback? onPressed;

  /// Actions shown above the button when it expands.
  final List<NativeItem> actions;

  /// Called with the index of the chosen action.
  final ValueChanged<int>? onActionSelected;

  /// VoiceOver label of the main button.
  final String? semanticLabel;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to a
  /// `FloatingActionButton`, which opens a menu of [actions] if there are any.
  final Widget? fallback;

  @override
  State<GlassFloatingActionButton> createState() =>
      _GlassFloatingActionButtonState();
}

class _GlassFloatingActionButtonState extends State<GlassFloatingActionButton> {
  static const double _buttonSize = 64;
  static const double _actionHeight = 56;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    // Platform views take every touch in their bounds, so the view only grows
    // while the actions are showing.
    return GlassyView(
      id: 'glassy-fab',
      width: _expanded ? 240 : _buttonSize,
      height: _expanded
          ? _buttonSize + widget.actions.length * _actionHeight
          : _buttonSize,
      style: widget.style,
      fallback: widget.fallback ?? _materialFab(),
      config: NativeComponentConfig(
        title: widget.semanticLabel,
        image: widget.icon,
        items: indexedItems(widget.actions),
      ),
      onEvent: (event) {
        switch (event.name) {
          case 'tap':
            widget.onPressed?.call();
          case 'select':
            final index = indexOf(event);
            if (index != null) widget.onActionSelected?.call(index);
          case 'expanded':
            setState(() => _expanded = event.value == true);
        }
      },
    );
  }

  Widget _materialFab() {
    final icon = materialImage(widget.icon);
    if (widget.actions.isEmpty) {
      return FloatingActionButton(
        onPressed: widget.onPressed,
        tooltip: widget.semanticLabel,
        child: icon,
      );
    }
    return MenuAnchor(
      menuChildren: [
        for (var i = 0; i < widget.actions.length; i++)
          MenuItemButton(
            leadingIcon: widget.actions[i].icon == null
                ? null
                : materialImage(widget.actions[i].icon, size: 20),
            onPressed: widget.actions[i].enabled
                ? () => widget.onActionSelected?.call(i)
                : null,
            child: Text(widget.actions[i].title),
          ),
      ],
      builder: (context, controller, _) => FloatingActionButton(
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        tooltip: widget.semanticLabel,
        child: icon,
      ),
    );
  }
}

/// A circular avatar (initials or photo) that opens a native menu.
///
/// ```dart
/// GlassAvatarButton(
///   initials: 'RP',
///   items: const [
///     NativeItem.symbol('Profile', 'person'),
///     NativeItem.symbol('Sign Out', 'rectangle.portrait.and.arrow.right',
///         role: NativeItemRole.destructive),
///   ],
///   onSelected: (id) => debugPrint(id),
/// )
/// ```
class GlassAvatarButton extends StatelessWidget {
  /// Creates an avatar menu button.
  const GlassAvatarButton({
    super.key,
    required this.items,
    required this.onSelected,
    this.initials,
    this.image,
    this.size = 40,
    this.style,
    this.fallback,
  });

  /// Menu entries (roles and nested `children` supported).
  final List<NativeItem> items;

  /// Called with the id of the chosen entry (`NativeItem.id`, or its title).
  final ValueChanged<String> onSelected;

  /// Initials shown on a tinted gradient when there is no [image].
  final String? initials;

  /// Profile photo (`NativeImage.asset` or `.bytes`).
  final NativeImage? image;

  /// Diameter of the avatar.
  final double size;

  /// Appearance. `tintColor` colors the gradient.
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to a `CircleAvatar` that
  /// opens a popup menu.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final photo = image?.assetPath != null || image?.bytes != null;
    return GlassyView(
      id: 'glassy-avatar-button',
      width: size,
      height: size,
      style: style,
      fallback:
          fallback ??
          PopupMenuButton<String>(
            onSelected: onSelected,
            itemBuilder: (_) => materialMenuEntries(items),
            child: CircleAvatar(
              radius: size / 2,
              backgroundColor: style?.tintColor,
              child: photo
                  ? ClipOval(child: materialImage(image, size: size))
                  : Text(initials ?? ''),
            ),
          ),
      config: NativeComponentConfig(
        title: initials,
        image: image,
        items: items,
      ),
      onEvent: (event) {
        if (event.stringValue case final id? when event.isSelect) {
          onSelected(id);
        }
      },
    );
  }
}

/// An artwork tile with a glass badge, e.g. a video or album cover.
///
/// ```dart
/// GlassImageButton(
///   image: const NativeImage.asset('assets/cover.jpg'),
///   onPressed: play,
/// )
/// ```
class GlassImageButton extends StatelessWidget {
  /// Creates an image button.
  const GlassImageButton({
    super.key,
    required this.image,
    required this.onPressed,
    this.badge = 'play.fill',
    this.semanticLabel,
    this.width = 160,
    this.height = 160,
    this.cornerRadius = 18,
    this.style,
    this.fallback,
  });

  /// Artwork (`NativeImage.asset` / `.bytes`; a symbol draws a gradient tile).
  final NativeImage image;

  /// Called when the tile is tapped; `null` disables it.
  final VoidCallback? onPressed;

  /// SF Symbol of the glass badge; `null` hides it.
  final String? badge;

  /// VoiceOver label.
  final String? semanticLabel;

  /// Width of the tile.
  final double width;

  /// Height of the tile.
  final double height;

  /// Corner radius of the tile.
  final double cornerRadius;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to a tappable rounded image.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(cornerRadius);
    return GlassyView(
      id: 'glassy-image-button',
      width: width,
      height: height,
      enabled: onPressed != null,
      fallback:
          fallback ??
          Semantics(
            button: true,
            label: semanticLabel,
            child: InkWell(
              onTap: onPressed,
              borderRadius: radius,
              child: ClipRRect(
                borderRadius: radius,
                child: SizedBox(
                  width: width,
                  height: height,
                  child: Stack(
                    fit: .expand,
                    children: [
                      materialImage(image, size: width),
                      if (badge != null)
                        Center(
                          child: CircleAvatar(
                            backgroundColor: Colors.black38,
                            foregroundColor: Colors.white,
                            child: Icon(materialIcon(.symbol(badge!))),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      style: (style ?? const NativeStyle()).copyWith(
        cornerRadius: cornerRadius,
      ),
      config: NativeComponentConfig(
        title: semanticLabel,
        image: image,
        extra: {'badge': badge ?? ''},
      ),
      onEvent: (event) {
        if (event.isTap) onPressed?.call();
      },
    );
  }
}
