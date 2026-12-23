# Coming from another glass package

[← Back to the README](../README.md)

Find the widget you use today and its closest match here. The match is by purpose: parameters differ, so check the [examples](widgets.md).

| You use | Package | Here |
| --- | --- | --- |
| `GlassContainer` | `liquid_glass_widgets` | [`GlassSurface`](widgets.md#glasssurface) |
| `LiquidGlassContainer` | `native_liquid_glass` | [`GlassSurface`](widgets.md#glasssurface) |
| `LiquidGlass` | `liquid_glass_renderer` | [`GlassSurface`](widgets.md#glasssurface) |
| `LiquidGlassLens` | `liquid_glass_easy` | [`GlassSurface`](widgets.md#glasssurface) |
| `GlassScaffold` with `GlassTabBar.bottom` | `liquid_glass_widgets` | [`GlassTabScaffold`](widgets.md#glasstabscaffold) |
| `GlassAppBar` | `liquid_glass_widgets` | [`GlassAppBar`](widgets.md#glassappbar) |
| `GlassModalSheet` | `liquid_glass_widgets` | [`GlassSheet`](widgets.md#glasssheetshow) |
| `LiquidGlassTabBar` | `native_liquid_glass` | [`GlassTabBar`](widgets.md#glasstabbar) |
| `CNTabBar` | `cupertino_native_better` | [`GlassTabBar`](widgets.md#glasstabbar) |
| `LiquidGlassButton`, `CNButton` | `native_liquid_glass`, `cupertino_native_better` | [`GlassButton`](widgets.md#glassbutton) |
| `LiquidGlassButton.icon`, `CNButton.icon` | `native_liquid_glass`, `cupertino_native_better` | [`GlassIconButton`](widgets.md#glassiconbutton) |
| `LiquidGlassButtonGroup`, `CNGlassButtonGroup` | `native_liquid_glass`, `cupertino_native_better` | [`GlassToolbar`](widgets.md#glasstoolbar) |

Using two packages in one file? Some widget names are the same, so import one with a prefix:

```dart
import 'package:glassy_ui_ios/glassy_ui_ios.dart' as glassy;
```
