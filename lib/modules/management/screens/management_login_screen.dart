
import 'package:flutter/material.dart';

import '../services/management_auth_service.dart';
import 'management_dashboard_screen.dart';

class ManagementLoginScreen extends StatefulWidget {
  const ManagementLoginScreen({super.key});

  @override
  State<ManagementLoginScreen> createState() =>
      _ManagementLoginScreenState();
}

class _ManagementLoginScreenState
    extends State<ManagementLoginScreen> {
  final _ownerEmailController = TextEditingController();
  final _ownerPasswordController = TextEditingController();

  final _driverEmailController = TextEditingController();
  final _driverPasswordController = TextEditingController();

  bool _ownerLoading = false;
  bool _driverLoading = false;

  @override
  void dispose() {
    _ownerEmailController.dispose();
    _ownerPasswordController.dispose();
    _driverEmailController.dispose();
    _driverPasswordController.dispose();
    super.dispose();
  }

  Future<void> _login(String role) async {
    final isOwner = role == 'owner';

    setState(() {
      if (isOwner) {
        _ownerLoading = true;
      } else {
        _driverLoading = true;
      }
    });

    try {
      final result = await ManagementAuthService.login(
        email: isOwner
            ? _ownerEmailController.text
            : _driverEmailController.text,
        password: isOwner
            ? _ownerPasswordController.text
            : _driverPasswordController.text,
        role: role,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ManagementDashboardScreen(
            role: result['role'] as String,
            account: result['account'] as Map<String, dynamic>,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      final message = e.toString().replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _ownerLoading = false;
          _driverLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 900;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 40 : 20,
              vertical: 28,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      tooltip: 'Back to passenger login',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'WAYGO',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Management Portal',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sign in to manage your buses, trips and staff.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _ManagementLoginCard(
                            title: 'Login as Owner',
                            subtitle:
                            'Manage buses, trips and your staff.',
                            icon: Icons.business_rounded,
                            emailController: _ownerEmailController,
                            passwordController: _ownerPasswordController,
                            loading: _ownerLoading,
                            onLogin: () => _login('owner'),
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: _ManagementLoginCard(
                            title: 'Login as Driver',
                            subtitle:
                            'Access your assigned bus and trips.',
                            icon: Icons.directions_bus_rounded,
                            emailController: _driverEmailController,
                            passwordController: _driverPasswordController,
                            loading: _driverLoading,
                            onLogin: () => _login('driver'),
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _ManagementLoginCard(
                          title: 'Login as Owner',
                          subtitle:
                          'Manage buses, trips and your staff.',
                          icon: Icons.business_rounded,
                          emailController: _ownerEmailController,
                          passwordController: _ownerPasswordController,
                          loading: _ownerLoading,
                          onLogin: () => _login('owner'),
                        ),
                        const SizedBox(height: 20),
                        _ManagementLoginCard(
                          title: 'Login as Driver',
                          subtitle:
                          'Access your assigned bus and trips.',
                          icon: Icons.directions_bus_rounded,
                          emailController: _driverEmailController,
                          passwordController: _driverPasswordController,
                          loading: _driverLoading,
                          onLogin: () => _login('driver'),
                        ),
                      ],
                    ),
                  const SizedBox(height: 28),
                  Text(
                    'WAYGO • Management Access',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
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

class _ManagementLoginCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool loading;
  final VoidCallback onLogin;

  const _ManagementLoginCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.emailController,
    required this.passwordController,
    required this.loading,
    required this.onLogin,
  });

  @override
  State<_ManagementLoginCard> createState() =>
      _ManagementLoginCardState();
}

class _ManagementLoginCardState extends State<_ManagementLoginCard> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                widget.icon,
                size: 36,
                color: colors.onSurface,
              ),
              const SizedBox(height: 16),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: widget.emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isEmpty) return 'Please enter your email';
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                      .hasMatch(email)) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: widget.passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) {
                  if (_formKey.currentState!.validate() &&
                      !widget.loading) {
                    widget.onLogin();
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: widget.loading
                      ? null
                      : () {
                    if (_formKey.currentState!.validate()) {
                      widget.onLogin();
                    }
                  },
                  child: widget.loading
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Text('Login'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
