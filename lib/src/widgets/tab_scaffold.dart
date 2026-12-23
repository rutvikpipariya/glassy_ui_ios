import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import 'navigation.dart';
import 'surface.dart';

/// A page with a [GlassTabBar], ready to use as your app's `home`.
///
/// It keeps the selected tab, keeps each page's state, lets pages scroll
/// under the glass, and shrinks the bar while the user scrolls down. For full
/// control, use [GlassTabBar] in your own `Scaffold` instead.
///
/// ```dart
/// GlassTabScaffold(
///   tabs: const [
///     NativeItem.symbol('Home', 'house.fill'),
///     NativeItem.symbol('Profile', 'person.fill'),
///   ],
///   pages: const [HomePage(), ProfilePage()],
/// )
/// ```
class GlassTabScaffold extends StatefulWidget {
  /// Creates a page with a glass tab bar.
  const GlassTabScaffold({
    super.key,
    required this.tabs,
    required this.pages,
    this.initialIndex = 0,
    this.onTabChanged,
    this.minimizeOnScroll = true,
    this.action,
    this.onAction,
    this.appBar,
    this.backgroundColor,
    this.style,
    this.barStyle,
    this.controller,
    this.accessory,
    this.onAccessoryTap,
  }) : assert(tabs.length == pages.length, 'Give one page for each tab.'),
       assert(initialIndex >= 0 && initialIndex < tabs.length);

  /// Tabs: title, SF Symbol and optional `badge`.
  final List<NativeItem> tabs;

  /// One page per tab, built the first time its tab is opened.
  final List<Widget> pages;

  /// Tab shown first.
  final int initialIndex;

  /// Called after the user switches to another tab.
  final ValueChanged<int>? onTabChanged;

  /// Shrink the bar to the selected tab while scrolling down (iOS only).
  final bool minimizeOnScroll;

  /// Separate round button beside the bar, see [GlassTabBar.action].
  final NativeItem? action;

  /// Called when [action] is tapped.
  final VoidCallback? onAction;

  /// Optional app bar above the pages.
  final PreferredSizeWidget? appBar;

  /// Page background; defaults to the theme's.
  final Color? backgroundColor;

  /// Appearance of the tab bar.
  final NativeStyle? style;

  /// Colors and sizes of the tabs.
  final GlassTabBarStyle? barStyle;

  /// Switches tabs from your code: set its `value` to a tab's index. It also
  /// follows the user's taps. Its first value replaces [initialIndex].
  final ValueNotifier<int>? controller;

  /// Small widget in its own glass capsule above the bar, such as a mini
  /// player.
  final Widget? accessory;

  /// Called when [accessory] is tapped.
  final VoidCallback? onAccessoryTap;

  @override
  State<GlassTabScaffold> createState() => _GlassTabScaffoldState();
}

class _GlassTabScaffoldState extends State<GlassTabScaffold> {
  late int _index = _valid(widget.controller?.value ?? widget.initialIndex);
  late final _opened = <int>{_index};
  bool _minimized = false;

  int _valid(int index) => index.clamp(0, widget.tabs.length - 1);

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_follow);
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_follow);
    super.dispose();
  }

  void _follow() {
    final index = _valid(widget.controller!.value);
    if (index != _index) _show(index);
  }

  void _show(int index) => setState(() {
    _index = index;
    _opened.add(index);
    _minimized = false;
  });

  @override
  void didUpdateWidget(GlassTabScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_follow);
      widget.controller?.addListener(_follow);
      _index = _valid(widget.controller?.value ?? _index);
    }
    if (_index >= widget.tabs.length) _index = widget.tabs.length - 1;
    _opened.add(_index);
    if (!widget.minimizeOnScroll) _minimized = false;
  }

  bool _onScroll(UserScrollNotification notification) {
    if (!widget.minimizeOnScroll || notification.metrics.axis != .vertical) {
      return false;
    }
    final minimized = switch (notification.direction) {
      ScrollDirection.reverse => true,
      ScrollDirection.forward => false,
      ScrollDirection.idle => _minimized,
    };
    if (minimized != _minimized) setState(() => _minimized = minimized);
    return false;
  }

  void _select(int index) {
    final changed = index != _index;
    _show(index);
    widget.controller?.value = index;
    if (changed) widget.onTabChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final bar = GlassTabBar(
      items: widget.tabs,
      selectedIndex: _index,
      onChanged: _select,
      minimized: _minimized,
      onExpand: () => setState(() => _minimized = false),
      action: widget.action,
      onAction: widget.onAction,
      style: widget.style,
      barStyle: widget.barStyle,
    );
    return Scaffold(
      extendBody: true,
      appBar: widget.appBar,
      backgroundColor: widget.backgroundColor,
      body: NotificationListener<UserScrollNotification>(
        onNotification: _onScroll,
        child: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < widget.pages.length; i++)
              _opened.contains(i) ? widget.pages[i] : const SizedBox.shrink(),
          ],
        ),
      ),
      bottomNavigationBar: widget.accessory == null
          ? bar
          : Column(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              children: [
                Padding(
                  padding: const .fromLTRB(16, 0, 16, 8),
                  child: GlassSurface(
                    capsule: true,
                    padding: const .symmetric(horizontal: 16, vertical: 10),
                    onTap: widget.onAccessoryTap,
                    style: widget.style,
                    child: widget.accessory!,
                  ),
                ),
                bar,
              ],
            ),
    );
  }
}
