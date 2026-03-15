/// Defines the weight (style) of an impact haptic.
enum HapticWeight {
  /// A light, subtle impact.
  light,

  /// A medium, standard impact.
  medium,

  /// A heavy, strong impact.
  heavy,

  /// A rigid, sharp impact (iOS 13+, mapped to heavy on Android).
  rigid,

  /// A soft, cushioned impact (iOS 13+, mapped to light on Android).
  soft,
}
