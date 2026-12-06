import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;

import '../services/ai_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/eagle_background.dart';
import '../widgets/raja_verde_logo.dart';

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
          fillColor: readOnly ? AppTheme.surfaceSecondary : AppTheme.surface,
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
      appBar: AppBar(title: const RajaVerdeLogo(fontSize: 18, compact: true)),
      body: EagleBackground(
        compact: true,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isDesktop = constraints.maxWidth >= 760;
                    final imageCard = InkWell(
                      onTap: _classifying || _saving ? null : _pickImage,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: double.infinity,
                        height: isDesktop ? 420 : 300,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _classifying
                                ? AppTheme.luminousGreen
                                : AppTheme.border,
                            width: _classifying ? 2 : 1,
                          ),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _imageBytes == null
                                ? const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.add_photo_alternate_outlined,
                                        size: 86,
                                        color: AppTheme.luminousGreen,
                                      ),
                                      SizedBox(height: 14),
                                      Text(
                                        'Importer une image',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  )
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.memory(
                                      _imageBytes!,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                            if (_classifying)
                              const Align(
                                alignment: Alignment.bottomCenter,
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: 8),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Color(0xCC03150E),
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(10),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppTheme.luminousGreen,
                                            ),
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            'Analyse intelligente en cours',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            Positioned(
                              right: 8,
                              top: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.background,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppTheme.border),
                                ),
                                child: Text(
                                  _imageBytes == null
                                      ? 'CLIP'
                                      : 'Changer l’image',
                                  style: const TextStyle(
                                    color: AppTheme.luminousGreen,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                    final resultCard = _prediction == null
                        ? const SizedBox()
                        : Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppTheme.surfaceSecondary,
                                  AppTheme.surface,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.auto_awesome,
                                      color: AppTheme.luminousGreen,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'AI POWERED • Powered by CLIP',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  _prediction!.category,
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.luminousGreen,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Score IA : ${(_prediction!.score * 100).toStringAsFixed(2)} %',
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                LinearProgressIndicator(
                                  value: _prediction!.score.clamp(0, 1),
                                  minHeight: 7,
                                  backgroundColor: AppTheme.background,
                                  color: AppTheme.emerald,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                if (_prediction!.score < 0.5)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 10),
                                    child: Text(
                                      'Prédiction incertaine. Essayez une image plus claire.',
                                      style: TextStyle(
                                        color: Color(0xFFFFB74D),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                    final formFields = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Nouveau vêtement',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Enrichissez la collection RAJAVERDE',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 20),
                        _field(
                          label: 'Titre',
                          controller: _title,
                          icon: Icons.title,
                        ),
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
                          child: ElevatedButton.icon(
                            onPressed:
                                _saving || _classifying || _prediction == null
                                ? null
                                : _saveClothing,
                            icon: const Icon(Icons.check),
                            label: Text(
                              _saving ? 'Enregistrement...' : 'Valider',
                            ),
                          ),
                        ),
                      ],
                    );

                    if (isDesktop) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: Column(
                              children: [
                                imageCard,
                                if (_prediction != null) ...[
                                  const SizedBox(height: 16),
                                  resultCard,
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(flex: 5, child: formFields),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        formFields,
                        const SizedBox(height: 20),
                        imageCard,
                        if (_prediction != null) ...[
                          const SizedBox(height: 16),
                          resultCard,
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
