# Styling, events and custom components

[← Back to the README](../README.md)

## Quick start

```dart
import 'package:glassy_ui_ios/glassy_ui_ios.dart';

SizedBox(
  height: 400,
  child: NativeComponent(
    type: NativeComponentType.prominentGlassButton,
    config: const NativeComponentConfig(
      title: 'Continue',
      image: NativeImage.symbol('arrow.right'),
      style: NativeStyle(
        tintColor: Colors.teal,
        cornerRadius: 20,
        backgroundGradient: [Colors.indigo, Colors.pink],
      ),
    ),
    onEvent: (event) => debugPrint('${event.name}: ${event.value}'),
  ),
);
```

`NativeComponent` fills the space its parent gives it. Inside a `Column` or `ListView` it is 400 points tall; wrap it in a `SizedBox` or `Expanded` to choose.

### Controlling a component from Dart

```dart
late NativeComponentController controller;

NativeComponent(
  type: NativeComponentType.halfSheet,
  onCreated: (c) => controller = c,
);

await controller.trigger();          // primary action: present, toggle, next…
await controller.reset();            // back to the initial state
await controller.send('custom', 42); // custom commands for your own components
controller.events.listen(print);     // stream of NativeEvent
```

`NativeComponentType.triggerLabel` describes what `trigger()` does for each component.

### Live updates

Put the config in state and change it. The native view updates in place without being recreated:

```dart
setState(() {
  config = config.copyWith(
    title: 'Updated',
    style: config.style.copyWith(tintColor: Colors.orange, glass: NativeGlass.clear),
  );
});
```

## Configuration

Every component reads the same `NativeComponentConfig`. Each one documents the fields it uses in its Swift source (`ios/glassy_ui_ios/Sources/glassy_ui_ios/Components/`).

| Field | Purpose |
| --- | --- |
| `title`, `subtitle`, `message`, `placeholder` | Text content |
| `image` | Main icon or artwork: `NativeImage.symbol('star.fill')`, `NativeImage.asset('assets/cover.jpg')`, `NativeImage.bytes(data)` |
| `items` | Tabs, menu actions, segments, options, rows (`List<NativeItem>`; nest with `children` for submenus and columns) |
| `value`, `min`, `max`, `step` | Initial value and range. `DateTime` and `Color` values are encoded automatically |
| `enabled` | Disables the whole component |
| `extra` | Component-specific options, e.g. `{'detents': ['0.25', 'medium', 'large']}` |
| `style` | A `NativeStyle` (see below) |

### `NativeStyle`

| Property | Description |
| --- | --- |
| `tintColor` | Accent color for buttons, switches, sliders and selection |
| `foregroundColor` | Primary text and icon color |
| `backgroundColor` / `backgroundGradient` | Background behind the component |
| `showBackdrop` | Colorful default backdrop that makes glass refraction visible |
| `surfaceColor` | Card color when glass is disabled |
| `cornerRadius` | Corner radius of cards, sheets and rounded glass |
| `glass` | `NativeGlass.regular`, `.clear` or `.none` |
| `glassTint`, `interactive` | Glass tint and touch reaction |
| `padding`, `spacing` | Layout |
| `fontSize`, `fontWeight`, `fontDesign` | Title typography |
| `fontFamily` | Font family for native text, e.g. `'Poppins'`. Register the font files first with `NativeSystem.registerFonts` |
| `maxDynamicTypeSize` | Largest Dynamic Type size native text may grow to, e.g. `NativeDynamicTypeSize.xxLarge` |
| `boldText` | Bold accessibility weight. Defaults to the app's `MediaQuery.boldText`, so `MediaQuery(boldText: false)` also turns it off in native views |
| `colorScheme` | Force `light` or `dark` |
| `controlSize` | `mini` … `extraLarge` |

#### Matching your app's text

Native views can't see fonts loaded by Flutter at runtime (for example by `google_fonts`), and they follow the system Dynamic Type and Bold Text settings unless told otherwise. Set all three once with `GlassTheme`:

```dart
await NativeSystem.registerFonts([
  'assets/fonts/Poppins-Regular.ttf',
  'assets/fonts/Poppins-Medium.ttf',
]);

GlassTheme(
  style: const NativeStyle(
    fontFamily: 'Poppins',
    maxDynamicTypeSize: NativeDynamicTypeSize.xxLarge,
  ),
  child: MaterialApp(...),
)
```

Dialogs, sheets, toasts and pickers given a `context:` follow the same theme.

### `NativeItem`

```dart
const NativeItem.symbol('Inbox', 'tray', badge: '3');
const NativeItem(id: 'delete', title: 'Delete', symbol: 'trash', role: NativeItemRole.destructive);
const NativeItem(title: 'Export', children: [NativeItem(title: 'PDF'), NativeItem(title: 'PNG')]);
```

### Images from assets

Declare the asset in your app's `pubspec.yaml` and pass its path:

```dart
NativeComponentConfig(image: const NativeImage.asset('assets/album.jpg'));
```

## Events

`NativeEvent` has a `name`, a `value` and a `time`. The names are consistent across components:

| Event | Sent when |
| --- | --- |
| `change` | A value changed (slider, toggle, picker, tab…) |
| `select` | An item, row or menu entry was chosen (`value` = item id) |
| `tap` / `action` | A button or action was pressed |
| `presented` / `dismissed` | A sheet or overlay appeared or disappeared |
| `complete` | A progress indicator finished |

Read the value without casting, using the typed getters. Each returns `null` when the value has another type:

```dart
NativeComponent(
  type: NativeComponentType.toggle,
  onEvent: (event) {
    if (event.isChange) {
      final change = event.mapValue; // {id: 'Wi-Fi', on: true}
      debugPrint('${change?['id']} is now ${change?['on']}');
    }
  },
)
// Also: doubleValue, intValue, stringValue, dateValue, mapValue, listValue,
// and isTap, isChange, isSelect.
```

## Custom native components

Any SwiftUI view in your app can become a component. Make it conform to `NativeComponent` and register it:

```swift
import glassy_ui_ios
import SwiftUI

struct RatingView: NativeComponent {
  static let componentId = "rating"
  @EnvironmentObject private var context: ComponentContext
  @Environment(\.nativeConfig) private var config
  @State private var rating = 0

  var body: some View {
    ComponentScaffold {
      GlassCard(config.title ?? "Rate") {
        HStack {
          ForEach(1...5, id: \.self) { star in
            Button {
              rating = star
              context.emit("change", star)
            } label: {
              Image(systemName: star <= rating ? "star.fill" : "star")
            }
          }
        }
      }
    }
    .seed($rating, from: config.int(or: 0))
    .onNativeCommand { if $0.name == "reset" { rating = 0 } }
  }
}

// AppDelegate, after GeneratedPluginRegistrant.register(...)
NativeComponentRegistry.register(RatingView.self)
```

```dart
NativeComponent.custom(id: 'rating', config: const NativeComponentConfig(title: 'Rate us'));
```

These building blocks are available to your views: `adaptiveGlass`, `nativeGlass`, `nativeButtonStyle`, `AdaptiveGlassContainer`, `adaptiveGlassID`, `adaptiveGlassUnion`, `ComponentScaffold`, `ComponentBackground`, `GlassCard`, `NativeIcon`, `NativeArtwork`, `NativeItemLabel`, `NativeItemButton`, `CloseButton`, `GlassIconButton` and `GlassSupport.isAvailable`.

## System helpers

```dart
final info = await NativeSystem.info(); // iOS version, liquidGlass, registered ids
await NativeSystem.haptic(NativeHaptic.success);
await NativeSystem.registerFonts(['assets/fonts/Poppins-Regular.ttf']); // for NativeStyle.fontFamily
```
