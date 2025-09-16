import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';


class Vec2SliderControl extends StatelessWidget {
  final String label;
  final double valueX, valueY;
  final double minX, maxX, minY, maxY;
  final ValueChanged<double> onChangedX;
  final ValueChanged<double> onChangedY;

  const Vec2SliderControl({
    super.key, required this.label, required this.valueX, required this.valueY,
    required this.minX, required this.maxX, required this.minY, required this.maxY,
    required this.onChangedX, required this.onChangedY,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8.0, left: 4),
          child: Text('$label (${valueX.toStringAsFixed(1)}, ${valueY.toStringAsFixed(1)})', style: const TextStyle(fontSize: 16)),
        ),
        Row(
          children: [
            Text('X:', style: TextStyle(color: Colors.grey[400])),
            Expanded(child: Slider(value: valueX, min: minX, max: maxX, onChanged: onChangedX)),
          ],
        ),
        Row(
          children: [
            Text('Y:', style: TextStyle(color: Colors.grey[400])),
            Expanded(child: Slider(value: valueY, min: minY, max: maxY, onChanged: onChangedY)),
          ],
        ),
      ],
    );
  }
}

class ControlRow extends StatelessWidget {
  final String label;
  final Widget control;
  const ControlRow({super.key, required this.label, required this.control});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        control,
      ],
    );
  }
}

class SliderControl extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const SliderControl({super.key, required this.label, required this.value, required this.min, required this.max, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ControlRow(
      label: '$label: ${value.toStringAsFixed(2)}',
      control: SizedBox(
        width: 250,
        child: Slider(value: value, min: min, max: max, onChanged: onChanged),
      ),
    );
  }
}

class ColorPickerButton extends StatelessWidget {
  final String label;
  final Color color;
  final ValueChanged<Color> onColorChanged;
  const ColorPickerButton({super.key, required this.label, required this.color, required this.onColorChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            Color pickerColor = color;
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('Pick a color for $label'),
                content: SingleChildScrollView(
                  child: ColorPicker(
                    pickerColor: pickerColor,
                    onColorChanged: (c) => pickerColor = c,
                    enableAlpha: true,
                  ),
                ),
                actions: <Widget>[
                  ElevatedButton(
                    child: const Text('Done'),
                    onPressed: () {
                      onColorChanged(pickerColor);
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            );
          },
          child: Container(
            width: 100,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white54),
            ),
          ),
        ),
      ],
    );
  }
}