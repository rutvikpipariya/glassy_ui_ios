import 'package:material_ui/material_ui.dart';
import 'package:glassy_ui_ios/glassy_ui_ios.dart';

import 'showcase.dart';

/// Every `Glass…` widget and native presenter, grouped like the catalog.
/// Each section is a standalone widget so apps can show them separately.
class WidgetsGalleryPage extends StatelessWidget {
  const WidgetsGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Glass Widgets')),
          SliverPadding(
            padding: const .fromLTRB(16, 0, 16, 8),
            sliver: SliverToBoxAdapter(
              child: GlassButton(
                label: 'Open the travel app demo',
                icon: const .symbol('arrow.right'),
                iconAtEnd: true,
                prominent: true,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const ShowcasePage()),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const .fromLTRB(16, 0, 16, 120),
            sliver: SliverList.list(
              children: const [
                BasicsDemo(),
                NavigationDemo(),
                ButtonsDemo(),
                MenusDemo(),
                ControlsDemo(),
                InputDemo(),
                ProgressMediaDemo(),
                PresentersDemo(),
              ],
            ),
          ),
        ],
      ),
      // Lift the button above a floating tab bar the page scrolls under
      // (`Scaffold.extendBody` adds the bar's height to the bottom padding).
      floatingActionButton: Padding(
        padding: .only(
          bottom:
              MediaQuery.paddingOf(context).bottom -
              MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: GlassFloatingActionButton(
          actions: const [
            .symbol('Photo', 'photo'),
            .symbol('Note', 'note.text'),
            .symbol('Reminder', 'checklist'),
          ],
          onActionSelected: (index) => report(context, 'FAB action $index'),
        ),
      ),
    );
  }
}

/// Shows what happened as a native toast (a snack bar elsewhere).
void report(BuildContext context, String message) {
  NativeToast.show(message, icon: 'hand.tap.fill', context: context);
}

/// A titled group of demos.
// MARK: - Basics

/// The four things every widget does the same way: sizing itself, turning
/// off with a `null` callback, following a [GlassTheme], and simple items.
class BasicsDemo extends StatefulWidget {
  const BasicsDemo({super.key});

  @override
  State<BasicsDemo> createState() => _BasicsDemoState();
}

class _BasicsDemoState extends State<BasicsDemo> {
  bool _enabled = true;
  int _size = 1;

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'The Basics',
      children: [
        DemoTile(
          name: 'Sizes itself in a Row',
          child: Row(
            mainAxisAlignment: .center,
            children: [
              GlassButton(label: 'Cancel', onPressed: () {}),
              const SizedBox(width: 12),
              GlassButton(label: 'Save', prominent: true, onPressed: () {}),
            ],
          ),
        ),
        DemoTile(
          name: 'onPressed: null disables',
          child: Column(
            children: [
              GlassSwitch(
                label: 'Buttons enabled',
                value: _enabled,
                onChanged: (v) => setState(() => _enabled = v),
              ),
              const SizedBox(height: 8),
              GlassButton(
                label: 'Continue',
                prominent: true,
                onPressed: _enabled ? () => report(context, 'Continue') : null,
              ),
            ],
          ),
        ),
        DemoTile(
          name: 'GlassTheme',
          child: GlassTheme(
            style: const NativeStyle(
              tintColor: Colors.teal,
              fontDesign: .rounded,
            ),
            child: Column(
              children: [
                GlassSegmentedControl(
                  items: NativeItem.texts(['S', 'M', 'L', 'XL']),
                  selectedIndex: _size,
                  onChanged: (i) => setState(() => _size = i),
                ),
                const SizedBox(height: 8),
                GlassButton(
                  label: 'Add to bag',
                  icon: const .symbol('bag'),
                  prominent: true,
                  onPressed: () => report(context, 'Added'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class DemoSection extends StatelessWidget {
  const DemoSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .only(top: 24),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            margin: .zero,
            child: Padding(
              padding: const .all(16),
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) const Divider(height: 32),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A demo with the widget's name above it.
class DemoTile extends StatelessWidget {
  const DemoTile({
    super.key,
    required this.name,
    required this.child,
    this.center = true,
  });

  final String name;
  final Widget child;
  final bool center;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Text(
          name,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontFamily: 'Menlo',
          ),
        ),
        const SizedBox(height: 10),
        center ? Center(child: child) : child,
      ],
    );
  }
}

// MARK: - Navigation

class NavigationDemo extends StatefulWidget {
  const NavigationDemo({super.key});

  @override
  State<NavigationDemo> createState() => _NavigationDemoState();
}

class _NavigationDemoState extends State<NavigationDemo> {
  int _tab = 0;
  bool _expandable = false;
  bool _minimized = false;

  static const _tabs = [
    NativeItem.symbol('Home', 'house.fill'),
    NativeItem.symbol('Search', 'magnifyingglass'),
    NativeItem.symbol('Inbox', 'tray.fill', badge: '3'),
    NativeItem.symbol('Profile', 'person.crop.circle.fill'),
  ];

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Navigation',
      children: [
        DemoTile(
          name: 'GlassTabBar',
          center: false,
          child: Column(
            children: [
              GlassTabBar(
                items: _tabs,
                selectedIndex: _tab,
                expandable: _expandable,
                safeArea: false,
                onChanged: (i) => setState(() => _tab = i),
                fallback: NavigationBar(
                  selectedIndex: _tab,
                  onDestinationSelected: (i) => setState(() => _tab = i),
                  destinations: [
                    for (final tab in _tabs)
                      NavigationDestination(
                        icon: const Icon(Icons.circle_outlined),
                        label: tab.title,
                      ),
                  ],
                ),
              ),
              GlassSwitch(
                label: 'expandable',
                value: _expandable,
                onChanged: (v) => setState(() => _expandable = v),
              ),
            ],
          ),
        ),
        DemoTile(
          name: 'GlassTabBar.action',
          center: false,
          child: GlassTabBar(
            items: _tabs.sublist(0, 3),
            selectedIndex: _tab.clamp(0, 2),
            safeArea: false,
            minimized: _minimized,
            onExpand: () => setState(() => _minimized = false),
            onChanged: (i) => setState(() => _tab = i),
            action: const .symbol(
              'Shrink',
              'arrow.down.right.and.arrow.up.left',
            ),
            onAction: () => setState(() => _minimized = !_minimized),
          ),
        ),
        DemoTile(
          name: 'GlassSurface',
          child: GlassSurface(
            onTap: () => report(context, 'Surface tapped'),
            child: const Text('Any Flutter widget'),
          ),
        ),
        DemoTile(
          name: 'GlassToolbar',
          child: GlassToolbar(
            width: 240,
            items: const [
              .symbol('Share', 'square.and.arrow.up'),
              .symbol('Favorite', 'heart'),
              .symbol('Info', 'info.circle'),
              .symbol('Delete', 'trash', role: .destructive),
            ],
            onPressed: (i) => report(context, 'Toolbar button $i'),
          ),
        ),
        DemoTile(
          name: 'GlassBackButton · GlassCloseButton',
          child: Row(
            mainAxisAlignment: .center,
            children: [
              GlassBackButton(onPressed: () => report(context, 'Back')),
              const SizedBox(width: 16),
              GlassCloseButton(onPressed: () => report(context, 'Close')),
            ],
          ),
        ),
      ],
    );
  }
}

// MARK: - Buttons

class ButtonsDemo extends StatelessWidget {
  const ButtonsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Buttons',
      children: [
        DemoTile(
          name: 'GlassButton',
          child: Row(
            children: [
              Expanded(
                child: GlassButton(
                  label: 'Glass',
                  onPressed: () => report(context, 'Glass button'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GlassButton(
                  label: 'Continue',
                  icon: const .symbol('arrow.right'),
                  prominent: true,
                  onPressed: () => report(context, 'Prominent button'),
                ),
              ),
            ],
          ),
        ),
        DemoTile(
          name: 'GlassIconButton',
          child: Row(
            mainAxisAlignment: .center,
            children: [
              for (final symbol in ['heart.fill', 'message.fill', 'phone.fill'])
                Padding(
                  padding: const .symmetric(horizontal: 8),
                  child: GlassIconButton(
                    icon: .symbol(symbol),
                    semanticLabel: symbol,
                    onPressed: () => report(context, symbol),
                  ),
                ),
              GlassIconButton(
                icon: const .symbol('plus'),
                prominent: true,
                onPressed: () => report(context, 'Prominent icon'),
              ),
            ],
          ),
        ),
        DemoTile(
          name: 'GlassImageButton',
          child: Row(
            mainAxisAlignment: .center,
            children: [
              GlassImageButton(
                image: const .symbol('mountain.2.fill'),
                width: 140,
                height: 140,
                onPressed: () => report(context, 'Play video'),
              ),
              const SizedBox(width: 12),
              GlassImageButton(
                image: const .symbol('music.note'),
                badge: 'headphones',
                width: 140,
                height: 140,
                onPressed: () => report(context, 'Play album'),
              ),
            ],
          ),
        ),
        DemoTile(
          name: 'GlassAvatarButton',
          child: GlassAvatarButton(
            initials: 'RP',
            size: 56,
            items: const [
              .symbol('Profile', 'person'),
              .symbol('Settings', 'gear'),
              .symbol(
                'Sign Out',
                'rectangle.portrait.and.arrow.right',
                role: .destructive,
              ),
            ],
            onSelected: (id) => report(context, id),
          ),
        ),
        const DemoTile(
          name: 'GlassFloatingActionButton',
          child: Text('Bottom-right corner of this page.'),
        ),
      ],
    );
  }
}

// MARK: - Menus

class MenusDemo extends StatefulWidget {
  const MenusDemo({super.key});

  @override
  State<MenusDemo> createState() => _MenusDemoState();
}

class _MenusDemoState extends State<MenusDemo> {
  int _repeat = 1;

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Menus',
      children: [
        DemoTile(
          name: 'GlassMenuButton',
          child: GlassMenuButton(
            title: 'File',
            width: 140,
            items: const [
              .symbol('New File', 'doc.badge.plus'),
              NativeItem(
                title: 'Export As',
                symbol: 'square.and.arrow.up',
                children: [
                  NativeItem(title: 'PDF'),
                  NativeItem(title: 'PNG'),
                ],
              ),
              .symbol('Delete', 'trash', role: .destructive),
            ],
            onSelected: (id) => report(context, id),
          ),
        ),
        DemoTile(
          name: 'GlassMenuButton (overflow)',
          child: GlassMenuButton(
            icon: const .symbol('ellipsis'),
            showChevron: false,
            prominent: false,
            width: 52,
            items: const [
              .symbol('Select', 'checkmark.circle'),
              .symbol('View Options', 'slider.horizontal.3'),
            ],
            onSelected: (id) => report(context, id),
          ),
        ),
        DemoTile(
          name: 'GlassPopupButton',
          child: GlassPopupButton(
            label: 'Repeat',
            items: NativeItem.texts(['Never', 'Daily', 'Weekly', 'Monthly']),
            selectedIndex: _repeat,
            onChanged: (i) => setState(() => _repeat = i),
          ),
        ),
      ],
    );
  }
}

// MARK: - Controls

class ControlsDemo extends StatefulWidget {
  const ControlsDemo({super.key});

  @override
  State<ControlsDemo> createState() => _ControlsDemoState();
}

class _ControlsDemoState extends State<ControlsDemo> {
  int _segment = 1;
  bool _wifi = true;
  double _guests = 2;
  double _brightness = 0.6;
  double _rating = 3;
  int _page = 0;
  bool _terms = false;
  final _filters = {'Vegan'};

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Controls',
      children: [
        DemoTile(
          name: 'GlassSegmentedControl',
          child: GlassSegmentedControl(
            items: NativeItem.texts(['Day', 'Week', 'Month']),
            selectedIndex: _segment,
            onChanged: (i) => setState(() => _segment = i),
          ),
        ),
        DemoTile(
          name: 'GlassSwitch',
          child: GlassSwitch(
            label: 'Wi-Fi',
            value: _wifi,
            onChanged: (v) => setState(() => _wifi = v),
          ),
        ),
        DemoTile(
          name: 'GlassStepper',
          child: GlassStepper(
            label: 'Guests',
            value: _guests,
            min: 1,
            max: 10,
            onChanged: (v) => setState(() => _guests = v),
          ),
        ),
        DemoTile(
          name: 'GlassSlider',
          child: Column(
            children: [
              GlassSlider(
                value: _brightness,
                minIcon: 'sun.min',
                maxIcon: 'sun.max.fill',
                onChanged: (v) => setState(() => _brightness = v),
              ),
              GlassSlider(
                value: _rating,
                min: 1,
                max: 5,
                divisions: 4,
                onChanged: (v) => setState(() => _rating = v),
              ),
              Text(
                'Brightness ${(_brightness * 100).round()}% · '
                'Rating ${_rating.round()}',
              ),
            ],
          ),
        ),
        DemoTile(
          name: 'GlassPageIndicator',
          child: GlassPageIndicator(
            count: 4,
            currentIndex: _page,
            onChanged: (i) => setState(() => _page = i),
          ),
        ),
        DemoTile(
          name: 'GlassCheckbox',
          child: GlassCheckbox(
            label: 'I agree to the terms',
            value: _terms,
            onChanged: (v) => setState(() => _terms = v),
          ),
        ),
        DemoTile(
          name: 'GlassChip',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, symbol) in const [
                ('Vegan', 'leaf'),
                ('Spicy', 'flame'),
                ('Nearby', 'location'),
              ])
                GlassChip(
                  label: label,
                  icon: .symbol(symbol),
                  selected: _filters.contains(label),
                  onChanged: (on) => setState(
                    () => on ? _filters.add(label) : _filters.remove(label),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// MARK: - Input

class InputDemo extends StatefulWidget {
  const InputDemo({super.key});

  @override
  State<InputDemo> createState() => _InputDemoState();
}

class _InputDemoState extends State<InputDemo> {
  final _search = GlassTextFieldController();
  String _query = '';
  DateTime _date = .now();
  int _size = 1;
  Color _accent = Colors.indigo;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Input & Pickers',
      children: [
        DemoTile(
          name: 'GlassSearchBar',
          child: Column(
            children: [
              GlassSearchBar(
                placeholder: 'Search photos',
                controller: _search,
                onChanged: (q) => setState(() => _query = q),
                onSubmitted: (q) => report(context, 'Search "$q"'),
              ),
              const SizedBox(height: 6),
              Text(_query.isEmpty ? 'Type to search' : 'Query: $_query'),
            ],
          ),
        ),
        DemoTile(
          name: 'GlassTextField',
          child: Column(
            children: [
              GlassTextField(
                placeholder: 'Email',
                keyboardType: .email,
                onSubmitted: (text) => report(context, text),
              ),
              const SizedBox(height: 10),
              const GlassTextField(placeholder: 'Password', obscureText: true),
              const SizedBox(height: 10),
              const GlassTextField(placeholder: 'Notes', multiline: true),
            ],
          ),
        ),
        DemoTile(
          name: 'GlassDatePicker',
          child: Column(
            children: [
              GlassDatePicker(
                label: 'Date',
                value: _date,
                onChanged: (d) => setState(() => _date = d),
              ),
              GlassDatePicker(
                label: 'Time',
                value: _date,
                mode: .time,
                onChanged: (d) => setState(() => _date = d),
              ),
              GlassDatePicker(
                value: _date,
                style: .graphical,
                onChanged: (d) => setState(() => _date = d),
              ),
            ],
          ),
        ),
        DemoTile(
          name: 'GlassWheelPicker',
          child: GlassWheelPicker(
            items: NativeItem.texts([
              'Small',
              'Medium',
              'Large',
              'Extra Large',
            ]),
            selectedIndex: _size,
            onChanged: (i) => setState(() => _size = i),
          ),
        ),
        DemoTile(
          name: 'GlassColorPicker',
          child: Row(
            children: [
              Expanded(
                child: GlassColorPicker(
                  label: 'Accent colour',
                  value: _accent,
                  onChanged: (c) => setState(() => _accent = c),
                  fallback: const Text('Colour picker is iOS only'),
                ),
              ),
              const SizedBox(width: 12),
              CircleAvatar(backgroundColor: _accent, radius: 14),
            ],
          ),
        ),
      ],
    );
  }
}

// MARK: - Progress & media

class ProgressMediaDemo extends StatefulWidget {
  const ProgressMediaDemo({super.key});

  @override
  State<ProgressMediaDemo> createState() => _ProgressMediaDemoState();
}

class _ProgressMediaDemoState extends State<ProgressMediaDemo> {
  double _progress = 0.4;
  bool _playing = false;
  int _track = 1;

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Progress & Media',
      children: [
        DemoTile(
          name: 'GlassProgressIndicator',
          child: Column(
            children: [
              GlassProgressIndicator(value: _progress, label: 'Uploading'),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: .spaceEvenly,
                children: [
                  GlassProgressIndicator(value: _progress, style: .circular),
                  const GlassProgressIndicator(),
                ],
              ),
              GlassSlider(
                value: _progress,
                onChanged: (v) => setState(() => _progress = v),
              ),
            ],
          ),
        ),
        DemoTile(
          name: 'GlassGauge',
          child: Column(
            children: [
              Row(
                mainAxisAlignment: .spaceEvenly,
                children: [
                  GlassGauge(
                    value: _progress * 100,
                    max: 100,
                    label: 'Battery',
                    valueLabel: '${(_progress * 100).round()}%',
                  ),
                  GlassGauge(
                    value: _progress * 40,
                    max: 40,
                    label: 'Temperature',
                    valueLabel: '${(_progress * 40).round()}°',
                    minLabel: '0',
                    maxLabel: '40',
                    nativeStyle: const NativeStyle(tintColor: Colors.orange),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GlassGauge(
                value: _progress,
                style: .linear,
                label: 'Storage',
                minLabel: '0 GB',
                maxLabel: '128 GB',
              ),
            ],
          ),
        ),
        DemoTile(
          name: 'GlassPlayPauseButton',
          child: GlassPlayPauseButton(
            isPlaying: _playing,
            onChanged: (v) => setState(() => _playing = v),
          ),
        ),
        DemoTile(
          name: 'GlassMediaControls',
          child: Column(
            children: [
              GlassMediaControls(
                isPlaying: _playing,
                onPlayPause: (v) => setState(() => _playing = v),
                onPrevious: () =>
                    setState(() => _track = (_track - 1).clamp(1, 12)),
                onNext: () =>
                    setState(() => _track = (_track + 1).clamp(1, 12)),
              ),
              const SizedBox(height: 6),
              Text('Track $_track · ${_playing ? 'Playing' : 'Paused'}'),
            ],
          ),
        ),
      ],
    );
  }
}

// MARK: - Presenters

class PresentersDemo extends StatelessWidget {
  const PresentersDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Alerts, Sheets & Toasts',
      children: [
        DemoTile(
          name: 'NativeDialog.alert',
          child: GlassButton(
            label: 'Delete photo…',
            width: 220,
            onPressed: () async {
              final id = await NativeDialog.alert(
                title: 'Delete photo?',
                message: 'This photo will be deleted from all your devices.',
                actions: const [
                  NativeItem(title: 'Delete', role: .destructive),
                  NativeItem(title: 'Cancel', role: .cancel),
                ],
                context: context,
              );
              if (id != null && context.mounted) report(context, id);
            },
          ),
        ),
        DemoTile(
          name: 'NativeDialog.confirm',
          child: GlassButton(
            label: 'Log out…',
            width: 220,
            onPressed: () async {
              final yes = await NativeDialog.confirm(
                title: 'Log out?',
                message: 'You can log back in at any time.',
                confirmLabel: 'Log out',
                destructive: true,
                context: context,
              );
              if (context.mounted) {
                report(context, yes ? 'Logged out' : 'Stayed');
              }
            },
          ),
        ),
        DemoTile(
          name: 'NativeDialog.actionSheet',
          child: GlassButton(
            label: 'Discard changes…',
            width: 220,
            onPressed: () async {
              final id = await NativeDialog.actionSheet(
                title: 'You have unsaved changes',
                actions: const [
                  NativeItem(title: 'Discard', role: .destructive),
                  NativeItem(title: 'Save Draft'),
                  NativeItem(title: 'Cancel', role: .cancel),
                ],
                context: context,
              );
              if (id != null && context.mounted) report(context, id);
            },
          ),
        ),
        DemoTile(
          name: 'NativeDialog.prompt',
          child: GlassButton(
            label: 'Rename…',
            width: 220,
            onPressed: () async {
              final name = await NativeDialog.prompt(
                title: 'Rename',
                placeholder: 'Name',
                initialValue: 'Beach.jpg',
                confirmLabel: 'Save',
                context: context,
              );
              if (name != null && context.mounted) report(context, name);
            },
          ),
        ),
        DemoTile(
          name: 'NativeSheet.show',
          child: GlassButton(
            label: 'Share to…',
            width: 220,
            onPressed: () async {
              final id = await NativeSheet.show(
                title: 'Share to',
                message: 'Choose where to send the photo.',
                items: const [
                  .symbol('Messages', 'message.fill'),
                  .symbol('Mail', 'envelope.fill'),
                  NativeItem(
                    title: 'AirDrop',
                    subtitle: 'Nearby devices',
                    symbol: 'airplayaudio',
                  ),
                ],
                context: context,
              );
              if (id != null && context.mounted) report(context, id);
            },
          ),
        ),
        DemoTile(
          name: 'NativeToast.show',
          child: GlassButton(
            label: 'Show toast',
            width: 220,
            onPressed: () => NativeToast.show(
              'Copied to clipboard',
              icon: 'doc.on.doc.fill',
              context: context,
            ),
          ),
        ),
        DemoTile(
          name: 'NativeToast.success · error · info',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: .center,
            children: [
              GlassButton(
                label: 'Success',
                width: 110,
                onPressed: () => NativeToast.success('Saved', context: context),
              ),
              GlassButton(
                label: 'Error',
                width: 110,
                onPressed: () => NativeToast.error(
                  'No internet connection',
                  context: context,
                ),
              ),
              GlassButton(
                label: 'Info',
                width: 110,
                onPressed: () =>
                    NativeToast.info('Pull down to refresh', context: context),
              ),
            ],
          ),
        ),
        DemoTile(
          name: 'NativeDatePicker.show',
          child: GlassButton(
            label: 'Pick a date…',
            icon: const .symbol('calendar'),
            width: 220,
            onPressed: () async {
              final date = await NativeDatePicker.show(
                title: 'Remind me',
                mode: .dateAndTime,
                firstDate: .now(),
                context: context,
              );
              if (date != null && context.mounted) {
                report(
                  context,
                  MaterialLocalizations.of(context).formatMediumDate(date),
                );
              }
            },
          ),
        ),
        DemoTile(
          name: 'NativeColorPicker.show',
          child: GlassButton(
            label: 'Pick a color…',
            icon: const .symbol('paintpalette'),
            width: 220,
            onPressed: () async {
              final color = await NativeColorPicker.show(
                initialColor: Colors.indigo,
                title: 'Accent color',
                context: context,
              );
              if (color != null && context.mounted) {
                report(
                  context,
                  '#${color.toARGB32().toRadixString(16).toUpperCase()}',
                );
              }
            },
          ),
        ),
        DemoTile(
          name: 'NativeShare.share',
          child: GlassButton(
            label: 'Share link',
            icon: const .symbol('square.and.arrow.up'),
            width: 220,
            onPressed: () => NativeShare.share(
              text: 'glassy_ui_ios',
              url: 'https://pub.dev/packages/glassy_ui_ios',
            ),
          ),
        ),
      ],
    );
  }
}
