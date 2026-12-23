import SwiftUI

/// Native segmented control.
///
/// - `items`: segments; `value`: selected id
/// - `extra.selectedColor`, `extra.selectedTextColor`, `extra.textColor`,
///   `extra.backgroundColor`: optional colors; `style.fontFamily` sets the font
/// - Events: `change(itemId)`
struct GlassySegmentedControl: NativeComponent {
  static let componentId = "glassy-segmented-control"
  @EnvironmentObject private var context: ComponentContext
  @Environment(\.nativeConfig) private var config
  @Environment(\.nativeStyle) private var style
  @State private var selection = ""

  var body: some View {
    let segments = config.items ?? []
    Picker(config.title ?? "", selection: context.binding($selection)) {
      ForEach(segments) { NativeItemLabel($0).tag($0.id) }
    }
    .pickerStyle(.segmented)
    .labelsHidden()
    .background {
      SegmentedControlAppearance(
        selectedColor: config.extraColor("selectedColor"),
        selectedTextColor: config.extraColor("selectedTextColor"),
        textColor: config.extraColor("textColor"),
        backgroundColor: config.extraColor("backgroundColor"),
        style: style,
        selection: selection
      )
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .controlled($selection, by: config.value?.string ?? segments.first?.id ?? "")
  }
}

/// Styles the `UISegmentedControl` behind a SwiftUI segmented `Picker`, which
/// has no SwiftUI API for segment colors or a custom font. Does nothing when
/// no color and no `fontFamily` is set.
private struct SegmentedControlAppearance: UIViewRepresentable {
  let selectedColor: Color?
  let selectedTextColor: Color?
  let textColor: Color?
  let backgroundColor: Color?
  let style: NativeStyle
  let selection: String

  private var isEmpty: Bool {
    selectedColor == nil && selectedTextColor == nil && textColor == nil && backgroundColor == nil
      && style.fontFamily == nil
  }

  func makeUIView(context: Context) -> UIView {
    let view = UIView()
    view.isUserInteractionEnabled = false
    return view
  }

  func updateUIView(_ view: UIView, context: Context) {
    guard !isEmpty else { return }
    DispatchQueue.main.async {
      guard let control = Self.segmentedControl(near: view) else { return }
      apply(to: control)
    }
  }

  private func apply(to control: UISegmentedControl) {
    if let selectedColor { control.selectedSegmentTintColor = UIColor(selectedColor) }
    if let backgroundColor {
      control.backgroundColor = UIColor(backgroundColor)
      control.subviews.forEach { if $0 is UIImageView { $0.isHidden = true } }
    }
    let font = style.uiFont(
      size: style.fontSize ?? 13,
      weight: style.uiFontWeight(.medium),
      textStyle: .footnote,
      traits: control.traitCollection
    )
    if textColor != nil || font != nil {
      var normal = control.titleTextAttributes(for: .normal) ?? [:]
      if let textColor { normal[.foregroundColor] = UIColor(textColor) }
      if let font { normal[.font] = font }
      control.setTitleTextAttributes(normal, for: .normal)
    }
    if selectedTextColor != nil || font != nil {
      var selected = control.titleTextAttributes(for: .selected) ?? [:]
      if let selectedTextColor { selected[.foregroundColor] = UIColor(selectedTextColor) }
      if let font { selected[.font] = font }
      control.setTitleTextAttributes(selected, for: .selected)
    }
  }

  /// The segmented control in the same hosting view as `view`.
  private static func segmentedControl(near view: UIView) -> UISegmentedControl? {
    var root = view
    while let parent = root.superview, !(root.next is UIViewController) { root = parent }
    return firstSegmentedControl(in: root)
  }

  private static func firstSegmentedControl(in view: UIView) -> UISegmentedControl? {
    if let control = view as? UISegmentedControl { return control }
    for subview in view.subviews {
      if let control = firstSegmentedControl(in: subview) { return control }
    }
    return nil
  }
}

/// Native switch, optionally with a label.
///
/// - `value`: on/off; `title`: label
/// - Events: `change(Bool)`
struct GlassySwitch: NativeComponent {
  static let componentId = "glassy-switch"
  @EnvironmentObject private var context: ComponentContext
  @Environment(\.nativeConfig) private var config
  @Environment(\.nativeStyle) private var style
  @State private var isOn = false

  var body: some View {
    Toggle(config.title ?? "", isOn: context.binding($isOn))
      .labelsHidden(config.title == nil)
      .foregroundStyle(style.foreground ?? .primary)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
      .controlled($isOn, by: config.bool(or: false))
  }
}

/// Glass minus / value / plus stepper.
///
/// - `value`, `min`, `max`, `step` (default 0…100 by 1); `title`: label
/// - Events: `change(Double)`
struct GlassyStepper: NativeComponent {
  static let componentId = "glassy-stepper"
  @EnvironmentObject private var context: ComponentContext
  @Environment(\.nativeConfig) private var config
  @Environment(\.nativeStyle) private var style
  @State private var value = 0.0

  var body: some View {
    let range = config.range(or: 0...100)
    let step = config.step ?? 1
    HStack(spacing: 12) {
      if let title = config.title {
        Text(title).foregroundStyle(style.foreground ?? .primary)
        Spacer()
      }
      GlassIconButton("minus", size: 14) { set(value - step, in: range) }
        .disabled(value <= range.lowerBound)
        .accessibilityLabel("Decrement")
      Text(value.formatted())
        .font(.title3.monospacedDigit().weight(.semibold))
        .foregroundStyle(style.foreground ?? .primary)
        .contentTransition(.numericText(value: value))
        .frame(minWidth: 40)
      GlassIconButton("plus", size: 14) { set(value + step, in: range) }
        .disabled(value >= range.upperBound)
        .accessibilityLabel("Increment")
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .accessibilityElement(children: .contain)
    .accessibilityValue(value.formatted())
    .controlled($value, by: config.double(or: range.lowerBound))
  }

  private func set(_ newValue: Double, in range: ClosedRange<Double>) {
    let clamped = min(max(newValue, range.lowerBound), range.upperBound)
    withAnimation(.snappy) { value = clamped }
    context.emit("change", clamped)
  }
}

/// Native slider with optional end icons.
///
/// - `value`, `min`, `max` (default 0…1), `step`: snap interval
/// - `extra.minImage` / `extra.maxImage`: SF Symbols at the ends
/// - Events: `change(Double)` while dragging, `changeEnd(Double)` on release
struct GlassySlider: NativeComponent {
  static let componentId = "glassy-slider"
  @EnvironmentObject private var context: ComponentContext
  @Environment(\.nativeConfig) private var config
  @Environment(\.nativeStyle) private var style
  @State private var value = 0.0

  var body: some View {
    let range = config.range(or: 0...1)
    HStack(spacing: 10) {
      if let symbol = config.extra["minImage"]?.string {
        Image(systemName: symbol).foregroundStyle(.secondary)
      }
      slider(range)
      if let symbol = config.extra["maxImage"]?.string {
        Image(systemName: symbol).foregroundStyle(.secondary)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .seed($value, from: config.double(or: range.lowerBound))
  }

  @ViewBuilder
  private func slider(_ range: ClosedRange<Double>) -> some View {
    let binding = context.binding($value)
    if let step = config.step, step > 0 {
      Slider(value: binding, in: range, step: step) { editing in
        if !editing { context.emit("changeEnd", value) }
      }
    } else {
      Slider(value: binding, in: range) { editing in
        if !editing { context.emit("changeEnd", value) }
      }
    }
  }
}

/// Page dots in a glass capsule; the current page stretches into a pill.
///
/// - `value`: current page; `extra.count`: number of pages
/// - Events: `change(Int)` when a dot is tapped
struct GlassyPageIndicator: NativeComponent {
  static let componentId = "glassy-page-indicator"
  @EnvironmentObject private var context: ComponentContext
  @Environment(\.nativeConfig) private var config
  @State private var current = 0

  var body: some View {
    let count = max(Int(config.extra("count", or: 3.0)), 1)
    HStack(spacing: 8) {
      ForEach(0..<count, id: \.self) { index in
        Capsule()
          .fill(index == current ? AnyShapeStyle(.tint) : AnyShapeStyle(Color.secondary.opacity(0.4)))
          .frame(width: index == current ? 22 : 8, height: 8)
          .contentShape(Rectangle().inset(by: -6))
          .onTapGesture {
            withAnimation(.snappy) { current = index }
            context.emit("change", index)
          }
      }
    }
    .padding(.horizontal, 14)
    .padding(.vertical, 10)
    .nativeGlass()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("Page \(current + 1) of \(count)")
    .animation(.snappy, value: current)
    .seed($current, from: config.int(or: 0))
  }
}

/// Round checkbox with an animated checkmark.
///
/// - `value`: checked; `title`: label
/// - Events: `change(Bool)`
struct GlassyCheckbox: NativeComponent {
  static let componentId = "glassy-checkbox"
  @EnvironmentObject private var context: ComponentContext
  @Environment(\.nativeConfig) private var config
  @Environment(\.nativeStyle) private var style
  @State private var checked = false

  var body: some View {
    Button {
      checked.toggle()
      context.emit("change", checked)
    } label: {
      HStack(spacing: 10) {
        Image(systemName: checked ? "checkmark.circle.fill" : "circle")
          .font(.title2)
          .foregroundStyle(checked ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
          .contentTransition(.symbolEffect(.replace))
        if let title = config.title {
          Text(title).foregroundStyle(style.foreground ?? .primary)
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityAddTraits(checked ? .isSelected : [])
    .controlled($checked, by: config.bool(or: false))
  }
}

/// Selectable glass capsule for filters and tags.
///
/// - `title`: text; `image`: optional leading icon; `value`: selected
/// - Selected chips use prominent glass; tapping toggles them
/// - Events: `change(Bool)`
struct GlassyChip: NativeComponent {
  static let componentId = "glassy-chip"
  @EnvironmentObject private var context: ComponentContext
  @Environment(\.nativeConfig) private var config
  @State private var selected = false

  var body: some View {
    Button {
      withAnimation(.snappy) { selected.toggle() }
      context.emit("change", selected)
    } label: {
      HStack(spacing: 6) {
        if let image = config.image { NativeIcon(image) }
        if let title = config.title { Text(title).lineLimit(1) }
      }
    }
    .buttonBorderShape(.capsule)
    .nativeButtonStyle(prominent: selected)
    .accessibilityAddTraits(selected ? .isSelected : [])
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .controlled($selected, by: config.bool(or: false))
  }
}

/// Native SwiftUI gauge.
///
/// - `value`, `min`, `max` (default 0…1); `title`: label
/// - `extra.style`: "circular" (default) | "linear"; `extra.valueLabel`:
///   text in the middle of a circular gauge; `extra.minLabel`, `extra.maxLabel`
struct GlassyGauge: NativeComponent {
  static let componentId = "glassy-gauge"
  @Environment(\.nativeConfig) private var config
  @Environment(\.nativeStyle) private var style

  var body: some View {
    let range = config.range(or: 0...1)
    let value = min(max(config.double(or: range.lowerBound), range.lowerBound), range.upperBound)
    let minLabel = config.extra("minLabel", or: "")
    let maxLabel = config.extra("maxLabel", or: "")
    let linear = config.extra("style", or: "circular") == "linear"
    let valueLabel = config.extra["valueLabel"]?.string
      ?? (linear ? nil : value.formatted(.number.precision(.fractionLength(0...1))))
    let gauge = Gauge(value: value, in: range) {
      Text(config.title ?? "")
    } currentValueLabel: {
      if let valueLabel { Text(valueLabel) }
    } minimumValueLabel: {
      Text(minLabel)
    } maximumValueLabel: {
      Text(maxLabel)
    }
    .foregroundStyle(style.foreground ?? .primary)
    .tint(style.tint ?? .accentColor)
    .animation(.easeInOut, value: value)
    Group {
      if linear {
        gauge.gaugeStyle(.linearCapacity)
      } else if minLabel.isEmpty && maxLabel.isEmpty {
        gauge.gaugeStyle(.accessoryCircularCapacity)
      } else {
        gauge.gaugeStyle(.accessoryCircular)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}
