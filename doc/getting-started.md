# Getting started

[← Back to the README](../README.md)

## Start here: your first glass button in 5 minutes

New to Flutter or to this package? Follow these steps in order. You only need a Mac with Xcode and Flutter installed.

**1. Add the package.** Open a terminal in your Flutter project folder and run:

```sh
flutter pub add glassy_ui_ios
```

**2. Turn on Swift Package Manager.** Open `pubspec.yaml` and add these lines at the bottom (the `flutter:` line probably already exists; put `config:` under it):

```yaml
flutter:
  config:
    enable-swift-package-manager: true
```

**3. Set the minimum iOS version to 17.** Open `ios/Runner.xcworkspace` in Xcode, click **Runner** → **General** → **Minimum Deployments**, and choose **17.0**.

**4. Use a widget.** Replace `lib/main.dart` with this and press **Run** with an iPhone simulator selected:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:glassy_ui_ios/glassy_ui_ios.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: HomePage());
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: GlassButton(
          label: 'Say hello',
          prominent: true,
          width: 200,
          onPressed: () => NativeToast.success('Hello from iOS!', context: context),
        ),
      ),
    );
  }
}
```

That's it. Tap the button and a real iOS toast slides in. On iOS 26 the button is made of Liquid Glass; on iOS 17–18 it uses the classic iOS look. On Android the same code shows a normal Material button and a snack bar, so your app never crashes.

**Words you'll see in this README**

| Word | Meaning |
| --- | --- |
| **Liquid Glass** | Apple's see-through, light-bending design from iOS 26. This package draws it with Apple's own code. |
| **SF Symbol** | One of Apple's free built-in icons, used by name: `NativeImage.symbol('heart.fill')`. Browse them in Apple's free [SF Symbols app](https://developer.apple.com/sf-symbols/). |
| **Fallback** | What is shown on Android, web or desktop instead of the iOS control. Every widget has a sensible default, and you can pass your own `fallback:`. |
| **Platform view** | A real iOS view placed inside your Flutter screen. That's how the controls stay 100% native. |
| **`context:`** | Pass your widget's `BuildContext` to dialogs, sheets and toasts so they follow your app's light/dark mode and work on Android too. |

### Which one do I need?

| I want to… | Use |
| --- | --- |
| Show a button | [`GlassButton`](widgets.md#glassbutton), or [`GlassIconButton`](widgets.md#glassiconbutton) for just an icon |
| Ask "Are you sure?" | [`NativeDialog.confirm`](widgets.md#nativedialogconfirm), which gives `true` or `false` |
| Show a short message that disappears | [`NativeToast.success`, `.error` or `.info`](widgets.md#nativetoastsuccess--error--info) |
| Let the user pick from a list | [`NativeSheet.show`](widgets.md#nativesheetshow), [`NativeDialog.actionSheet`](widgets.md#nativedialogactionsheet) or [`GlassMenuButton`](widgets.md#glassmenubutton) |
| Ask the user to type something | [`NativeDialog.prompt`](widgets.md#nativedialogprompt) or [`GlassTextField`](widgets.md#glasstextfield) |
| Pick a date or time | [`NativeDatePicker.show`](widgets.md#nativedatepickershow) (pop-up) or [`GlassDatePicker`](widgets.md#glassdatepicker) (on the page) |
| Pick a color | [`NativeColorPicker.show`](widgets.md#nativecolorpickershow) (pop-up) or [`GlassColorPicker`](widgets.md#glasscolorpicker) (on the page) |
| An on/off setting | [`GlassSwitch`](widgets.md#glassswitch) or [`GlassCheckbox`](widgets.md#glasscheckbox) |
| Filters or tags you can turn on and off | [`GlassChip`](widgets.md#glasschip) |
| Choose between a few options | [`GlassSegmentedControl`](widgets.md#glasssegmentedcontrol) |
| Choose a number | [`GlassStepper`](widgets.md#glassstepper) or [`GlassSlider`](widgets.md#glassslider) |
| Show progress or loading | [`GlassProgressIndicator`](widgets.md#glassprogressindicator) |
| Show a level, score or battery | [`GlassGauge`](widgets.md#glassgauge) |
| Bottom tab bar | [`GlassTabBar`](widgets.md#glasstabbar) |
| Share text, a link or a file | [`NativeShare.share`](widgets.md#nativeshareshare) |
| A complete, ready-made iOS screen | [`NativeComponent`](demo.md#component-gallery), with 90 to choose from |

### Five things that work the same for every widget

Learn these once and you know the whole library.

**1. Sizes are automatic.** Every widget has a sensible height. In a `Column` it takes the full width; in a `Row` it fits its text. You only pass `width:` / `height:` when you want a different size. If a widget ever has no room to measure, it picks a default and prints a tip in the debug console instead of crashing.

```dart
Row(
  children: [
    GlassButton(label: 'Cancel', onPressed: cancel),
    GlassButton(label: 'Save', prominent: true, onPressed: save),
  ],
)
```

**2. `null` turns a control off**, exactly like Flutter's own buttons. The native control is dimmed and ignores touches.

```dart
GlassButton(
  label: 'Continue',
  onPressed: formIsValid ? submit : null, // disabled until the form is valid
)
GlassSwitch(value: wifi, onChanged: null) // read-only switch
```

**3. Style everything once with `GlassTheme`.** Without it, widgets already use your app's `Theme` color and light/dark mode.

```dart
MaterialApp(
  builder: (context, child) => GlassTheme(
    style: const NativeStyle(
      tintColor: Colors.teal,
      fontDesign: NativeFontDesign.rounded,
    ),
    child: child!,
  ),
  home: const HomePage(),
)
```

A widget's own `style:` still wins, so you can change one button without touching the rest.

**4. Lists of options are one line.** `NativeItem.texts` turns titles into items. Use `NativeItem.symbol` when you want icons.

```dart
GlassSegmentedControl(
  items: NativeItem.texts(['Day', 'Week', 'Month']),
  selectedIndex: range,
  onChanged: (i) => setState(() => range = i),
)
```

**5. Android just works.** Every widget shows its Material version on Android, web and desktop: `GlassTabBar` becomes a `NavigationBar`, `GlassSwitch` a `Switch`, and so on, with SF Symbols swapped for matching Material icons. Pass `context:` to dialogs, sheets, toasts and pickers so they can show their Material version too. Want something else? Every widget takes a `fallback:`. For Liquid Glass on Android, use [`glassy_ui_android`](https://pub.dev/packages/glassy_ui_android) next to this package.

## Requirements

| | Minimum |
| --- | --- |
| iOS | 17.0 (Liquid Glass needs iOS 26 or newer) |
| Flutter | 3.47 (Dart 3.13) |
| Xcode | 26 (to compile the Liquid Glass APIs) |
| Integration | Swift Package Manager |

On Flutter 3.27 to 3.46? `flutter pub add glassy_ui_ios` picks 0.3.1 for you, an older version with fewer widgets. Upgrade Flutter to get everything on this page.

## Installation

Three small steps. You do them once per app.

**1. Add the package.**

```sh
flutter pub add glassy_ui_ios
```

This adds the newest version that fits your Flutter version to `pubspec.yaml`:

```yaml
dependencies:
  glassy_ui_ios: ^1.0.0
```

**2. Turn on Swift Package Manager.** It is Apple's tool for adding native code, and this package needs it. Add this to `pubspec.yaml`:

```yaml
flutter:
  config:
    enable-swift-package-manager: true
```

To turn it on for all your apps instead, run `flutter config --enable-swift-package-manager`. Your CocoaPods plugins keep working.

**3. Set the minimum iOS version to 17.0.** In Xcode, open **Runner → General → Minimum Deployments**. If your app has a `Podfile`, also set `platform :ios, '17.0'` there.

Now stop the app and run it again. Hot reload can't load new native code. If something goes wrong, [troubleshooting](help.md#troubleshooting) lists the common messages and their fixes.
