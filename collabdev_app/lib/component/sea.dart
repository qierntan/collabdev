import 'dart:math';
import 'package:flutter/material.dart';

class Sea extends StatefulWidget {
  final String seaName;
  final VoidCallback onTap;

  const Sea({super.key, required this.seaName, required this.onTap});

  @override
  State<Sea> createState() => _SeaState();
}

class _SeaState extends State<Sea> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        double floatY = sin(_controller.value * pi * 2) * 10;
        return Column(
          children: [
            Transform.translate(
              offset: Offset(0, floatY),
              child: GestureDetector(
                onTap: widget.onTap,
                child: Image.asset(
                  'assets/images/sea.png',
                  width: 150,
                  height: 150,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Transform.translate(
              offset: Offset(0, floatY / 2), // Apply floating effect to text
              child: Text(
                widget.seaName,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      blurRadius: 10,
                      color: Colors.black,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
