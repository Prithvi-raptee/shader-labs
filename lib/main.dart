// import 'dart:ui' as ui;
// import 'package:flutter/material.dart';
// import 'dart:math' as math;
// import 'package:flutter_colorpicker/flutter_colorpicker.dart';
//
// void main() {
//   runApp(const ShaderApp());
// }
//
// class ShaderApp extends StatelessWidget {
//   const ShaderApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData.dark().copyWith(
//         sliderTheme: const SliderThemeData(
//           overlayColor: Colors.transparent,
//         ),
//       ),
//       home: const ShaderScreen(),
//     );
//   }
// }
//
// class ShaderScreen extends StatefulWidget {
//   const ShaderScreen({super.key});
//
//   @override
//   State<ShaderScreen> createState() => _ShaderScreenState();
// }
//
// class _ShaderScreenState extends State<ShaderScreen> with SingleTickerProviderStateMixin {
//   late final AnimationController _animationController;
//   ui.FragmentProgram? _shaderProgram;
//
//   // == STATE VARIABLES FOR ALL SHADER CONTROLS ==
//   // These variables will be controlled by the UI
//   double _speed = 2.0;
//   Color _colorBack = Colors.transparent; // #00000000
//   Color _colorFront = const Color(0x660FB700); // #0FB70066
//   double _shape = 5.0; // Default to Ripple
//   double _type = 4.0; // Default to 8x8
//   double _pxSize = 3.0;
//   double _scale = 3.09;
//
//   // Maps for readable dropdowns
//   final Map<String, double> shapeOptions = const {
//     'Simplex': 1.0, 'Warp': 2.0, 'Dots': 3.0,
//     'Wave': 4.0, 'Ripple': 5.0, 'Swirl': 6.0, 'Sphere': 7.0,
//   };
//   final Map<String, double> typeOptions = const {
//     'Random': 1.0, '2x2': 2.0, '4x4': 3.0, '8x8': 4.0,
//   };
//
//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();
//     _loadShader();
//   }
//
//   Future<void> _loadShader() async {
//     try {
//       final program = await ui.FragmentProgram.fromAsset('assets/shaders/dithering.frag');
//       setState(() => _shaderProgram = program);
//     } catch (e) {
//       debugPrint('Error loading shader: $e');
//     }
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Shader Controls'),
//       ),
//       body: SingleChildScrollView(
//         child: Center(
//           child: Padding(
//             padding: const EdgeInsets.all(20.0),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 // Shader Display
//                 SizedBox(
//                   width: 800,
//                   height: 480,
//                   child: Transform.rotate(
//                     angle: math.pi,
//                     child: _shaderProgram == null
//                         ? const Center(child: CircularProgressIndicator())
//                         : AnimatedBuilder(
//                       animation: _animationController,
//                       builder: (context, child) {
//                         return CustomPaint(
//                           painter: DitheringPainter(
//                             program: _shaderProgram!,
//                             time: (_animationController.value * 1000) * _speed,
//                             colorBack: _colorBack,
//                             colorFront: _colorFront,
//                             shape: _shape,
//                             type: _type,
//                             pxSize: _pxSize,
//                             scale: _scale,
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 const Divider(),
//                 const SizedBox(height: 12),
//
//                 // --- UI CONTROLS ---
//                 ControlRow(
//                   label: 'Shape',
//                   control: DropdownButton<double>(
//                     value: _shape,
//                     items: shapeOptions.entries.map((e) => DropdownMenuItem(value: e.value, child: Text(e.key))).toList(),
//                     onChanged: (v) => setState(() => _shape = v!),
//                   ),
//                 ),
//                 ControlRow(
//                   label: 'Dithering',
//                   control: DropdownButton<double>(
//                     value: _type,
//                     items: typeOptions.entries.map((e) => DropdownMenuItem(value: e.value, child: Text(e.key))).toList(),
//                     onChanged: (v) => setState(() => _type = v!),
//                   ),
//                 ),
//                 SliderControl(label: 'Speed', value: _speed, min: 0, max: 10, onChanged: (v) => setState(() => _speed = v)),
//                 SliderControl(label: 'Scale', value: _scale, min: 0.1, max: 10, onChanged: (v) => setState(() => _scale = v)),
//                 SliderControl(label: 'Pixel Size', value: _pxSize, min: 1, max: 20, onChanged: (v) => setState(() => _pxSize = v)),
//
//                 const SizedBox(height: 20),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     ColorPickerButton(label: 'Front Color', color: _colorFront, onColorChanged: (c) => setState(() => _colorFront = c)),
//                     ColorPickerButton(label: 'Back Color', color: _colorBack, onColorChanged: (c) => setState(() => _colorBack = c)),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// // --- NEW PAINTER THAT ACCEPTS ALL PARAMETERS ---
// class DitheringPainter extends CustomPainter {
//   final ui.FragmentProgram program;
//   final double time;
//   final Color colorBack;
//   final Color colorFront;
//   final double shape;
//   final double type;
//   final double pxSize;
//   final double scale;
//
//   DitheringPainter({
//     required this.program,
//     required this.time,
//     required this.colorBack,
//     required this.colorFront,
//     required this.shape,
//     required this.type,
//     required this.pxSize,
//     required this.scale,
//   });
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final shader = program.fragmentShader();
//
//     shader.setFloat(0, time);
//     shader.setFloat(1, size.width);
//     shader.setFloat(2, size.height);
//     shader.setFloat(3, colorBack.red / 255.0);
//     shader.setFloat(4, colorBack.green / 255.0);
//     shader.setFloat(5, colorBack.blue / 255.0);
//     shader.setFloat(6, colorBack.opacity);
//     shader.setFloat(7, colorFront.red / 255.0);
//     shader.setFloat(8, colorFront.green / 255.0);
//     shader.setFloat(9, colorFront.blue / 255.0);
//     shader.setFloat(10, colorFront.opacity);
//     shader.setFloat(11, shape);
//     shader.setFloat(12, type);
//     shader.setFloat(13, pxSize);
//     shader.setFloat(14, scale);
//
//     canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..shader = shader);
//   }
//
//   @override
//   bool shouldRepaint(covariant DitheringPainter oldDelegate) {
//     // Repaint if any of the parameters change
//     return oldDelegate.time != time ||
//         oldDelegate.colorBack != colorBack ||
//         oldDelegate.colorFront != colorFront ||
//         oldDelegate.shape != shape ||
//         oldDelegate.type != type ||
//         oldDelegate.pxSize != pxSize ||
//         oldDelegate.scale != scale;
//   }
// }
//
// // --- HELPER WIDGETS FOR A CLEANER UI ---
// class ControlRow extends StatelessWidget {
//   final String label;
//   final Widget control;
//   const ControlRow({super.key, required this.label, required this.control});
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(label, style: const TextStyle(fontSize: 16)),
//         control,
//       ],
//     );
//   }
// }
//
// class SliderControl extends StatelessWidget {
//   final String label;
//   final double value;
//   final double min;
//   final double max;
//   final ValueChanged<double> onChanged;
//
//   const SliderControl({super.key, required this.label, required this.value, required this.min, required this.max, required this.onChanged});
//
//   @override
//   Widget build(BuildContext context) {
//     return ControlRow(
//       label: '$label: ${value.toStringAsFixed(2)}',
//       control: SizedBox(
//         width: 250,
//         child: Slider(value: value, min: min, max: max, onChanged: onChanged),
//       ),
//     );
//   }
// }
//
// class ColorPickerButton extends StatelessWidget {
//   final String label;
//   final Color color;
//   final ValueChanged<Color> onColorChanged;
//   const ColorPickerButton({super.key, required this.label, required this.color, required this.onColorChanged});
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Text(label),
//         const SizedBox(height: 8),
//         GestureDetector(
//           onTap: () {
//             showDialog(
//               context: context,
//               builder: (context) => AlertDialog(
//                 title: Text('Pick a color for $label'),
//                 content: SingleChildScrollView(
//                   child: ColorPicker(
//                     pickerColor: color,
//                     onColorChanged: onColorChanged,
//                     enableAlpha: true,
//                   ),
//                 ),
//                 actions: <Widget>[
//                   ElevatedButton(
//                     child: const Text('Done'),
//                     onPressed: () => Navigator.of(context).pop(),
//                   ),
//                 ],
//               ),
//             );
//           },
//           child: Container(
//             width: 100,
//             height: 50,
//             decoration: BoxDecoration(
//               color: color,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: Colors.white54),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app_theme.dart';
import 'bloc/shader_cubit.dart';
import 'screens/control_screen.dart';

void main() {
  runApp(const ShaderLabsApp());
}

class ShaderLabsApp extends StatelessWidget {
  const ShaderLabsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ShaderCubit(),
      child: MaterialApp(
        title: 'Shader Labs',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const ControlScreen(),
      ),
    );
  }
}