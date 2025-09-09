import 'package:flutter/material.dart';

class AnimatedBlob extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double scale;

  const AnimatedBlob({super.key, required this.child, this.duration = const Duration(seconds: 10), this.scale = 1.2});

  @override
  State<AnimatedBlob> createState() => _AnimatedBlobState();
}

class _AnimatedBlobState extends State<AnimatedBlob> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(duration: widget.duration, vsync: this)..repeat(reverse: true);
  late final Animation<double> _animation = Tween<double>(begin: 1.0, end: widget.scale).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _animation, child: widget.child);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
