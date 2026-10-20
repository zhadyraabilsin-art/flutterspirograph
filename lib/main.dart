import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const SpirographApp());
}

class SpirographApp extends StatelessWidget {
  const SpirographApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Spirograph Curve Studio',
      theme: ThemeData.dark(useMaterial3: true),
      home: const SpirographScreen(),
    );
  }
}

class SpirographScreen extends StatefulWidget {
  const SpirographScreen({super.key});

  @override
  State<SpirographScreen> createState() => _SpirographScreenState();
}

class _SpirographScreenState extends State<SpirographScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _progress = 1.0;

  double _outerR = 110;
  double _innerR = 42;
  double _penOffset = 68;
  int _colorIndex = 0;

  final List<(String, Color, Color)> _themes = const [
    ('Cyber Cyan', Colors.cyanAccent, Colors.purpleAccent),
    ('Solar Flare', Colors.amberAccent, Colors.pinkAccent),
    ('Emerald Matrix', Colors.greenAccent, Colors.tealAccent),
    ('Royal Neon', Colors.indigoAccent, Colors.lightBlueAccent),
  ];

  void _applyPreset(String name) {
    setState(() {
      if (name == 'Cyber Lotus') {
        _outerR = 120;
        _innerR = 45;
        _penOffset = 75;
      } else if (name == 'Starburst') {
        _outerR = 115;
        _innerR = 23;
        _penOffset = 64;
      } else if (name == 'Cosmic Atom') {
        _outerR = 108;
        _innerR = 72;
        _penOffset = 82;
      }
      _replayAnimation();
    });
  }

  void _replayAnimation() {
    _controller.reset();
    _controller.forward();
  }

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..addListener(() {
            setState(() {
              _progress = _controller.value;
            });
          });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = _themes[_colorIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF060911),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'Spirograph Curve Studio',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _replayAnimation,
            icon: const Icon(Icons.replay),
            tooltip: 'Replay Curve Drawing',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 6,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF0B101C),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: theme.$2.withValues(alpha: 0.3)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: CustomPaint(
                  painter: _SpirographPainter(
                    outerR: _outerR,
                    innerR: _innerR,
                    penOffset: _penOffset,
                    progress: _progress,
                    startColor: theme.$2,
                    endColor: theme.$3,
                  ),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: ['Cyber Lotus', 'Starburst', 'Cosmic Atom'].map((
                      p,
                    ) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ActionChip(
                          label: Text(p, style: const TextStyle(fontSize: 12)),
                          onPressed: () => _applyPreset(p),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_themes.length, (i) {
                      final t = _themes[i];
                      final selected = _colorIndex == i;
                      return GestureDetector(
                        onTap: () => setState(() => _colorIndex = i),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [t.$2, t.$3]),
                            shape: BoxShape.circle,
                            border: selected
                                ? Border.all(color: Colors.white, width: 2.5)
                                : null,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 6),
                  _sliderRow(
                    'Fixed Radius (R)',
                    _outerR.round().toString(),
                    _outerR,
                    60,
                    140,
                    (v) => setState(() {
                      _outerR = v;
                      _progress = 1.0;
                    }),
                    theme.$2,
                  ),
                  _sliderRow(
                    'Gear Radius (r)',
                    _innerR.round().toString(),
                    _innerR,
                    12,
                    95,
                    (v) => setState(() {
                      _innerR = v;
                      _progress = 1.0;
                    }),
                    theme.$2,
                  ),
                  _sliderRow(
                    'Pen Distance (d)',
                    _penOffset.round().toString(),
                    _penOffset,
                    15,
                    110,
                    (v) => setState(() {
                      _penOffset = v;
                      _progress = 1.0;
                    }),
                    theme.$2,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sliderRow(
    String label,
    String valText,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
    Color accent,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 118,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            activeColor: accent,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 36,
          child: Text(
            valText,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _SpirographPainter extends CustomPainter {
  final double outerR;
  final double innerR;
  final double penOffset;
  final double progress;
  final Color startColor;
  final Color endColor;

  _SpirographPainter({
    required this.outerR,
    required this.innerR,
    required this.penOffset,
    required this.progress,
    required this.startColor,
    required this.endColor,
  });

  int _gcd(int a, int b) {
    while (b != 0) {
      final t = b;
      b = a % b;
      a = t;
    }
    return max(1, a);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxExtent = (outerR - innerR).abs() + penOffset;
    final availableRadius = min(size.width, size.height) * 0.44;
    final scale = maxExtent > 0 ? availableRadius / maxExtent : 1.0;

    final intR = outerR.round();
    final intr = innerR.round();
    final revolutions = (intr / _gcd(intR, intr)).clamp(1, 36);
    final maxTheta = 2 * pi * revolutions * progress;

    final path = Path();
    const double step = 0.03;
    bool first = true;

    for (double theta = 0; theta <= maxTheta; theta += step) {
      final diff = outerR - innerR;
      final ratio = diff / innerR;
      final x = (diff * cos(theta) + penOffset * cos(ratio * theta)) * scale;
      final y = (diff * sin(theta) - penOffset * sin(ratio * theta)) * scale;
      final pt = Offset(center.dx + x, center.dy + y);

      if (first) {
        path.moveTo(pt.dx, pt.dy);
        first = false;
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }

    final rect = Rect.fromCircle(center: center, radius: availableRadius);
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [startColor, endColor],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SpirographPainter oldDelegate) => true;
}
