import 'package:art_gallery/constants/app_strings.dart';
import 'package:art_gallery/repositories/auth_repository.dart';
import 'package:art_gallery/screens/registration_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'artist@example.com');
  final _passwordController = TextEditingController(text: 'password');

  final _authRepository = AuthRepository();
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }


  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() { _isLoading = true; });

    try {
      await _authRepository.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      String errorMessage = AppStrings.unknownError;
      if (e.code == 'invalid-credential') {
        errorMessage = AppStrings.invalidCredentialError;
      }
      _showError(errorMessage);
    } catch (e) {
      _showError(e.toString());
    }

    if (mounted) {
      setState(() { _isLoading = false; });
    }
  }

  Future<void> _loginWithGoogle() async {
    setState(() { _isGoogleLoading = true; });
    try {
      await _authRepository.signInWithGoogle();
    } catch (e, stackTrace) {
      // ОСЬ ТУТ МИ ВИВОДИМО ПОМИЛКУ В КОНСОЛЬ
      print("GOOGLE SIGN IN ERROR: $e");
      print("STACK TRACE: $stackTrace");

      if (e.toString().contains('Вхід скасовано')) {
        // нічого не робимо
      } else {
        // Показуємо технічну помилку на екрані тимчасово, щоб ви її прочитали
        _showError('Помилка: $e');
      }
    }

    if (mounted) {
      setState(() { _isGoogleLoading = false; });
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.appTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  SizedBox(height: 40),
                  Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          AppStrings.loginToAccount,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 24),

                        ElevatedButton.icon(
                          icon: Image.asset('assets/google_logo.png', height: 20, width: 20),
                          label: Text('Увійти через Google'),
                          onPressed: _isGoogleLoading || _isLoading ? null : _loginWithGoogle,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black87,
                            side: BorderSide(color: Colors.grey.shade300),
                            padding: EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),

                        if (_isGoogleLoading)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Center(child: CircularProgressIndicator()),
                          ),

                        SizedBox(height: 16),
                        Text(
                          'Або увійдіть за допомогою email',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        SizedBox(height: 16),

                        TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: AppStrings.emailLabel,
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppStrings.fieldRequiredError;
                            }
                            if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                              return AppStrings.emailInvalidError;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          decoration: InputDecoration(
                            labelText: AppStrings.passwordLabel,
                          ),
                          obscureText: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppStrings.fieldRequiredError;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 24),

                        FilledButton(
                          onPressed: _isLoading || _isGoogleLoading ? null : _login,
                          child: _isLoading
                              ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                              : Text(AppStrings.loginButton),
                        ),
                        SizedBox(height: 16),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => RegistrationPage(),
                              ),
                            );
                          },
                          child: Text(
                            AppStrings.noAccount + ' ' + AppStrings.registerButton,
                            style: TextStyle(color: Theme.of(context).primaryColor),
                          ),
                        ),
                      ],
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

