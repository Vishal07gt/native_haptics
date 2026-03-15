part of 'haptic_event.dart';

/// A library of pre-built haptic patterns.
///
/// Each preset is a `List<HapticEvent>` ready to pass to
/// [NativeHaptics.pattern].
class HapticPreset {
  HapticPreset._();

  /// Two quick taps in succession.
  static const List<HapticEvent> doubleTap = [
    HapticEvent._(
      type: 'transient',
      intensity: 0.8,
      sharpness: 0.6,
      timeOffset: 0.0,
      duration: 0.0,
    ),
    HapticEvent._(
      type: 'transient',
      intensity: 0.8,
      sharpness: 0.6,
      timeOffset: 0.12,
      duration: 0.0,
    ),
  ];

  /// A rhythmic heartbeat: two strong beats followed by a pause.
  static const List<HapticEvent> heartbeat = [
    HapticEvent._(
      type: 'transient',
      intensity: 1.0,
      sharpness: 0.4,
      timeOffset: 0.0,
      duration: 0.0,
    ),
    HapticEvent._(
      type: 'transient',
      intensity: 0.6,
      sharpness: 0.2,
      timeOffset: 0.2,
      duration: 0.0,
    ),
    HapticEvent._(
      type: 'transient',
      intensity: 1.0,
      sharpness: 0.4,
      timeOffset: 0.8,
      duration: 0.0,
    ),
    HapticEvent._(
      type: 'transient',
      intensity: 0.6,
      sharpness: 0.2,
      timeOffset: 1.0,
      duration: 0.0,
    ),
  ];

  /// A coin landing and bouncing: decreasing intensity taps.
  static const List<HapticEvent> coinDrop = [
    HapticEvent._(
      type: 'transient',
      intensity: 1.0,
      sharpness: 1.0,
      timeOffset: 0.0,
      duration: 0.0,
    ),
    HapticEvent._(
      type: 'transient',
      intensity: 0.7,
      sharpness: 0.9,
      timeOffset: 0.15,
      duration: 0.0,
    ),
    HapticEvent._(
      type: 'transient',
      intensity: 0.5,
      sharpness: 0.8,
      timeOffset: 0.25,
      duration: 0.0,
    ),
    HapticEvent._(
      type: 'transient',
      intensity: 0.3,
      sharpness: 0.7,
      timeOffset: 0.32,
      duration: 0.0,
    ),
    HapticEvent._(
      type: 'transient',
      intensity: 0.15,
      sharpness: 0.6,
      timeOffset: 0.37,
      duration: 0.0,
    ),
  ];

  /// A 3-2-1 countdown with increasing intensity.
  static const List<HapticEvent> countdown = [
    HapticEvent._(
      type: 'transient',
      intensity: 0.4,
      sharpness: 0.5,
      timeOffset: 0.0,
      duration: 0.0,
    ),
    HapticEvent._(
      type: 'transient',
      intensity: 0.6,
      sharpness: 0.5,
      timeOffset: 0.5,
      duration: 0.0,
    ),
    HapticEvent._(
      type: 'transient',
      intensity: 0.8,
      sharpness: 0.5,
      timeOffset: 1.0,
      duration: 0.0,
    ),
    HapticEvent._(
      type: 'continuous',
      intensity: 1.0,
      sharpness: 0.8,
      timeOffset: 1.5,
      duration: 0.3,
    ),
  ];

  /// A revving engine: continuous vibration rising in intensity.
  static const List<HapticEvent> engineRevv = [
    HapticEvent._(
      type: 'continuous',
      intensity: 0.3,
      sharpness: 0.3,
      timeOffset: 0.0,
      duration: 0.3,
    ),
    HapticEvent._(
      type: 'continuous',
      intensity: 0.5,
      sharpness: 0.4,
      timeOffset: 0.35,
      duration: 0.3,
    ),
    HapticEvent._(
      type: 'continuous',
      intensity: 0.7,
      sharpness: 0.5,
      timeOffset: 0.7,
      duration: 0.3,
    ),
    HapticEvent._(
      type: 'continuous',
      intensity: 1.0,
      sharpness: 0.7,
      timeOffset: 1.05,
      duration: 0.5,
    ),
  ];

  /// All available presets with their names.
  static const Map<String, List<HapticEvent>> all = {
    'Double Tap': doubleTap,
    'Heartbeat': heartbeat,
    'Coin Drop': coinDrop,
    'Countdown': countdown,
    'Engine Revv': engineRevv,
  };
}
