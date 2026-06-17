import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../UserProvider.dart';
import '../utils/image_assets.dart';
import '../utils/app_colors.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String selectedLang = "en";
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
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
          content: const Text('Login successful!'),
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

  Future<void> _loginUser() async {
    setState(() => _isLoading = true);
    print('🔵 Attempting login with email: ${_emailController.text.trim()}');
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      
      await credential.user?.reload();
      final currentUser = FirebaseAuth.instance.currentUser;
      
      print('✅ Login successful! User: ${currentUser?.email}');
      print('✅ User display name: ${currentUser?.displayName}');

      final userProvider = context.read<UserProvider>();
      userProvider.setUser(
        name: currentUser?.displayName ?? "User",
        email: currentUser?.email ?? "",
      );

      _showSuccessDialog();
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      String message = "";
      if (e.code == 'user-not-found') {
        message = "No user found for that email.";
      } else if (e.code == 'wrong-password') {
        message = "Wrong password provided.";
      } else {
        message = e.message ?? "Login failed.";
      }
      _showErrorDialog(message);
    } catch (e) {
      print('❌ Unknown Error: $e');
      _showErrorDialog('Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loginWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        setState(() => _isLoading = false);
        return;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      
      await userCredential.user?.reload();
      final currentUser = FirebaseAuth.instance.currentUser;
      
      print('✅ Google Login successful! User: ${currentUser?.email}');
      print('✅ User display name: ${currentUser?.displayName}');

      final userProvider = context.read<UserProvider>();
      userProvider.setUser(
        name: currentUser?.displayName ?? "User",
        email: currentUser?.email ?? "",
      );

      _showSuccessDialog();
    } catch (e) {
      _showErrorDialog("Google Login Failed: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _AppLogoSection(),
              const SizedBox(height: 40),
              _LoginFormSection(
                emailController: _emailController,
                passwordController: _passwordController,
                onLogin: _loginUser,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 16),
              _SocialLoginSection(onGoogleLogin: _loginWithGoogle),
              const SizedBox(height: 30),
              _LanguageFlagsSection(
                selectedLang: selectedLang,
                onChanged: (lang) => setState(() => selectedLang = lang),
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
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _LoginFormSection extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onLogin;
  final bool isLoading;

  const _LoginFormSection({
    required this.emailController,
    required this.passwordController,
    required this.onLogin,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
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
          controller: passwordController,
          isPassword: true,
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {},
            child: const Text(
              "Forget Password?",
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : _PrimaryButton(text: "Login", onPressed: onLogin),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Don’t Have Account ? "),
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/register'),
              child: const Text(
                "Create Account",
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
      decoration: InputDecoration(
        prefixIcon: Icon(widget.prefixIcon, color: AppColors.hint),
        suffixIcon: widget.isPassword
            ? IconButton(
          icon: Icon(
            _obscureText ? Icons.visibility_off : Icons.visibility,
            color: AppColors.hint,
          ),
          onPressed: () => setState(() => _obscureText = !_obscureText),
        )
            : null,
        hintText: widget.hintText,
        filled: true,
        fillColor: isDark ? Colors.black12 : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const _PrimaryButton({required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }
}

class _SocialLoginSection extends StatelessWidget {
  final VoidCallback onGoogleLogin;
  const _SocialLoginSection({required this.onGoogleLogin});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Row(
          children: const [
            Expanded(child: Divider(thickness: 1, color: AppColors.primary)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text("Or", style: TextStyle(color: AppColors.primary)),
            ),
            Expanded(child: Divider(thickness: 1, color: AppColors.primary)),
          ],
        ),
        const SizedBox(height: 20),
        _GoogleLoginButton(onPressed: onGoogleLogin),
      ],
    );
  }
}

class _GoogleLoginButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _GoogleLoginButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.primary),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(ImageAssets.loginGoogle),
          const SizedBox(width: 12),
          const Text("Login With Google", style: TextStyle(color: AppColors.primary, fontSize: 18)),
        ],
      ),
    );
  }
}

class _LanguageFlagsSection extends StatelessWidget {
  final String selectedLang;
  final ValueChanged<String> onChanged;
  const _LanguageFlagsSection({required this.selectedLang, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () => onChanged("en"),
          child: Image.asset(ImageAssets.onboardingLR,
              width: 22, height: 22, fit: BoxFit.cover),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () => onChanged("ar"),
          child: Image.asset(ImageAssets.onboardingEG,
              width: 22, height: 22, fit: BoxFit.cover),
        ),
      ],
    );
  }
}
