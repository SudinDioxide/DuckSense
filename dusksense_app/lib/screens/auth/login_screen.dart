import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';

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

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo & Header
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryTeal, AppTheme.primaryEmerald],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryTeal.withOpacity(0.35),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.egg_rounded, size: 48, color: Colors.white),
                ),
                const SizedBox(height: 20),
                const Text(
                  'DuskSense IoT',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.darkTextPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Intelligent Duck Coop Monitoring & Infaq Distribution System',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.darkTextSecondary,
                  ),
                ),
                const SizedBox(height: 32),

                // Card Container
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: AppTheme.darkCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.darkCardBorder),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Select User Access Role',
                          style: TextStyle(
                            color: AppTheme.darkTextPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Role Selector Tabs
                        Row(
                          children: [
                            Expanded(
                              child: _buildRoleSelectorTab(
                                title: 'Farm Manager',
                                subtitle: 'Full Admin & Sales',
                                icon: Icons.admin_panel_settings_rounded,
                                role: UserRole.farmManager,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildRoleSelectorTab(
                                title: 'Caretaker',
                                subtitle: 'Egg Logging & Ops',
                                icon: Icons.engineering_rounded,
                                role: UserRole.caretaker,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Email Field
                        TextFormField(
                          controller: _emailController,
                          style: const TextStyle(color: AppTheme.darkTextPrimary),
                          decoration: InputDecoration(
                            labelText: 'Email Address',
                            labelStyle: const TextStyle(color: AppTheme.darkTextSecondary),
                            prefixIcon: const Icon(Icons.email_outlined, color: AppTheme.darkTextSecondary),
                            filled: true,
                            fillColor: AppTheme.darkBg,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppTheme.darkCardBorder),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppTheme.darkCardBorder),
                            ),
                          ),
                          validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null,
                        ),
                        const SizedBox(height: 16),

                        // Password Field
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          style: const TextStyle(color: AppTheme.darkTextPrimary),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            labelStyle: const TextStyle(color: AppTheme.darkTextSecondary),
                            prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppTheme.darkTextSecondary),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                color: AppTheme.darkTextMuted,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            filled: true,
                            fillColor: AppTheme.darkBg,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppTheme.darkCardBorder),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppTheme.darkCardBorder),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Sign In Button
                        ElevatedButton(
                          onPressed: auth.isLoading
                              ? null
                              : () {
                                  if (_formKey.currentState!.validate()) {
                                    auth.signInWithEmailPassword(
                                      _emailController.text.trim(),
                                      _passwordController.text,
                                      _selectedRole,
                                    );
                                  }
                                },
                          child: auth.isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : Text('Sign In as ${_selectedRole == UserRole.farmManager ? "Farm Manager" : "Caretaker"}'),
                        ),

                        const SizedBox(height: 20),
                        const Row(
                          children: [
                            Expanded(child: Divider(color: AppTheme.darkCardBorder)),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Text('OR QUICK DEMO ACCESS', style: TextStyle(color: AppTheme.darkTextMuted, fontSize: 11)),
                            ),
                            Expanded(child: Divider(color: AppTheme.darkCardBorder)),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Quick 1-Click Login Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.verified_user_rounded, size: 16, color: AppTheme.primaryTeal),
                                label: const Text('Demo Manager', style: TextStyle(fontSize: 12, color: AppTheme.primaryTeal)),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: AppTheme.primaryTeal),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                onPressed: () => auth.loginAsRole(UserRole.farmManager),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.badge_outlined, size: 16, color: AppTheme.accentAmber),
                                label: const Text('Demo Caretaker', style: TextStyle(fontSize: 12, color: AppTheme.accentAmber)),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: AppTheme.accentAmber),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                onPressed: () => auth.loginAsRole(UserRole.caretaker),
                              ),
                            ),
                          ],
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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryTeal.withOpacity(0.15) : AppTheme.darkBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryTeal : AppTheme.darkCardBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primaryTeal : AppTheme.darkTextMuted,
              size: 22,
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? AppTheme.darkTextPrimary : AppTheme.darkTextSecondary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppTheme.darkTextMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
