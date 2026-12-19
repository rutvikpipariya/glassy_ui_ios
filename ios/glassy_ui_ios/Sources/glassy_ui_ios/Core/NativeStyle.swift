import SwiftUI

/// Glass appearance requested from Dart.
public enum NativeGlassVariant: String {
  /// `Glass.regular` on iOS 26+, `.regularMaterial` before.
  case regular
  /// `Glass.clear` on iOS 26+, `.ultraThinMaterial` before.
  case clear
  /// No glass: a solid surface using the style's surface color.
  case none
}

/// Visual customization shared by every component (`NativeStyle` in Dart).
///
/// Every property is optional; `nil` means "use the component's default".
public struct NativeStyle: Equatable {
  /// Accent color applied with `.tint(_:)` (buttons, toggles, sliders…).
  public var tint: Color?
  /// Color of primary text and icons.
  public var foreground: Color?
  /// Solid background behind the component. Overrides the decorative backdrop.
  public var background: Color?
  /// Gradient background behind the component. Overrides the decorative backdrop.
  public var backgroundGradient: [Color]?
  /// Shows the colorful decorative backdrop when no background is set.
  public var showBackdrop = true
  /// Color of cards and glass-less surfaces.
  public var surface: Color?
  /// Corner radius of cards, sheets and rounded glass shapes.
  public var cornerRadius: CGFloat?
  /// Glass variant for glass surfaces.
  public var glass: NativeGlassVariant = .regular
  /// Optional tint mixed into glass surfaces.
  public var glassTint: Color?
  /// Whether glass reacts to touch (`Glass.interactive()`).
  public var interactive = true
  /// Outer padding of the component content.
  public var padding: CGFloat?
  /// Spacing between repeated elements.
  public var spacing: CGFloat?
  /// Font size of titles. `nil` keeps the semantic text style.
  public var fontSize: CGFloat?
  public var fontWeight: Font.Weight?
  public var fontDesign: Font.Design?
  /// Forces light or dark appearance. `nil` follows the system.
  public var colorScheme: ColorScheme?
  public var controlSize: ControlSize?
  /// Font family for native text. `nil` keeps the system font.
  public var fontFamily: String?
  /// Largest Dynamic Type size native text may grow to. `nil` follows the system.
  public var maxDynamicTypeSize: DynamicTypeSize?
  /// Bold accessibility weight for native text. `nil` follows the system.
  public var legibilityWeight: LegibilityWeight?

  public init() {}

  init(_ map: [String: Any]) {
    tint = map.color("tintColor")
    foreground = map.color("foregroundColor")
    background = map.color("backgroundColor")
    backgroundGradient = map.colors("backgroundGradient")
    showBackdrop = map.bool("showBackdrop") ?? true
    surface = map.color("surfaceColor")
    cornerRadius = map.cgFloat("cornerRadius")
    glass = map.string("glass").flatMap(NativeGlassVariant.init(rawValue:)) ?? .regular
    glassTint = map.color("glassTint")
    interactive = map.bool("interactive") ?? true
    padding = map.cgFloat("padding")
    spacing = map.cgFloat("spacing")
    fontSize = map.cgFloat("fontSize")
    fontWeight = map.string("fontWeight").flatMap(Self.weight)
    fontDesign = map.string("fontDesign").flatMap(Self.design)
    colorScheme = map.string("colorScheme").flatMap(Self.scheme)
    controlSize = map.string("controlSize").flatMap(Self.size)
    fontFamily = map.string("fontFamily").flatMap { $0.isEmpty ? nil : $0 }
    maxDynamicTypeSize = map.string("maxDynamicTypeSize").flatMap(Self.dynamicTypeSize)
    legibilityWeight = map.bool("boldText").map { $0 ? .bold : .regular }
  }

  /// Title font honoring `fontSize`, `fontWeight` and `fontDesign`.
  public func titleFont(_ fallback: Font) -> Font {
    if let fontFamily {
      return .custom(fontFamily, size: fontSize ?? 17, relativeTo: .headline).weight(fontWeight ?? .semibold)
    }
    guard let fontSize else { return fallback.weight(fontWeight ?? .semibold) }
    return .system(size: fontSize, weight: fontWeight ?? .semibold, design: fontDesign ?? .default)
  }

  /// `UIFont` in `fontFamily` at `size` and `weight`, scaled for Dynamic Type
  /// like `textStyle`. `nil` when no family is set or it is not registered.
  public func uiFont(size: CGFloat, weight: UIFont.Weight, textStyle: UIFont.TextStyle, traits: UITraitCollection?) -> UIFont? {
    guard let fontFamily else { return nil }
    let descriptor = UIFontDescriptor(fontAttributes: [.family: fontFamily])
      .addingAttributes([.traits: [UIFontDescriptor.TraitKey.weight: weight]])
    let font = UIFont(descriptor: descriptor, size: size)
    guard font.familyName == fontFamily else { return nil }
    return UIFontMetrics(forTextStyle: textStyle).scaledFont(for: font, compatibleWith: traits)
  }

  /// `fontWeight` as a `UIFont.Weight`, or `fallback` when unset.
  public func uiFontWeight(_ fallback: UIFont.Weight) -> UIFont.Weight {
    switch fontWeight {
    case .ultraLight: .ultraLight
    case .thin: .thin
    case .light: .light
    case .regular: .regular
    case .medium: .medium
    case .semibold: .semibold
    case .bold: .bold
    case .heavy: .heavy
    case .black: .black
    default: fallback
    }
  }

  /// Corner radius with a component-specific default.
  public func radius(_ fallback: CGFloat) -> CGFloat { cornerRadius ?? fallback }

  var userInterfaceStyle: UIUserInterfaceStyle {
    switch colorScheme {
    case .light: .light
    case .dark: .dark
    default: .unspecified
    }
  }

  private static func weight(_ name: String) -> Font.Weight? {
    ["ultraLight": .ultraLight, "thin": .thin, "light": .light, "regular": .regular, "medium": .medium,
     "semibold": .semibold, "bold": .bold, "heavy": .heavy, "black": .black][name]
  }

  private static func design(_ name: String) -> Font.Design? {
    ["default": .default, "rounded": .rounded, "serif": .serif, "monospaced": .monospaced][name]
  }

  private static func scheme(_ name: String) -> ColorScheme? {
    ["light": .light, "dark": .dark][name]
  }

  private static func dynamicTypeSize(_ name: String) -> DynamicTypeSize? {
    ["xSmall": .xSmall, "small": .small, "medium": .medium, "large": .large, "xLarge": .xLarge,
     "xxLarge": .xxLarge, "xxxLarge": .xxxLarge, "accessibility1": .accessibility1,
     "accessibility2": .accessibility2, "accessibility3": .accessibility3,
     "accessibility4": .accessibility4, "accessibility5": .accessibility5][name]
  }

  private static func size(_ name: String) -> ControlSize? {
    ["mini": .mini, "small": .small, "regular": .regular, "large": .large, "extraLarge": .extraLarge][name]
  }
}

// MARK: - Text environment

/// Applies the style's `fontFamily`, `maxDynamicTypeSize` and
/// `legibilityWeight`. Unset values leave the environment unchanged.
struct NativeTextEnvironment: ViewModifier {
  let style: NativeStyle

  func body(content: Content) -> some View {
    content
      .modifier(LegibilityOverride(weight: style.legibilityWeight))
      .modifier(DynamicTypeLimit(size: style.maxDynamicTypeSize))
      .modifier(DefaultFontFamily(family: style.fontFamily))
  }
}

private struct LegibilityOverride: ViewModifier {
  let weight: LegibilityWeight?

  func body(content: Content) -> some View {
    if let weight {
      content.environment(\.legibilityWeight, weight)
    } else {
      content
    }
  }
}

private struct DynamicTypeLimit: ViewModifier {
  let size: DynamicTypeSize?

  func body(content: Content) -> some View {
    if let size {
      content.dynamicTypeSize(...size)
    } else {
      content
    }
  }
}

private struct DefaultFontFamily: ViewModifier {
  let family: String?

  func body(content: Content) -> some View {
    if let family {
      content.font(.custom(family, size: 17, relativeTo: .body))
    } else {
      content
    }
  }
}

extension View {
  /// Applies the style's font family, Dynamic Type limit and bold-text weight.
  public func nativeTextEnvironment(_ style: NativeStyle) -> some View {
    modifier(NativeTextEnvironment(style: style))
  }
}

extension UIViewController {
  /// UIKit counterpart of `nativeTextEnvironment` for presented controllers.
  func applyNativeTraits(_ style: NativeStyle) {
    if let weight = style.legibilityWeight {
      traitOverrides.legibilityWeight = weight == .bold ? .bold : .regular
    } else if traitOverrides.contains(UITraitLegibilityWeight.self) {
      traitOverrides.remove(UITraitLegibilityWeight.self)
    }
    view.maximumContentSizeCategory = style.maxDynamicTypeSize.map(UIContentSizeCategory.init) ?? .unspecified
  }
}

extension UIContentSizeCategory {
  init(_ size: DynamicTypeSize) {
    switch size {
    case .xSmall: self = .extraSmall
    case .small: self = .small
    case .medium: self = .medium
    case .large: self = .large
    case .xLarge: self = .extraLarge
    case .xxLarge: self = .extraExtraLarge
    case .xxxLarge: self = .extraExtraExtraLarge
    case .accessibility1: self = .accessibilityMedium
    case .accessibility2: self = .accessibilityLarge
    case .accessibility3: self = .accessibilityExtraLarge
    case .accessibility4: self = .accessibilityExtraExtraLarge
    case .accessibility5: self = .accessibilityExtraExtraExtraLarge
    @unknown default: self = .large
    }
  }
}

// MARK: - Environment

private struct NativeStyleKey: EnvironmentKey {
  static let defaultValue = NativeStyle()
}

private struct NativeConfigKey: EnvironmentKey {
  static let defaultValue = NativeConfig()
}

extension EnvironmentValues {
  /// Style of the enclosing native component, set from Dart.
  public var nativeStyle: NativeStyle {
    get { self[NativeStyleKey.self] }
    set { self[NativeStyleKey.self] = newValue }
  }

  /// Full configuration of the enclosing native component, set from Dart.
  public var nativeConfig: NativeConfig {
    get { self[NativeConfigKey.self] }
    set { self[NativeConfigKey.self] = newValue }
  }
}
