import Flutter
import UIKit
import CoreHaptics

// MARK: - Comparable clamped helper

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        return min(max(self, range.lowerBound), range.upperBound)
    }
}

// MARK: - Plugin

public class NativeHapticsPlugin: NSObject, FlutterPlugin {

    private var engine: CHHapticEngine?
    private var supportsHaptics = false

    // MARK: Registration

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "native_haptics",
            binaryMessenger: registrar.messenger()
        )
        let instance = NativeHapticsPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    // MARK: Init

    override init() {
        super.init()
        setupEngine()
    }

    private func setupEngine() {
        if #available(iOS 13.0, *) {
            supportsHaptics = CHHapticEngine.capabilitiesForHardware().supportsHaptics
            guard supportsHaptics else { return }

            do {
                engine = try CHHapticEngine()

                engine?.resetHandler = { [weak self] in
                    do {
                        try self?.engine?.start()
                    } catch {
                        self?.engine = nil
                    }
                }

                engine?.stoppedHandler = { [weak self] reason in
                    // Attempt restart on next use.
                    self?.engine = nil
                }

                try engine?.start()
            } catch {
                engine = nil
            }
        }
    }

    /// Ensures the engine is running. Call before each play.
    @available(iOS 13.0, *)
    private func ensureEngine() -> CHHapticEngine? {
        if engine == nil {
            setupEngine()
        }
        return engine
    }

    // MARK: Method dispatch

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "semantic":
            handleSemantic(call, result: result)
        case "impact":
            handleImpact(call, result: result)
        case "custom":
            handleCustom(call, result: result)
        case "pattern":
            handlePattern(call, result: result)
        case "capabilities":
            handleCapabilities(result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - Semantic

    private func handleSemantic(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let type = args["type"] as? String else {
            result(nil)
            return
        }

        switch type {
        case "success":
            let gen = UINotificationFeedbackGenerator()
            gen.prepare()
            gen.notificationOccurred(.success)
        case "warning":
            let gen = UINotificationFeedbackGenerator()
            gen.prepare()
            gen.notificationOccurred(.warning)
        case "error":
            let gen = UINotificationFeedbackGenerator()
            gen.prepare()
            gen.notificationOccurred(.error)
        case "selection":
            let gen = UISelectionFeedbackGenerator()
            gen.prepare()
            gen.selectionChanged()
        default:
            break
        }

        result(nil)
    }

    // MARK: - Impact

    private func handleImpact(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let weight = args["weight"] as? String else {
            result(nil)
            return
        }

        let style: UIImpactFeedbackGenerator.FeedbackStyle

        switch weight {
        case "light":
            style = .light
        case "medium":
            style = .medium
        case "heavy":
            style = .heavy
        case "rigid":
            if #available(iOS 13.0, *) {
                style = .rigid
            } else {
                style = .heavy
            }
        case "soft":
            if #available(iOS 13.0, *) {
                style = .soft
            } else {
                style = .light
            }
        default:
            style = .medium
        }

        let gen = UIImpactFeedbackGenerator(style: style)
        gen.prepare()
        gen.impactOccurred()
        result(nil)
    }

    // MARK: - Custom

    private func handleCustom(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any] else {
            result(nil)
            return
        }

        let intensity = (args["intensity"] as? Double ?? 1.0).clamped(to: 0.0...1.0)
        let sharpness = (args["sharpness"] as? Double ?? 0.5).clamped(to: 0.0...1.0)
        let duration = args["duration"] as? Double ?? 0.0

        if #available(iOS 13.0, *), let eng = ensureEngine() {
            do {
                let hapticIntensity = CHHapticEventParameter(
                    parameterID: .hapticIntensity,
                    value: Float(intensity)
                )
                let hapticSharpness = CHHapticEventParameter(
                    parameterID: .hapticSharpness,
                    value: Float(sharpness)
                )

                let eventType: CHHapticEvent.EventType = duration > 0
                    ? .hapticContinuous
                    : .hapticTransient
                let eventDuration: TimeInterval = duration > 0 ? duration : 0.1

                let event = CHHapticEvent(
                    eventType: eventType,
                    parameters: [hapticIntensity, hapticSharpness],
                    relativeTime: 0,
                    duration: eventDuration
                )

                let pattern = try CHHapticPattern(events: [event], parameters: [])
                let player = try eng.makePlayer(with: pattern)
                try player.start(atTime: CHHapticTimeImmediate)
            } catch {
                // Fallback to impact generator.
                let gen = UIImpactFeedbackGenerator(style: .medium)
                gen.prepare()
                gen.impactOccurred()
            }
        } else {
            // Pre-iOS 13 fallback.
            let gen = UIImpactFeedbackGenerator(style: .medium)
            gen.prepare()
            gen.impactOccurred()
        }

        result(nil)
    }

    // MARK: - Pattern

    private func handlePattern(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let eventMaps = args["events"] as? [[String: Any]] else {
            result(nil)
            return
        }

        if #available(iOS 13.0, *), let eng = ensureEngine() {
            do {
                var hapticEvents: [CHHapticEvent] = []

                for map in eventMaps {
                    let type = map["type"] as? String ?? "transient"
                    let intensity = (map["intensity"] as? Double ?? 1.0).clamped(to: 0.0...1.0)
                    let sharpness = (map["sharpness"] as? Double ?? 0.5).clamped(to: 0.0...1.0)
                    let timeOffset = map["timeOffset"] as? Double ?? 0.0
                    let duration = map["duration"] as? Double ?? 0.0

                    let eventType: CHHapticEvent.EventType = type == "continuous"
                        ? .hapticContinuous
                        : .hapticTransient
                    let eventDuration: TimeInterval = type == "continuous" && duration > 0
                        ? duration
                        : 0.1

                    let params = [
                        CHHapticEventParameter(
                            parameterID: .hapticIntensity,
                            value: Float(intensity)
                        ),
                        CHHapticEventParameter(
                            parameterID: .hapticSharpness,
                            value: Float(sharpness)
                        ),
                    ]

                    let event = CHHapticEvent(
                        eventType: eventType,
                        parameters: params,
                        relativeTime: timeOffset,
                        duration: eventDuration
                    )
                    hapticEvents.append(event)
                }

                let pattern = try CHHapticPattern(events: hapticEvents, parameters: [])
                let player = try eng.makeAdvancedPlayer(with: pattern)
                try player.start(atTime: CHHapticTimeImmediate)
            } catch {
                // Fallback: fire impact generator for each event.
                fallbackPatternPlay(eventMaps)
            }
        } else {
            fallbackPatternPlay(eventMaps)
        }

        result(nil)
    }

    /// Pre-iOS 13 fallback: loops through events with delays.
    private func fallbackPatternPlay(_ events: [[String: Any]]) {
        let gen = UIImpactFeedbackGenerator(style: .medium)
        gen.prepare()

        for map in events {
            let timeOffset = map["timeOffset"] as? Double ?? 0.0
            let delayMs = Int(timeOffset * 1000)

            if delayMs > 0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(delayMs)) {
                    gen.impactOccurred()
                }
            } else {
                gen.impactOccurred()
            }
        }
    }

    // MARK: - Capabilities

    private func handleCapabilities(result: @escaping FlutterResult) {
        var canVibrate = true // All iPhones can vibrate
        var supportsCustom = false
        var supportsSharpnessVal = false
        var supportsPatterns = false

        if #available(iOS 13.0, *) {
            let caps = CHHapticEngine.capabilitiesForHardware()
            canVibrate = true
            supportsCustom = caps.supportsHaptics
            supportsSharpnessVal = caps.supportsHaptics
            supportsPatterns = caps.supportsHaptics
        }

        result([
            "canVibrate": canVibrate,
            "supportsCustomIntensity": supportsCustom,
            "supportsSharpness": supportsSharpnessVal,
            "supportsPatterns": supportsPatterns,
        ] as [String: Any])
    }
}
