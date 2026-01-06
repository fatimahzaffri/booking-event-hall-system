import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../user_provider.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // 1. Added Form Key and Visibility State
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;

  final AuthService _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    // 2. Trigger Security Validation
    if (!_formKey.currentState!.validate()) {
      return;
    }

    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    setState(() => _isLoading = true);

    final user = await _authService.loginWithEmail(email, password);

    if (user != null) {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final userData = userDoc.data();

      final String displayName = userData?['name'] ?? email.split('@')[0];
      final String role = userData?['role'] ?? 'user';

      if (mounted) {
        final userProv = Provider.of<UserProvider>(context, listen: false);

        if (role == "admin" || email == "admin@event.com") {
          userProv.loginAsAdmin();
          context.go('/admin');
        } else {
          userProv.loginAsUser(displayName);
          context.go('/user-home');
        }
      }
    } else {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Login Failed: Invalid email or password")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.list, color: Colors.black, size: 30),
          onPressed: () => context.go('/'),
        ),
        title: const Text(
          "Event Space Manager",
          style: TextStyle(color: Colors.black, fontSize: 24, fontFamily: 'Serif'),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(2),
          child: Divider(color: Colors.black, thickness: 2),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30.0),
        child: SingleChildScrollView(
          child: Form( // 3. Wrapped in Form for Security
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 40),
                Image.asset(
                  'assets/images/logo.jpg',
                  height: 200, width: 200, fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.business, size: 100, color: Colors.grey),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Event Space Manager",
                  style: TextStyle(fontSize: 24, fontFamily: 'Serif'),
                ),
                const SizedBox(height: 40),

                // 4. Fields now handle validation and eye button
                _inputField("Email", controller: _emailController),
                _inputField("Password", isPassword: true, controller: _passwordController),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD9D9D9),
                    minimumSize: const Size(double.infinity, 50),
                    shape: const RoundedRectangleBorder(
                      side: BorderSide(color: Colors.black),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)
                  )
                      : const Text(
                    "L O G I N",
                    style: TextStyle(color: Colors.black, letterSpacing: 2),
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have account?"),
                    TextButton(
                      onPressed: () => context.push('/register'),
                      child: const Text(
                        "Sign Up",
                        style: TextStyle(decoration: TextDecoration.underline),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 5. Updated Helper Method for Eye Button & Validation
  Widget _inputField(String label, {bool isPassword = false, required TextEditingController controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        TextFormField( // Changed to TextFormField
          controller: controller,
          obscureText: isPassword && !_isPasswordVisible, // Visibility logic
          decoration: InputDecoration(
            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            fillColor: Colors.white,
            filled: true,
            // Added Eye Button
            suffixIcon: isPassword
                ? IconButton(
              icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off),
              onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
            )
                : null,
          ),
          // Added Security Validation
          validator: (value) {
            if (value == null || value.isEmpty) return "This field is required";
            if (!isPassword && !value.contains('@')) return "Enter a valid email address";
            if (isPassword && value.length < 6) return "Password must be at least 6 characters";
            return null;
          },
        ),
        const SizedBox(height: 15),
      ],
    );
  }
}