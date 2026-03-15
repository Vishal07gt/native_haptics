part 'haptic_preset.dart';

/// Represents a single haptic event within a pattern.
///
/// Events can be either [transient] (a brief tap) or [continuous]
/// (a sustained vibration over a [duration]).
class HapticEvent {
  /// The type of event: `'transient'` or `'continuous'`.
  final String type;

  /// Intensity of the haptic, clamped to 0.0–1.0.
  final double intensity;

  /// Sharpness of the haptic, clamped to 0.0–1.0.
  ///
  /// On iOS, maps directly to `CHHapticEventParameter.hapticSharpness`.
  /// On Android (API 26+), approximated via waveform envelope shaping;
  /// on API 30+, uses composition primitives (CLICK/TICK/LOW_TICK).
  final double sharpness;

  /// When this event starts, in seconds from the beginning of the pattern.
  final double timeOffset;

  /// Duration in seconds (only used for continuous events).
  final double duration;

  const HapticEvent._({
    required this.type,
    required this.intensity,
    required this.sharpness,
    required this.timeOffset,
    required this.duration,
  });

  /// Creates a brief, tap-like haptic event.
  ///
  /// [at] is the time offset in seconds from the start of the pattern.
  /// [intensity] and [sharpness] are clamped to 0.0–1.0.
  factory HapticEvent.transient({
    double at = 0.0,
    double intensity = 1.0,
    double sharpness = 0.5,
  }) {
    return HapticEvent._(
      type: 'transient',
      intensity: intensity.clamp(0.0, 1.0),
      sharpness: sharpness.clamp(0.0, 1.0),
      timeOffset: at,
      duration: 0.0,
    );
  }

  /// Creates a sustained haptic event.
  ///
  /// [at] is the time offset in seconds from the start of the pattern.
  /// [duration] is how long the vibration lasts, in seconds.
  /// [intensity] and [sharpness] are clamped to 0.0–1.0.
  factory HapticEvent.continuous({
    double at = 0.0,
    required double duration,
    double intensity = 1.0,
    double sharpness = 0.5,
  }) {
    return HapticEvent._(
      type: 'continuous',
      intensity: intensity.clamp(0.0, 1.0),
      sharpness: sharpness.clamp(0.0, 1.0),
      timeOffset: at,
      duration: duration,
    );
  }

  /// Serializes this event to a map for the platform channel.
  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'intensity': intensity,
      'sharpness': sharpness,
      'timeOffset': timeOffset,
      'duration': duration,
    };
  }

  @override
  String toString() =>
      'HapticEvent($type, at: ${timeOffset}s, intensity: $intensity, '
      'sharpness: $sharpness, duration: ${duration}s)';
}
