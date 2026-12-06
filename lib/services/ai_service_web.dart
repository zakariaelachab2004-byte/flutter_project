import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import '../models/classification_result.dart';

@JS('classifyClothing')
external JSPromise<JSString> classifyClothing(JSString imageData);

Future<ClassificationResult> classifyImage(Uint8List imageBytes) async {
  final base64Image = base64Encode(imageBytes);
  final imageData = 'data:image/jpeg;base64,$base64Image';
  final response = await classifyClothing(imageData.toJS).toDart;
  final data = jsonDecode(response.toDart) as Map<String, dynamic>;

  return ClassificationResult(
    category: data['category'] as String,
    label: data['label'] as String,
    score: (data['score'] as num).toDouble(),
  );
}
