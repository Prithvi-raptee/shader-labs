import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../bloc/shader_cubit.dart';

class DitheringPainter extends CustomPainter {
  final ui.FragmentProgram program;
  final double time;
  final ShaderState shaderState;

  DitheringPainter({
    required this.program,
    required this.time,
    required this.shaderState,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final shader = program.fragmentShader();

    // Set floats in the exact order they appear in the GLSL file
    shader.setFloat(0, time); // u_time
    shader.setFloat(1, size.width); // u_resolution.x
    shader.setFloat(2, size.height); // u_resolution.y
    shader.setFloat(3, shaderState.pixelRatio); // u_pixelRatio
    shader.setFloat(4, shaderState.canvasSize.width); // u_canvasSize.x
    shader.setFloat(5, shaderState.canvasSize.height); // u_canvasSize.y
    shader.setFloat(6, shaderState.objectSize.width); // u_objectSize.x
    shader.setFloat(7, shaderState.objectSize.height); // u_objectSize.y
    shader.setFloat(8, shaderState.patternSize.width); // u_patternSize.x
    shader.setFloat(9, shaderState.patternSize.height); // u_patternSize.y
    shader.setFloat(10, shaderState.objectOffset.dx); // u_objectOffset.x
    shader.setFloat(11, shaderState.objectOffset.dy); // u_objectOffset.y
    shader.setFloat(12, shaderState.patternOffset.dx); // u_patternOffset.x
    shader.setFloat(13, shaderState.patternOffset.dy); // u_patternOffset.y
    shader.setFloat(14, shaderState.colorBack.red / 255.0); // u_colorBack
    shader.setFloat(15, shaderState.colorBack.green / 255.0);
    shader.setFloat(16, shaderState.colorBack.blue / 255.0);
    shader.setFloat(17, shaderState.colorBack.opacity);
    shader.setFloat(18, shaderState.colorFront.red / 255.0); // u_colorFront
    shader.setFloat(19, shaderState.colorFront.green / 255.0);
    shader.setFloat(20, shaderState.colorFront.blue / 255.0);
    shader.setFloat(21, shaderState.colorFront.opacity);
    shader.setFloat(22, shaderState.shape); // u_shape
    shader.setFloat(23, shaderState.type); // u_type
    shader.setFloat(24, shaderState.pxSize); // u_pxSize

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant DitheringPainter oldDelegate) {
    return oldDelegate.time != time || oldDelegate.shaderState != shaderState;
  }
}