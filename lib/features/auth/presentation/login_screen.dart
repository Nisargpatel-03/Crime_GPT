import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../domain/auth_model.dart';
import 'auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  UserRole _selectedRole = UserRole.officer;
  bool _rememberMe = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final success = await ref
          .read(authProvider.notifier)
          .login(
            _emailController.text.trim(),
            _passwordController.text,
            _selectedRole,
            _rememberMe,
          );
      if (success) {
        if (mounted) {
          context.go('/dashboard');
        }
      } else {
        if (mounted) {
          final error = ref.read(authProvider).errorMessage;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                error ?? 'Login failed. Please verify credentials.',
              ),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  void _showForgotPasswordDialog() {
    final emailForgotController = TextEditingController(
      text: _emailController.text,
    );
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.darkCard,
          title: const Text(
            'Reset Password',
            style: TextStyle(color: AppColors.textWhite),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter your registered email address and we will send a password reset link.',
                style: TextStyle(color: AppColors.textLight, fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailForgotController,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textLight),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final email = emailForgotController.text.trim();
                if (email.isNotEmpty) {
                  Navigator.pop(context);
                  final success = await ref
                      .read(authProvider.notifier)
                      .resetPassword(email);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? 'Password reset email sent successfully.'
                              : 'Failed to send reset email.',
                        ),
                        backgroundColor: success
                            ? AppColors.closedStatus
                            : Colors.redAccent,
                      ),
                    );
                  }
                }
              },
              child: const Text('Send Reset Link'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 800;

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: isDesktop ? 900 : double.infinity,
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Cyber security graphical side card for larger screens
                if (isDesktop) ...[
                  Expanded(
                    child: Container(
                      height: 520,
                      decoration: BoxDecoration(
                        color: AppColors.darkCard,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          bottomLeft: Radius.circular(16),
                        ),
                        border: Border.all(color: AppColors.borderDark),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.security,
                            color: AppColors.primaryTeal,
                            size: 84,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'CRIMEGPT',
                            style: TextStyle(
                              color: AppColors.textWhite,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2.0,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24.0),
                            child: Text(
                              'AI-Powered Crime Documentation & Legal Intelligence Portal',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textLight,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                          // Key Features lists
                          _buildFeatureBullet('AI-Powered FIR Summarization'),
                          _buildFeatureBullet(
                            'Automatic Legal Section Matches (IPC/BNS)',
                          ),
                          _buildFeatureBullet(
                            'Smart Case Timeline & Entity Extraction',
                          ),
                          _buildFeatureBullet(
                            'Secure Role-Based Access Control',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                // Active Form Side
                Container(
                  width: isDesktop ? 450 : double.infinity,
                  height: 520,
                  decoration: BoxDecoration(
                    color: isDesktop
                        ? AppColors.darkCardSecondary
                        : AppColors.darkCard,
                    borderRadius: isDesktop
                        ? const BorderRadius.only(
                            topRight: Radius.circular(16),
                            bottomRight: Radius.circular(16),
                          )
                        : BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderDark),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 24,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Welcome Back',
                          style: TextStyle(
                            color: AppColors.textWhite,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Sign in to secure terminal',
                          style: TextStyle(
                            color: AppColors.textLight,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),

                        // Role Selector Tabs
                        Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.darkBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      _selectedRole = UserRole.officer;
                                      _emailController.text =
                                          'officer@crimegpt.gov';
                                    });
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _selectedRole == UserRole.officer
                                          ? AppColors.primaryTeal.withOpacity(
                                              0.2,
                                            )
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(6),
                                      border: _selectedRole == UserRole.officer
                                          ? Border.all(
                                              color: AppColors.primaryTeal,
                                              width: 0.5,
                                            )
                                          : null,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Officer',
                                      style: TextStyle(
                                        color: _selectedRole == UserRole.officer
                                            ? AppColors.primaryTeal
                                            : AppColors.textLight,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      _selectedRole = UserRole.admin;
                                      _emailController.text =
                                          'admin@crimegpt.gov';
                                    });
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _selectedRole == UserRole.admin
                                          ? AppColors.primaryTeal.withOpacity(
                                              0.2,
                                            )
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(6),
                                      border: _selectedRole == UserRole.admin
                                          ? Border.all(
                                              color: AppColors.primaryTeal,
                                              width: 0.5,
                                            )
                                          : null,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Admin',
                                      style: TextStyle(
                                        color: _selectedRole == UserRole.admin
                                            ? AppColors.primaryTeal
                                            : AppColors.textLight,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Officer ID / Email Input
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: AppColors.textWhite),
                          decoration: InputDecoration(
                            labelText: _selectedRole == UserRole.officer
                                ? 'Officer ID / Email'
                                : 'Admin ID / Email',
                            prefixIcon: const Icon(
                              Icons.badge_outlined,
                              color: AppColors.textLight,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Credentials email is required';
                            }
                            if (!value.contains('@')) {
                              return 'Enter a valid identifier';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Password Input
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          style: const TextStyle(color: AppColors.textWhite),
                          decoration: InputDecoration(
                            labelText: 'Access Password',
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              color: AppColors.textLight,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: AppColors.textLight,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Remember Me & Forgot Password row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    value: _rememberMe,
                                    onChanged: (val) {
                                      setState(() {
                                        _rememberMe = val ?? false;
                                      });
                                    },
                                    activeColor: AppColors.primaryTeal,
                                    checkColor: Colors.black,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Remember Me',
                                  style: TextStyle(
                                    color: AppColors.textLight,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: _showForgotPasswordDialog,
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                              ),
                              child: const Text(
                                'Forgot Password?',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Login Button
                        ElevatedButton(
                          onPressed: authState.isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryTeal,
                          ),
                          child: authState.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Authenticate Security Login'),
                        ),
                        const SizedBox(height: 20),

                        // Quick demo credentials assist box
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.darkBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppColors.borderDark,
                              width: 0.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'DEMO ACCESS KEYS (Any password):',
                                style: TextStyle(
                                  color: AppColors.primaryTeal,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _selectedRole == UserRole.officer
                                    ? 'Email: officer@crimegpt.gov'
                                    : 'Email: admin@crimegpt.gov',
                                style: const TextStyle(
                                  color: AppColors.textWhite,
                                  fontSize: 10,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureBullet(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 4.0),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: AppColors.primaryTeal,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.textLight, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
