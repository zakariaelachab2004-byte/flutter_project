import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;

import '../services/ai_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';

class AddClothingScreen extends StatefulWidget {
  const AddClothingScreen({super.key});

  @override
  State<AddClothingScreen> createState() => _AddClothingScreenState();
}

class _AddClothingScreenState extends State<AddClothingScreen> {
  final _formKey = GlobalKey<FormState>();

  final _title = TextEditingController();
  final _category = TextEditingController();
  final _size = TextEditingController();
  final _brand = TextEditingController();
  final _price = TextEditingController();

  final _aiService = AIService();
  final _firestoreService = FirestoreService();

  Uint8List? _imageBytes;

  ClassificationResult? _prediction;

  bool _classifying = false;
  bool _saving = false;

  void _message(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : AppTheme.primary,
      ),
    );
  }

  // Sélectionner et classifier une image
  Future<void> _pickImage() async {
    if (_classifying || _saving) return;

    setState(() => _classifying = true);

    try {
      final selected = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );

      if (selected == null || !mounted) return;

      final bytes = await selected.readAsBytes();

      final decoded = img.decodeImage(bytes);

      if (decoded == null) {
        throw Exception('Image invalide');
      }

      // Redimensionnement et compression
      final resized = img.copyResize(
        decoded,
        width: decoded.width > 600 ? 600 : decoded.width,
      );

      final compressed = Uint8List.fromList(
        img.encodeJpg(resized, quality: 75),
      );

      if (compressed.length > 500000) {
        throw Exception('Image trop volumineuse');
      }

      if (!mounted) return;

      setState(() {
        _imageBytes = compressed;
        _prediction = null;
        _category.clear();
      });

      // Appel du véritable modèle CLIP
      final result = await _aiService.classifyImage(compressed);

      if (!mounted) return;

      setState(() {
        _prediction = result;
        _category.text = result.category;
      });

      _message('Classification terminée !');
    } catch (e) {
      debugPrint('Erreur image ou IA : $e');

      if (!mounted) return;

      _message('Impossible de traiter cette image.', error: true);
    } finally {
      if (mounted) {
        setState(() => _classifying = false);
      }
    }
  }

  // Enregistrer le nouveau vêtement
  Future<void> _saveClothing() async {
    if (!_formKey.currentState!.validate()) return;

    if (_imageBytes == null || _prediction == null) {
      _message('Veuillez importer et classifier une image.', error: true);
      return;
    }

    setState(() => _saving = true);

    try {
      final encodedImage = base64Encode(_imageBytes!);

      final imageUrl = 'data:image/jpeg;base64,$encodedImage';

      await _firestoreService.addClothing(
        title: _title.text.trim(),
        category: _prediction!.category,
        size: _size.text.trim(),
        brand: _brand.text.trim(),
        price: int.parse(_price.text),
        imageUrl: imageUrl,
      );

      if (!mounted) return;

      _message('Vêtement ajouté avec succès !');

      Navigator.pop(context);
    } catch (e) {
      debugPrint('Erreur enregistrement : $e');

      if (!mounted) return;

      _message('Impossible d’enregistrer le vêtement.', error: true);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool readOnly = false,
    bool numeric = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        enabled: !_saving,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        inputFormatters: numeric
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.primary),
          suffixIcon: readOnly ? const Icon(Icons.lock_outline) : null,
          filled: true,
          fillColor: readOnly ? Colors.grey.shade200 : Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Champ obligatoire';
          }

          if (numeric) {
            final price = int.tryParse(value);

            if (price == null || price <= 0 || price > 1000000) {
              return 'Prix invalide';
            }
          } else if (value.trim().length > 120) {
            return 'Valeur trop longue';
          }

          return null;
        },
      ),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _category.dispose();
    _size.dispose();
    _brand.dispose();
    _price.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('RAJA STORE')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nouveau vêtement',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkGreen,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text('Enrichissez la collection RAJA STORE'),

                  const SizedBox(height: 24),

                  // Zone de sélection de l'image
                  InkWell(
                    onTap: _classifying || _saving ? null : _pickImage,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: double.infinity,
                      height: 260,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.primary),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: _imageBytes == null
                                ? const Icon(
                                    Icons.add_photo_alternate,
                                    size: 80,
                                    color: AppTheme.primary,
                                  )
                                : Image.memory(
                                    _imageBytes!,
                                    fit: BoxFit.contain,
                                  ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            _imageBytes == null
                                ? 'Importer une image'
                                : 'Changer l’image',
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Zone de classification IA
                  if (_classifying)
                    const Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 12),
                          Text('Analyse de l’image par CLIP...'),
                        ],
                      ),
                    ),

                  if (_prediction != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5F3E9),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.auto_awesome, color: AppTheme.primary),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Classification intelligente',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          Text(
                            _prediction!.category,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primary,
                            ),
                          ),

                          Text(
                            'Score IA : '
                            '${(_prediction!.score * 100).toStringAsFixed(2)} %',
                          ),

                          const SizedBox(height: 10),

                          LinearProgressIndicator(
                            value: _prediction!.score,
                            color: AppTheme.primary,
                          ),

                          if (_prediction!.score < 0.5)
                            const Padding(
                              padding: EdgeInsets.only(top: 10),
                              child: Text(
                                'Prédiction incertaine. '
                                'Essayez une image plus claire.',
                                style: TextStyle(color: Colors.deepOrange),
                              ),
                            ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 24),

                  _field(label: 'Titre', controller: _title, icon: Icons.title),

                  _field(
                    label: 'Catégorie automatique',
                    controller: _category,
                    icon: Icons.auto_awesome,
                    readOnly: true,
                  ),

                  _field(
                    label: 'Taille',
                    controller: _size,
                    icon: Icons.straighten,
                  ),

                  _field(
                    label: 'Marque',
                    controller: _brand,
                    icon: Icons.sell_outlined,
                  ),

                  _field(
                    label: 'Prix (DH)',
                    controller: _price,
                    icon: Icons.payments_outlined,
                    numeric: true,
                  ),

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: _saving || _classifying || _prediction == null
                          ? null
                          : _saveClothing,
                      icon: const Icon(Icons.check),
                      label: Text(_saving ? 'Enregistrement...' : 'Valider'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
