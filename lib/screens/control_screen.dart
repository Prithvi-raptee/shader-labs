import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:ui' as ui;
import '../bloc/shader_cubit.dart';
import '../widgets/shader_painter.dart';
import '../widgets/control_widgets.dart';
import 'fullscreen_screen.dart';

class ControlScreen extends StatefulWidget {
  const ControlScreen({super.key});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  ui.FragmentProgram? _shaderProgram;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();
    _loadShader();
  }

  Future<void> _loadShader() async {
    try {
      final program = await ui.FragmentProgram.fromAsset('assets/shaders/dithering.frag');
      setState(() => _shaderProgram = program);
    } catch (e) {
      debugPrint('Error loading shader: $e');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shader Labs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.fullscreen),
            tooltip: 'Fullscreen Preview',
            onPressed: _shaderProgram == null ? null : () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => FullscreenScreen(shaderProgram: _shaderProgram, animationController: _controller),
            )),
          ),
        ],
      ),
      body: _shaderProgram == null
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : BlocBuilder<ShaderCubit, ShaderState>(
        builder: (context, state) {
          final cubit = context.read<ShaderCubit>();
          return SingleChildScrollView(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 800,
                      height: 480,
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (_, __) => CustomPaint(
                          painter: DitheringPainter(
                            program: _shaderProgram!,
                            time: (_controller.value * 100),
                            shaderState: state,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 12),

                    // Basic Controls
                    ControlRow(
                      label: 'Shape',
                      control: DropdownButton<double>(
                        value: state.shape,
                        items: ShaderState.shapeOptions.entries.map((e) => DropdownMenuItem(value: e.value, child: Text(e.key))).toList(),
                        onChanged: (v) => cubit.updateShape(v!),
                      ),
                    ),
                    ControlRow(
                      label: 'Dithering',
                      control: DropdownButton<double>(
                        value: state.type,
                        items: ShaderState.typeOptions.entries.map((e) => DropdownMenuItem(value: e.value, child: Text(e.key))).toList(),
                        onChanged: (v) => cubit.updateType(v!),
                      ),
                    ),
                    SliderControl(label: 'Speed', value: state.speed, min: 0, max: 10, onChanged: cubit.updateSpeed),
                    SliderControl(label: 'Pixel Size', value: state.pxSize, min: 1, max: 20, onChanged: cubit.updatePxSize),

                    const Divider(height: 30),

                    // Sizing Controls
                    Vec2SliderControl(
                      label: 'Object Size',
                      valueX: state.objectSize.width, valueY: state.objectSize.height,
                      minX: 1, maxX: 1000, minY: 1, maxY: 1000,
                      onChangedX: (v) => cubit.updateObjectSize(Size(v, state.objectSize.height)),
                      onChangedY: (v) => cubit.updateObjectSize(Size(state.objectSize.width, v)),
                    ),
                    Vec2SliderControl(
                      label: 'Pattern Size',
                      valueX: state.patternSize.width, valueY: state.patternSize.height,
                      minX: 1, maxX: 1000, minY: 1, maxY: 1000,
                      onChangedX: (v) => cubit.updatePatternSize(Size(v, state.patternSize.height)),
                      onChangedY: (v) => cubit.updatePatternSize(Size(state.patternSize.width, v)),
                    ),
                    Vec2SliderControl(
                      label: 'Object Offset',
                      valueX: state.objectOffset.dx, valueY: state.objectOffset.dy,
                      minX: -500, maxX: 500, minY: -500, maxY: 500,
                      onChangedX: (v) => cubit.updateObjectOffset(Offset(v, state.objectOffset.dy)),
                      onChangedY: (v) => cubit.updateObjectOffset(Offset(state.objectOffset.dx, v)),
                    ),
                    Vec2SliderControl(
                      label: 'Pattern Offset',
                      valueX: state.patternOffset.dx, valueY: state.patternOffset.dy,
                      minX: -500, maxX: 500, minY: -500, maxY: 500,
                      onChangedX: (v) => cubit.updatePatternOffset(Offset(v, state.patternOffset.dy)),
                      onChangedY: (v) => cubit.updatePatternOffset(Offset(state.patternOffset.dx, v)),
                    ),

                    const Divider(height: 30),

                    // Color Controls
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ColorPickerButton(label: 'Front Color', color: state.colorFront, onColorChanged: cubit.updateColorFront),
                        ColorPickerButton(label: 'Back Color', color: state.colorBack, onColorChanged: cubit.updateColorBack),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}