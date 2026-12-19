import CoreText
import Flutter
import UIKit

/// Flutter entry point. Registers the `glassy_ui_ios/view` platform
/// view, the `glassy_ui_ios/system` channel and all built-in components.
public final class GlassyUiIosPlugin: NSObject, FlutterPlugin {
  /// View type used by `UiKitView` in Dart.
  public static let viewType = "glassy_ui_ios/view"

  public static func register(with registrar: FlutterPluginRegistrar) {
    NativeAssets.lookupKey = { registrar.lookupKey(forAsset: $0) }
    NativeComponentRegistry.register(BuiltInComponents.all)
    NativeComponentRegistry.register(GlassyWidgets.all)

    let messenger = registrar.messenger()
    registrar.register(NativeComponentFactory(messenger: messenger), withId: viewType)

    let system = FlutterMethodChannel(name: "glassy_ui_ios/system", binaryMessenger: messenger)
    registrar.addMethodCallDelegate(GlassyUiIosPlugin(), channel: system)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getInfo":
      result([
        "systemName": UIDevice.current.systemName,
        "systemVersion": UIDevice.current.systemVersion,
        "model": UIDevice.current.model,
        "liquidGlass": GlassSupport.isAvailable,
        "components": NativeComponentRegistry.registeredIds,
      ])
    case "registerFonts":
      result(Self.registerFonts(call.arguments as? [String] ?? []))
    case "haptic":
      Self.playHaptic(call.arguments as? String ?? "light")
      result(nil)
    case "showAlert":
      NativePresenters.showAlert(arguments(of: call), result: result)
    case "showPrompt":
      NativePresenters.showPrompt(arguments(of: call), result: result)
    case "showSheet":
      NativePresenters.showSheet(arguments(of: call), result: result)
    case "showToast":
      NativePresenters.showToast(arguments(of: call), result: result)
    case "showDatePicker":
      NativePresenters.showDatePicker(arguments(of: call), result: result)
    case "showColorPicker":
      NativePresenters.showColorPicker(arguments(of: call), result: result)
    case "share":
      NativePresenters.share(arguments(of: call), result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func arguments(of call: FlutterMethodCall) -> [String: Any] {
    call.arguments as? [String: Any] ?? [:]
  }

  /// Registers each Flutter font asset for this process and returns the
  /// family names of the fonts found. Fonts already registered are kept.
  private static func registerFonts(_ assets: [String]) -> [String] {
    var families: [String] = []
    for asset in assets {
      guard let path = NativeAssets.path(forAsset: asset) else { continue }
      let url = URL(fileURLWithPath: path) as CFURL
      CTFontManagerRegisterFontsForURL(url, .process, nil)
      let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url) as? [CTFontDescriptor] ?? []
      for descriptor in descriptors {
        if let family = CTFontDescriptorCopyAttribute(descriptor, kCTFontFamilyNameAttribute) as? String,
           !families.contains(family) {
          families.append(family)
        }
      }
    }
    return families
  }

  private static func playHaptic(_ style: String) {
    switch style {
    case "success": UINotificationFeedbackGenerator().notificationOccurred(.success)
    case "warning": UINotificationFeedbackGenerator().notificationOccurred(.warning)
    case "error": UINotificationFeedbackGenerator().notificationOccurred(.error)
    case "selection": UISelectionFeedbackGenerator().selectionChanged()
    case "medium": UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    case "heavy": UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
    default: UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
  }
}
