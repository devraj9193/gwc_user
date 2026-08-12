import 'package:flutter/material.dart';

class HoverWrapper extends StatefulWidget {
  final Widget Function(bool isHover) builder;
  final VoidCallback? onTap;
  final Duration duration;

  const HoverWrapper({
    Key? key,
    required this.builder,
    this.onTap,
    this.duration = const Duration(milliseconds: 200),
  }) : super(key: key);

  @override
  State<HoverWrapper> createState() => _HoverWrapperState();
}

class _HoverWrapperState extends State<HoverWrapper> {
  bool isHover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHover = true),
      onExit: (_) => setState(() => isHover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: widget.duration,
          curve: Curves.easeInOut,
          transform: Matrix4.identity()
            ..translate(0.0, isHover ? -6.0 : 0.0)
            ..scale(isHover ? 1.03 : 1.0),
          child: widget.builder(isHover),
        ),
      ),
    );
  }
}