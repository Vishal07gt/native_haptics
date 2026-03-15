## 0.1.0

* Initial release
* Semantic haptic feedback: success, warning, error, selection
* Impact feedback with 5 weights: light, medium, heavy, rigid, soft
* Custom parametric feedback with intensity, sharpness, and duration
* Pattern sequencing from Dart-side `List<HapticEvent>`
* Preset library: doubleTap, heartbeat, coinDrop, countdown, engineRevv
* Runtime capability detection via `capabilities()`
* Graceful degradation on older iOS and Android versions
