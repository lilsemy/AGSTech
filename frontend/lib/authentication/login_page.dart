import 'dart:convert';

import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/config/api_config.dart';
import 'package:app_frontend/routes.dart';
import 'package:app_frontend/styles/app_snackbar.dart';
import 'package:app_frontend/styles/app_themes.dart';
import 'package:app_frontend/styles/space_widgets.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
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

  String result = '';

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

  void loginPlaceholder() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isNotEmpty && password.isNotEmpty) {
      context.read<MyAppState>().login(email);

      AppSnackbar.show(
        context,
        message: 'Erfolgreich eingeloggt!',
        type: SnackBarType.info,
      );

      Navigator.of(context)
          .pushNamedAndRemoveUntil(Routes.home, (route) => false);
    } else {
      AppSnackbar.show(
        context,
        message: 'Ungültige E-Mail-Adresse oder Passwort.',
        type: SnackBarType.error,
      );
    }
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

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.loginUrl),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'email': email,
          'password': password,
        }),
      );

      debugPrint('HTTP Status: ${response.statusCode}');
      debugPrint('Response: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 200) {
        context.read<MyAppState>().login(email);

        AppSnackbar.show(
          context,
          message: 'Erfolgreich eingeloggt!',
          type: SnackBarType.info,
        );

        Navigator.of(context)
            .pushNamedAndRemoveUntil(Routes.home, (route) => false);
      } else {
        AppSnackbar.show(
          context,
          message: 'Ungültige E-Mail-Adresse oder Passwort.',
          type: SnackBarType.error,
        );
      }
    } catch (e) {
      debugPrint('Login error: $e');
      if (!mounted) return;

      AppSnackbar.show(
        context,
        message: 'Login error',
        type: SnackBarType.error,
      );
    }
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
                        onPressed: loginPlaceholder,
                        child: const Text('Login'),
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
