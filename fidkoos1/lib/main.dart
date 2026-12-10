import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AuthApp());
}

class AuthApp extends StatelessWidget {
  const AuthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login and Register',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const AuthBothScreens(),
    );
  }
}

class AuthBothScreens extends StatefulWidget {
  const AuthBothScreens({super.key});

  @override
  State<AuthBothScreens> createState() => _AuthBothScreensState();
}

class _AuthBothScreensState extends State<AuthBothScreens> {
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();
  bool _showRegister = false;
  bool _loading = false;

  // Login controllers
  final _loginEmail = TextEditingController();
  final _loginPassword = TextEditingController();

  // Register controllers
  final _fullName = TextEditingController();
  final _username = TextEditingController();
  final _regEmail = TextEditingController();
  final _regPassword = TextEditingController();

  @override
  void dispose() {
    _loginEmail.dispose();
    _loginPassword.dispose();
    _fullName.dispose();
    _username.dispose();
    _regEmail.dispose();
    _regPassword.dispose();
    super.dispose();
  }

  void _msg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  String _authError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email ama password waa khalad.';
      case 'email-already-in-use':
        return 'Email-kan hore ayaa loo isticmaalay.';
      case 'weak-password':
        return 'Password-ku aad buu u liitaa (ugu yaraan 6 xaraf).';
      case 'invalid-email':
        return 'Email-ku sax ma aha.';
      case 'network-request-failed':
        return 'Internet-ka hubi, xiriirka waa go\'an yahay.';
      case 'too-many-requests':
        return 'Isku dayo badan. Fadlan dib u day wax yar ka dib.';
      default:
        return 'Khalad ayaa dhacay: $code';
    }
  }

  Future<void> _login() async {
    if (!_loginFormKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _loginEmail.text.trim(),
        password: _loginPassword.text,
      );
      _msg('Si guul leh ayaad u gashay!');
     
    } on FirebaseAuthException catch (e) {
      _msg(_authError(e.code));
    } catch (e) {
      _msg('Khalad ayaa dhacay: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _register() async {
    if (!_registerFormKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _regEmail.text.trim(),
        password: _regPassword.text,
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .set({
        'fullName': _fullName.text.trim(),
        'username': _username.text.trim(),
        'email': _regEmail.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      _fullName.clear();
      _username.clear();
      _regEmail.clear();
      _regPassword.clear();
      _msg('Akoonka waa la abuuray!');
     
    } on FirebaseAuthException catch (e) {
      _msg(_authError(e.code));
    } on FirebaseException catch (e) {
      _msg('Xogta lama keydin karin: ${e.message ?? e.code}');
    } catch (e) {
      _msg('Khalad ayaa dhacay: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildLoginCard() {
    return _AuthCard(
      title: 'Welcome to',
      subtitle: 'Login Page',
      form: Form(
        key: _loginFormKey,
        child: Column(
          children: [
            _AuthTextField(
              label: 'Email',
              icon: Icons.alternate_email_rounded,
              controller: _loginEmail,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 18),
            _PasswordField(controller: _loginPassword),
            const SizedBox(height: 26),
            _SubmitButton(
              label: 'Login',
              loading: _loading,
              onPressed: _login,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterCard() {
    return _AuthCard(
      title: 'Welcome to',
      subtitle: 'Register Page',
      form: Form(
        key: _registerFormKey,
        child: Column(
          children: [
            _AuthTextField(
              label: 'Full Name',
              icon: Icons.person_outline_rounded,
              controller: _fullName,
            ),
            const SizedBox(height: 18),
            _AuthTextField(
              label: 'Username',
              icon: Icons.account_circle_outlined,
              controller: _username,
            ),
            const SizedBox(height: 18),
            _AuthTextField(
              label: 'Email',
              icon: Icons.alternate_email_rounded,
              controller: _regEmail,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 18),
            _PasswordField(controller: _regPassword),
            const SizedBox(height: 26),
            _SubmitButton(
              label: 'Register',
              loading: _loading,
              onPressed: _register,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0, 0.42, 0.42, 1],
            colors: [
              Color(0xFF2563EB),
              Color(0xFF60A5FA),
              Color(0xFFF4F8FF),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 32,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      color: Colors.white,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Welcome',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Login or create an account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFEAF2FF),
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 30),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'login',
                          label: Text('Login'),
                          icon: Icon(Icons.login_rounded),
                        ),
                        ButtonSegment(
                          value: 'register',
                          label: Text('Register'),
                          icon: Icon(Icons.person_add_alt_1_rounded),
                        ),
                      ],
                      selected: {_showRegister ? 'register' : 'login'},
                      onSelectionChanged: _loading
                          ? null
                          : (selection) {
                              setState(() {
                                _showRegister = selection.first == 'register';
                              });
                            },
                      showSelectedIcon: false,
                      expandedInsets: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 20),
                    _showRegister ? _buildRegisterCard() : _buildLoginCard(),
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

class _AuthCard extends StatelessWidget {
  const _AuthCard({
    required this.title,
    required this.subtitle,
    required this.form,
  });

  final String title;
  final String subtitle;
  final Widget form;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF174EA6).withOpacity(0.1),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Image.asset(
              'lib/assets/east_africa_university_logo-removebg-preview.png',
              width: 176,
              height: 84,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF1E3A8A),
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
          ),
          const SizedBox(height: 24),
          form,
        ],
      ),
    );
  }
}

class _AuthTextField extends StatelessWidget {
  const _AuthTextField({
    required this.label,
    required this.icon,
    required this.controller,
    this.keyboardType,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      decoration: _fieldDecoration(label: label, icon: icon),
      validator: (value) {
        final v = value?.trim() ?? '';
        if (v.isEmpty) {
          return 'Please enter your $label';
        }
        if (keyboardType == TextInputType.emailAddress &&
            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
          return 'Enter a valid email';
        }
        return null;
      },
    );
  }
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({required this.controller});

  final TextEditingController controller;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscureText,
      textInputAction: TextInputAction.done,
      decoration: _fieldDecoration(
        label: 'Password',
        icon: Icons.lock_outline_rounded,
      ).copyWith(
        suffixIcon: IconButton(
          tooltip: _obscureText ? 'Show password' : 'Hide password',
          onPressed: () => setState(() => _obscureText = !_obscureText),
          icon: Icon(
            _obscureText
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your password';
        }
        if (value.length < 6) {
          return 'Minimum 6 characters';
        }
        return null;
      },
    );
  }
}

InputDecoration _fieldDecoration({
  required String label,
  required IconData icon,
}) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: const Color(0xFFF8FAFC),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
    ),
  );
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: loading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}