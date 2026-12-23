# Widgets, dialogs and sheets

[← Back to the README](../README.md)

## Glass widgets

Every everyday control is also a typed Flutter widget: named parameters, typed callbacks, a normal widget size, and a tint and light/dark appearance taken from your app's `Theme`. They all start with `Glass`, so autocomplete lists them:

```dart
Scaffold(
  extendBody: true, // pages scroll under the glass bar
  appBar: AppBar(
    title: const Text('Home'),
    actions: [
      GlassIconButton(
        icon: const NativeImage.symbol('person.crop.circle'),
        onPressed: openProfile,
      ),
    ],
  ),
  body: ListView(
    padding: const EdgeInsets.all(16),
    children: [
      GlassSegmentedControl(
        items: NativeItem.texts(['Day', 'Week']),
        selectedIndex: range,
        onChanged: (i) => setState(() => range = i),
      ),
      GlassSwitch(
        label: 'Wi-Fi',
        value: wifi,
        onChanged: (v) => setState(() => wifi = v),
      ),
      GlassSlider(value: volume, onChanged: (v) => setState(() => volume = v)),
      GlassMenuButton(
        title: 'Choose an option',
        items: NativeItem.texts(['Option 1', 'Option 2']),
        onSelected: (id) => NativeDialog.alert(title: 'Selected', message: id),
      ),
    ],
  ),
  bottomNavigationBar: GlassTabBar(
    items: const [
      NativeItem.symbol('Home', 'house.fill'),
      NativeItem.symbol('Profile', 'person.crop.circle.fill', badge: '2'),
    ],
    selectedIndex: index,
    onChanged: (i) => setState(() => index = i),
  ),
);
```

| Group | Widgets |
| --- | --- |
| Layout | `GlassTabScaffold`, `GlassAppBar`, `GlassSurface`, `GlassSheet` |
| Navigation | `GlassTabBar` (also `expandable`), `GlassToolbar`, `GlassBackButton`, `GlassCloseButton` |
| Buttons | `GlassButton`, `GlassIconButton`, `GlassFloatingActionButton` (expands into actions), `GlassAvatarButton`, `GlassImageButton` |
| Menus | `GlassMenuButton` (submenus, overflow), `GlassMenuAnchor` (on any widget), `GlassPopupButton` |
| Lists | `GlassList` (inset grouped, Settings style) |
| Controls | `GlassSegmentedControl`, `GlassSwitch`, `GlassStepper`, `GlassSlider`, `GlassPageIndicator`, `GlassCheckbox`, `GlassChip` |
| Input | `GlassTextField` (secure, multiline, keyboards), `GlassSearchBar`, `GlassDatePicker` (compact, wheel, calendar), `GlassWheelPicker`, `GlassColorPicker` |
| Progress & media | `GlassProgressIndicator` (bar, ring, spinner), `GlassGauge` (ring or bar), `GlassPlayPauseButton`, `GlassMediaControls` |

Native UI that appears over the app is one call. Each returns what the user chose:

| Call | Native UI |
| --- | --- |
| `NativeDialog.confirm` | Yes/no alert that returns `true` or `false` |
| `NativeDialog.alert` / `.actionSheet` / `.prompt` | `UIAlertController`, with a text field for `prompt` |
| `NativeSheet.show` | Sheet with medium / large detents listing options |
| `NativeToast.show` / `.success` / `.error` / `.info` | Glass toast at the top or bottom; touches pass through |
| `NativeDatePicker.show` | Calendar or wheels in a sheet with Cancel and Done |
| `NativeColorPicker.show` | The system color picker (`UIColorPickerViewController`) |
| `NativeShare.share` | `UIActivityViewController` for text, links and files |

**On Android and other platforms** every widget falls back to its Material equivalent (`NavigationBar`, `Switch`, `Slider`, `SegmentedButton`, `TextField`, `MenuAnchor`, `FloatingActionButton`…), and every widget takes a `fallback` to show your own instead. Pass `context:` to the dialog, sheet and toast calls to get Material dialogs, bottom sheets and snack bars there; this also makes the iOS versions follow your app's light/dark theme.

Each widget is a platform view, which takes every touch inside its bounds. Inside scroll views the widgets only claim taps, so drags still scroll the page; sliders also claim horizontal drags, and wheels and calendars claim all drags.

Copy-paste code for each one is in [Widget examples](#widget-examples) below; the [example app](../example) shows them all on its **Widgets** tab ([`example/lib/widgets_gallery.dart`](../example/lib/widgets_gallery.dart)).

## Widget examples

Copy-paste examples for every `Glass…` widget and native presenter, grouped like the [table above](#glass-widgets). Each snippet goes in a `build` method; the ones with a value keep it in your `State` and call `setState` in the callback. Every snippet also works on Android, where it shows the Material fallback.

- [Navigation](#navigation): [tab bar](#glasstabbar) · [tab scaffold](#glasstabscaffold) · [surface](#glasssurface) · [toolbar](#glasstoolbar) · [back & close](#glassbackbutton--glassclosebutton)
- [Buttons](#buttons): [button](#glassbutton) · [icon button](#glassiconbutton) · [floating action button](#glassfloatingactionbutton) · [avatar](#glassavatarbutton) · [image button](#glassimagebutton)
- [Menus](#menus): [menu button](#glassmenubutton) · [pop-up button](#glasspopupbutton)
- [Controls](#controls): [segmented control](#glasssegmentedcontrol) · [switch](#glassswitch) · [stepper](#glassstepper) · [slider](#glassslider) · [page indicator](#glasspageindicator) · [checkbox](#glasscheckbox) · [chip](#glasschip)
- [Input & pickers](#input--pickers): [search bar](#glasssearchbar) · [text field](#glasstextfield) · [date picker](#glassdatepicker) · [wheel picker](#glasswheelpicker) · [color picker](#glasscolorpicker)
- [Progress & media](#progress--media): [progress](#glassprogressindicator) · [gauge](#glassgauge) · [play / pause](#glassplaypausebutton) · [media controls](#glassmediacontrols)
- [Alerts, sheets & toasts](#alerts-sheets--toasts): [confirm](#nativedialogconfirm) · [alert](#nativedialogalert) · [action sheet](#nativedialogactionsheet) · [prompt](#nativedialogprompt) · [sheet](#nativesheetshow) · [toast](#nativetoastshow) · [success / error / info toast](#nativetoastsuccess--error--info) · [date picker](#nativedatepickershow) · [color picker](#nativecolorpickershow) · [share](#nativeshareshare)
- [Full screen example](#full-screen-example)

### Navigation

#### `GlassTabBar`

A floating glass tab bar. Only the bar is native; the pages stay Flutter widgets.

```dart
int tab = 0;

Scaffold(
  extendBody: true, // pages scroll under the glass bar
  body: IndexedStack(index: tab, children: pages),
  bottomNavigationBar: GlassTabBar(
    items: const [
      NativeItem.symbol('Home', 'house.fill'),
      NativeItem.symbol('Search', 'magnifyingglass'),
      NativeItem.symbol('Inbox', 'tray.fill', badge: '3'),
      NativeItem.symbol('Profile', 'person.crop.circle.fill'),
    ],
    selectedIndex: tab,
    onChanged: (i) => setState(() => tab = i),
    expandable: false, // true: only the selected tab shows its title
  ),
);
```

On Android it automatically becomes a Material `NavigationBar` with the same tabs, icons and badges.

Placed anywhere other than the bottom of the screen, pass `safeArea: false`.

Shrink it yourself, or add a separate round button beside it. Both are optional:

```dart
GlassTabBar(
  items: tabs,
  selectedIndex: tab,
  onChanged: (i) => setState(() => tab = i),
  minimized: minimized,
  onExpand: () => setState(() => minimized = false),
  action: const NativeItem.symbol('Search', 'magnifyingglass'),
  onAction: openSearch,
)
```

#### `GlassTabScaffold`

A whole tabbed page in one widget. It keeps the selected tab and each page's state, builds a page when its tab is first opened, and shrinks the bar while scrolling down (iOS). On Android it uses a Material `NavigationBar`.

```dart
GlassTabScaffold(
  tabs: const [
    NativeItem.symbol('Home', 'house.fill'),
    NativeItem.symbol('Profile', 'person.fill'),
  ],
  pages: const [HomePage(), ProfilePage()],
  minimizeOnScroll: true, // the default
  action: const NativeItem.symbol('Search', 'magnifyingglass'),
  onAction: openSearch,
)
```

Two more options: `accessory` puts a small widget in its own glass capsule above the bar, and `controller` switches tabs from your code.

```dart
final tab = ValueNotifier(0); // keep it in your State and dispose it

GlassTabScaffold(
  controller: tab,
  accessory: const Text('Lisbon, gate B12'),
  onAccessoryTap: openBoardingPass,
  tabs: tabs,
  pages: pages,
)

tab.value = 1; // opens the second tab
```

#### `GlassTabBarStyle`

Fine-tune the tabs. Pass it as `barStyle` to `GlassTabBar` or `GlassTabScaffold`.

```dart
GlassTabBar(
  items: const [
    NativeItem.symbol('Home', 'house', selectedSymbol: 'house.fill'),
    NativeItem.symbol('Saved', 'heart', selectedSymbol: 'heart.fill'),
  ],
  selectedIndex: tab,
  onChanged: (i) => setState(() => tab = i),
  barStyle: const GlassTabBarStyle(
    selectedColor: Colors.teal,
    indicatorColor: Color(0x2200897B),
    iconSize: 22,
    showLabels: false, // screen readers still read the titles
  ),
)
```

#### `GlassAppBar`

A clear bar with floating glass buttons. It adds a back or close button when there is a page to return to.

```dart
Scaffold(
  extendBodyBehindAppBar: true, // content scrolls under the bar
  appBar: GlassAppBar(
    title: const Text('Trips'),
    actions: [
      GlassIconButton(
        icon: const NativeImage.symbol('plus'),
        semanticLabel: 'Plan a trip',
        onPressed: planTrip,
      ),
    ],
  ),
  body: tripList,
)
```

#### `GlassSurface`

Native glass behind any Flutter widget. It takes the size of its child.

```dart
GlassSurface(
  padding: const EdgeInsets.all(20),
  cornerRadius: 28,
  tint: Colors.teal,
  onTap: openPlayer,
  child: const Text('Now playing'),
)

GlassSurface(
  capsule: true,
  style: const NativeStyle(glass: NativeGlass.clear),
  child: const Icon(Icons.favorite),
)
```

#### `GlassToolbar`

A glass capsule of buttons. Items with an icon show the icon; the destructive role is red.

```dart
GlassToolbar(
  items: const [
    NativeItem.symbol('Share', 'square.and.arrow.up'),
    NativeItem.symbol('Favorite', 'heart'),
    NativeItem.symbol('Info', 'info.circle'),
    NativeItem.symbol('Delete', 'trash', role: NativeItemRole.destructive),
  ],
  onPressed: (index) => debugPrint('Toolbar button $index'),
)
```

#### `GlassBackButton` · `GlassCloseButton`

Both pop the current route unless you pass `onPressed`.

```dart
AppBar(
  leading: const GlassBackButton(),
  actions: [GlassCloseButton(onPressed: () => Navigator.pop(context))],
)
```

### Buttons

#### `GlassButton`

```dart
GlassButton(
  label: 'Glass',
  onPressed: () {},
)

GlassButton(
  label: 'Continue',
  icon: const NativeImage.symbol('arrow.right'),
  prominent: true, // filled glass
  size: NativeControlSize.large,
  onPressed: () {},
)
```

More ways to adjust it:

```dart
GlassButton(
  label: 'Continue',
  icon: const NativeImage.symbol('arrow.right'),
  iconAtEnd: true,
  loading: saving, // shows a spinner and ignores taps
  cornerRadius: 12,
  foregroundColor: Colors.white,
  prominent: true,
  onPressed: save,
)
```

#### `GlassIconButton`

```dart
GlassIconButton(
  icon: const NativeImage.symbol('person.crop.circle'),
  semanticLabel: 'Profile',
  onPressed: () {},
)

GlassIconButton(
  icon: const NativeImage.symbol('plus'),
  prominent: true,
  onPressed: () {},
)
```

`iconColor` colors the icon on its own, e.g. a black icon on glass tinted with your brand color.

#### `GlassFloatingActionButton`

Without `actions` it calls `onPressed`; with `actions` it expands into labelled glass buttons.

```dart
Scaffold(
  floatingActionButton: GlassFloatingActionButton(
    actions: const [
      NativeItem.symbol('Photo', 'photo'),
      NativeItem.symbol('Note', 'note.text'),
      NativeItem.symbol('Reminder', 'checklist'),
    ],
    onActionSelected: (index) => debugPrint('Create $index'),
  ),
);
```

#### `GlassAvatarButton`

An avatar (initials or photo) that opens a native menu.

```dart
GlassAvatarButton(
  initials: 'RP',
  // image: const NativeImage.asset('assets/me.jpg'),
  size: 40,
  items: const [
    NativeItem.symbol('Profile', 'person'),
    NativeItem.symbol('Settings', 'gear'),
    NativeItem.symbol('Sign Out', 'rectangle.portrait.and.arrow.right',
        role: NativeItemRole.destructive),
  ],
  onSelected: (id) => debugPrint(id), // 'Profile', 'Settings', 'Sign Out'
)
```

#### `GlassImageButton`

Artwork with a glass badge, e.g. a video or album cover.

```dart
GlassImageButton(
  image: const NativeImage.asset('assets/cover.jpg'),
  badge: 'play.fill', // null hides the badge
  width: 160,
  height: 160,
  cornerRadius: 18,
  onPressed: () {},
)
```

### Menus

#### `GlassMenuButton`

Entries support icons, the destructive role and nested `children` (submenus). `onSelected` gets the entry's `id`, or its title.

```dart
GlassMenuButton(
  title: 'File',
  width: 140, // platform views can't size themselves: fit the title
  items: const [
    NativeItem.symbol('New File', 'doc.badge.plus'),
    NativeItem(
      title: 'Export As',
      symbol: 'square.and.arrow.up',
      children: [NativeItem(title: 'PDF'), NativeItem(title: 'PNG')],
    ),
    NativeItem.symbol('Delete', 'trash', role: NativeItemRole.destructive),
  ],
  onSelected: (id) => debugPrint(id),
)
```

An icon-only "more" menu:

```dart
GlassMenuButton(
  icon: const NativeImage.symbol('ellipsis'),
  showChevron: false,
  prominent: false,
  width: 52,
  items: const [
    NativeItem.symbol('Select', 'checkmark.circle'),
    NativeItem.symbol('View Options', 'slider.horizontal.3'),
  ],
  onSelected: (id) => debugPrint(id),
)
```

A menu that shows an alert for the chosen option:

```dart
GlassMenuButton(
  title: 'Choose an option',
  items: const [
    NativeItem(title: 'Option 1'),
    NativeItem(title: 'Option 2'),
    NativeItem(title: 'Option 3'),
  ],
  onSelected: (option) => NativeDialog.alert(
    title: 'Selected',
    message: 'You selected $option',
    context: context,
  ),
)
```

#### `GlassMenuAnchor`

A native menu on any Flutter widget. A tap opens it. If you pass `onTap`, the tap is yours and a long press opens the menu.

```dart
GlassMenuAnchor(
  items: const [
    NativeItem.symbol('Share', 'square.and.arrow.up'),
    NativeItem.symbol('Delete', 'trash', role: NativeItemRole.destructive),
  ],
  onTap: openPhoto,
  onSelected: (choice) => debugPrint(choice),
  child: photo,
)
```

Before iOS 17.4 the choices open as an action sheet.

#### `GlassPopupButton`

Shows the current choice and opens a native picker menu.

```dart
int repeat = 0;

GlassPopupButton(
  label: 'Repeat',
  items: const [
    NativeItem(title: 'Never'),
    NativeItem(title: 'Daily'),
    NativeItem(title: 'Weekly'),
    NativeItem(title: 'Monthly'),
  ],
  selectedIndex: repeat,
  onChanged: (i) => setState(() => repeat = i),
)
```

Pass `selectedIndex: null` with a `placeholder` to start with nothing chosen.

To keep your own Flutter field and still open the native menu, pass it as `child`. On iOS a transparent native button covers the child and opens the menu where it is tapped; on Android the child opens a Material `PopupMenuButton`.

```dart
int? type;

GlassPopupButton(
  items: NativeItem.texts(['Wedding', 'Birthday', 'Party']),
  selectedIndex: type,
  onChanged: (i) => setState(() => type = i),
  child: MyDropdownField(value: type == null ? null : types[type!]),
)
```

### Lists

#### `GlassList`

A native inset grouped list, like the Settings app. Each section has a header and its rows; an empty header is not shown. `tintColor` colors a row's icon, and a destructive row is red without a chevron. It scrolls itself: use `Expanded` to fill the screen. In a `Column` or `ListView` it is as tall as its rows.

```dart
GlassList(
  sections: const [
    NativeItem.section('Account', [
      NativeItem.symbol('My Profile', 'person',
          id: 'profile', subtitle: 'Manage your details'),
      NativeItem.symbol('About Us', 'info.circle', id: 'about'),
    ]),
    NativeItem.section('', [ // no header
      NativeItem.symbol('Log Out', 'rectangle.portrait.and.arrow.right',
          id: 'logout', role: NativeItemRole.destructive),
    ]),
  ],
  style: const NativeStyle(surfaceColor: Colors.white),
  onSelected: (row) => debugPrint(row.id),
)
```

### Controls

#### `GlassSegmentedControl`

```dart
int range = 1;

GlassSegmentedControl(
  items: const [
    NativeItem(title: 'Day'),
    NativeItem(title: 'Week'),
    NativeItem(title: 'Month'),
  ],
  selectedIndex: range,
  onChanged: (i) => setState(() => range = i),
)
```

`selectedColor`, `selectedTextColor`, `textColor` and `backgroundColor` color the segments, and `NativeStyle.fontFamily` sets their font. Left unset, the control keeps the system look.

#### `GlassSwitch`

```dart
bool wifi = true;

GlassSwitch(
  label: 'Wi-Fi', // omit for a bare switch
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
)
```

#### `GlassStepper`

```dart
double guests = 2;

GlassStepper(
  label: 'Guests',
  value: guests,
  min: 1,
  max: 10,
  step: 1,
  onChanged: (v) => setState(() => guests = v),
)
```

#### `GlassSlider`

```dart
double brightness = 0.6;
double rating = 3;

GlassSlider(
  value: brightness,
  minIcon: 'sun.min',
  maxIcon: 'sun.max.fill',
  onChanged: (v) => setState(() => brightness = v),
  onChangeEnd: (v) => debugPrint('Saved $v'),
)

GlassSlider(
  value: rating,
  min: 1,
  max: 5,
  divisions: 4, // snaps to 1, 2, 3, 4, 5
  onChanged: (v) => setState(() => rating = v),
)
```

#### `GlassPageIndicator`

```dart
int page = 0;

GlassPageIndicator(
  count: 4,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i), // tapped dot
)
```

#### `GlassCheckbox`

```dart
bool terms = false;

GlassCheckbox(
  label: 'I agree to the terms',
  value: terms,
  onChanged: (v) => setState(() => terms = v),
)
```

#### `GlassChip`

A capsule you tap to turn on and off, for filters and tags. Its width fits the label.

```dart
bool vegan = false;

GlassChip(
  label: 'Vegan',
  icon: const NativeImage.symbol('leaf'), // optional
  selected: vegan,
  onChanged: (v) => setState(() => vegan = v),
)
```

### Input & pickers

#### `GlassSearchBar`

```dart
final search = GlassTextFieldController(); // optional: text, clear(), focus(), unfocus()
String query = '';

GlassSearchBar(
  placeholder: 'Search photos',
  controller: search,
  onChanged: (q) => setState(() => query = q),
  onSubmitted: (q) => debugPrint('Search "$q"'),
)
```

`autofocus: true` shows the keyboard as soon as the search bar appears.

#### `GlassTextField`

```dart
GlassTextField(
  placeholder: 'Email',
  keyboardType: GlassKeyboardType.email,
  onChanged: (text) => debugPrint(text),
  onSubmitted: (text) => debugPrint('Done: $text'),
)

const GlassTextField(placeholder: 'Password', obscureText: true)

const GlassTextField(placeholder: 'Notes', multiline: true)
```

A small form. The controller reads and changes the text, and `next` moves to the next field:

```dart
final name = GlassTextFieldController(text: ''); // dispose it with your State
final email = GlassTextFieldController(text: '');

Column(
  children: [
    GlassTextField(
      placeholder: 'Name',
      controller: name,
      autofocus: true,
      textInputAction: TextInputAction.next,
    ),
    GlassTextField(
      placeholder: 'Email',
      controller: email,
      keyboardType: GlassKeyboardType.email,
      textInputAction: TextInputAction.done,
    ),
    GlassButton(
      label: 'Sign up',
      prominent: true,
      onPressed: () {
        FocusManager.instance.primaryFocus?.unfocus(); // hides the keyboard
        signUp(name.text, email.text);
      },
    ),
  ],
)
```

#### `GlassDatePicker`

```dart
DateTime date = DateTime.now();

// Compact field with a label
GlassDatePicker(
  label: 'Date',
  value: date,
  onChanged: (d) => setState(() => date = d),
)

// Time only
GlassDatePicker(
  label: 'Time',
  value: date,
  mode: GlassDatePickerMode.time,
  onChanged: (d) => setState(() => date = d),
)

// Inline calendar, limited to the next year
GlassDatePicker(
  value: date,
  style: GlassDatePickerStyle.graphical, // or .wheel
  firstDate: DateTime.now(),
  lastDate: DateTime.now().add(const Duration(days: 365)),
  onChanged: (d) => setState(() => date = d),
)
```

#### `GlassWheelPicker`

```dart
int size = 1;

GlassWheelPicker(
  items: const [
    NativeItem(title: 'Small'),
    NativeItem(title: 'Medium'),
    NativeItem(title: 'Large'),
  ],
  selectedIndex: size,
  onChanged: (i) => setState(() => size = i),
)
```

#### `GlassColorPicker`

iOS only: pass a `fallback` for other platforms.

```dart
Color accent = Colors.indigo;

GlassColorPicker(
  label: 'Accent colour',
  value: accent,
  supportsOpacity: false,
  onChanged: (c) => setState(() => accent = c),
)
```

### Progress & media

#### `GlassProgressIndicator`

```dart
double progress = 0.4;

GlassProgressIndicator(value: progress, label: 'Uploading') // bar

GlassProgressIndicator(
  value: progress,
  style: GlassProgressStyle.circular, // ring with percentage
)

const GlassProgressIndicator() // no value: spinner
```

#### `GlassGauge`

Shows where a value sits in a range: battery, score, temperature, storage.

```dart
GlassGauge(value: 72, max: 100, valueLabel: '72%') // ring

GlassGauge(
  value: 21,
  min: 0,
  max: 40,
  valueLabel: '21°',
  minLabel: '0',
  maxLabel: '40',
  nativeStyle: const NativeStyle(tintColor: Colors.orange),
)

GlassGauge(
  value: 0.4,
  style: GlassGaugeStyle.linear, // bar
  label: 'Storage',
  minLabel: '0 GB',
  maxLabel: '128 GB',
)
```

#### `GlassPlayPauseButton`

```dart
bool playing = false;

GlassPlayPauseButton(
  isPlaying: playing,
  onChanged: (v) => setState(() => playing = v),
)
```

#### `GlassMediaControls`

```dart
GlassMediaControls(
  isPlaying: playing,
  onPlayPause: (v) => setState(() => playing = v),
  onPrevious: () => debugPrint('Previous'),
  onNext: () => debugPrint('Next'),
)
```

### Alerts, sheets & toasts

Pass `context:` so the iOS UI follows your app's light/dark theme and other platforms get the Material equivalent.

#### `NativeDialog.confirm`

The easiest way to ask "Are you sure?". Returns `true` only when the user taps the confirm button.

```dart
final yes = await NativeDialog.confirm(
  title: 'Log out?',
  message: 'You can log back in at any time.',
  confirmLabel: 'Log out',
  destructive: true, // red button, for actions that can't be undone
  context: context,
);
if (yes) logOut();
```

#### `NativeDialog.alert`

Returns the id (or title) of the tapped action.

```dart
final choice = await NativeDialog.alert(
  title: 'Delete photo?',
  message: 'This photo will be deleted from all your devices.',
  actions: const [
    NativeItem(title: 'Delete', role: NativeItemRole.destructive),
    NativeItem(title: 'Cancel', role: NativeItemRole.cancel),
  ],
  context: context,
);
if (choice == 'Delete') deletePhoto();
```

Without `actions` it shows a single "OK".

#### `NativeDialog.actionSheet`

```dart
final choice = await NativeDialog.actionSheet(
  title: 'You have unsaved changes',
  actions: const [
    NativeItem(title: 'Discard', role: NativeItemRole.destructive),
    NativeItem(title: 'Save Draft'),
    NativeItem(title: 'Cancel', role: NativeItemRole.cancel),
  ],
  context: context,
);
```

#### `NativeDialog.prompt`

Returns the entered text, or `null` when cancelled.

```dart
final name = await NativeDialog.prompt(
  title: 'Rename',
  placeholder: 'Name',
  initialValue: 'Beach.jpg',
  confirmLabel: 'Save',
  context: context,
);
if (name != null) rename(name);
```

#### `NativeSheet.show`

Returns the id (or title) of the tapped item, or `null` when dismissed.

```dart
final target = await NativeSheet.show(
  title: 'Share to',
  message: 'Choose where to send the photo.',
  items: const [
    NativeItem.symbol('Messages', 'message.fill'),
    NativeItem.symbol('Mail', 'envelope.fill'),
    NativeItem(title: 'AirDrop', subtitle: 'Nearby devices', symbol: 'airplayaudio'),
  ],
  detents: const [NativeSheetDetent.medium, NativeSheetDetent.large],
  context: context,
);
```

#### `GlassSheet.show`

A glass sheet with your own Flutter widgets. It returns what you pass to `Navigator.pop`.

```dart
final saved = await GlassSheet.show<bool>(
  context: context,
  builder: (context) => FilterForm(
    onSave: () => Navigator.pop(context, true),
  ),
);
```

#### `NativeToast.show`

A glass toast over the whole app; touches pass through it.

```dart
NativeToast.show(
  'Copied to clipboard',
  icon: 'doc.on.doc.fill',
  position: NativeToastPosition.top, // or .bottom
  duration: const Duration(seconds: 2),
  context: context,
);
```

#### `NativeToast.success` · `.error` · `.info`

Ready-made toasts with the right icon and color, so you only write the message.

```dart
NativeToast.success('Saved', context: context);                   // green check
NativeToast.error('No internet connection', context: context);    // red cross
NativeToast.info('Pull down to refresh', context: context);       // blue "i"
```

#### `NativeDatePicker.show`

Opens a native date and/or time picker in a sheet. Returns the chosen `DateTime`, or `null` when cancelled.

```dart
final date = await NativeDatePicker.show(
  title: 'Remind me',
  initialDate: DateTime.now(),
  mode: GlassDatePickerMode.dateAndTime, // .date, .time or .dateAndTime
  firstDate: DateTime.now(),             // optional limits
  context: context,
);
if (date != null) setReminder(date);
```

Use `style: NativeDatePickerStyle.wheel` for spinning wheels instead of a calendar.

#### `NativeColorPicker.show`

Opens the system color picker (grid, spectrum, sliders and eyedropper). Returns the selected `Color` when the picker is closed. On platforms other than iOS it returns `null`.

```dart
final color = await NativeColorPicker.show(
  initialColor: Colors.indigo,
  title: 'Accent color',
  supportsOpacity: false,
  context: context,
);
if (color != null) setState(() => accent = color);
```

#### `NativeShare.share`

Returns whether the user completed a share. Share text, a link, files, or any mix.

```dart
await NativeShare.share(
  text: 'Check out glassy_ui_ios',
  url: 'https://pub.dev/packages/glassy_ui_ios',
);

await NativeShare.share(files: [invoice.path]); // absolute file paths
```

### Full screen example

A complete app using the tab bar, an app bar button, a menu and an alert:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:glassy_ui_ios/glassy_ui_ios.dart';

void main() => runApp(const MaterialApp(home: HomePage()));

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _Page(
        title: 'Home',
        onProfile: () => setState(() => tab = 1),
        child: GlassMenuButton(
          title: 'Choose an option',
          items: NativeItem.texts(['Option 1', 'Option 2']),
          onSelected: (option) => NativeDialog.alert(
            title: 'Selected',
            message: 'You selected $option',
            context: context,
          ),
        ),
      ),
      const _Page(title: 'Profile', child: Text('Profile Screen')),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: GlassTabBar(
        items: const [
          NativeItem.symbol('Home', 'house.fill'),
          NativeItem.symbol('Profile', 'person.crop.circle.fill'),
        ],
        selectedIndex: tab,
        onChanged: (i) => setState(() => tab = i),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.child, this.onProfile});

  final String title;
  final Widget child;
  final VoidCallback? onProfile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          GlassIconButton(
            icon: const NativeImage.symbol('person.crop.circle'),
            semanticLabel: 'Profile',
            onPressed: onProfile, // null on the Profile page: dimmed
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(child: child),
    );
  }
}
```
