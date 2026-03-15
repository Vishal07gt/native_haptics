import 'package:flutter/material.dart';
import 'package:native_haptics/native_haptics.dart';

void main() {
  runApp(const HapticsPlayground());
}

class HapticsPlayground extends StatelessWidget {
  const HapticsPlayground({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Native Haptics',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  HapticCapabilities? _capabilities;
  double _customIntensity = 0.8;
  double _customSharpness = 0.5;

  @override
  void initState() {
    super.initState();
    _loadCapabilities();
  }

  Future<void> _loadCapabilities() async {
    final caps = await NativeHaptics.capabilities();
    if (mounted) setState(() => _capabilities = caps);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Native Haptics Playground')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildCapabilitiesCard(),
          const SizedBox(height: 24),
          _buildSection('Semantic', [
            _chipButton('Success', NativeHaptics.success),
            _chipButton('Warning', NativeHaptics.warning),
            _chipButton('Error', NativeHaptics.error),
            _chipButton('Selection', NativeHaptics.selection),
          ]),
          const SizedBox(height: 24),
          _buildSection('Impact', [
            for (final w in HapticWeight.values)
              _chipButton(
                w.name[0].toUpperCase() + w.name.substring(1),
                () => NativeHaptics.impact(w),
              ),
          ]),
          const SizedBox(height: 24),
          _buildCustomSection(),
          const SizedBox(height: 24),
          _buildSection('Presets', [
            for (final entry in HapticPreset.all.entries)
              _chipButton(
                entry.key,
                () => NativeHaptics.pattern(entry.value),
              ),
          ]),
          const SizedBox(height: 24),
          _buildPatternSection(),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  // ── Capabilities card ───────────────────────────────────────────────

  Widget _buildCapabilitiesCard() {
    final caps = _capabilities;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Device Capabilities',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            if (caps == null)
              const Center(child: CircularProgressIndicator())
            else ...[
              _capRow('Can Vibrate', caps.canVibrate),
              _capRow('Custom Intensity', caps.supportsCustomIntensity),
              _capRow('Sharpness', caps.supportsSharpness),
              _capRow('Patterns', caps.supportsPatterns),
            ],
          ],
        ),
      ),
    );
  }

  Widget _capRow(String label, bool value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            value ? Icons.check_circle : Icons.cancel,
            size: 18,
            color: value ? Colors.greenAccent : Colors.redAccent,
          ),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }

  // ── Section builder ─────────────────────────────────────────────────

  Widget _buildSection(String title, List<Widget> chips) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: chips),
      ],
    );
  }

  Widget _chipButton(String label, VoidCallback onTap) {
    return FilledButton.tonal(onPressed: onTap, child: Text(label));
  }

  // ── Custom section ──────────────────────────────────────────────────

  Widget _buildCustomSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Custom', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            const SizedBox(width: 80, child: Text('Intensity')),
            Expanded(
              child: Slider(
                value: _customIntensity,
                onChanged: (v) => setState(() => _customIntensity = v),
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(_customIntensity.toStringAsFixed(2)),
            ),
          ],
        ),
        Row(
          children: [
            const SizedBox(width: 80, child: Text('Sharpness')),
            Expanded(
              child: Slider(
                value: _customSharpness,
                onChanged: (v) => setState(() => _customSharpness = v),
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(_customSharpness.toStringAsFixed(2)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        FilledButton.tonal(
          onPressed: () => NativeHaptics.custom(
            intensity: _customIntensity,
            sharpness: _customSharpness,
          ),
          child: const Text('Fire'),
        ),
      ],
    );
  }

  // ── Pattern demo section ────────────────────────────────────────────

  Widget _buildPatternSection() {
    final demoPattern = [
      HapticEvent.transient(at: 0.0, intensity: 1.0, sharpness: 0.8),
      HapticEvent.transient(at: 0.15, intensity: 0.6, sharpness: 0.4),
      HapticEvent.continuous(
          at: 0.4, duration: 0.3, intensity: 0.8, sharpness: 0.5),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pattern (Custom)', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final e in demoPattern)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      e.toString(),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  onPressed: () => NativeHaptics.pattern(demoPattern),
                  child: const Text('Play Pattern'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
