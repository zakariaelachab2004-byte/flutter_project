
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('classifyClothing')
external JSPromise<JSString> classifyClothing(
  JSString imageData,
);

class ClassificationResult {
  final String category;
  final String label;
  final double score;

  const ClassificationResult({
    required this.category,
    required this.label,
    required this.score,
  });
}

class AIService {
  Future<ClassificationResult> classifyImage(
    Uint8List imageBytes,
  ) async {
    final base64Image = base64Encode(imageBytes);

    final imageData =
        'data:image/jpeg;base64,$base64Image';

    final response = await classifyClothing(
      imageData.toJS,
    ).toDart;

    final data = jsonDecode(
      response.toDart,
    ) as Map<String, dynamic>;

    return ClassificationResult(
      category: data['category'] as String,
      label: data['label'] as String,
      score: (data['score'] as num).toDouble(),
    );
  }
}
