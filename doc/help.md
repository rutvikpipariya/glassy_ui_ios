# Help: comparison, limitations, troubleshooting and FAQ

[← Back to the README](../README.md)

## Why glassy_ui_ios?

There are two ways to get Liquid Glass in Flutter: draw it with a shader, or embed Apple's own controls. **glassy_ui_ios embeds Apple's own controls**, so the glass, animations, menus, haptics and VoiceOver come from iOS itself.

| | **glassy_ui_ios** (native) | Shader-based packages |
| --- | --- | --- |
| Drawn by | SwiftUI / UIKit | Flutter, with a fragment shader |
| Liquid Glass | Apple's `glassEffect` | A recreation of it |
| When Apple updates the design | Follows the system | Needs a package update |
| System sheets, menus, share sheet, haptics | The real ones | Recreated, or not included |
| Android, web, desktop | Material versions of the `Glass…` widgets | Glass on every platform |
| Glass over your own Flutter widgets | Yes, with `GlassSurface` | Yes |
| Many glass items in one scrolling list | Not recommended (platform views) | Better suited |

**Choose glassy_ui_ios** when you want your iPhone app to look and behave like a real iOS app, with one codebase that still works on Android. **Choose a shader package** when you need the same glass on every platform, or many glass items in one scrolling list.

What you get here in one package:

- **Android doesn't break**: every `Glass…` widget turns into its Material version, with no `if (Platform.isIOS)`.
- **One-line native UI**: `NativeDialog.confirm`, `NativeSheet.show`, `NativeToast.success`, `NativeShare.share` and more.
- **Your own SwiftUI views**: [register them](guide.md#custom-native-components) and use them from Dart.

## Limitations

- The full-screen `NativeComponent` catalog draws its own colorful backdrop. Turn it off with `NativeStyle(showBackdrop: false)`. `Glass…` widgets have none: their glass shows the Flutter content behind them.
- The native look is iOS only. Elsewhere `Glass…` widgets show Material versions and `NativeComponent` shows its `fallback` widget.
- Picture-in-picture and camera controls are UI only: no video asset and no camera session are used. `MPVolumeView` renders only on physical devices.
- Every component is a platform view, so prefer a few large components per screen over many small ones.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| `MissingPluginException` | Stop the app completely and run it again (hot reload doesn't load new plugins). If it continues, run `flutter clean` and then `flutter run`. |
| "requires minimum platform version 17.0 for the iOS platform, but this target supports 15.0" | Set **Minimum Deployments** to **17.0** (see [Installation](getting-started.md#installation)) and in your `Podfile` if you have one. |
| A switch or tab jumps back after a tap | Your app rebuilt with the old value. Save the new value in `onChanged` with `setState` (or your state manager). If you wait for a server, update first and undo it if saving fails. |
| The keyboard stays open | Call `FocusManager.instance.primaryFocus?.unfocus()`, as with any Flutter field. |
| A button is wider than you want | In a `Column` or a dialog it fills the width. Put it in a `Row`, or pass `width:`. |
| "This plugin requires Swift Package Manager" or the plugin isn't found | Add `enable-swift-package-manager: true` under `flutter: config:` in `pubspec.yaml`, then `flutter clean`. |
| `flutter pub get` says the SDK version is too old | This version needs Flutter 3.47 or newer. Run `flutter upgrade`, or use `glassy_ui_ios: ^0.3.1` on older Flutter versions. |
| A widget is too small, too wide or cut off | Set `width:` / `height:`, or wrap it in `Expanded` / `SizedBox`. The debug console prints a tip when a widget had to guess its size. |
| A widget doesn't react to taps | Check its callback isn't `null`: `onPressed: null` and `onChanged: null` disable a control on purpose. |
| No glass effect, just a plain look | Liquid Glass needs **iOS 26** and **Xcode 26**. On iOS 17–18 you get the classic iOS look; that's expected. |
| Dialogs or toasts don't match dark mode | Pass `context: context` to them. |
| Native text ignores your app font | Register the font files with `NativeSystem.registerFonts` and set `NativeStyle.fontFamily` to the family name it returns. |
| Native text is bold or very large while Flutter text is not | Set `boldText` / `maxDynamicTypeSize` on `NativeStyle` (or `GlassTheme`). |
| The date picker sheet is taller than the picker | Pass `fitContent: true` to `NativeDatePicker.show`. |
| Nothing happens on Android | Dialogs, sheets and toasts need `context:` to show their Material version on Android. |
| I can't scroll the page over a widget | Wheels and calendars keep drags for themselves, as on iOS. Leave some space around them to scroll. |

## FAQ

<details>
<summary><b>Does it work on Android, web or desktop?</b></summary>

Your app runs everywhere, but the native look is iOS only. On Android, web and desktop every `Glass…` widget shows its Material version automatically, and dialogs, sheets, toasts and pickers do the same when you pass `context:`. The full-screen `NativeComponent` catalog has no automatic version: it shows the `fallback` widget you give it.
</details>

<details>
<summary><b>Can I get Liquid Glass on Android too?</b></summary>

Yes, with the companion package [`glassy_ui_android`](https://pub.dev/packages/glassy_ui_android). It draws Liquid Glass with a shader and is fully customizable from one theme. Its classes start with `GlassAndroid`, so you can import both packages in the same file and pick per platform:

```dart
Platform.isIOS
    ? GlassButton(label: 'Save', onPressed: save)
    : GlassAndroidButton(label: 'Save', onPressed: save)
```

Both packages need the same Flutter (3.47+) and Dart (3.13+) versions and allow the same `cupertino_ui` versions, so they always resolve together.
</details>

<details>
<summary><b>Do my users need iOS 26?</b></summary>

No. The minimum is iOS 17. On iOS 26+ components use Liquid Glass. On iOS 17–18 the same components use classic materials (`.regularMaterial`, `.bordered`…) automatically. Check at runtime with `NativeSystem.info()` → `liquidGlass`.
</details>

<details>
<summary><b>My app still uses CocoaPods. Can I use this package?</b></summary>

Yes. Turn on Swift Package Manager for your app (see [Installation](getting-started.md#installation)). Flutter then integrates this plugin through SPM, while your other CocoaPods plugins keep working.
</details>

<details>
<summary><b>How do I get the code for a specific component?</b></summary>

Run the [example app](../example) and tap the **Code** button on any component, or browse [`example/lib/snippets.dart`](../example/lib/snippets.dart). Every snippet is compiled and tested against the current API.
</details>

<details>
<summary><b>What about performance?</b></summary>

Each component is a platform view. That's fine for whole screens, bars, sheets and cards. Prefer a few larger components per screen over dozens of tiny ones in a scrolling list.
</details>

<details>
<summary><b>Can I add my own SwiftUI views?</b></summary>

Yes. See [Custom native components](guide.md#custom-native-components).
</details>
