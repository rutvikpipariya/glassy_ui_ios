import SwiftUI

/// Single native controls for your own Flutter layouts (app bars, bottom bars,
/// page bodies): no backdrop, no demo content, transparent background.
/// Each one backs a typed `Glass…` widget in Dart (`lib/src/widgets/`).
enum GlassyWidgets {
  static let all: [any NativeComponent.Type] = [
    // Navigation & menus
    GlassyTabBar.self, GlassyToolbar.self, GlassySurface.self,
    GlassyMenuButton.self, GlassyPopupButton.self, GlassyMenuAnchor.self,
    // Lists
    GlassyList.self,
    // Buttons
    GlassyButton.self, GlassyIconButton.self, GlassyFloatingActionButton.self,
    GlassyAvatarButton.self, GlassyImageButton.self,
    // Controls
    GlassySegmentedControl.self, GlassySwitch.self, GlassyStepper.self,
    GlassySlider.self, GlassyPageIndicator.self, GlassyCheckbox.self,
    GlassyChip.self, GlassyGauge.self,
    // Input
    GlassyTextField.self, GlassySearchBar.self, GlassyDatePicker.self,
    GlassyWheelPicker.self, GlassyColorPicker.self,
    // Progress & media
    GlassyProgress.self, GlassyPlayPause.self, GlassyMediaControls.self,
  ]
}

// MARK: - Helpers

extension ComponentContext {
  /// A binding that updates `state` and reports user changes to Dart as
  /// `event`. Values seeded from Dart bypass it, so they are not echoed back.
  func binding<Value>(_ state: Binding<Value>, event: String = "change", encode: @escaping (Value) -> Any? = { $0 }) -> Binding<Value> {
    Binding(
      get: { state.wrappedValue },
      set: { newValue in
        state.wrappedValue = newValue
        self.emit(event, encode(newValue))
      }
    )
  }
}

extension View {
  /// `labelsHidden()` when `hidden` is true.
  @ViewBuilder
  func labelsHidden(_ hidden: Bool) -> some View {
    if hidden { labelsHidden() } else { self }
  }
}

// MARK: - Lists

/// Inset grouped list, like the Settings app.
///
/// - `items`: sections. A section's `title` is its header (empty for none) and
///   its `children` are the rows: `title`, `subtitle`, `image` (icon),
///   `tintColor` (icon color), `badge`, `role: destructive` (red, no chevron)
/// - `extra.chevron` (default true): disclosure chevron on rows
/// - `style.surfaceColor`: row background; `style.backgroundColor`: list
///   background (default transparent); `style.padding`: side margins
/// - Events: `select(rowId)`
struct GlassyList: NativeComponent {
  static let componentId = "glassy-list"
  @EnvironmentObject private var context: ComponentContext
  @Environment(\.nativeConfig) private var config
  @Environment(\.nativeStyle) private var style

  var body: some View {
    let sections = config.items ?? []
    let chevron = config.extra("chevron", or: true)
    List {
      ForEach(sections) { section in
        Section {
          ForEach(section.children) { row in
            Button { context.emit("select", row.id) } label: {
              GlassyListRow(row: row, chevron: chevron, style: style)
            }
            .disabled(!row.isEnabled)
            .listRowBackground(style.surface)
          }
        } header: {
          if !section.title.isEmpty { Text(section.title) }
        }
      }
    }
    .listStyle(.insetGrouped)
    .scrollContentBackground(.hidden)
    .modifier(ListSideMargins(padding: style.padding))
    .background(style.background ?? .clear)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

private struct ListSideMargins: ViewModifier {
  let padding: CGFloat?

  func body(content: Content) -> some View {
    if let padding {
      content.contentMargins(.horizontal, padding, for: .scrollContent)
    } else {
      content
    }
  }
}

private struct GlassyListRow: View {
  let row: NativeItem
  let chevron: Bool
  let style: NativeStyle

  private var isDestructive: Bool { row.role == .destructive }

  private var iconColor: Color {
    row.tintColor ?? (isDestructive ? .red : style.tint ?? .accentColor)
  }

  var body: some View {
    HStack(spacing: 14) {
      if row.image != nil {
        NativeIcon(row.image, size: 17)
          .foregroundStyle(iconColor)
          .frame(width: 36, height: 36)
          .background(iconColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
      }
      VStack(alignment: .leading, spacing: 2) {
        Text(row.title)
          .font(font(size: 16, weight: .medium, relativeTo: .body))
          .foregroundStyle(isDestructive ? (row.tintColor ?? .red) : style.foreground ?? .primary)
        if let subtitle = row.subtitle {
          Text(subtitle)
            .font(font(size: 13, weight: .regular, relativeTo: .footnote))
            .foregroundStyle(.secondary)
        }
      }
      Spacer(minLength: 8)
      if let badge = row.badge {
        Text(badge).font(font(size: 15, weight: .regular, relativeTo: .subheadline)).foregroundStyle(.secondary)
      }
      if chevron && !isDestructive {
        Image(systemName: "chevron.right")
          .font(.footnote.weight(.semibold))
          .foregroundStyle(.tertiary)
      }
    }
    .padding(.vertical, 4)
    .contentShape(Rectangle())
  }

  private func font(size: CGFloat, weight: Font.Weight, relativeTo textStyle: Font.TextStyle) -> Font {
    if let family = style.fontFamily {
      return .custom(family, size: size, relativeTo: textStyle).weight(weight)
    }
    return .system(textStyle, weight: weight)
  }
}

// MARK: - Navigation

/// Floating glass tab bar without page content; Flutter renders the pages.
///
/// - `items`: tabs (use `badge`); `value`: selected tab id
/// - `extra.expandable`: only the selected tab shows its title
/// - `extra.minimized`: shrink to a circle with the selected tab's icon
/// - `extra.actionSymbol`, `extra.actionTitle`: separate round button
/// - `extra`: `selectedColor`, `unselectedColor`, `indicatorColor`,
///   `badgeColor`, `iconSize`, `labelSize`, `showLabels`, `selectedSymbols`
/// - Commands: `trigger` selects the next tab
/// - Events: `change(itemId)`, `expand` (minimized bar tapped), `action`
struct GlassyTabBar: NativeComponent {
  static let componentId = "glassy-tab-bar"
  @EnvironmentObject private var context: ComponentContext
  @Environment(\.nativeConfig) private var config
  @Environment(\.nativeStyle) private var style
  @Namespace private var namespace
  @State private var selection = ""

  var body: some View {
    let tabs = config.items ?? []
    let expandable = config.extra("expandable", or: false)
    let minimized = config.extra("minimized", or: false)
    let barHeight = CGFloat(config.extra("barHeight", or: 64.0))
    HStack(spacing: 8) {
      HStack(spacing: 0) {
        ForEach(minimized ? tabs.filter { $0.id == selection } : tabs) { tab in
          Button {
            if minimized { context.emit("expand") } else { select(tab.id) }
          } label: {
            GlassyTabItem(
              tab: tab,
              isSelected: tab.id == selection,
              showsTitle: !minimized && config.extra("showLabels", or: true) && (!expandable || tab.id == selection),
              selectedSymbol: selectedSymbol(tab.id),
              namespace: namespace
            )
          }
          .buttonStyle(.plain)
          .frame(maxWidth: expandable && tab.id != selection ? 64 : .infinity)
        }
      }
      .padding(4)
      .frame(width: minimized ? barHeight : nil)
      .nativeGlass(interactive: true)
      if minimized { Spacer(minLength: 0) }
      if let symbol = config.extra["actionSymbol"]?.string {
        Button { context.emit("action") } label: {
          Image(systemName: symbol)
            .font(.system(size: 20, weight: .medium))
            .foregroundStyle(style.foreground ?? .primary)
            .frame(width: barHeight)
            .frame(maxHeight: .infinity)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .nativeGlass(interactive: true)
        .accessibilityLabel(config.extra("actionTitle", or: ""))
      }
    }
    .animation(.bouncy, value: minimized)
    .padding(.horizontal, style.padding ?? 16)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .ignoresSafeArea()
    .controlled($selection, by: config.value?.string ?? tabs.first?.id ?? "")
    .onNativeCommand { command in
      guard command.name == "trigger", !tabs.isEmpty else { return }
      let index = tabs.firstIndex { $0.id == selection } ?? 0
      select(tabs[(index + 1) % tabs.count].id)
    }
  }

  private func selectedSymbol(_ id: String) -> String? {
    let symbols = config.extra("selectedSymbols", or: [])
    guard id == selection, let index = Int(id), symbols.indices.contains(index), !symbols[index].isEmpty else { return nil }
    return symbols[index]
  }

  private func select(_ id: String) {
    withAnimation(.bouncy) { selection = id }
    context.emit("change", id)
  }
}

/// One tab: icon, title, optional badge and the sliding selection capsule.
private struct GlassyTabItem: View {
  @Environment(\.nativeStyle) private var style
  @Environment(\.nativeConfig) private var config
  let tab: NativeItem
  let isSelected: Bool
  let showsTitle: Bool
  let selectedSymbol: String?
  let namespace: Namespace.ID

  var body: some View {
    VStack(spacing: 2) {
      NativeIcon(selectedSymbol.map { .system($0) } ?? tab.image, size: CGFloat(config.extra("iconSize", or: 20.0)))
      if showsTitle {
        Text(tab.title).font(labelFont).lineLimit(1)
      }
    }
    .foregroundStyle(foreground)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background { selectionCapsule }
    .overlay(alignment: .topTrailing) { badge }
    .contentShape(Capsule())
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(tab.title)
    .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
  }

  private var labelFont: Font {
    guard let size = config.extra["labelSize"]?.double else { return .caption2.weight(.medium) }
    return .system(size: size, weight: .medium)
  }

  private var foreground: AnyShapeStyle {
    if let color = config.extraColor(isSelected ? "selectedColor" : "unselectedColor") { return AnyShapeStyle(color) }
    return isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(style.foreground ?? .primary)
  }

  @ViewBuilder
  private var selectionCapsule: some View {
    if isSelected {
      Capsule()
        .fill(config.extraColor("indicatorColor").map { AnyShapeStyle($0) } ?? AnyShapeStyle(.tint.opacity(0.15)))
        .matchedGeometryEffect(id: "selection", in: namespace)
    }
  }

  @ViewBuilder
  private var badge: some View {
    if let badge = tab.badge {
      Text(badge)
        .font(.caption2.weight(.bold))
        .foregroundStyle(.white)
        .padding(.horizontal, 5)
        .background(config.extraColor("badgeColor") ?? .red, in: Capsule())
        .padding(.top, 4)
        .padding(.trailing, 12)
    }
  }
}

/// Plain glass behind a Flutter child. Flutter draws the child and handles
/// its touches, so the glass itself is not interactive.
///
/// - `extra.radius`: corner radius; `extra.capsule`: fully round ends
struct GlassySurface: NativeComponent {
  static let componentId = "glassy-surface"
  @Environment(\.nativeConfig) private var config

  var body: some View {
    let shape = config.extra("capsule", or: false)
      ? AnyShape(Capsule())
      : AnyShape(RoundedRectangle(cornerRadius: CGFloat(config.extra("radius", or: 24.0)), style: .continuous))
    Color.clear
      .nativeGlass(shape, interactive: false)
      .ignoresSafeArea()
      .accessibilityHidden(true)
  }
}

/// Floating glass capsule of buttons: toolbars, button groups, photo actions.
///
/// - `items`: buttons (icon, or title when no icon; `destructive` role is red)
/// - Events: `tap(itemId)`
struct GlassyToolbar: NativeComponent {
  static let componentId = "glassy-toolbar"
  @EnvironmentObject private var context: ComponentContext
  @Environment(\.nativeConfig) private var config
  @Environment(\.nativeStyle) private var style

  var body: some View {
    HStack(spacing: style.spacing ?? 4) {
      ForEach(config.items ?? []) { item in
        Button { context.emit("tap", item.id) } label: {
          Group {
            if item.image != nil {
              NativeIcon(item.image, size: 18).frame(width: 44, height: 44)
            } else {
              Text(item.title).font(.body.weight(.semibold)).padding(.horizontal, 12).frame(height: 44)
            }
          }
          .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(item.role == .destructive ? Color.red : (style.foreground ?? Color.primary))
        .disabled(!item.isEnabled)
        .accessibilityLabel(item.title)
      }
    }
    .padding(.horizontal, 6)
    .padding(.vertical, 2)
    .nativeGlass(interactive: true)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

// MARK: - Menus

/// Glass button that opens a native menu.
///
/// - `title`: button text; `image`: optional leading icon; `items`: menu entries
///   (roles and nested `children` supported); `extra.prominent` (default true);
///   `extra.chevron` (default true). Without title and chevron it is a circle.
/// - Events: `select(itemId)`
struct GlassyMenuButton: NativeComponent {
  static let componentId = "glassy-menu-button"
  @EnvironmentObject private var context: ComponentContext
  @Environment(\.nativeConfig) private var config

  var body: some View {
    let chevron = config.extra("chevron", or: true)
    let iconOnly = config.title == nil && !chevron
    Menu {
      NativeMenuContent(items: config.items ?? []) { context.emit("select", $0.id) }
    } label: {
      HStack(spacing: 6) {
        if let image = config.image { NativeIcon(image) }
        if let title = config.title { Text(title) }
        if chevron { Image(systemName: "chevron.down").font(.footnote.weight(.semibold)) }
      }
      .frame(minWidth: iconOnly ? 28 : nil, minHeight: iconOnly ? 28 : nil)
    }
    .buttonBorderShape(iconOnly ? .circle : .capsule)
    .nativeButtonStyle(prominent: config.extra("prominent", or: true))
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

/// Invisible button behind a Flutter widget that opens a menu on command.
/// Flutter handles the touches, so it works the same inside scroll views.
///
/// - `items`: menu entries (roles and nested `children` supported)
/// - Commands: `open`
/// - Events: `select(itemId)`; `unsupported` before iOS 17.4
struct GlassyMenuAnchor: NativeComponent {
  static let componentId = "glassy-menu-anchor"
  @EnvironmentObject private var context: ComponentContext
  @Environment(\.nativeConfig) private var config
  @State private var button = UIButton(type: .custom)

  var body: some View {
    MenuAnchorButton(button: button, items: config.items ?? []) { context.emit("select", $0) }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .ignoresSafeArea()
      .accessibilityHidden(true)
      .onNativeCommand { command in
        guard command.name == "open" else { return }
        if #available(iOS 17.4, *) {
          button.performPrimaryAction()
        } else {
          context.emit("unsupported")
        }
      }
  }
}

private struct MenuAnchorButton: UIViewRepresentable {
  let button: UIButton
  let items: [NativeItem]
  let onSelect: (String) -> Void

  func makeUIView(context: Context) -> UIButton {
    button.showsMenuAsPrimaryAction = true
    return button
  }

  func updateUIView(_ button: UIButton, context: Context) {
    button.menu = UIMenu(children: elements(items))
  }

  private func elements(_ items: [NativeItem]) -> [UIMenuElement] {
    items.map { item in
      guard item.children.isEmpty else {
        return UIMenu(title: item.title, image: image(item), children: elements(item.children))
      }
      var attributes: UIMenuElement.Attributes = []
      if item.role == .destructive { attributes.insert(.destructive) }
      if !item.isEnabled { attributes.insert(.disabled) }
      return UIAction(
        title: item.title,
        subtitle: item.subtitle,
        image: image(item),
        attributes: attributes,
        state: item.isSelected ? .on : .off
      ) { _ in onSelect(item.id) }
    }
  }

  private func image(_ item: NativeItem) -> UIImage? {
    if case .system(let name) = item.image { return UIImage(systemName: name) }
    return item.image?.uiImage
  }
}

/// Pop-up button showing the current choice (`Menu` + `Picker`).
///
/// - `items`: options; `value`: selected id; `title`: optional label in front
/// - `placeholder`: shown while nothing is selected
/// - `extra.overlay`: an invisible button filling the view, laid over a
///   Flutter widget, that opens the menu where it is tapped
/// - Events: `change(itemId)`
struct GlassyPopupButton: NativeComponent {
  static let componentId = "glassy-popup-button"
  @EnvironmentObject private var context: ComponentContext
  @Environment(\.nativeConfig) private var config
  @Environment(\.nativeStyle) private var style
  @State private var selection = ""

  var body: some View {
    let options = config.items ?? []
    let initial = config.value?.string ?? (config.placeholder == nil ? options.first?.id : nil) ?? ""
    Group {
      if config.extra("overlay", or: false) {
        Menu { picker(options) } label: {
          Color.clear
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .accessibilityLabel(options.first { $0.id == selection }?.title ?? config.placeholder ?? "")
      } else {
        HStack {
          if let title = config.title {
            Text(title).foregroundStyle(style.foreground ?? .primary)
            Spacer()
          }
          Menu { picker(options) } label: {
            HStack(spacing: 4) {
              Text(options.first { $0.id == selection }?.title ?? config.placeholder ?? "")
              Image(systemName: "chevron.up.chevron.down").font(.caption)
            }
          }
          .nativeButtonStyle()
        }
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .controlled($selection, by: initial)
  }

  private func picker(_ options: [NativeItem]) -> some View {
    Picker(config.title ?? "", selection: context.binding($selection)) {
      ForEach(options) { NativeItemLabel($0).tag($0.id) }
    }
  }
}
