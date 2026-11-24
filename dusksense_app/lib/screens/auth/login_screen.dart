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
                                      const SizedBox(height: 14),

                                      // Register New Account Option
                                      Center(
                                        child: TextButton.icon(
                                          icon: const Icon(Icons.person_add_rounded, size: 15, color: AppTheme.duckYellow),
                                          label: const Text(
                                            "Don't have an account? Create Account",
                                            style: TextStyle(color: AppTheme.duckYellow, fontSize: 12, fontWeight: FontWeight.w700),
                                          ),
                                          onPressed: () => _showCreateAccountDialog(context, auth),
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

  void _showCreateAccountDialog(BuildContext context, AuthProvider auth) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    UserRole regRole = _selectedRole;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          backgroundColor: const Color(0xFF141C2B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.duckYellow.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.person_add_rounded, color: AppTheme.duckYellow, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'Enroll New Account',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Account profiles are stored in Cloud Firestore & authenticated via Firebase.',
                      style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 11),
                    ),
                    const SizedBox(height: 14),
                    // Role picker
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Farm Manager'),
                            selected: regRole == UserRole.farmManager,
                            selectedColor: AppTheme.duckYellow.withValues(alpha: 0.25),
                            side: BorderSide(color: regRole == UserRole.farmManager ? AppTheme.duckYellow : AppTheme.darkCardBorder),
                            onSelected: (val) => setModalState(() => regRole = UserRole.farmManager),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Caretaker'),
                            selected: regRole == UserRole.caretaker,
                            selectedColor: AppTheme.duckYellow.withValues(alpha: 0.25),
                            side: BorderSide(color: regRole == UserRole.caretaker ? AppTheme.duckYellow : AppTheme.darkCardBorder),
                            onSelected: (val) => setModalState(() => regRole = UserRole.caretaker),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nameCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.badge_outlined, size: 18)),
                      validator: (v) => v == null || v.trim().isEmpty ? 'Enter full name' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: emailCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined, size: 18)),
                      validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: passCtrl,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_outline, size: 18)),
                      validator: (v) => v == null || v.length < 6 ? 'Password must be at least 6 characters' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: phoneCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: const InputDecoration(labelText: 'Phone Number (optional)', prefixIcon: Icon(Icons.phone_outlined, size: 18)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: AppTheme.darkTextMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.duckYellow,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  try {
                    await auth.registerNewAccount(
                      email: emailCtrl.text.trim(),
                      password: passCtrl.text,
                      displayName: nameCtrl.text.trim(),
                      role: regRole,
                      phone: phoneCtrl.text.trim(),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Account registered and saved in Cloud Firestore! Welcome to DuskSense.'),
                          backgroundColor: AppTheme.primaryEmerald,
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.toString().replaceAll('Exception: ', '')),
                          backgroundColor: AppTheme.dangerRose,
                        ),
                      );
                    }
                  }
                }
              },
              child: const Text('Create & Sign In', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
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
