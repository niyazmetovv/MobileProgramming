import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);
  bool _liked = false;
  SMITrigger? _riveTrigger;

  @override
  void dispose() {
    _lottie.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    if (_liked) {
      _lottie.forward();
    } else {
      _lottie.reverse();
    }
  }

  void _onRiveInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(
      artboard,
      'State Machine 1',
    );
    if (controller != null) {
      artboard.addController(controller);
      _riveTrigger = controller.findInput<bool>('Trigger 1') as SMITrigger?;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie like button (tap to play/reverse)'),
          const SizedBox(height: 8),
          Center(
            child: InkWell(
              onTap: _toggleLike,
              child: Lottie.asset(
                'assets/lottie/heart.json',
                controller: _lottie,
                height: 180,
                onLoaded: (composition) {
                  _lottie.duration = composition.duration;
                },
              ),
            ),
          ),
          Center(
            child: FilledButton(
              onPressed: _toggleLike,
              child: Text(_liked ? 'Liked (tap to unlike)' : 'Like'),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Rive state machine (little_machine.riv)'),
          const SizedBox(height: 8),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/little_machine.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: FilledButton(
              onPressed: () => _riveTrigger?.fire(),
              child: const Text('Trigger state'),
            ),
          ),
        ],
      ),
    );
  }
}
