import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/eagle_background.dart';
import '../widgets/raja_verde_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _authService.login(_loginController.text, _passwordController.text);
    } on FirebaseAuthException catch (e) {
      debugPrint('Erreur de connexion : ${e.code}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login ou mot de passe incorrect.'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Une erreur est survenue.')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MediaQuery.sizeOf(context).width < 900
          ? AppBar(title: const RajaVerdeLogo(fontSize: 20, compact: true))
          : null,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 900;
          final form = _LoginForm(
            formKey: _formKey,
            loginController: _loginController,
            passwordController: _passwordController,
            obscurePassword: _obscurePassword,
            isLoading: _isLoading,
            onVisibility: () =>
                setState(() => _obscurePassword = !_obscurePassword),
            onLogin: _login,
          );

          if (isDesktop) {
            return Row(
              children: [
                const Expanded(flex: 5, child: EagleLoginPanel()),
                Expanded(
                  flex: 4,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(color: AppTheme.background),
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(48),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: form,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return EagleBackground(
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/images/raja_logo.png',
                          height: 78,
                          errorBuilder: (_, __, ___) =>
                              const SizedBox(height: 78),
                        ),
                        const SizedBox(height: 12),
                        const RajaVerdeLogo(fontSize: 30, letterSpacing: 1),
                        const SizedBox(height: 28),
                        form,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController loginController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool isLoading;
  final VoidCallback onVisibility;
  final VoidCallback onLogin;

  const _LoginForm({
    required this.formKey,
    required this.loginController,
    required this.passwordController,
    required this.obscurePassword,
    required this.isLoading,
    required this.onVisibility,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.border),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'ESPACE SUPPORTER',
              style: TextStyle(
                color: AppTheme.luminousGreen,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Bienvenue',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            const Text(
              'Connectez-vous a votre boutique',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 28),
            TextFormField(
              controller: loginController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Login',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Veuillez saisir votre login'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: passwordController,
              obscureText: obscurePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => onLogin(),
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    obscurePassword ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: onVisibility,
                ),
              ),
              validator: (value) => value == null || value.isEmpty
                  ? 'Veuillez saisir votre mot de passe'
                  : null,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: isLoading ? null : onLogin,
                child: isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'SE CONNECTER',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EagleLoginPanel extends StatelessWidget {
  const EagleLoginPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return EagleBackground(
      child: Container(
        padding: const EdgeInsets.all(64),
        alignment: Alignment.bottomLeft,
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: AppTheme.border)),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const RajaVerdeLogo(fontSize: 58, letterSpacing: 1.5),
            SizedBox(height: 28),
            Text(
              'PLUS QU\'UN CLUB, UNE PASSION.',
              style: TextStyle(
                color: AppTheme.luminousGreen,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'CASABLANCA · SINCE 1949',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
