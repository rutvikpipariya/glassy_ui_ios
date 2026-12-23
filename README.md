<p align="center">
  <img src="https://raw.githubusercontent.com/rutvikpipariya/glassy_ui_ios/main/screenshots/banner.png" alt="glassy_ui_ios: real iOS controls and Liquid Glass for your Flutter app" width="100%">
</p>

<p align="center">
  <a href="https://pub.dev/packages/glassy_ui_ios"><img src="https://img.shields.io/pub/v/glassy_ui_ios.svg?label=pub.dev&color=0175C2" alt="pub version"></a>
  <a href="https://pub.dev/packages/glassy_ui_ios/score"><img src="https://img.shields.io/pub/likes/glassy_ui_ios?color=ff4f8b" alt="pub likes"></a>
  <a href="https://pub.dev/packages/glassy_ui_ios/score"><img src="https://img.shields.io/pub/points/glassy_ui_ios?color=2ea44f" alt="pub points"></a>
  <a href="https://pub.dev/packages/glassy_ui_ios"><img src="https://img.shields.io/pub/dm/glassy_ui_ios?color=8a2be2" alt="downloads"></a>
  <img src="https://img.shields.io/badge/platform-iOS%2017%2B-black?logo=apple" alt="iOS 17+">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT license"></a>
</p>

<h3 align="center">Make your Flutter app feel at home on iPhone.</h3>

<p align="center">
  <a href="https://github.com/rutvikpipariya/glassy_ui_ios/blob/main/doc/demo.md">Demo</a> ·
  <a href="https://github.com/rutvikpipariya/glassy_ui_ios/blob/main/doc/getting-started.md">Getting started</a> ·
  <a href="https://github.com/rutvikpipariya/glassy_ui_ios/blob/main/doc/widgets.md">Widget examples</a> ·
  <a href="https://github.com/rutvikpipariya/glassy_ui_ios/blob/main/doc/guide.md">Styling &amp; events</a> ·
  <a href="https://github.com/rutvikpipariya/glassy_ui_ios/blob/main/doc/help.md">Help</a>
</p>

iPhone users know how a real iOS button, menu or tab bar should look and move. This package gives your Flutter app those real controls. Apple's own SwiftUI and UIKit draw them, and you write only Dart.

| Your user has | They see |
| --- | --- |
| iOS 26 or 27 | Real Liquid Glass |
| iOS 17 or 18 | The classic iOS look |
| Android, web or desktop | The matching Material widget |

You write the code once. Each user gets the version that fits their device.

<p align="center">
  <img src="https://raw.githubusercontent.com/rutvikpipariya/glassy_ui_ios/main/screenshots/demo/showcase-scroll.gif" width="230" alt="A travel app whose glass tab bar shrinks while scrolling">
  <img src="https://raw.githubusercontent.com/rutvikpipariya/glassy_ui_ios/main/screenshots/demo/showcase-menu.gif" width="230" alt="A native menu opening from a photo card">
  <img src="https://raw.githubusercontent.com/rutvikpipariya/glassy_ui_ios/main/screenshots/demo/showcase-sheet.gif" width="230" alt="A glass sheet with a form">
</p>

<p align="center"><a href="https://github.com/rutvikpipariya/glassy_ui_ios/blob/main/doc/demo.md"><b>See every video and screenshot →</b></a></p>

## Install

**1. Add the package**

```sh
flutter pub add glassy_ui_ios
```

**2. Turn on Swift Package Manager** in your app's `pubspec.yaml`. Flutter uses it to add the native code.

```yaml
flutter:
  config:
    enable-swift-package-manager: true
```

**3. Set the iOS version.** In Xcode, open **Runner → General → Minimum Deployments** and choose **17.0**.

That's all the setup. You need Flutter 3.47 and Xcode 26, or newer. First time doing this? The [step-by-step guide](doc/getting-started.md) explains each part.

## Your first screen

Paste this into `lib/main.dart` and run it. You get two tabs, a glass tab bar and a button that shows a native message.

```dart
import 'package:glassy_ui_ios/glassy_ui_ios.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: Home()));

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassTabScaffold(
      tabs: const [
        NativeItem.symbol('Home', 'house.fill'),
        NativeItem.symbol('Profile', 'person.fill'),
      ],
      pages: [
        Center(
          child: GlassButton(
            label: 'Say hello',
            prominent: true,
            width: 200,
            onPressed: () => NativeToast.success('Hello!', context: context),
          ),
        ),
        const Center(child: Text('Profile')),
      ],
    );
  }
}
```

## Everyday examples

**Ask before doing something important.** You get back `true` or `false`.

```dart
final yes = await NativeDialog.confirm(
  title: 'Delete photo?',
  confirmLabel: 'Delete',
  destructive: true,
  context: context,
);
```

**Let people choose from a menu.**

```dart
GlassMenuButton(
  title: 'Sort by',
  items: NativeItem.texts(['Name', 'Date', 'Size']),
  onSelected: (choice) => debugPrint(choice),
)
```

**Add a menu to any widget.** A tap opens your page, a long press opens the menu.

```dart
GlassMenuAnchor(
  items: NativeItem.texts(['Share', 'Edit', 'Delete']),
  onTap: () => debugPrint('open'),
  onSelected: (choice) => debugPrint(choice),
  child: const Card(child: Text('Lisbon')),
)
```

**Put glass behind any widget you already have.**

```dart
GlassSurface(
  onTap: () => debugPrint('tapped'),
  child: const Text('Now playing'),
)
```

**Show your own form in a glass sheet.**

```dart
final saved = await GlassSheet.show<bool>(
  context: context,
  builder: (context) => const Text('Your widgets go here'),
);
```

**Use your brand color everywhere.** Set it once at the top of your app.

```dart
MaterialApp(
  builder: (context, child) => GlassTheme(
    style: const NativeStyle(tintColor: Colors.teal),
    child: child!,
  ),
  home: const Home(),
)
```

[See an example for every widget →](doc/widgets.md)

## What you can build with it

| You need | You can use |
| --- | --- |
| **App layout** | Tab scaffold, tab bar, app bar, toolbar, back and close buttons, glass surface |
| **Buttons and menus** | Button, icon button, floating action button, avatar, image button, menu, menu on any widget, pop-up button |
| **Settings and forms** | List, switch, slider, stepper, segments, checkbox, chip, text field, search bar |
| **Pickers** | Date, time, wheel and color |
| **Messages** | Alert, confirm, prompt, action sheet, list sheet, sheet with your own widgets, toast, share |
| **Progress and media** | Bar, ring, spinner, gauge, play / pause, media controls |
| **Complete iOS screens** | [90 ready-made native components](doc/demo.md#component-gallery) |
| **Something of your own** | [Your SwiftUI view, used from Dart](doc/guide.md#custom-native-components) |

## Make it yours

Start with the defaults, then change only what you need:

- **The whole app:** `GlassTheme` sets color, font, glass and light or dark mode.
- **One widget:** every widget has a `style`, and it wins over the theme.
- **The details:** `GlassTabBarStyle` sets tab colors, icon size and labels. `GlassButton` has a loading state, corner radius and text color.
- **Other platforms:** pass a `fallback` to replace the Material version of a widget.

## Where to go next

- **New here?** Follow the [step-by-step guide](doc/getting-started.md).
- **Using another glass package?** Find [the matching widget](doc/coming-from.md).
- **Deciding between native and shader glass?** Read the [comparison](doc/help.md#why-glassy_ui_ios) and [performance tips](doc/help.md#limitations).
- **Want glass on Android too?** Add [`glassy_ui_android`](https://pub.dev/packages/glassy_ui_android).
- **Stuck?** Check [troubleshooting](doc/help.md#troubleshooting) and the [FAQ](doc/help.md#faq), or [ask us](https://github.com/rutvikpipariya/glassy_ui_ios/issues/new/choose).

## Support the project

If this package saved you time, a like on [pub.dev](https://pub.dev/packages/glassy_ui_ios) or a star on [GitHub](https://github.com/rutvikpipariya/glassy_ui_ios) helps other developers find it. Ideas and pull requests are welcome; start with [CONTRIBUTING](CONTRIBUTING.md).

MIT license. See [LICENSE](LICENSE).
