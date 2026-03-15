import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_haptics/native_haptics.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> log;

  setUp(() {
    log = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('native_haptics'),
      (MethodCall call) async {
        log.add(call);
        if (call.method == 'capabilities') {
          return {
            'canVibrate': true,
            'supportsCustomIntensity': true,
            'supportsSharpness': false,
            'supportsPatterns': true,
          };
        }
        return null;
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('native_haptics'),
      null,
    );
  });

  // ── Semantic layer ──────────────────────────────────────────────────

  group('Semantic', () {
    test('success invokes semantic with type success', () async {
      await NativeHaptics.success();
      expect(log, hasLength(1));
      expect(log.first.method, 'semantic');
      expect(log.first.arguments, {'type': 'success'});
    });

    test('warning invokes semantic with type warning', () async {
      await NativeHaptics.warning();
      expect(log.first.method, 'semantic');
      expect(log.first.arguments, {'type': 'warning'});
    });

    test('error invokes semantic with type error', () async {
      await NativeHaptics.error();
      expect(log.first.method, 'semantic');
      expect(log.first.arguments, {'type': 'error'});
    });

    test('selection invokes semantic with type selection', () async {
      await NativeHaptics.selection();
      expect(log.first.method, 'semantic');
      expect(log.first.arguments, {'type': 'selection'});
    });
  });

  // ── Impact layer ────────────────────────────────────────────────────

  group('Impact', () {
    test('maps each HapticWeight correctly', () async {
      for (final weight in HapticWeight.values) {
        log.clear();
        await NativeHaptics.impact(weight);
        expect(log, hasLength(1));
        expect(log.first.method, 'impact');
        expect(log.first.arguments, {'weight': weight.name});
      }
    });
  });

  // ── Custom layer ────────────────────────────────────────────────────

  group('Custom', () {
    test('sends clamped intensity and sharpness', () async {
      await NativeHaptics.custom(intensity: 1.5, sharpness: -0.2);
      expect(log.first.method, 'custom');
      final args = log.first.arguments as Map;
      expect(args['intensity'], 1.0); // clamped
      expect(args['sharpness'], 0.0); // clamped
    });

    test('sends default values', () async {
      await NativeHaptics.custom();
      final args = log.first.arguments as Map;
      expect(args['intensity'], 1.0);
      expect(args['sharpness'], 0.5);
      expect(args['duration'], 0.0);
    });

    test('sends custom duration', () async {
      await NativeHaptics.custom(duration: 0.5);
      final args = log.first.arguments as Map;
      expect(args['duration'], 0.5);
    });
  });

  // ── Pattern layer ───────────────────────────────────────────────────

  group('Pattern', () {
    test('serializes events correctly', () async {
      final events = [
        HapticEvent.transient(at: 0.0, intensity: 1.0, sharpness: 0.8),
        HapticEvent.continuous(
            at: 0.2, duration: 0.5, intensity: 0.6, sharpness: 0.3),
      ];

      await NativeHaptics.pattern(events);
      expect(log.first.method, 'pattern');

      final args = log.first.arguments as Map;
      final eventList = args['events'] as List;
      expect(eventList, hasLength(2));

      final first = eventList[0] as Map;
      expect(first['type'], 'transient');
      expect(first['intensity'], 1.0);
      expect(first['sharpness'], 0.8);
      expect(first['timeOffset'], 0.0);
      expect(first['duration'], 0.0);

      final second = eventList[1] as Map;
      expect(second['type'], 'continuous');
      expect(second['intensity'], 0.6);
      expect(second['sharpness'], 0.3);
      expect(second['timeOffset'], 0.2);
      expect(second['duration'], 0.5);
    });

    test('clamps event values', () async {
      final events = [
        HapticEvent.transient(intensity: 2.0, sharpness: -1.0),
      ];

      await NativeHaptics.pattern(events);
      final eventList =
          (log.first.arguments as Map)['events'] as List;
      final first = eventList[0] as Map;
      expect(first['intensity'], 1.0);
      expect(first['sharpness'], 0.0);
    });
  });

  // ── Capabilities ────────────────────────────────────────────────────

  group('Capabilities', () {
    test('returns correct HapticCapabilities object', () async {
      final caps = await NativeHaptics.capabilities();
      expect(caps.canVibrate, true);
      expect(caps.supportsCustomIntensity, true);
      expect(caps.supportsSharpness, false);
      expect(caps.supportsPatterns, true);
    });
  });

  // ── HapticEvent ─────────────────────────────────────────────────────

  group('HapticEvent', () {
    test('transient factory defaults', () {
      final e = HapticEvent.transient();
      expect(e.type, 'transient');
      expect(e.intensity, 1.0);
      expect(e.sharpness, 0.5);
      expect(e.timeOffset, 0.0);
      expect(e.duration, 0.0);
    });

    test('continuous factory', () {
      final e = HapticEvent.continuous(at: 1.0, duration: 0.5);
      expect(e.type, 'continuous');
      expect(e.timeOffset, 1.0);
      expect(e.duration, 0.5);
    });

    test('toMap round-trip', () {
      final e = HapticEvent.transient(
          at: 0.3, intensity: 0.7, sharpness: 0.9);
      final m = e.toMap();
      expect(m['type'], 'transient');
      expect(m['intensity'], 0.7);
      expect(m['sharpness'], 0.9);
      expect(m['timeOffset'], 0.3);
    });
  });

  // ── HapticPreset ────────────────────────────────────────────────────

  group('HapticPreset', () {
    test('all presets are non-empty', () {
      for (final entry in HapticPreset.all.entries) {
        expect(entry.value, isNotEmpty,
            reason: '${entry.key} should not be empty');
      }
    });

    test('all map contains 5 presets', () {
      expect(HapticPreset.all.length, 5);
    });
  });

  // ── Error handling ──────────────────────────────────────────────────

  group('Error handling', () {
    test('swallows PlatformException silently', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('native_haptics'),
        (MethodCall call) async {
          throw PlatformException(code: 'ERROR', message: 'test');
        },
      );

      // Should not throw.
      await NativeHaptics.success();
      await NativeHaptics.impact(HapticWeight.medium);
      await NativeHaptics.custom();
    });

    test('capabilities returns fallback on error', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('native_haptics'),
        (MethodCall call) async {
          throw PlatformException(code: 'ERROR', message: 'test');
        },
      );

      final caps = await NativeHaptics.capabilities();
      expect(caps.canVibrate, false);
      expect(caps.supportsCustomIntensity, false);
    });
  });
}
