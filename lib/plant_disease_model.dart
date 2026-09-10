import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class Prediction {
  final String disease;
  final double confidence;

  Prediction({required this.disease, required this.confidence});
}

class PlantDiseaseModel {
  late Interpreter interpreter;
  late List<String> labels;

  Future<void> loadModel() async {
    interpreter = await Interpreter.fromAsset(
      'assets/model/plant_disease_mobilenetv2.tflite',
    );

    final labelData = await rootBundle.loadString('assets/model/labels.txt');

    labels = labelData
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    print('==============================');
    print('MODEL LOADED SUCCESSFULLY');
    print('Input shape: ${interpreter.getInputTensor(0).shape}');
    print('Input type: ${interpreter.getInputTensor(0).type}');
    print('Output shape: ${interpreter.getOutputTensor(0).shape}');
    print('Output type: ${interpreter.getOutputTensor(0).type}');
    print('Number of labels: ${labels.length}');
    print('==============================');
  }

  Future<Prediction> predict(File imageFile) async {
    // Read image
    final imageBytes = await imageFile.readAsBytes();
    final image = img.decodeImage(imageBytes);

    if (image == null) {
      throw Exception('Could not read image');
    }

    // Resize image to MobileNetV2 input size
    final resizedImage = img.copyResize(image, width: 224, height: 224);

    // Create input: [1, 224, 224, 3]
    final input = List.generate(
      1,
      (_) => List.generate(
        224,
        (y) => List.generate(224, (x) {
          final pixel = resizedImage.getPixel(x, y);

          final r = (pixel.r.toDouble() / 127.5) - 1.0;
          final g = (pixel.g.toDouble() / 127.5) - 1.0;
          final b = (pixel.b.toDouble() / 127.5) - 1.0;

          return [r, g, b];
        }),
      ),
    );

    // Output: [1, 39]
    final output = List.generate(1, (_) => List.filled(39, 0.0));

    // Run model
    interpreter.run(input, output);

    // Find highest prediction
    final predictions = output[0];

    int bestIndex = 0;

    for (int i = 1; i < predictions.length; i++) {
      if (predictions[i] > predictions[bestIndex]) {
        bestIndex = i;
      }
    }

    final disease = labels[bestIndex];

    // Convert logits to probabilities using softmax.
    final maxValue = predictions.reduce(max);

    final expValues = predictions
        .map((value) => exp(value - maxValue))
        .toList();

    final sumExp = expValues.reduce((a, b) => a + b);

    final confidence = expValues[bestIndex] / sumExp;

    print('Disease: $disease');
    print('Confidence: ${(confidence * 100).toStringAsFixed(2)}%');

    return Prediction(disease: disease, confidence: confidence);
  }

  void close() {
    interpreter.close();
  }
}
