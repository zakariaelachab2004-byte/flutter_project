import 'dart:typed_data';

import '../models/classification_result.dart';
import 'ai_service_stub.dart'
    if (dart.library.js_interop) 'ai_service_web.dart'
    as implementation;

export '../models/classification_result.dart';

class AIService {
  Future<ClassificationResult> classifyImage(Uint8List imageBytes) {
    return implementation.classifyImage(imageBytes);
  }
}
