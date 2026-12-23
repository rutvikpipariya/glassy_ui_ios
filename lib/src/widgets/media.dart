import 'package:material_ui/material_ui.dart';

import '../config.dart';
import 'glassy_view.dart';

/// Shape of a [GlassProgressIndicator].
enum GlassProgressStyle {
  /// A horizontal bar.
  linear,

  /// A ring with the percentage in the middle.
  circular,
}

/// A native progress bar or ring. Without a [value] it is a spinner.
/// Falls back to Material progress indicators.
///
/// ```dart
/// GlassProgressIndicator(value: 0.4, label: 'Uploading')
/// GlassProgressIndicator(value: 0.4, style: GlassProgressStyle.circular)
/// const GlassProgressIndicator() // spinner
/// ```
class GlassProgressIndicator extends StatelessWidget {
  /// Creates a progress indicator.
  const GlassProgressIndicator({
    super.key,
    this.value,
    this.style = .linear,
    this.label,
    this.width,
    this.height,
    this.nativeStyle,
    this.fallback,
  });

  /// Progress from 0 to 1; `null` shows a spinner.
  final double? value;

  /// Bar or ring.
  final GlassProgressStyle style;

  /// Text above a linear bar.
  final String? label;

  /// Width of the native view; defaults to the available width for a bar, 64
  /// for a ring or spinner.
  final double? width;

  /// Height of the native view; defaults to fit the style.
  final double? height;

  /// Appearance. `tintColor` colors the progress.
  final NativeStyle? nativeStyle;

  /// Shown on platforms other than iOS. Defaults to a Material indicator.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final round = value == null || style == .circular;
    return GlassyView(
      id: 'glassy-progress',
      width: width ?? (round ? 64 : null),
      height: height ?? (round ? 64 : (label == null ? 24 : 48)),
      style: nativeStyle,
      fallback:
          fallback ??
          (round
              ? Center(child: CircularProgressIndicator(value: value))
              : fitFallback(
                  200,
                  Column(
                    mainAxisSize: .min,
                    crossAxisAlignment: .start,
                    children: [
                      if (label != null) Text(label!),
                      LinearProgressIndicator(value: value),
                    ],
                  ),
                )),
      config: NativeComponentConfig(
        title: label,
        value: value,
        extra: {'style': style.name},
      ),
    );
  }
}

/// A glass play / pause button with an animated symbol swap.
/// Falls back to a Material `IconButton`.
///
/// ```dart
/// GlassPlayPauseButton(
///   isPlaying: playing,
///   onChanged: (v) => setState(() => playing = v),
/// )
/// ```
class GlassPlayPauseButton extends StatelessWidget {
  /// Creates a play / pause button.
  const GlassPlayPauseButton({
    super.key,
    required this.isPlaying,
    required this.onChanged,
    this.size = 64,
    this.style,
    this.fallback,
  });

  /// Whether playback is running.
  final bool isPlaying;

  /// Called with the new playing state; `null` disables it.
  final ValueChanged<bool>? onChanged;

  /// Diameter of the button.
  final double size;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to an `IconButton`.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    return GlassyView(
      id: 'glassy-play-pause',
      controlled: true,
      width: size,
      height: size,
      enabled: onChanged != null,
      style: style,
      fallback:
          fallback ??
          IconButton.filledTonal(
            iconSize: size * 0.45,
            icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
            onPressed: onChanged == null ? null : () => onChanged!(!isPlaying),
          ),
      config: NativeComponentConfig(value: isPlaying),
      onEvent: (event) {
        if (event.boolValue case final playing? when event.isChange) {
          onChanged?.call(playing);
        }
      },
    );
  }
}

/// Previous / play-pause / next controls in a glass capsule.
/// Falls back to Material icon buttons.
///
/// ```dart
/// GlassMediaControls(
///   isPlaying: playing,
///   onPlayPause: (v) => setState(() => playing = v),
///   onPrevious: player.previous,
///   onNext: player.next,
/// )
/// ```
class GlassMediaControls extends StatelessWidget {
  /// Creates media controls.
  const GlassMediaControls({
    super.key,
    required this.isPlaying,
    required this.onPlayPause,
    this.onPrevious,
    this.onNext,
    this.width = 260,
    this.height = 72,
    this.style,
    this.fallback,
  });

  /// Whether playback is running.
  final bool isPlaying;

  /// Called with the new playing state; `null` disables it.
  final ValueChanged<bool>? onPlayPause;

  /// Called when "previous" is tapped.
  final VoidCallback? onPrevious;

  /// Called when "next" is tapped.
  final VoidCallback? onNext;

  /// Width of the native view.
  final double width;

  /// Height of the native view.
  final double height;

  /// Appearance. Tint and color scheme default to the app's [Theme].
  final NativeStyle? style;

  /// Shown on platforms other than iOS. Defaults to Material icon buttons.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    return GlassyView(
      id: 'glassy-media-controls',
      controlled: true,
      width: width,
      height: height,
      style: style,
      fallback:
          fallback ??
          Row(
            mainAxisSize: .min,
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous),
                onPressed: onPrevious,
              ),
              IconButton.filledTonal(
                icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: onPlayPause == null
                    ? null
                    : () => onPlayPause!(!isPlaying),
              ),
              IconButton(icon: const Icon(Icons.skip_next), onPressed: onNext),
            ],
          ),
      config: NativeComponentConfig(value: isPlaying),
      onEvent: (event) {
        switch (event.name) {
          case 'change':
            if (event.boolValue case final playing?) {
              onPlayPause?.call(playing);
            }
          case 'previous':
            onPrevious?.call();
          case 'next':
            onNext?.call();
        }
      },
    );
  }
}

/// Shape of a [GlassGauge].
enum GlassGaugeStyle {
  /// A ring, like the Apple Watch and Lock Screen gauges.
  circular,

  /// A horizontal capacity bar.
  linear,
}

/// A native gauge that shows a value inside a range, e.g. a battery level,
/// a score or a temperature. Falls back to Material progress indicators.
///
/// ```dart
/// GlassGauge(value: 72, max: 100, label: 'Battery', valueLabel: '72%')
/// ```
class GlassGauge extends StatelessWidget {
  /// Creates a gauge.
  const GlassGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.style = .circular,
    this.label,
    this.valueLabel,
    this.minLabel,
    this.maxLabel,
    this.width,
    this.height,
    this.nativeStyle,
    this.fallback,
  });

  /// Current value, between [min] and [max].
  final double value;

  /// Lowest value.
  final double min;

  /// Highest value.
  final double max;

  /// Ring or bar.
  final GlassGaugeStyle style;

  /// Text describing the gauge (shown above a linear gauge, read by
  /// VoiceOver for a circular one).
  final String? label;

  /// Text in the middle of a circular gauge; defaults to [value].
  final String? valueLabel;

  /// Text at the start of the gauge.
  final String? minLabel;

  /// Text at the end of the gauge.
  final String? maxLabel;

  /// Width of the native view; defaults to 64 for a ring, otherwise the
  /// available width.
  final double? width;

  /// Height of the native view; defaults to fit [style].
  final double? height;

  /// Appearance. `tintColor` colors the gauge.
  final NativeStyle? nativeStyle;

  /// Shown on platforms other than iOS. Defaults to a Material indicator.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    debugCheckRange('GlassGauge', min, max);
    final circular = style == .circular;
    final fraction = max > min
        ? ((value - min) / (max - min)).clamp(0.0, 1.0)
        : 0.0;
    return GlassyView(
      id: 'glassy-gauge',
      width: width ?? (circular ? 64 : null),
      height: height ?? (circular ? 64 : 56),
      style: nativeStyle,
      fallback:
          fallback ??
          (circular
              ? Center(child: CircularProgressIndicator(value: fraction))
              : fitFallback(
                  200,
                  Column(
                    mainAxisSize: .min,
                    crossAxisAlignment: .start,
                    children: [
                      if (label != null) Text(label!),
                      LinearProgressIndicator(value: fraction),
                    ],
                  ),
                )),
      config: NativeComponentConfig(
        title: label,
        value: value,
        min: min,
        max: max,
        extra: {
          'style': style.name,
          if (valueLabel != null) 'valueLabel': valueLabel,
          if (minLabel != null) 'minLabel': minLabel,
          if (maxLabel != null) 'maxLabel': maxLabel,
        },
      ),
    );
  }
}
