import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../UserProvider.dart';
import './LoginScereen.dart';
import '../utils/app_colors.dart';
import '../utils/image_assets.dart';

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  String selectedLang = "en";

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _rePasswordController = TextEditingController();

  bool _isLoading = false;

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Error'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Success'),
          content: const Text('Account created successfully!'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushReplacementNamed(context, '/home');
              },
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _createAccount() async {
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _rePasswordController.text.isEmpty) {
      _showErrorDialog('Please fill in all fields');
      return;
    }

    if (_passwordController.text != _rePasswordController.text) {
      _showErrorDialog('Passwords do not match');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      print('🔵 Starting registration process...');
      print('🔵 Email: ${_emailController.text.trim()}');
      print('🔵 Name: ${_nameController.text.trim()}');
      
      final auth = FirebaseAuth.instance;
      print('🔵 Firebase Auth instance created');

      final userCredential = await auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      print('✅ User created in Firebase Auth');

      await userCredential.user?.updateDisplayName(_nameController.text.trim());
      await userCredential.user?.reload();

      print('✅ User created successfully: ${userCredential.user?.email}');
      print('✅ User display name: ${userCredential.user?.displayName}');

      final userProvider = context.read<UserProvider>();
      userProvider.setUser(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
      );

      _showSuccessDialog();
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      String message = "An error occurred";
      if (e.code == 'email-already-in-use') {
        message = "This email is already registered";
      } else if (e.code == 'invalid-email') {
        message = "Invalid email format";
      } else if (e.code == 'weak-password') {
        message = "Password is too weak";
      } else if (e.code == 'operation-not-allowed') {
        message = "Email/Password authentication is not enabled";
      } else {
        message = e.message ?? "Registration failed: ${e.code}";
      }

      _showErrorDialog(message);
    } catch (e) {
      print('❌ General Error: $e');
      _showErrorDialog('Registration failed: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _AppLogoSection(),
              _CreateAccountFormSection(
                nameController: _nameController,
                emailController: _emailController,
                passwordController: _passwordController,
                rePasswordController: _rePasswordController,
                onCreateAccount: _isLoading ? null : _createAccount,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 20),
              _LanguageFlagsSection(
                selectedLang: selectedLang,
                onChanged: (lang) {
                  setState(() {
                    selectedLang = lang;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppLogoSection extends StatelessWidget {
  const _AppLogoSection();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Image.asset(ImageAssets.loginLogo),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _CreateAccountFormSection extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController rePasswordController;
  final VoidCallback? onCreateAccount;
  final bool isLoading;

  const _CreateAccountFormSection({
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.rePasswordController,
    required this.onCreateAccount,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AppTextField(hintText: "Name", prefixIcon: Icons.person_outline, controller: nameController),
        const SizedBox(height: 10),
        _AppTextField(
          hintText: "Email",
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          controller: emailController,
        ),
        const SizedBox(height: 10),
        _AppTextField(
          hintText: "Password",
          prefixIcon: Icons.lock_outline,
          isPassword: true,
          controller: passwordController,
        ),
        const SizedBox(height: 10),
        _AppTextField(
          hintText: "Re Password",
          prefixIcon: Icons.lock_outline,
          isPassword: true,
          controller: rePasswordController,
        ),
        const SizedBox(height: 20),
        _PrimaryButton(
          text: isLoading ? "Creating..." : "Create Account",
          onPressed: onCreateAccount ?? () {},
          isLoading: isLoading,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Already have an account? ", style: TextStyle(color: AppColors.border)),
            GestureDetector(
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
              },
              child: const Text(
                "Login",
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LanguageFlagsSection extends StatelessWidget {
  final String selectedLang;
  final ValueChanged<String> onChanged;

  const _LanguageFlagsSection({
    required this.selectedLang,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () => onChanged("ar"),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: selectedLang == "ar" ? Colors.blue : Colors.transparent, width: 2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Image.asset(ImageAssets.loginLR),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () => onChanged("en"),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: selectedLang == "en" ? Colors.blue : Colors.transparent, width: 2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Image.asset(ImageAssets.loginEG),
          ),
        ),
      ],
    );
  }
}

class _AppTextField extends StatefulWidget {
  final String hintText;
  final IconData prefixIcon;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextEditingController? controller;

  const _AppTextField({
    required this.hintText,
    required this.prefixIcon,
    this.isPassword = false,
    this.keyboardType,
    this.controller,
  });

  @override
  State<_AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<_AppTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: widget.controller,
      obscureText: _obscureText,
      keyboardType: widget.keyboardType,
      style: TextStyle(color: isDark ? Colors.white : AppColors.border),
      decoration: InputDecoration(
        prefixIcon: Icon(widget.prefixIcon, color: isDark ? Colors.white70 : AppColors.hint),
        suffixIcon: widget.isPassword
            ? IconButton(
          icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility,
              color: isDark ? Colors.white70 : AppColors.hint),
          onPressed: () {
            setState(() {
              _obscureText = !_obscureText;
            });
          },
        )
            : null,
        hintText: widget.hintText,
        hintStyle: TextStyle(color: isDark ? Colors.white54 : AppColors.hint),
        filled: true,
        fillColor: isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: isDark ? const Color(0xFF2A2B35) : AppColors.primary)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.primary, width: 2)),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;

  const _PrimaryButton({required this.text, required this.onPressed, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: 5,
        ),
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
        )
            : Text(text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }
}
