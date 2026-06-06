import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/cubit/auth_cubit.dart';
import '../../domain/cubit/auth_state.dart';
import '../../l10n/app_localizations.dart';
import 'home.dart';
import 'signup.dart';
import 'email_verification_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(l10n.appName),
      ),
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          } else if (state is AuthUnverified) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const EmailVerificationScreen()),
            );
          } else if (state is AuthError) {
            String errorMessage = state.message ?? state.errorCode;
            switch (state.errorCode) {
              case 'errorUserNotFound':
                errorMessage = l10n.errorUserNotFound;
                break;
              case 'errorWrongPassword':
                errorMessage = l10n.errorWrongPassword;
                break;
              case 'errorInvalidEmail':
                errorMessage = l10n.errorInvalidEmail;
                break;
              case 'errorWeakPassword':
                errorMessage = l10n.errorWeakPassword;
                break;
              case 'errorEmailInUse':
                errorMessage = l10n.errorEmailInUse;
                break;
              case 'errorNetworkRequestFailed':
                errorMessage = l10n.errorNetworkRequestFailed;
                break;
              case 'errorTooManyRequests':
                errorMessage = l10n.errorTooManyRequests;
                break;
              case 'errorUnknown':
                errorMessage = l10n.errorUnknown;
                break;
            }
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(errorMessage)),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                // Logo
                Image.asset(
                  'assets/images/logo.png',
                  height: 120,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                const SizedBox(height: 16),

                // Title
                Center(
                  child: Text(
                    l10n.loginLabel,
                    style: const TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Email Field
                _buildEmailField(l10n),
                const SizedBox(height: 16),

                // Password Field
                _buildPasswordField(l10n),
                const SizedBox(height: 7),

                // Forgot Password Link
                _buildForgotPasswordLink(l10n),
                const SizedBox(height: 24),

                // Login Button
                _buildLoginButton(l10n),
                const SizedBox(height: 12),

                // Google Sign-In Button
                _buildGoogleSignInButton(l10n),
                const SizedBox(height: 12),

                // Sign Up Link
                _buildSignUpLink(l10n),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailField(AppLocalizations l10n) {
    return TextFormField(
      controller: emailController,
      decoration: InputDecoration(
        labelText: l10n.emailLabel,
        hintText: l10n.emailHint,
        prefixIcon: const Icon(Icons.email),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return l10n.pleaseEnterEmail;
        } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
          return l10n.enterValidEmail;
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField(AppLocalizations l10n) {
    return TextFormField(
      controller: passwordController,
      decoration: InputDecoration(
        labelText: l10n.passwordLabel,
        hintText: l10n.passwordHint,
        prefixIcon: const Icon(Icons.lock),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      obscureText: true,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return l10n.pleaseEnterPassword;
        } else if (value.length < 6) {
          return l10n.passwordMinLength;
        }
        return null;
      },
    );
  }

  Widget _buildForgotPasswordLink(AppLocalizations l10n) {
    return GestureDetector(
      onTap: _forgotPassword,
      child: Text(
        l10n.forgotPassword,
        style: const TextStyle(
          decoration: TextDecoration.underline,
        //  color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildLoginButton(AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
        //  backgroundColor: Color(0xFF6200EE), // الأحمر الداكن
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 5, // إضافة ظل
        ),
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            _loginWithEmailPassword();
          }
        },
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            return isLoading
                ? Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.onPrimary))
                : Text(
                    l10n.loginLabel,
                    style: TextStyle(
                      fontSize: 18,
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  );
          },
        ),
      ),
    );
  }

  Widget _buildGoogleSignInButton(AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.surface, // لون الخلفية الأبيض
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24), // زيادة الحشوة
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12), // زوايا دائرية
            side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant), // إضافة حدود
          ),
          elevation: 3, // ظل خفيف
        ),
        icon: Image.asset(
          'assets/images/google_logo.png', // استبدل الأيقونة بصورة Google
          height: 24,
          width: 24,
        ),
        onPressed: () {
          context.read<AuthCubit>().signInWithGoogle();
        },
        label: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            return isLoading
                ? CircularProgressIndicator(color: Theme.of(context).colorScheme.primary)
                : Text(
                    l10n.signInWithGoogle,
                    style: TextStyle(
                      fontSize: 18,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.bold,
                    ),
                  );
          },
        ),
      ),
    );
  }

  Widget _buildSignUpLink(AppLocalizations l10n) {
    return Center(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SignUpScreen(),
            ),
          );
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${l10n.dontHaveAccount} '),
            Text(
              l10n.signUpLabel,
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ],
        ),
      ),
    );
  }

  // Email/Password Login
  void _loginWithEmailPassword() {
    context.read<AuthCubit>().loginWithEmail(
      emailController.text.trim(),
      passwordController.text.trim(),
    );
  }

  // Forgot Password
  void _forgotPassword() async {
    final l10n = AppLocalizations.of(context)!;
    if (emailController.text.isNotEmpty &&
        RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(emailController.text)) {
      try {
        await FirebaseAuth.instance.sendPasswordResetEmail(
          email: emailController.text.trim(),
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.passwordResetSent)),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.errorLabel} $e')),
        );
      }
    } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.pleaseEnterEmail)),
        );
      }
    }


}