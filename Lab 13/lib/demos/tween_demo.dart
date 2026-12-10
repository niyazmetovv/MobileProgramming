import 'dart:math' as math;
import 'package:flutter/material.dart';

class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  double _target = 0;
  Curve _curve = Curves.linear;

  static const _curveOptions = <String, Curve>{
    'linear': Curves.linear,
    'easeIn': Curves.easeIn,
    'easeOutCubic': Curves.easeOutCubic,
    'elasticOut': Curves.elasticOut,
    'bounceOut': Curves.bounceOut,
  };

  void _run(Curve curve) {
    setState(() {
      _curve = curve;
      _target = _target == 0 ? 1 : 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tween animation')),
      body: Center(
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(
            begin: Colors.grey.shade300,
            end: _target == 1 ? Colors.teal : Colors.grey.shade300,
          ),
          duration: const Duration(seconds: 1),
          curve: _curve,
          builder: (context, bgColor, child) => Container(
            width: 300,
            height: 180,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(child: child),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _target),
            duration: const Duration(seconds: 1),
            curve: _curve,
            builder: (context, value, child) => Transform.translate(
              offset: Offset(value * 160 - 80, 0),
              child: Transform.rotate(angle: value * 2 * math.pi, child: child),
            ),
            child: const FlutterLogo(size: 80),
          ),
        ),
      ),
      floatingActionButton: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: DropdownButton<Curve>(
              value: _curve,
              underline: const SizedBox.shrink(),
              items: [
                for (final entry in _curveOptions.entries)
                  DropdownMenuItem(
                    value: entry.value,
                    child: Text(entry.key),
                  ),
              ],
              onChanged: (selected) {
                if (selected != null) {
                  _run(selected);
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => _run(_curve),
            child: const Text('Animate'),
          ),
        ],
      ),
    );
  }
}
