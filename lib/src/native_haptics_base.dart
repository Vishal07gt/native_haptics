import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'haptic_capabilities.dart';
import 'haptic_event.dart';
import 'haptic_weight.dart';

/// Provides unified haptic feedback across iOS and Android.
///
/// All methods are static and fail silently so haptic calls never crash
/// your app. In debug mode, errors are printed to the console.
class NativeHaptics {
  NativeHaptics._();

  static const MethodChannel _channel = MethodChannel('native_haptics');

  // ── Semantic layer ──────────────────────────────────────────────────

  /// Plays a success haptic (e.g. task completed).
  static Future<void> success() => _invoke('semantic', {'type': 'success'});

  /// Plays a warning haptic (e.g. destructive action ahead).
  static Future<void> warning() => _invoke('semantic', {'type': 'warning'});

  /// Plays an error haptic (e.g. action failed).
  static Future<void> error() => _invoke('semantic', {'type': 'error'});

  /// Plays a selection-change haptic (e.g. picker scroll tick).
  static Future<void> selection() =>
      _invoke('semantic', {'type': 'selection'});

  // ── Impact layer ────────────────────────────────────────────────────

  /// Plays an impact haptic with the given [weight].
  static Future<void> impact(HapticWeight weight) =>
      _invoke('impact', {'weight': weight.name});

  // ── Parametric layer ────────────────────────────────────────────────

  /// Plays a single custom haptic event.
  ///
  /// [intensity] and [sharpness] are clamped to 0.0–1.0.
  /// [duration] is in seconds (only meaningful for continuous events on
  /// devices that support it).
  static Future<void> custom({
    double intensity = 1.0,
    double sharpness = 0.5,
    double duration = 0.0,
  }) =>
      _invoke('custom', {
        'intensity': intensity.clamp(0.0, 1.0),
        'sharpness': sharpness.clamp(0.0, 1.0),
        'duration': duration,
      });

  // ── Pattern layer ───────────────────────────────────────────────────

  /// Plays a sequence of [HapticEvent]s as a pattern.
  static Future<void> pattern(List<HapticEvent> events) =>
      _invoke('pattern', {
        'events': events.map((e) => e.toMap()).toList(),
      });

  // ── Capability detection ────────────────────────────────────────────

  /// Returns the haptic capabilities of the current device.
  static Future<HapticCapabilities> capabilities() async {
    try {
      final result = await _channel.invokeMethod<Map>('capabilities');
      if (result != null) {
        return HapticCapabilities.fromMap(result);
      }
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print('NativeHaptics: capabilities query failed: $e');
      }
    }
    return const HapticCapabilities(
      canVibrate: false,
      supportsCustomIntensity: false,
      supportsSharpness: false,
      supportsPatterns: false,
    );
  }

  // ── Internal ────────────────────────────────────────────────────────

  static Future<void> _invoke(
    String method,
    Map<String, dynamic> arguments,
  ) async {
    try {
      await _channel.invokeMethod<void>(method, arguments);
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print('NativeHaptics: $method failed: $e');
      }
    } on MissingPluginException {
      // Plugin not available on this platform — ignore.
    }
  }
}
