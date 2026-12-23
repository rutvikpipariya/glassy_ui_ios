/// Native iOS components (SwiftUI + UIKit) for Flutter with Liquid Glass on
/// iOS 26+ and classic styling on iOS 17–18.
///
/// * `Glass…` widgets ([GlassTabBar], [GlassButton], [GlassSlider], …): one
///   native control each, sized like a normal widget, for your own layouts.
/// * [NativeDialog], [NativeSheet], [NativeToast], [NativeDatePicker],
///   [NativeColorPicker], [NativeShare]: native UI presented with one call.
/// * [NativeComponent]: the 90 full-page catalog components.
library;

export 'src/component_type.dart';
export 'src/config.dart';
export 'src/glass_theme.dart';
export 'src/native_component.dart';
export 'src/native_dialog.dart' hide missingContext;
export 'src/native_pickers.dart' hide showMaterialDateTime;
export 'src/native_system.dart';
export 'src/widgets/app_bar.dart';
export 'src/widgets/buttons.dart';
export 'src/widgets/controls.dart';
export 'src/widgets/input.dart';
export 'src/widgets/list.dart';
export 'src/widgets/material_fallback.dart';
export 'src/widgets/media.dart';
export 'src/widgets/menu_anchor.dart';
export 'src/widgets/menus.dart';
export 'src/widgets/navigation.dart';
export 'src/widgets/sheet.dart';
export 'src/widgets/surface.dart';
export 'src/widgets/tab_scaffold.dart';
