import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  UserRole _selectedRole = UserRole.farmManager;
  final _emailController = TextEditingController(text: 'manager@dusksense.org');
  final _passwordController = TextEditingController(text: 'dusksense2026');
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = constraints.maxWidth > constraints.maxHeight;
        final bgAsset = isLandscape
            ? 'assets/images/login_bg_landscape.png'
            : 'assets/images/login_bg_portrait.png';

        return Scaffold(
          backgroundColor: const Color(0xFF0F172A),
          body: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Duck & Pond Background Image
              Image.asset(
                bgAsset,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                alignment: isLandscape ? Alignment.center : const Alignment(0, -0.2),
              ),

              // 2. Subtle Dark Scrim / Vignette Gradient (allows artwork to show while ensuring high contrast for form)
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.25),
                      const Color(0xFF0B111E).withValues(alpha: 0.55),
                      const Color(0xFF070B14).withValues(alpha: 0.75),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),

              // 3. Foreground Glassmorphism Login Container
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // DuckSense Logo Header Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.duckYellow.withValues(alpha: 0.4),
                                  blurRadius: 24,
                                  spreadRadius: 2,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/images/logo.png',
                              height: 46,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) => const AppLogo(height: 46),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                            ),
                            child: const Text(
                              'Intelligent Duck Coop Monitoring & Infaq System',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),

                          // Frosted Glassmorphism Login Card
                          ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                              child: Container(
                                padding: const EdgeInsets.all(26),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF141C2B).withValues(alpha: 0.82),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.45),
                                      blurRadius: 28,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      const Text(
                                        'Select User Role',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 10),

                                      // Role Selector Tabs (Glass pills)
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _buildRoleSelectorTab(
                                              title: 'Farm Manager',
                                              subtitle: 'Admin & Oversight',
                                              icon: Icons.admin_panel_settings_rounded,
                                              role: UserRole.farmManager,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: _buildRoleSelectorTab(
                                              title: 'Caretaker',
                                              subtitle: 'Coop Operations',
                                              icon: Icons.person_rounded,
                                              role: UserRole.caretaker,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 18),

                                      // Email Field (Semi-transparent background)
                                      TextFormField(
                                        controller: _emailController,
                                        style: const TextStyle(color: Colors.white, fontSize: 13),
                                        decoration: InputDecoration(
                                          labelText: 'Email Address',
                                          labelStyle: const TextStyle(color: Colors.white70, fontSize: 12),
                                          prefixIcon: const Icon(Icons.email_outlined, color: AppTheme.duckYellow, size: 18),
                                          filled: true,
                                          fillColor: Colors.black.withValues(alpha: 0.35),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(14),
                                            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(14),
                                            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(14),
                                            borderSide: const BorderSide(color: AppTheme.duckYellow, width: 1.5),
                                          ),
                                        ),
                                        validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null,
                                      ),
                                      const SizedBox(height: 14),

                                      // Password Field (Semi-transparent background)
                                      TextFormField(
                                        controller: _passwordController,
                                        obscureText: _obscurePassword,
                                        style: const TextStyle(color: Colors.white, fontSize: 13),
                                        validator: (v) => v == null || v.isEmpty ? 'Enter your password' : null,
                                        decoration: InputDecoration(
                                          labelText: 'Password',
                                          labelStyle: const TextStyle(color: Colors.white70, fontSize: 12),
                                          prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppTheme.duckYellow, size: 18),
                                          suffixIcon: IconButton(
                                            icon: Icon(
                                              _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                              color: Colors.white54,
                                              size: 18,
                                            ),
                                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                          ),
                                          filled: true,
                                          fillColor: Colors.black.withValues(alpha: 0.35),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(14),
                                            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(14),
                                            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(14),
                                            borderSide: const BorderSide(color: AppTheme.duckYellow, width: 1.5),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 20),

                                      // Sign In Button
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.duckYellow,
                                          foregroundColor: Colors.black,
                                          elevation: 4,
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                        ),
                                        onPressed: auth.isLoading
                                            ? null
                                            : () async {
                                                if (_formKey.currentState!.validate()) {
                                                  try {
                                                    await auth.signInWithEmailPassword(
                                                      _emailController.text.trim(),
                                                      _passwordController.text,
                                                      _selectedRole,
                                                    );
                                                  } catch (e) {
                                                    if (context.mounted) {
                                                      final errorMsg = auth.errorMessage ?? e.toString().replaceAll('Exception: ', '');
                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                        SnackBar(
                                                          backgroundColor: AppTheme.dangerRose,
                                                          content: Row(
                                                            children: [
                                                              const Icon(Icons.error_outline_rounded, color: Colors.white, size: 18),
                                                              const SizedBox(width: 10),
                                                              Expanded(
                                                                child: Text(
                                                                  errorMsg,
                                                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          behavior: SnackBarBehavior.floating,
                                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                          duration: const Duration(seconds: 4),
                                                        ),
                                                      );
                                                    }
                                                  }
                                                }
                                              },
                                        child: auth.isLoading
                                            ? const SizedBox(
                                                height: 20,
                                                width: 20,
                                                child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                                              )
                                            : Text(
                                                'Sign In as ${_selectedRole == UserRole.farmManager ? "Farm Manager" : "Caretaker"}',
                                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                                              ),
                                      ),
                                      const SizedBox(height: 16),

                                      // Manager Authorization Guard Notice
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.verified_user_outlined,
                                            size: 13,
                                            color: AppTheme.darkTextMuted.withValues(alpha: 0.8),
                                          ),
                                          const SizedBox(width: 6),
                                          const Text(
                                            'Only Farm Managers can provision staff accounts',
                                            style: TextStyle(
                                              color: AppTheme.darkTextMuted,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRoleSelectorTab({
    required String title,
    required String subtitle,
    required IconData icon,
    required UserRole role,
  }) {
    final isSelected = _selectedRole == role;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedRole = role;
          if (role == UserRole.farmManager) {
            _emailController.text = 'manager@dusksense.org';
          } else {
            _emailController.text = 'caretaker@dusksense.org';
          }
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.duckYellow.withValues(alpha: 0.2)
              : Colors.black.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.duckYellow : Colors.white.withValues(alpha: 0.15),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.duckYellow : Colors.white60,
              size: 20,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: isSelected ? AppTheme.duckYellow : Colors.white38,
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
