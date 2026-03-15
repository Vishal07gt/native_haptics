/// Describes the haptic capabilities of the current device.
class HapticCapabilities {
  /// Whether the device can produce any vibration at all.
  final bool canVibrate;

  /// Whether custom intensity values are supported (Android API 26+, iOS 13+).
  final bool supportsCustomIntensity;

  /// Whether sharpness control is supported (iOS 13+ only; always false on Android).
  final bool supportsSharpness;

  /// Whether multi-event pattern playback is supported (Android API 26+, iOS 13+).
  final bool supportsPatterns;

  const HapticCapabilities({
    required this.canVibrate,
    required this.supportsCustomIntensity,
    required this.supportsSharpness,
    required this.supportsPatterns,
  });

  /// Creates a [HapticCapabilities] from a platform channel map.
  factory HapticCapabilities.fromMap(Map<dynamic, dynamic> map) {
    return HapticCapabilities(
      canVibrate: map['canVibrate'] as bool? ?? false,
      supportsCustomIntensity:
          map['supportsCustomIntensity'] as bool? ?? false,
      supportsSharpness: map['supportsSharpness'] as bool? ?? false,
      supportsPatterns: map['supportsPatterns'] as bool? ?? false,
    );
  }

  @override
  String toString() =>
      'HapticCapabilities(canVibrate: $canVibrate, '
      'customIntensity: $supportsCustomIntensity, '
      'sharpness: $supportsSharpness, '
      'patterns: $supportsPatterns)';
}
