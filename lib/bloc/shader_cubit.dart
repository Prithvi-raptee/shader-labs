import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

class ShaderState extends Equatable {
  // Common uniforms
  final double speed;
  final Color colorBack;
  final Color colorFront;
  final double shape;
  final double type;
  final double pxSize;

  // New Sizing uniforms
  final double pixelRatio;
  final Size canvasSize;
  final Size objectSize;
  final Size patternSize;
  final Offset objectOffset;
  final Offset patternOffset;

  // Dropdown options
  static const Map<String, double> shapeOptions = {
    'Simplex': 1.0,
    'Warp': 2.0,
    'Dots': 3.0,
    'Wave': 4.0,
    'Ripple': 5.0,
    'Swirl': 6.0,
    'Sphere': 7.0
  };
  static const Map<String, double> typeOptions = {
    'Random': 1.0,
    '2x2': 2.0,
    '4x4': 3.0,
    '8x8': 4.0
  };

  const ShaderState({
    required this.speed,
    required this.colorBack,
    required this.colorFront,
    required this.shape,
    required this.type,
    required this.pxSize,
    required this.pixelRatio,
    required this.canvasSize,
    required this.objectSize,
    required this.patternSize,
    required this.objectOffset,
    required this.patternOffset,
  });

  factory ShaderState.initial() {
    const canvas = Size(800, 480);
    // REMOVE 'const' from the line below to fix the error
    return ShaderState(
      speed: 2.0,
      colorBack: Colors.transparent,
      colorFront: const Color(0x660FB700),
      shape: 5.0, // Ripple
      type: 4.0, // 8x8
      pxSize: 3.0,
      pixelRatio: 1.0,
      canvasSize: canvas,
      objectSize: canvas,
      patternSize: Size(canvas.width / 3.09, canvas.height / 3.09),
      objectOffset: Offset.zero,
      patternOffset: Offset.zero,
    );
  }

  @override
  List<Object?> get props => [
        speed,
        colorBack,
        colorFront,
        shape,
        type,
        pxSize,
        pixelRatio,
        canvasSize,
        objectSize,
        patternSize,
        objectOffset,
        patternOffset
      ];

  ShaderState copyWith({
    double? speed,
    Color? colorBack,
    Color? colorFront,
    double? shape,
    double? type,
    double? pxSize,
    double? pixelRatio,
    Size? canvasSize,
    Size? objectSize,
    Size? patternSize,
    Offset? objectOffset,
    Offset? patternOffset,
  }) {
    return ShaderState(
      speed: speed ?? this.speed,
      colorBack: colorBack ?? this.colorBack,
      colorFront: colorFront ?? this.colorFront,
      shape: shape ?? this.shape,
      type: type ?? this.type,
      pxSize: pxSize ?? this.pxSize,
      pixelRatio: pixelRatio ?? this.pixelRatio,
      canvasSize: canvasSize ?? this.canvasSize,
      objectSize: objectSize ?? this.objectSize,
      patternSize: patternSize ?? this.patternSize,
      objectOffset: objectOffset ?? this.objectOffset,
      patternOffset: patternOffset ?? this.patternOffset,
    );
  }
}

class ShaderCubit extends Cubit<ShaderState> {
  ShaderCubit() : super(ShaderState.initial());

  void updateSpeed(double value) => emit(state.copyWith(speed: value));
  void updateColorBack(Color value) => emit(state.copyWith(colorBack: value));
  void updateColorFront(Color value) => emit(state.copyWith(colorFront: value));
  void updateShape(double value) => emit(state.copyWith(shape: value));
  void updateType(double value) => emit(state.copyWith(type: value));
  void updatePxSize(double value) => emit(state.copyWith(pxSize: value));
  void updatePixelRatio(double value) =>
      emit(state.copyWith(pixelRatio: value));

  void updateObjectSize(Size value) => emit(state.copyWith(objectSize: value));
  void updatePatternSize(Size value) =>
      emit(state.copyWith(patternSize: value));
  void updateObjectOffset(Offset value) =>
      emit(state.copyWith(objectOffset: value));
  void updatePatternOffset(Offset value) =>
      emit(state.copyWith(patternOffset: value));
}
