/// A Flutter plugin providing unified, expressive haptic feedback
/// for iOS and Android.
///
/// Goes beyond Flutter's built-in [HapticFeedback] with semantic types,
/// custom intensity/sharpness, Dart-side pattern sequencing, a preset
/// library, capability detection, and graceful degradation on older devices.
library;

export 'src/haptic_capabilities.dart';
export 'src/haptic_event.dart' show HapticEvent, HapticPreset;
export 'src/haptic_weight.dart';
export 'src/native_haptics_base.dart';
