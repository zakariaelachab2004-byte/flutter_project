import 'package:flutter/material.dart';

import '../services/profile_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'add_clothing_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _service = ProfileService();
  final _formKey = GlobalKey<FormState>();

  final _login = TextEditingController();
  final _birthday = TextEditingController();
  final _address = TextEditingController();
  final _postalCode = TextEditingController();
  final _city = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _loadError = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _service.getProfile();

      if (!mounted) return;

      _login.text = profile.login;
      _birthday.text = profile.birthday;
      _address.text = profile.address;
      _postalCode.text = profile.postalCode;
      _city.text = profile.city;

      setState(() {
        _loading = false;
        _loadError = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _loadError = true;
      });

      _message('Impossible de charger le profil.', error: true);
    }
  }

  void _message(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : AppTheme.primary,
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      await _service.updateProfile(
        birthday: _birthday.text.trim(),
        address: _address.text.trim(),
        postalCode: _postalCode.text.trim(),
        city: _city.text.trim(),
      );

      if (!mounted) return;

      _message('Profil modifié avec succès !');
    } catch (e) {
      if (!mounted) return;

      _message('Erreur de modification du profil.', error: true);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _selectBirthday() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (selected != null && mounted) {
      final day = selected.day.toString().padLeft(2, '0');
      final month = selected.month.toString().padLeft(2, '0');

      _birthday.text = '$day/$month/${selected.year}';
    }
  }

  Future<void> _showPasswordDialog() async {
    String currentPassword = '';
    String newPassword = '';

    final passwordForm = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Changer le mot de passe'),
          content: Form(
            key: passwordForm,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Mot de passe actuel',
                  ),
                  onChanged: (value) {
                    currentPassword = value;
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Champ obligatoire';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Nouveau mot de passe',
                  ),
                  onChanged: (value) {
                    newPassword = value;
                  },
                  validator: (value) {
                    if (value == null || value.length < 8) {
                      return 'Au moins 8 caractères';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                if (passwordForm.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Valider'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _saving = true);

    try {
      await _service.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      if (!mounted) return;

      _message('Mot de passe modifié avec succès.');
    } catch (e) {
      if (!mounted) return;

      _message(
        'Mot de passe incorrect ou modification impossible.',
        error: true,
      );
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
    VoidCallback? onTap,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.primary),
          filled: true,
          fillColor: readOnly && onTap == null
              ? Colors.grey.shade200
              : Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Champ obligatoire';
          }
          return null;
        },
      ),
    );
  }

  @override
  void dispose() {
    _login.dispose();
    _birthday.dispose();
    _address.dispose();
    _postalCode.dispose();
    _city.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError) {
      return const Center(child: Text('Impossible de charger le profil'));
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 45,
                  backgroundColor: Color(0xFFE1EFE5),
                  child: Icon(
                    Icons.person_outline,
                    color: AppTheme.primary,
                    size: 50,
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Mon profil',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGreen,
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _saving
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AddClothingScreen(),
                              ),
                            );
                          },
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Ajouter un nouveau vêtement'),
                  ),
                ),

                const SizedBox(height: 30),

                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informations personnelles',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkGreen,
                        ),
                      ),

                      const SizedBox(height: 24),

                      _field(
                        label: 'Login',
                        controller: _login,
                        icon: Icons.person_outline,
                        readOnly: true,
                      ),

                      _field(
                        label: "Date d'anniversaire",
                        controller: _birthday,
                        icon: Icons.calendar_today,
                        readOnly: true,
                        onTap: _selectBirthday,
                      ),

                      _field(
                        label: 'Adresse',
                        controller: _address,
                        icon: Icons.location_on_outlined,
                      ),

                      _field(
                        label: 'Code postal',
                        controller: _postalCode,
                        icon: Icons.local_post_office_outlined,
                        keyboardType: TextInputType.number,
                      ),

                      _field(
                        label: 'Ville',
                        controller: _city,
                        icon: Icons.location_city,
                      ),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _saving ? null : _saveProfile,
                          icon: const Icon(Icons.check),
                          label: Text(
                            _saving
                                ? 'Traitement en cours...'
                                : 'Valider les modifications',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: const Icon(
                      Icons.lock_outline,
                      color: AppTheme.primary,
                    ),
                    title: const Text('Changer le mot de passe'),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: AppTheme.primary,
                    ),
                    onTap: _saving ? null : _showPasswordDialog,
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: _saving
                        ? null
                        : () async {
                            await AuthService().logout();
                          },
                    icon: const Icon(Icons.logout),
                    label: const Text('Se déconnecter'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
