import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/routes.dart';
import 'package:app_frontend/service/auth_service.dart';
import 'package:app_frontend/styles/app_snackbar.dart';
import 'package:app_frontend/styles/app_themes.dart';
import 'package:app_frontend/styles/space_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool obscurePassword = true;

  final _phoneNumberController = TextEditingController();
  final _dateOfBirthController = TextEditingController();
  final _licenseExpiryDateController = TextEditingController();
  final _streetController = TextEditingController();
  final _houseNumberController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();

  bool _isLoading = false;

  String? _licenseClass;

  final List<String> _licenseClasses = [
    'AM',
    'A1',
    'A2',
    'A',
    'B',
    'BE',
    'C',
    'CE',
    'D',
    'DE',
  ];

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneNumberController.dispose();
    _dateOfBirthController.dispose();
    _licenseExpiryDateController.dispose();
    _streetController.dispose();
    _houseNumberController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    _countryController.dispose();

    super.dispose();
  }

  void toggleObscurePassword() {
    setState(() {
      obscurePassword = !obscurePassword;
    });
  }

  String? formatGermanDateToIso(String input) {
    final inputTrimmed = input.trim();
    final parts = inputTrimmed.split('.');

    if (parts.length != 3) return null;

    final dayText = parts[0].trim();
    final monthText = parts[1].trim();
    final yearText = parts[2].trim();

    if (yearText.length != 4) return null;

    final day = int.tryParse(dayText);
    final month = int.tryParse(monthText);
    final year = int.tryParse(yearText);

    if (day == null || month == null || year == null) return null;

    final isoString =
        '${year.toString().padLeft(4, '0')}-'
        '${month.toString().padLeft(2, '0')}-'
        '${day.toString().padLeft(2, '0')}';

    final parsedDate = DateTime.tryParse(isoString);

    if (parsedDate == null) return null;

    // checken, ob user das Datum eingegeben hat
    final isSameDate =
        parsedDate.year == year &&
        parsedDate.month == month &&
        parsedDate.day == day;

    if (!isSameDate) return null;

    return isoString;
  }

  Future<void> register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final appState = context.read<MyAppState>();

    setState(() => _isLoading = true);

    // 1) Konto anlegen
    String? errorMessage;
    try {
      await appState.register({
        'firstName': _firstNameController.text.trim(),
        'lastName': _lastNameController.text.trim(),
        'email': email,
        'password': password,
        'phoneNumber': _phoneNumberController.text.trim(),
        'dateOfBirth': formatGermanDateToIso(_dateOfBirthController.text),
        'licenseClass': _licenseClass,
        'licenseExpiryDate': formatGermanDateToIso(
          _licenseExpiryDateController.text,
        ),
        'street': _streetController.text.trim(),
        'houseNumber': _houseNumberController.text.trim(),
        'postalCode': _postalCodeController.text.trim(),
        'city': _cityController.text.trim(),
        'country': _countryController.text.trim(),
      });
    } on AuthException catch (e) {
      // z.B. E-Mail schon vergeben, zu jung, Führerschein abgelaufen
      errorMessage = e.code == 'UNKNOWN_ERROR'
          ? 'Registrierung fehlgeschlagen (Fehler ${e.statusCode}).'
          : 'Registrierung fehlgeschlagen: ${e.code}';
    } catch (e) {
      debugPrint('Register request failed: ${e.runtimeType}');
      errorMessage = 'Server nicht erreichbar. Bitte später erneut versuchen.';
    }

    if (errorMessage != null) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppSnackbar.show(
        context,
        message: errorMessage,
        type: SnackBarType.error,
      );
      return;
    }

    // 2) Mit denselben Daten direkt einloggen
    try {
      await appState.login(email, password);
    } catch (e) {
      debugPrint('Login after registration failed: ${e.runtimeType}');
      if (!mounted) return;
      setState(() => _isLoading = false);
      // Konto existiert schon -> zur Login-Seite statt nochmal registrieren
      AppSnackbar.show(
        context,
        message:
            'Konto angelegt, aber Anmeldung fehlgeschlagen. Bitte einloggen.',
        type: SnackBarType.warning,
      );
      Navigator.of(context)
          .pushNamedAndRemoveUntil(Routes.login, (route) => false);
      return;
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
    AppSnackbar.show(
      context,
      message: 'Registrierung erfolgreich!',
      type: SnackBarType.info,
    );
    Navigator.of(context)
        .pushNamedAndRemoveUntil(Routes.home, (route) => false);
  }

  Widget buildRequiredField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final theme = Theme.of(context);
    final isPassword = controller == _passwordController;

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: isPassword ? obscurePassword : false,

      decoration: InputDecoration(
        label: RichText(
          text: TextSpan(
            text: '$label ',
            style: theme.textTheme.bodyLarge,
            children: const [
              TextSpan(
                text: '*',
                style: TextStyle(
                  color: AppColors.burgundy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.grey,
                ),
                onPressed: toggleObscurePassword,
              )
            : null,

        border: theme.inputDecorationTheme.border,
        enabledBorder: theme.inputDecorationTheme.enabledBorder,
        focusedBorder: theme.inputDecorationTheme.focusedBorder,

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.burgundy, width: 1.5),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.burgundy, width: 1.5),
        ),
      ),

      validator: (value) {
        final text = (value == null ? '' : value.trim());

        if (text.isEmpty) {
          return 'Bitte $label eingeben';
        }

        if (controller == _emailController && !validateEmail(text)) {
          return 'Bitte eine gültige E-Mail-Adresse eingeben';
        }

        if (controller == _postalCodeController && text.length != 5) {
          return 'Bitte eine gültige Postleitzahl eingeben';
        }

        if (controller == _dateOfBirthController ||
            controller == _licenseExpiryDateController) {
          final isoDate = formatGermanDateToIso(text);
          if (isoDate == null) {
            return 'Bitte ein gültiges Datum im Format TT.MM.JJJJ eingeben';
          }
        }

        return null;
      },
    );
  }

  bool validateEmail(String email) {
    final RegExp emailPattern = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    final bool isValidEmail = emailPattern.hasMatch(email);
    return isValidEmail;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(70),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUnfocus,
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
                    children: [
                      Image.asset('assets/images/logo_darker.png'),

                      SpaceWidgets.large,

                      Text(
                        'Registrierung',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),

                      SpaceWidgets.medium,

                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, Routes.login);
                        },
                        child: const Text('Schon registriert? Hier einloggen.'),
                      ),

                      SpaceWidgets.medium,

                      Text(
                        'Persönliche Daten',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),

                      SpaceWidgets.small,

                      // Vorname
                      buildRequiredField(
                        context: context,
                        controller: _firstNameController,
                        label: 'Vorname',
                      ),

                      SpaceWidgets.small,

                      // Nachname
                      buildRequiredField(
                        context: context,
                        controller: _lastNameController,
                        label: 'Nachname',
                      ),

                      SpaceWidgets.small,

                      // Geburtsdatum
                      buildRequiredField(
                        context: context,
                        controller: _dateOfBirthController,
                        label: 'Geburtsdatum (TT.MM.JJJJ)',
                        keyboardType: TextInputType.datetime,
                      ),

                      SpaceWidgets.small,

                      // Telefonnummer
                      buildRequiredField(
                        context: context,
                        controller: _phoneNumberController,
                        label: 'Telefonnummer',
                        keyboardType: TextInputType.phone,
                      ),

                      SpaceWidgets.medium,

                      Text(
                        'Adresse',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),

                      SpaceWidgets.small,

                      // Straße
                      buildRequiredField(
                        context: context,
                        controller: _streetController,
                        label: 'Straße',
                      ),

                      SpaceWidgets.small,

                      // Hausnummer
                      buildRequiredField(
                        context: context,
                        controller: _houseNumberController,
                        label: 'Hausnummer',
                      ),

                      SpaceWidgets.small,

                      // Postleitzahl
                      buildRequiredField(
                        context: context,
                        controller: _postalCodeController,
                        label: 'Postleitzahl',
                        keyboardType: TextInputType.number,
                      ),

                      SpaceWidgets.small,

                      // Stadt
                      buildRequiredField(
                        context: context,
                        controller: _cityController,
                        label: 'Stadt',
                      ),

                      SpaceWidgets.small,

                      // Land
                      buildRequiredField(
                        context: context,
                        controller: _countryController,
                        label: 'Land',
                      ),

                      SpaceWidgets.medium,

                      Text(
                        'Führerscheindaten',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),

                      SpaceWidgets.small,

                      // Führerscheinklasse
                      DropdownButtonFormField<String>(
                        initialValue: _licenseClass,
                        decoration: const InputDecoration(
                          labelText: 'Führerscheinklasse *',
                        ),
                        items: _licenseClasses.map((klasse) {
                          return DropdownMenuItem<String>(
                            value: klasse,
                            child: Text(klasse),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _licenseClass = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Bitte Führerscheinklasse auswählen';
                          }
                          return null;
                        },
                      ),

                      SpaceWidgets.small,

                      // Führerscheinablaufdatum
                      buildRequiredField(
                        context: context,
                        controller: _licenseExpiryDateController,
                        label: 'Führerscheinablaufdatum',
                        keyboardType: TextInputType.datetime,
                      ),

                      SpaceWidgets.medium,

                      Text(
                        'Account',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),

                      SpaceWidgets.small,

                      // E-Mail
                      buildRequiredField(
                        context: context,
                        controller: _emailController,
                        label: 'E-Mail',
                        keyboardType: TextInputType.emailAddress,
                      ),

                      SpaceWidgets.small,

                      // Passwort
                      buildRequiredField(
                        context: context,
                        controller: _passwordController,
                        label: 'Passwort',
                      ),

                      SpaceWidgets.medium,

                      ElevatedButton(
                        onPressed: _isLoading ? null : register,
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Registrieren'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
