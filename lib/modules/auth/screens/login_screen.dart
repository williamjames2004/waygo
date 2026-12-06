import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waygo/modules/auth/layouts/desktop/desktop_login.dart';
import 'package:waygo/modules/auth/layouts/mobile/mobile_login.dart';
import 'package:waygo/modules/management/screens/management_login_screen.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_loading.dart';

import '../services/auth_service.dart';
import '../widgets/auth_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();

  final aadharController = TextEditingController();
  final passwordController = TextEditingController();

  bool isPasswordVisible = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    checkExistingLogin();
  }

  Future<void> checkExistingLogin() async {
    final prefs = await SharedPreferences.getInstance();

    final passengerId = prefs.getString('passengerId');

    if (passengerId != null && passengerId.isNotEmpty) {
      final passengerJson = prefs.getString('passengerData');

      Map<String, dynamic> passenger = {
        'passengerId': passengerId,
      };

      if (passengerJson != null) {
        passenger = Map<String, dynamic>.from(
          jsonDecode(passengerJson),
        );
      }

      if (!mounted) return;

      Navigator.pushReplacementNamed(
        context,
        AppRoutes.dashboard,
        arguments: passenger,
      );
    }
  }
  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {
      final response = await AuthService.login(
        aadhar: aadharController.text.trim(),
        password: passwordController.text,
      );

      if (!mounted) return;

      final passenger = Map<String, dynamic>.from(response["passenger"]);
      final prefs = await SharedPreferences.getInstance();

      final passengerId = passenger['passengerId']?.toString() ?? '';

      if (passengerId.isEmpty) {
        throw Exception('Passenger ID was not received from the server');
      }

      await prefs.setString('passengerId', passengerId);
      await prefs.setString('passengerData', jsonEncode(passenger));
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.dashboard,
        arguments: passenger,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst("Exception: ", ""),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    aadharController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Widget buildLoginForm() {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "Welcome Back!",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text("Login to continue your journey."),

          const SizedBox(height: 30),

          AuthTextField(
            controller: aadharController,
            label: "Aadhaar Number",
            icon: Icons.badge_outlined,
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Aadhaar number is required";
              }

              if (!RegExp(r'^\d{12}$').hasMatch(value)) {
                return "Enter a valid 12-digit number";
              }

              return null;
            },
          ),

          const SizedBox(height: 18),

          AuthTextField(
            controller: passwordController,
            label: "Password",
            icon: Icons.lock_outline,
            obscureText: !isPasswordVisible,
            suffixIcon: IconButton(
              onPressed: () {
                setState(() {
                  isPasswordVisible = !isPasswordVisible;
                });
              },
              icon: Icon(
                isPasswordVisible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Password is required";
              }

              return null;
            },
          ),

          const SizedBox(height: 12),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                // Password reset will be implemented later.
              },
              child: const Text("Forgot Password?"),
            ),
          ),

          const SizedBox(height: 15),

          ElevatedButton(
            onPressed: isLoading ? null : login,
            child: const Text("Login"),
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Don't have an account?"),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.register,
                  );
                },
                child: const Text("Register"),
              ),
            ],
          ),

          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ManagementLoginScreen(),
                ),
              );
            },
            icon: const Icon(Icons.business_outlined),
            label: const Text('Owner / Driver Login'),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: isDesktop
                  ? DesktopLogin(
                form: buildLoginForm(),
              )
                  : MobileLogin(
                form: buildLoginForm(),
              ),
            ),

            if (isLoading)
              Positioned.fill(
                child: WayGoLoadingOverlay(
                  isLoading: true,
                  message: "Signing in...",
                  child: const SizedBox.expand(),
                ),
              ),
          ],
        ),
      ),
    );
  }

}