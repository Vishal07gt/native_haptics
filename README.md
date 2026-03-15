# native_haptics

[![pub package](https://img.shields.io/pub/v/native_haptics.svg)](https://pub.dev/packages/native_haptics)
[![license](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)

Unified, expressive haptic feedback for iOS and Android. Goes beyond Flutter's
built-in `HapticFeedback` with semantic types, custom intensity/sharpness,
Dart-side pattern sequencing, a preset library, capability detection, and
graceful degradation on older devices.

## Features

- **Semantic layer** — `success()`, `warning()`, `error()`, `selection()` with
  platform-native implementations
- **Impact layer** — five weights: `light`, `medium`, `heavy`, `rigid`, `soft`
- **Parametric layer** — arbitrary `intensity` and `sharpness` (0–1), with
  optional duration for continuous events
- **Pattern sequencing** — compose `List<HapticEvent>` in Dart, no `.ahap` files
  needed
- **Preset library** — ready-made patterns: double tap, heartbeat, coin drop,
  countdown, engine revv
- **Capability detection** — query what the device supports at runtime
- **Graceful degradation** — never crashes; falls back on older APIs silently

## Platform Support

| Feature | iOS | Android |
|---|---|---|
| Semantic feedback | UINotificationFeedbackGenerator (iOS 10+) | HapticFeedbackConstants (API 30+), VibrationEffect (26+), legacy vibrate (21+) |
| Impact feedback | UIImpactFeedbackGenerator (iOS 10+, rigid/soft iOS 13+) | VibrationEffect.createPredefined (API 29+), createOneShot (26+), legacy (21+) |
| Custom intensity | Core Haptics CHHapticEngine (iOS 13+) | VibrationEffect.createOneShot amplitude (API 26+) |
| Custom sharpness | Core Haptics (iOS 13+) | Not supported |
| Pattern playback | CHHapticPattern + advancedPlayer (iOS 13+) | VibrationEffect.createWaveform (API 26+) |
| Capability query | CHHapticEngine.capabilitiesForHardware() | Vibrator.hasVibrator() + hasAmplitudeControl() |

## Installation

```yaml
dependencies:
  native_haptics: ^0.1.0
```

```bash
flutter pub get
```

No additional setup required. The `VIBRATE` permission is already declared in
the plugin's Android manifest.

## Usage

```dart
import 'package:native_haptics/native_haptics.dart';
```

### Semantic Feedback

```dart
await NativeHaptics.success();   // Task completed
await NativeHaptics.warning();   // Destructive action ahead
await NativeHaptics.error();     // Action failed
await NativeHaptics.selection(); // Picker scroll tick
```

### Impact Feedback

```dart
await NativeHaptics.impact(HapticWeight.light);
await NativeHaptics.impact(HapticWeight.medium);
await NativeHaptics.impact(HapticWeight.heavy);
await NativeHaptics.impact(HapticWeight.rigid);  // iOS 13+, heavy on Android
await NativeHaptics.impact(HapticWeight.soft);   // iOS 13+, light on Android
```

### Custom (Parametric)

```dart
// Transient tap with specific intensity and sharpness
await NativeHaptics.custom(intensity: 0.8, sharpness: 0.3);

// Continuous vibration for 0.5 seconds
await NativeHaptics.custom(intensity: 0.6, sharpness: 0.5, duration: 0.5);
```

### Pattern Sequencing

```dart
final pattern = [
  HapticEvent.transient(at: 0.0, intensity: 1.0, sharpness: 0.8),
  HapticEvent.transient(at: 0.15, intensity: 0.6, sharpness: 0.4),
  HapticEvent.continuous(at: 0.4, duration: 0.3, intensity: 0.8, sharpness: 0.5),
];

await NativeHaptics.pattern(pattern);
```

### Presets

```dart
await NativeHaptics.pattern(HapticPreset.doubleTap);
await NativeHaptics.pattern(HapticPreset.heartbeat);
await NativeHaptics.pattern(HapticPreset.coinDrop);
await NativeHaptics.pattern(HapticPreset.countdown);
await NativeHaptics.pattern(HapticPreset.engineRevv);

// List all presets
for (final entry in HapticPreset.all.entries) {
  print('${entry.key}: ${entry.value.length} events');
}
```

### Capability Detection

```dart
final caps = await NativeHaptics.capabilities();

if (caps.canVibrate) {
  print('Device can vibrate');
}
if (caps.supportsCustomIntensity) {
  print('Custom intensity supported');
}
if (caps.supportsSharpness) {
  print('Sharpness control available (iOS only)');
}
if (caps.supportsPatterns) {
  print('Pattern playback supported');
}
```

## Platform Behavior

| Method | iOS | Android |
|---|---|---|
| `success()` | `UINotificationFeedbackGenerator(.success)` | `CONFIRM` (API 30+) or vibrate 50ms |
| `warning()` | `UINotificationFeedbackGenerator(.warning)` | `REJECT` (API 30+) or vibrate 100ms |
| `error()` | `UINotificationFeedbackGenerator(.error)` | `REJECT` (API 30+) or vibrate 150ms |
| `selection()` | `UISelectionFeedbackGenerator` | `CLOCK_TICK` (API 30+) or vibrate 30ms |
| `impact(weight)` | `UIImpactFeedbackGenerator(style:)` | Predefined (29+), oneShot (26+), legacy |
| `custom(...)` | `CHHapticEvent` with intensity + sharpness | `createOneShot(ms, amplitude)` — sharpness ignored |
| `pattern(...)` | `CHHapticPattern` via `makeAdvancedPlayer` | `createWaveform(timings, amplitudes)` |

## Example App

The `example/` directory contains a full playground app with sections for every
layer, sliders for the custom parametric API, and buttons for all presets.

```bash
cd example
flutter run
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/my-feature`)
3. Make your changes and add tests
4. Run `flutter test` to verify
5. Submit a pull request

## License

MIT — see [LICENSE](LICENSE) for details.
