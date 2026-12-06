import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/profile_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'add_clothing_screen.dart';
import '../widgets/eagle_background.dart';
import '../widgets/raja_verde_logo.dart';

String? validatePostalCode(String? value) {
  final postalCode = value?.trim() ?? '';
  if (postalCode.isEmpty) return 'Champ obligatoire';
  if (!RegExp(r'^\d+$').hasMatch(postalCode)) {
    return 'Code postal invalide';
  }
  return null;
}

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

  Widget _profileAction({
    required IconData icon,
    required String title,
    required VoidCallback? onTap,
    bool danger = false,
  }) {
    final color = danger ? const Color(0xFFFF8A80) : Colors.white;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: danger ? const Color(0x66FF8A80) : AppTheme.border,
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          title,
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
        trailing: Icon(Icons.chevron_right, color: color),
        onTap: onTap,
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool readOnly = false,
    VoidCallback? onTap,
    TextInputType? keyboardType,
    List<TextInputFormatter>? formatters,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: keyboardType,
        inputFormatters: formatters,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.primary),
          filled: true,
          fillColor: readOnly && onTap == null
              ? AppTheme.surfaceSecondary
              : AppTheme.surface,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator:
            validator ??
            (value) {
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
    return EagleBackground(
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
                  final header = Container(
                    height: 210,
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.darkGreen,
                          AppTheme.emerald,
                          AppTheme.surface,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppTheme.gold.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: Colors.white.withValues(alpha: 0.14),
                          child: const Icon(
                            Icons.person,
                            size: 52,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _login.text,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'GREEN NATION',
                                style: TextStyle(
                                  color: AppTheme.gold,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Espace supporter',
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const RajaVerdeLogo(fontSize: 20, compact: true),
                      ],
                    ),
                  );
                  final aiCard = InkWell(
                    onTap: _saving
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddClothingScreen(),
                            ),
                          ),
                    child: Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.darkGreen, AppTheme.emerald],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppTheme.luminousGreen.withValues(alpha: 0.65),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 34,
                            color: Colors.white,
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ajouter un nouveau vêtement',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 17,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'AI POWERED',
                                  style: TextStyle(
                                    color: AppTheme.luminousGreen,
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.arrow_forward),
                        ],
                      ),
                    ),
                  );
                  final personal = Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informations personnelles',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _field(
                          label: 'Login',
                          controller: _login,
                          icon: Icons.person_outline,
                          readOnly: true,
                        ),
                        TextFormField(
                          initialValue: 'password',
                          obscureText: true,
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: 'Mot de passe',
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              color: AppTheme.primary,
                            ),
                            filled: true,
                            fillColor: AppTheme.surfaceSecondary,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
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
                          formatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: validatePostalCode,
                        ),
                        _field(
                          label: 'Ville',
                          controller: _city,
                          icon: Icons.location_city,
                        ),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _saving ? null : _saveProfile,
                            icon: const Icon(Icons.check),
                            label: Text(
                              _saving ? 'Traitement en cours...' : 'Valider',
                            ),
                          ),
                        ),
                      ],
                    ),
                  );

                  return Column(
                    children: [
                      header,
                      const SizedBox(height: 16),
                      aiCard,
                      const SizedBox(height: 16),
                      isDesktop
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 3, child: personal),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    children: [
                                      _profileAction(
                                        icon: Icons.lock_outline,
                                        title: 'Changer le mot de passe',
                                        onTap: _saving
                                            ? null
                                            : _showPasswordDialog,
                                      ),
                                      const SizedBox(height: 12),
                                      _profileAction(
                                        icon: Icons.logout,
                                        title: 'Se déconnecter',
                                        danger: true,
                                        onTap: _saving
                                            ? null
                                            : () => AuthService().logout(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                personal,
                                const SizedBox(height: 12),
                                _profileAction(
                                  icon: Icons.lock_outline,
                                  title: 'Changer le mot de passe',
                                  onTap: _saving ? null : _showPasswordDialog,
                                ),
                                const SizedBox(height: 12),
                                _profileAction(
                                  icon: Icons.logout,
                                  title: 'Se déconnecter',
                                  danger: true,
                                  onTap: _saving
                                      ? null
                                      : () => AuthService().logout(),
                                ),
                              ],
                            ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
