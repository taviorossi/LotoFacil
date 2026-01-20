import 'package:flutter/material.dart';
import 'dart:math' as math;

class ConfettiWidget extends StatefulWidget {
  final Widget child;
  final bool show;

  const ConfettiWidget({
    super.key,
    required this.child,
    this.show = false,
  });

  @override
  State<ConfettiWidget> createState() => _ConfettiWidgetState();
}

class _ConfettiWidgetState extends State<ConfettiWidget>
    with TickerProviderStateMixin {
  List<AnimationController> _controllers = [];
  List<Animation<double>> _animations = [];
  List<ConfettiParticle> _particles = [];

  @override
  void initState() {
    super.initState();
    _createParticles();
  }

  void _createParticles() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    
    _particles = [];
    for (int i = 0; i < 50; i++) {
      _particles.add(ConfettiParticle(
        color: _getRandomColor(),
        startX: math.Random().nextDouble(),
        startY: -0.1,
        angle: math.Random().nextDouble() * 2 * math.pi,
        speed: 0.5 + math.Random().nextDouble() * 0.5,
      ));
    }

    _controllers = List.generate(
      _particles.length,
      (index) => AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 2000 + math.Random().nextInt(1000)),
      ),
    );

    _animations = _controllers.map((controller) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeOut),
      );
    }).toList();
  }

  Color _getRandomColor() {
    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.orange,
      Colors.purple,
      Colors.pink,
    ];
    return colors[math.Random().nextInt(colors.length)];
  }

  @override
  void didUpdateWidget(ConfettiWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.show && !oldWidget.show) {
      for (var controller in _controllers) {
        controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.show)
          ...List.generate(_particles.length, (index) {
            return AnimatedBuilder(
              animation: _animations[index],
              builder: (context, child) {
                final particle = _particles[index];
                final progress = _animations[index].value;
                final x = particle.startX +
                    math.cos(particle.angle) * progress * particle.speed;
                final y = particle.startY + progress * 1.2;

                return Positioned(
                  left: x * MediaQuery.of(context).size.width,
                  top: y * MediaQuery.of(context).size.height,
                  child: Transform.rotate(
                    angle: progress * 4 * math.pi,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: particle.color,
                        shape: BoxShape.rectangle,
                      ),
                    ),
                  ),
                );
              },
            );
          }),
      ],
    );
  }
}

class ConfettiParticle {
  final Color color;
  final double startX;
  final double startY;
  final double angle;
  final double speed;

  ConfettiParticle({
    required this.color,
    required this.startX,
    required this.startY,
    required this.angle,
    required this.speed,
  });
}
