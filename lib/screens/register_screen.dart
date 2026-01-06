import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../user_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // 1. Controllers and Form Key
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  // 2. Separate visibility states for the two password fields
  bool _isPasswordVisible = false;
  bool _isConfirmVisible = false;

  final AuthService _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    // 3. Trigger Form Validation
    if (!_formKey.currentState!.validate()) {
      return; // Stop if any field is invalid
    }

    setState(() => _isLoading = true);

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    final user = await _authService.registerWithEmail(email, password, name);

    setState(() => _isLoading = false);

    if (user != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Account Created! Please Log In.")),
        );
        context.go('/login');
      }
    } else {
      _showError("Registration failed. Email may be in use.");
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.list, color: Colors.black),
          onPressed: () => context.go('/'),
        ),
        title: const Text("Event Space Manager",
            style: TextStyle(color: Colors.black, fontFamily: 'Serif')),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Form( // 4. Wrapped in a Form
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("REGISTER",
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, fontFamily: 'Serif')),
              const SizedBox(height: 30),

              // 5. Fields with custom validation logic
              _buildField("Name", _nameController),
              _buildField("Email", _emailController, isEmail: true),
              _buildField("Password", _passwordController, isPass: true, fieldType: "main"),
              _buildField("Confirm password", _confirmPasswordController, isPass: true, fieldType: "confirm"),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD9D9D9),
                    side: const BorderSide(color: Colors.black),
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  ),
                  onPressed: _isLoading ? null : _handleRegister,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.black)
                      : const Text("S I G N   U P", style: TextStyle(color: Colors.black, letterSpacing: 2)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Already have account? "),
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text("Log In",
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 6. Updated Helper Method to handle Validation and Eye Icons
  Widget _buildField(String label, TextEditingController controller, {bool isPass = false, bool isEmail = false, String? fieldType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          TextFormField(
            controller: controller,
            // Toggle visibility based on which password field this is
            obscureText: isPass ? (fieldType == "main" ? !_isPasswordVisible : !_isConfirmVisible) : false,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              // Eye Icon Logic
              suffixIcon: isPass ? IconButton(
                icon: Icon(
                    fieldType == "main"
                        ? (_isPasswordVisible ? Icons.visibility : Icons.visibility_off)
                        : (_isConfirmVisible ? Icons.visibility : Icons.visibility_off)
                ),
                onPressed: () {
                  setState(() {
                    if (fieldType == "main") {
                      _isPasswordVisible = !_isPasswordVisible;
                    } else {
                      _isConfirmVisible = !_isConfirmVisible;
                    }
                  });
                },
              ) : null,
            ),
            // SECURITY VALIDATORS
            validator: (value) {
              if (value == null || value.isEmpty) return "Please enter your $label";
              if (isEmail && !value.contains('@')) return "Please enter a valid email";
              if (isPass && value.length < 6) return "Password must be at least 6 characters";
              if (fieldType == "confirm" && value != _passwordController.text) {
                return "Passwords do not match";
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}