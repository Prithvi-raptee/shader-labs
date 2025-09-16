import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:ui' as ui;
import '../bloc/shader_cubit.dart';
import '../widgets/shader_painter.dart';

class FullscreenScreen extends StatelessWidget {
  final ui.FragmentProgram? shaderProgram;
  final AnimationController animationController;

  const FullscreenScreen({
    super.key,
    required this.shaderProgram,
    required this.animationController,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (shaderProgram != null)
            BlocBuilder<ShaderCubit, ShaderState>(
              builder: (context, state) {
                return AnimatedBuilder(
                  animation: animationController,
                  builder: (_, __) => CustomPaint(
                    size: MediaQuery.of(context).size,
                    painter: DitheringPainter(
                      program: shaderProgram!,
                      time: (animationController.value * 1000),
                      shaderState: state,
                    ),
                  ),
                );
              },
            ),
          Positioned(
            top: 40,
            left: 16,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}