package com.vishal.native_haptics

import android.app.Activity
import android.content.Context
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.view.HapticFeedbackConstants
import android.view.View
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class NativeHapticsPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {

    private lateinit var channel: MethodChannel
    private var context: Context? = null
    private var activity: Activity? = null

    // ── FlutterPlugin ─────────────────────────────────────────────────

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "native_haptics")
        channel.setMethodCallHandler(this)
        context = binding.applicationContext
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        context = null
    }

    // ── ActivityAware ─────────────────────────────────────────────────

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    // ── MethodCallHandler ─────────────────────────────────────────────

    override fun onMethodCall(call: MethodCall, result: Result) {
        try {
            when (call.method) {
                "semantic" -> handleSemantic(call, result)
                "impact" -> handleImpact(call, result)
                "custom" -> handleCustom(call, result)
                "pattern" -> handlePattern(call, result)
                "capabilities" -> handleCapabilities(result)
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            // Never crash — swallow and report.
            result.success(null)
        }
    }

    // ── Semantic ──────────────────────────────────────────────────────

    private fun handleSemantic(call: MethodCall, result: Result) {
        val type = call.argument<String>("type") ?: "success"

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            // API 30+: use View haptic feedback constants
            val view = activity?.window?.decorView
            if (view != null) {
                val constant = when (type) {
                    "success" -> HapticFeedbackConstants.CONFIRM
                    "warning" -> HapticFeedbackConstants.REJECT
                    "error" -> HapticFeedbackConstants.REJECT
                    "selection" -> HapticFeedbackConstants.CLOCK_TICK
                    else -> HapticFeedbackConstants.CONFIRM
                }
                view.performHapticFeedback(constant)
                result.success(null)
                return
            }
        }

        // Fallback: use vibration effects or legacy vibrate
        val durationMs = when (type) {
            "success" -> 50L
            "warning" -> 100L
            "error" -> 150L
            "selection" -> 30L
            else -> 50L
        }
        vibrateOnce(durationMs, 128)
        result.success(null)
    }

    // ── Impact ────────────────────────────────────────────────────────

    private fun handleImpact(call: MethodCall, result: Result) {
        val weight = call.argument<String>("weight") ?: "medium"

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            // API 29+: predefined effects
            val effectId = when (weight) {
                "light" -> VibrationEffect.EFFECT_TICK
                "medium" -> VibrationEffect.EFFECT_CLICK
                "heavy" -> VibrationEffect.EFFECT_HEAVY_CLICK
                "rigid" -> VibrationEffect.EFFECT_HEAVY_CLICK
                "soft" -> VibrationEffect.EFFECT_TICK
                else -> VibrationEffect.EFFECT_CLICK
            }
            val effect = VibrationEffect.createPredefined(effectId)
            getVibrator()?.vibrate(effect)
            result.success(null)
            return
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // API 26–28: one-shot with amplitude
            val (durationMs, amplitude) = when (weight) {
                "light" -> Pair(20L, 60)
                "medium" -> Pair(30L, 128)
                "heavy" -> Pair(50L, 255)
                "rigid" -> Pair(40L, 255)
                "soft" -> Pair(30L, 50)
                else -> Pair(30L, 128)
            }
            val effect = VibrationEffect.createOneShot(durationMs, amplitude)
            getVibrator()?.vibrate(effect)
            result.success(null)
            return
        }

        // API 21–25: legacy
        val durationMs = when (weight) {
            "light" -> 20L
            "medium" -> 30L
            "heavy" -> 50L
            "rigid" -> 40L
            "soft" -> 30L
            else -> 30L
        }
        @Suppress("DEPRECATION")
        getVibrator()?.vibrate(durationMs)
        result.success(null)
    }

    // ── Custom ────────────────────────────────────────────────────────

    private fun handleCustom(call: MethodCall, result: Result) {
        val intensity = (call.argument<Double>("intensity") ?: 1.0).coerceIn(0.0, 1.0)
        val sharpness = (call.argument<Double>("sharpness") ?: 0.5).coerceIn(0.0, 1.0)
        val duration = call.argument<Double>("duration") ?: 0.0
        val isTransient = duration <= 0

        // API 30+: use composition primitives for transient haptics
        if (isTransient && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            if (vibrateWithPrimitive(intensity, sharpness)) {
                result.success(null)
                return
            }
        }

        // API 26+: shaped waveform
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val effect = createShapedEffect(intensity, sharpness, duration)
            getVibrator()?.vibrate(effect)
        } else {
            val durationMs = if (duration > 0) (duration * 1000).toLong() else 30L
            @Suppress("DEPRECATION")
            getVibrator()?.vibrate(durationMs)
        }
        result.success(null)
    }

    // ── Pattern ───────────────────────────────────────────────────────

    private fun handlePattern(call: MethodCall, result: Result) {
        val events = call.argument<List<Map<String, Any>>>("events")
        if (events == null || events.isEmpty()) {
            result.success(null)
            return
        }

        // API 30+: try composition primitives for all-transient patterns
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            if (vibratePatternWithComposition(events)) {
                result.success(null)
                return
            }
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // Build waveform from events with sharpness-aware shaping
            val timings = mutableListOf<Long>()
            val amplitudes = mutableListOf<Int>()
            var currentTimeMs = 0L

            for (event in events) {
                val timeOffsetSec = (event["timeOffset"] as? Double) ?: 0.0
                val intensity = ((event["intensity"] as? Double) ?: 1.0).coerceIn(0.0, 1.0)
                val sharpness = ((event["sharpness"] as? Double) ?: 0.5).coerceIn(0.0, 1.0)
                val durationSec = (event["duration"] as? Double) ?: 0.0
                val type = (event["type"] as? String) ?: "transient"

                val eventStartMs = (timeOffsetSec * 1000).toLong()
                val silenceMs = (eventStartMs - currentTimeMs).coerceAtLeast(0)

                if (silenceMs > 0) {
                    timings.add(silenceMs)
                    amplitudes.add(0) // silence
                }

                val amplitude = (intensity * 255).toInt().coerceIn(1, 255)

                when (type) {
                    "continuous" -> {
                        val totalMs = if (durationSec > 0) (durationSec * 1000).toLong() else 100L
                        // Low sharpness: add ramp up/down envelope
                        if (sharpness < 0.8) {
                            val rampFraction = (1.0 - sharpness) * 0.35
                            val rampMs = (totalMs * rampFraction).toLong().coerceAtLeast(5L)
                            val sustainMs = (totalMs - rampMs * 2).coerceAtLeast(5L)
                            val steps = 3
                            val stepMs = (rampMs / steps).coerceAtLeast(5L)
                            // Ramp up
                            for (i in 1..steps) {
                                timings.add(stepMs)
                                amplitudes.add((amplitude * i / steps).coerceIn(1, 255))
                            }
                            // Sustain
                            timings.add(sustainMs)
                            amplitudes.add(amplitude)
                            // Ramp down
                            for (i in steps downTo 1) {
                                timings.add(stepMs)
                                amplitudes.add((amplitude * i / steps).coerceIn(1, 255))
                            }
                            currentTimeMs = eventStartMs + totalMs
                        } else {
                            timings.add(totalMs)
                            amplitudes.add(amplitude)
                            currentTimeMs = eventStartMs + totalMs
                        }
                    }
                    else -> {
                        // Transient: sharpness affects effective duration
                        // High sharpness = shorter, crisper; low sharpness = longer, softer
                        val eventDurationMs = (30.0 * (0.5 + (1.0 - sharpness))).toLong().coerceIn(10L, 50L)
                        timings.add(eventDurationMs)
                        amplitudes.add(amplitude)
                        currentTimeMs = eventStartMs + eventDurationMs
                    }
                }
            }

            val effect = VibrationEffect.createWaveform(
                timings.toLongArray(),
                amplitudes.toIntArray(),
                -1 // no repeat
            )
            getVibrator()?.vibrate(effect)
        } else {
            // Fallback: single legacy vibrate for the total pattern duration
            val lastEvent = events.maxByOrNull {
                ((it["timeOffset"] as? Double) ?: 0.0) + ((it["duration"] as? Double) ?: 0.0)
            }
            val totalMs = if (lastEvent != null) {
                val t = ((lastEvent["timeOffset"] as? Double) ?: 0.0)
                val d = ((lastEvent["duration"] as? Double) ?: 0.0)
                ((t + d) * 1000).toLong().coerceAtLeast(50L)
            } else {
                100L
            }
            @Suppress("DEPRECATION")
            getVibrator()?.vibrate(totalMs)
        }
        result.success(null)
    }

    // ── Capabilities ──────────────────────────────────────────────────

    private fun handleCapabilities(result: Result) {
        val vibrator = getVibrator()
        val canVibrate = vibrator?.hasVibrator() ?: false
        val hasAmplitudeControl = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator?.hasAmplitudeControl() ?: false
        } else {
            false
        }

        result.success(
            mapOf(
                "canVibrate" to canVibrate,
                "supportsCustomIntensity" to (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && hasAmplitudeControl),
                "supportsSharpness" to (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && hasAmplitudeControl),
                "supportsPatterns" to (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            )
        )
    }

    // ── Helpers ───────────────────────────────────────────────────────

    private fun getVibrator(): Vibrator? {
        val ctx = context ?: return null
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager = ctx.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager
            manager?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            ctx.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
    }

    private fun vibrateOnce(durationMs: Long, amplitude: Int) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val effect = VibrationEffect.createOneShot(durationMs, amplitude.coerceIn(1, 255))
            getVibrator()?.vibrate(effect)
        } else {
            @Suppress("DEPRECATION")
            getVibrator()?.vibrate(durationMs)
        }
    }

    /**
     * API 30+: Play a composition primitive selected by sharpness.
     * Returns true if the device supports the chosen primitive.
     */
    @androidx.annotation.RequiresApi(Build.VERSION_CODES.R)
    private fun vibrateWithPrimitive(intensity: Double, sharpness: Double): Boolean {
        val vibrator = getVibrator() ?: return false

        val primitiveId = when {
            sharpness >= 0.66 -> VibrationEffect.Composition.PRIMITIVE_CLICK
            sharpness >= 0.33 -> VibrationEffect.Composition.PRIMITIVE_TICK
            else -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                VibrationEffect.Composition.PRIMITIVE_LOW_TICK
            } else {
                VibrationEffect.Composition.PRIMITIVE_SLOW_RISE
            }
        }

        if (!vibrator.areAllPrimitivesSupported(primitiveId)) return false

        val composition = VibrationEffect.startComposition()
            .addPrimitive(primitiveId, intensity.toFloat(), 0)
        vibrator.vibrate(composition.compose())
        return true
    }

    /**
     * API 30+: Play an all-transient pattern using composition primitives.
     * Returns false if any event is continuous or primitive is unsupported.
     */
    @androidx.annotation.RequiresApi(Build.VERSION_CODES.R)
    private fun vibratePatternWithComposition(events: List<Map<String, Any>>): Boolean {
        val vibrator = getVibrator() ?: return false

        // Only use composition for all-transient patterns
        if (events.any { ((it["type"] as? String) ?: "transient") != "transient" }) return false

        val composition = VibrationEffect.startComposition()
        var previousStartMs = 0

        for ((index, event) in events.withIndex()) {
            val intensity = ((event["intensity"] as? Double) ?: 1.0).coerceIn(0.0, 1.0)
            val sharpness = ((event["sharpness"] as? Double) ?: 0.5).coerceIn(0.0, 1.0)
            val timeOffsetMs = ((event["timeOffset"] as? Double) ?: 0.0) * 1000

            val primitiveId = when {
                sharpness >= 0.66 -> VibrationEffect.Composition.PRIMITIVE_CLICK
                sharpness >= 0.33 -> VibrationEffect.Composition.PRIMITIVE_TICK
                else -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    VibrationEffect.Composition.PRIMITIVE_LOW_TICK
                } else {
                    VibrationEffect.Composition.PRIMITIVE_SLOW_RISE
                }
            }

            if (!vibrator.areAllPrimitivesSupported(primitiveId)) return false

            val eventStartMs = timeOffsetMs.toInt()
            val delayMs = if (index == 0) eventStartMs else (eventStartMs - previousStartMs).coerceAtLeast(0)
            composition.addPrimitive(primitiveId, intensity.toFloat(), delayMs)
            previousStartMs = eventStartMs
        }

        vibrator.vibrate(composition.compose())
        return true
    }

    /**
     * API 26+: Create a VibrationEffect with waveform envelope shaped by sharpness.
     * High sharpness → short crisp pulse. Low sharpness → longer with ramp up/down.
     */
    @androidx.annotation.RequiresApi(Build.VERSION_CODES.O)
    private fun createShapedEffect(intensity: Double, sharpness: Double, duration: Double): VibrationEffect {
        val amplitude = (intensity * 255).toInt().coerceIn(1, 255)

        // High sharpness: crisp, sharp single pulse
        if (sharpness >= 0.8) {
            val durationMs = if (duration > 0) (duration * 1000).toLong() else 20L
            return VibrationEffect.createOneShot(durationMs, amplitude)
        }

        // Lower sharpness: build a ramped envelope for a softer feel
        val baseDurationMs = if (duration > 0) (duration * 1000).toLong() else 30L
        // Stretch duration for softer haptics: up to 3x at sharpness=0
        val totalMs = (baseDurationMs * (1.0 + (1.0 - sharpness) * 2.0)).toLong()

        val rampFraction = (1.0 - sharpness) * 0.35
        val rampMs = (totalMs * rampFraction).toLong().coerceAtLeast(5L)
        val sustainMs = (totalMs - rampMs * 2).coerceAtLeast(5L)

        val steps = 3
        val stepMs = (rampMs / steps).coerceAtLeast(5L)
        val timings = mutableListOf<Long>()
        val amps = mutableListOf<Int>()

        // Ramp up
        for (i in 1..steps) {
            timings.add(stepMs)
            amps.add((amplitude * i / steps).coerceIn(1, 255))
        }
        // Sustain
        timings.add(sustainMs)
        amps.add(amplitude)
        // Ramp down
        for (i in steps downTo 1) {
            timings.add(stepMs)
            amps.add((amplitude * i / steps).coerceIn(1, 255))
        }

        return VibrationEffect.createWaveform(timings.toLongArray(), amps.toIntArray(), -1)
    }
}
