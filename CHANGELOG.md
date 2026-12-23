## 1.0.0

**The first stable release: build a complete iOS-style app, not just single controls.**

Safe to update: nothing was removed or renamed, everything new is optional, and
your existing widgets look and work as they did in 0.8.0. From now on, a change
that breaks your code will only come in a new major version.

To update, set `glassy_ui_ios: ^1.0.0` in `pubspec.yaml`.

**Build whole screens**

* `GlassTabScaffold`: a tabbed app in one widget. It remembers each page,
  shrinks the bar while scrolling down, can show a small widget above the bar
  (`accessory`), and can be switched from code (`controller`).
* `GlassAppBar`: a clear app bar with floating glass buttons. The back or close
  button appears on its own, and the title stays readable over your content.
* `GlassSheet.show`: your own Flutter widgets in a glass sheet that moves above
  the keyboard and returns a result.

**Use glass and menus with your own widgets**

* `GlassSurface`: native glass behind any Flutter widget.
* `GlassMenuAnchor`: a native menu on any Flutter widget, on tap or long press.

**Customize more**

* `GlassTabBar`: `barStyle` sets colors, icon size, title size and whether
  titles show. `minimized` shrinks the bar, and `action` adds a separate round
  button.
* `NativeItem.selectedSymbol`: a different icon for the selected tab.
* `GlassButton`: `loading`, `iconAtEnd`, `foregroundColor` and `cornerRadius`.

**Easier in real projects**

* Widgets now work inside `IntrinsicHeight`, `IntrinsicWidth`, `Table` and
  aligned rows, where many of them failed before. Their Android versions also
  work in a plain `Row`.
* `GlassTextFieldController`: read or change the `text`. Create it with `text:`
  to keep what was typed when a list scrolls the field away.
* Text fields follow Flutter's focus: `unfocus()` hides the keyboard, `next`
  goes to the next field, and the page scrolls so the field stays visible.
* `GlassTextField`: `autofocus` and `textInputAction`.
* `NativeItem.section`: a shorter way to write the groups of a `GlassList`.
* Fewer debug tips: a widget that already fits its content no longer prints one.

**Behavior to know about**

* If your app rebuilds without accepting a change, the control goes back to
  your value, like Flutter's own `Switch`. Before, a native switch could show
  "on" while your app said "off". If you save to a server first, update the
  value right away and undo it if saving fails.

**Easier to learn**

* A much shorter README that starts with a screen you can paste and run. Full
  guides, examples, videos and screenshots are in `doc/`.
* Short, explained examples in the pub.dev Example tab.
* A small travel app in the example project shows the new widgets together.
* New screenshots and videos for every component.
* A page that lists the matching widget if you come from another glass package.

**Corrected**

* The docs said glass can't show the Flutter content behind it. `Glass…`
  widgets do, and the docs now say so.

Checked on the iOS 27.3 simulator.

## 0.8.0

Additive release: existing code looks and behaves as in 0.7.0.

* New `GlassList`: a native inset grouped list, like the Settings app.
  Sections of rows with an icon, title, subtitle, badge and chevron, all drawn
  by SwiftUI, with the system tap highlight. Destructive rows are red without
  a chevron. The list background is transparent so your page background shows
  through; `surfaceColor` sets the row background. Falls back to Material
  cards of `ListTile`s.
* New `NativeItem.tintColor`, used for the icon color of `GlassList` rows.
* `GlassSegmentedControl`: `backgroundColor` now shows as set. iOS drew its
  translucent gray segment track over it, so a white background looked
  light gray. The selected segment's look and animation are unchanged.
  Controls without `backgroundColor` look as before.

## 0.7.0

Native views can now match the app's text and colors. Every change is
optional and additive: apps that don't use the new options look and behave
as in 0.6.1.

* **Fonts.** New `NativeStyle.fontFamily`, plus `NativeSystem.registerFonts`
  to register font files that are Flutter assets (for example the ones
  `google_fonts` bundles), which native views could not see before.
* **Dynamic Type limit.** New `NativeStyle.maxDynamicTypeSize` and the
  `NativeDynamicTypeSize` enum, like SwiftUI's `.dynamicTypeSize(...size)`.
* **Bold Text.** New `NativeStyle.boldText`. When unset, `Glass…` widgets now
  follow the app's `MediaQuery.boldText`, so `MediaQuery(boldText: false)`
  turns off bold native text too. If the app never sets `boldText` in
  `MediaQuery`, the system setting applies as before.
* Dialogs, sheets, toasts and the date and color pickers given a `context:`
  get the same font, Dynamic Type limit and Bold Text setting from the theme.
* `GlassSegmentedControl`: new `selectedColor`, `selectedTextColor`,
  `textColor` and `backgroundColor`, and it uses `NativeStyle.fontFamily`. A
  segmented control ignores SwiftUI tint and font, so apps had to set
  `UISegmentedControl.appearance()` in native code before.
* `GlassPopupButton`: `selectedIndex` may be `null`, shown with the new
  `placeholder`. New `child`: your own Flutter widget, which opens the native
  menu on iOS (a transparent native button covers it) and a Material
  `PopupMenuButton` elsewhere.
* `GlassIconButton`: new `iconColor`, to color the icon separately from the
  tint.
* `GlassSearchBar`: new `autofocus`.
* `NativeDatePicker.show`: new `fitContent`, which sizes the sheet to the
  picker instead of full height (calendar) or half height (wheels).

## 0.6.1

Documentation only. No code changes: `lib/` and the native iOS code are the
same as in 0.6.0 and 0.4.0.

* Adds the missing 0.5.0 and 0.6.0 entries below.
* The README install line now shows the current version (it still said
  `^0.4.0`).
* Points to [`glassy_ui_android`](https://pub.dev/packages/glassy_ui_android)
  for Liquid Glass on Android. Both packages can be imported in the same
  file and need the same Flutter, Dart and `cupertino_ui` versions.
* No longer ships a test file for the Android code removed in 0.6.0.

## 0.6.0

**Breaking for 0.5.0 users only.** Liquid Glass on Android moved out of this
package into [`glassy_ui_android`](https://pub.dev/packages/glassy_ui_android).
This version is the same as 0.4.0.

* Removes `GlassTheme.liquidGlassOnAndroid` and
  `GlassTheme.liquidGlassOnAndroidOf`. On Android every `Glass…` widget shows
  its Material version again, as in 0.4.0.
* `GlassTheme.style` is required again, as in 0.4.0.
* Removes the `cupertino_icons` dependency added in 0.5.0.
* Apps that never used 0.5.0 see no change. Apps on 0.5.0 that set
  `liquidGlassOnAndroid: true` can stay on `^0.5.0`, or move to 0.6.x and use
  `glassy_ui_android` for their Android screens.

## 0.5.0

### Liquid Glass on Android (opt-in)

* `GlassTheme(liquidGlassOnAndroid: true)` draws every `Glass…` widget and
  the `NativeDialog`, `NativeSheet`, `NativeToast` and `NativeDatePicker`
  presenters as Liquid Glass on Android, using a fragment shader, with the
  same code as on iOS. Tab bar with badges, buttons, menus, controls, text
  fields, pickers, alerts, action sheets, sheets and toasts are all covered.
* Off by default: apps that do not set it see no change on Android.
* iOS is unchanged.
* Falls back to the Material versions where Impeller is not available.
  A widget's own `fallback` still wins.
* `GlassTheme.style` is now optional, so `GlassTheme` can be used only to
  turn this on.
* SF Symbols map to matching Cupertino icons in the Android glass widgets.
  Adds a dependency on `cupertino_icons`.

## 0.4.0

**Breaking:** needs Flutter 3.47+ and Dart 3.13+. Apps on older Flutter
versions can stay on `glassy_ui_ios: ^0.3.1`.

### Easier to use, everywhere

* **Sizes are automatic.** Widgets with no `width` in a `Row` fit their
  text, and widgets with no `height` in a `Column` or `ListView` use a
  default, instead of crashing. `NativeComponent` uses 400 points inside a
  `Column` or `ListView`. A debug-console tip explains how to choose a size.
  `GlassMenuButton` now fits its title (it was a fixed 220 points).
* **`null` disables a control**, like Flutter's own buttons: `onPressed`
  on `GlassButton`, `GlassIconButton` and `GlassImageButton`, `onChanged`
  on every control and picker, and `onSelected` on `GlassMenuButton`. The
  native control is dimmed. `GlassTextField` gets `enabled`.
* **`GlassTheme`** sets the default `NativeStyle` (tint, glass, fonts…) of
  every `Glass…` widget and `NativeComponent` below it. A widget's own
  `style` still wins. `NativeStyle.merge` combines two styles.
* **Android works out of the box.** `GlassTabBar` (`NavigationBar` with
  badges), `GlassToolbar`, `GlassIconButton`, `GlassFloatingActionButton`
  (with an actions menu), `GlassAvatarButton`, `GlassImageButton` and
  `GlassColorPicker` now have default Material fallbacks; before, they
  showed nothing. SF Symbols are swapped for matching Material icons
  (`materialIcon`, `materialImage`).
* **Typed events:** `NativeEvent.boolValue`, `doubleValue`, `intValue`,
  `stringValue`, `dateValue`, `mapValue`, `listValue`, and `isTap`,
  `isChange`, `isSelect`.
* **`NativeItem.texts(['Day', 'Week'])`** makes plain items in one line.
  `NativeItem.icon` and `NativeImage.symbolName` / `assetPath` / `bytes`
  read an item's or image's contents.
* **Clear messages for common mistakes** in debug mode: a `selectedIndex`
  outside the items, empty items, `min` not below `max`, and dialogs,
  sheets or toasts called without `context:` off iOS.
* Off iOS, a `NativeComponent` without a `fallback` names itself and says
  how to add one.

### New

* New one-call presenters:
  * `NativeDialog.confirm`: a yes/no alert that returns `true` or `false`.
  * `NativeToast.success`, `NativeToast.error` and `NativeToast.info`:
    ready-made toasts with the right icon and color.
  * `NativeDatePicker.show`: a native date and/or time picker in a sheet
    (calendar or wheels) with Cancel and Done. Falls back to the Material
    pickers.
  * `NativeColorPicker.show`: the system color picker
    (`UIColorPickerViewController`).
* `NativeShare.share` can share local files with `files:`.
* New widgets:
  * `GlassChip`: a selectable glass capsule for filters and tags. Its width
    fits the label. Falls back to `FilterChip`.
  * `GlassGauge`: a native SwiftUI gauge (ring or bar) for levels, scores
    and capacity. Falls back to Material progress indicators.
* Uses the new `material_ui` and `cupertino_ui` packages instead of the
  deprecated `package:flutter/material.dart` and `cupertino.dart` imports.
  The pub.dev static analysis score goes from 40/50 to 50/50.
* Code uses Dart dot shorthands (`.center` instead of
  `MainAxisAlignment.center`), applied with the `dot_shorthand` tool.
* README for beginners: a 5-minute "Start here" guide, a "Which one do I
  need?" table, a glossary, and a Troubleshooting section.
* `GlassTextFieldController` constructor is documented, so the public API
  is 100% documented.
* Example app: the Widgets tab shows the new widgets and presenters.

## 0.3.1

* README: a **Widget examples** section with copy-paste code for every
  `Glass…` widget and native presenter, grouped by section, plus a full
  screen example.

## 0.3.0

* Typed `Glass…` widgets for every everyday control, sized like normal
  widgets and themed from the app:
  * Navigation: `GlassToolbar`, `GlassBackButton`, `GlassCloseButton`;
    `GlassTabBar` gains `expandable` and `safeArea`.
  * Buttons: `GlassButton`, `GlassFloatingActionButton`, `GlassAvatarButton`,
    `GlassImageButton`; `GlassIconButton` gains `semanticLabel`.
  * Menus: `GlassPopupButton`; `GlassMenuButton` gains `showChevron` for
    icon-only (overflow) menus.
  * Controls: `GlassSegmentedControl`, `GlassSwitch`, `GlassStepper`,
    `GlassSlider`, `GlassPageIndicator`, `GlassCheckbox`.
  * Input: `GlassTextField`, `GlassSearchBar` (with
    `GlassTextFieldController`), `GlassDatePicker`, `GlassWheelPicker`,
    `GlassColorPicker`.
  * Progress & media: `GlassProgressIndicator`, `GlassPlayPauseButton`,
    `GlassMediaControls`.
* Most widgets fall back to their Material equivalent on other platforms.
* Inside scroll views the widgets claim only taps (sliders also claim
  horizontal drags; wheels and calendars all drags), so lists still scroll.
* New native presenters: `NativeDialog.prompt`, `NativeSheet.show`,
  `NativeToast.show` and `NativeShare.share`. With a `context:` they follow
  the app's light/dark theme and show Material equivalents off iOS.
* Example app: a **Widgets** tab with every widget and presenter, next to the
  component catalog, behind a `GlassTabBar`.

## 0.2.0

* Embeddable widgets for use inside your own Flutter layouts:
  `GlassTabBar` (bar only, for `Scaffold.bottomNavigationBar`),
  `GlassIconButton` and `GlassMenuButton`. Each one is a single native
  control on a transparent background, and its tint and light/dark
  appearance come from the app's `Theme`. A `fallback` widget is shown on
  other platforms.
* `NativeDialog.alert` and `NativeDialog.actionSheet` present a native
  `UIAlertController` from Dart and return the id of the tapped action.

## 0.1.2

* Every public API is documented. Each `NativeComponentType` value lists the
  config fields, commands and events of its component.
* README redesign: banner, animated demos, comparison table and FAQ.
* pub.dev screenshots: banner and an animated Liquid Glass demo.

## 0.1.1

* Example app: a **Code** button on every component page with copy-paste
  ready Dart code (also in `example/lib/snippets.dart`). Every snippet is
  compiled and built by `example/test/snippets_test.dart`.
* Example app is Swift Package Manager only (removed leftover CocoaPods files).

## 0.1.0

* Initial release.
* 90 native SwiftUI / UIKit components across navigation, buttons, controls,
  tabs, sheets & dialogs, menus, input, progress, media and Liquid Glass.
* Liquid Glass on iOS 26+, classic materials on iOS 17–18.
* Typed Dart configuration (`NativeComponentConfig`, `NativeStyle`,
  `NativeItem`, `NativeImage`) with live updates.
* `NativeComponentController` with `trigger`, `reset`, `send` and an event stream.
* Custom Swift components via `NativeComponentRegistry`.
* Swift Package Manager integration and privacy manifest.
