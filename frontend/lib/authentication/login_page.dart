import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/routes.dart';
import 'package:app_frontend/service/auth_service.dart';
import 'package:app_frontend/styles/app_snackbar.dart';
import 'package:app_frontend/styles/app_themes.dart';
import 'package:app_frontend/styles/space_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void toggleObscurePassword() {
    setState(() {
      obscurePassword = !obscurePassword;
    });
  }

  Future<void> login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      AppSnackbar.show(
        context,
        message: 'Bitte E-Mail-Adresse und Passwort eingeben.',
        type: SnackBarType.error,
      );
      return;
    }

    setState(() => _isLoading = true);

    String? errorMessage;
    try {
      await context.read<MyAppState>().login(email, password);
    } on AuthException catch (e) {
      errorMessage = e.isInvalidCredentials
          ? 'Ungültige E-Mail-Adresse oder Passwort.'
          : 'Anmeldung fehlgeschlagen (Fehler ${e.statusCode}).';
    } catch (e) {
      debugPrint('Login request failed: ${e.runtimeType}');
      errorMessage = 'Server nicht erreichbar. Bitte später erneut versuchen.';
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (errorMessage != null) {
      AppSnackbar.show(
        context,
        message: errorMessage,
        type: SnackBarType.error,
      );
      return;
    }

    AppSnackbar.show(
      context,
      message: 'Erfolgreich eingeloggt!',
      type: SnackBarType.info,
    );
    Navigator.of(context)
        .pushNamedAndRemoveUntil(Routes.home, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/images/logo_darker.png',
                        height: 200,
                        fit: BoxFit.contain,
                      ),
                    ),

                    SpaceWidgets.large,

                    Text(
                      'Willkommen zurück',
                      style: theme.textTheme.headlineLarge,
                      textAlign: TextAlign.center,
                    ),

                    SpaceWidgets.small,

                    Text(
                      'Bitte melde dich mit deinem Konto an.',
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),

                    SpaceWidgets.large,

                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'E-Mail',
                        hintText: 'E-Mail-Adresse eingeben',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),

                    SpaceWidgets.medium,

                    TextField(
                      controller: _passwordController,
                      obscureText: obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Passwort',
                        hintText: 'Passwort eingeben',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: toggleObscurePassword,
                        ),
                      ),
                    ),

                    SpaceWidgets.large,

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : login,
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Login'),
                      ),
                    ),

                    SpaceWidgets.medium,

                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, Routes.register);
                      },
                      child: const Text('Noch kein Konto? Konto anlegen'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
