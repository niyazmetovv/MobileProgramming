import 'package:flutter/material.dart';
import '../widgets/dots_painter.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  double _targetSweep = 0.75;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom animation')),
      body: Column(
        children: [
          const SizedBox(height: 24),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _targetSweep),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, sweep, _) => SizedBox(
              width: 140,
              height: 140,
              child: CustomPaint(
                painter: RingPainter(sweep),
                child: Center(
                  child: Text(
                    '${(sweep * 100).round()} %',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              setState(() => _targetSweep = _targetSweep == 0.75 ? 0.35 : 0.75);
            },
            child: const Text('Toggle ring'),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 160,
            height: 48,
            child: CustomPaint(
              painter: DotsPainter(_controller, Colors.teal),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: CustomPaint(
              painter: WavePainter(_controller, Colors.teal),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}
