import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';

class StaffManagementScreen extends StatefulWidget {
  final bool openRegisterImmediately;
  const StaffManagementScreen({super.key, this.openRegisterImmediately = false});

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  String _searchQuery = '';
  UserRole? _filterRole;

  @override
  void initState() {
    super.initState();
    if (widget.openRegisterImmediately) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showRegisterStaffDialog(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isManager = auth.isFarmManager;

    // Security Gate: Non-managers cannot access
    if (!isManager) {
      return Scaffold(
        backgroundColor: AppTheme.darkBg,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.dangerRose.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.dangerRose.withValues(alpha: 0.4)),
                  ),
                  child: const Icon(Icons.gpp_bad_rounded, size: 64, color: AppTheme.dangerRose),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Farm Manager Authorization Required',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.darkTextPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Only authenticated Farm Managers (Admins) are authorized to register new employees and update staff biodata or credentials.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.darkTextMuted,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Return to Dashboard'),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final staffList = auth.staffList.where((u) {
      final matchesSearch = u.displayName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          u.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (u.staffId?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
      final matchesRole = _filterRole == null || u.role == _filterRole;
      return matchesSearch && matchesRole;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header Hero Card (Unified Theme)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E283C), Color(0xFF141A27)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF26334D)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 780;
                  final titleSection = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.duckYellow, AppTheme.duckYellowDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.duckYellow.withValues(alpha: 0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(Icons.people_alt_rounded, color: Colors.black87, size: 22),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Staff & Employee Directory',
                              style: TextStyle(
                                color: AppTheme.darkTextPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppTheme.duckYellow.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppTheme.duckYellow.withValues(alpha: 0.4)),
                                  ),
                                  child: Text(
                                    '${staffList.length} Active',
                                    style: const TextStyle(
                                      color: AppTheme.duckYellow,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const Text(
                                  'RBAC & Cloud Firestore',
                                  style: TextStyle(
                                    color: AppTheme.darkTextSecondary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );

                  final actions = Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.person_add_rounded, size: 15),
                        label: const Text('Register Staff', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.duckYellow,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _showRegisterStaffDialog(context),
                      ),
                    ],
                  );

                  if (isWide) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        titleSection,
                        actions,
                      ],
                    );
                  } else {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        titleSection,
                        const SizedBox(height: 12),
                        actions,
                      ],
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 18),

            // Search & Filter Row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search by name, ID or email...',
                      hintStyle: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 13),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.darkTextMuted, size: 18),
                      filled: true,
                      fillColor: const Color(0xFF161E2E),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF26334D)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF26334D)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButtonHideUnderline(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161E2E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF26334D)),
                    ),
                    child: DropdownButton<UserRole?>(
                      value: _filterRole,
                      dropdownColor: const Color(0xFF161E2E),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      hint: const Text('All Roles', style: TextStyle(color: AppTheme.darkTextMuted, fontSize: 12)),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('All Roles')),
                        DropdownMenuItem(value: UserRole.farmManager, child: Text('Managers')),
                        DropdownMenuItem(value: UserRole.caretaker, child: Text('Caretakers')),
                      ],
                      onChanged: (val) => setState(() => _filterRole = val),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Staff Count Badge
            Text(
              'Enrolled Employees (${staffList.length})',
              style: const TextStyle(
                color: AppTheme.duckYellow,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 10),

            // Staff List Cards
            if (staffList.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF161E2E),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF26334D)),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.people_outline_rounded, size: 40, color: AppTheme.darkTextMuted),
                    SizedBox(height: 8),
                    Text(
                      'No matching employees found.',
                      style: TextStyle(color: AppTheme.darkTextMuted, fontSize: 13),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: staffList.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final staff = staffList[index];
                  return _buildStaffCard(context, staff, auth);
                },
              ),
            const SizedBox(height: 80), // Padding for FAB
          ],
        ),
      ),
    );
  }

  Widget _buildStaffCard(BuildContext context, AppUser staff, AuthProvider auth) {
    final isCurrentUser = staff.uid == auth.currentUser?.uid;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161E2E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: staff.isManager
              ? AppTheme.primaryTeal.withValues(alpha: 0.5)
              : AppTheme.duckYellow.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Avatar + Name + Role Badge
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: staff.isManager
                        ? [AppTheme.primaryTeal, const Color(0xFF0F766E)]
                        : [AppTheme.duckYellow, AppTheme.duckYellowDark],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    staff.isManager ? Icons.admin_panel_settings_rounded : Icons.person_rounded,
                    color: Colors.black87,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            staff.displayName,
                            style: const TextStyle(
                              color: AppTheme.darkTextPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (isCurrentUser) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryEmerald.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'YOU',
                              style: TextStyle(
                                color: AppTheme.primaryEmerald,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          staff.staffId ?? 'DS-STF',
                          style: const TextStyle(
                            color: AppTheme.darkTextMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '• ${staff.assignedCoopId ?? "Coop Alpha"}',
                          style: const TextStyle(
                            color: AppTheme.darkTextSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (staff.isManager ? AppTheme.primaryTeal : AppTheme.duckYellow).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: (staff.isManager ? AppTheme.primaryTeal : AppTheme.duckYellow).withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  staff.roleDisplayName,
                  style: TextStyle(
                    color: staff.isManager ? AppTheme.primaryTeal : AppTheme.duckYellow,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFF26334D), height: 1),
          const SizedBox(height: 10),

          // Contact Details
          Row(
            children: [
              const Icon(Icons.email_outlined, size: 14, color: AppTheme.darkTextMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  staff.email,
                  style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12),
                ),
              ),
              if (staff.phone?.isNotEmpty == true) ...[
                const Icon(Icons.phone_outlined, size: 14, color: AppTheme.primaryEmerald),
                const SizedBox(width: 4),
                Text(
                  staff.phone!,
                  style: const TextStyle(color: AppTheme.primaryEmerald, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ],
          ),

          // Biodata Notes
          if (staff.biodata?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF26334D)),
              ),
              child: Text(
                staff.biodata!,
                style: const TextStyle(
                  color: AppTheme.darkTextSecondary,
                  fontSize: 11,
                  height: 1.4,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),

          // Action Buttons: Edit & Delete
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.edit_note_rounded, size: 16, color: AppTheme.duckYellow),
                label: const Text('Edit Biodata & Password', style: TextStyle(fontSize: 12, color: AppTheme.duckYellow)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.duckYellow),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _showEditStaffDialog(context, staff),
              ),
              if (!isCurrentUser) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppTheme.dangerRose),
                  tooltip: 'Delete Staff Record',
                  onPressed: () => _confirmDeleteStaff(context, staff, auth),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // Dialog: Register New Employee
  void _showRegisterStaffDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final biodataCtrl = TextEditingController();
    final staffIdCtrl = TextEditingController();
    UserRole selectedRole = UserRole.caretaker;
    String selectedCoop = 'coop_alpha';
    bool obscurePass = true;

    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: const Color(0xFF141A27),
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFF26334D)),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: StatefulBuilder(
              builder: (context, setModalState) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.person_add_alt_1_rounded, color: AppTheme.duckYellow, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Register New Employee',
                                style: TextStyle(
                                  color: AppTheme.darkTextPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, color: AppTheme.darkTextMuted),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Name Field
                      TextFormField(
                        controller: nameCtrl,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: _inputDecoration('Full Name / Username', Icons.person_outline),
                        validator: (v) => v?.trim().isEmpty == true ? 'Enter full name' : null,
                      ),
                      const SizedBox(height: 12),

                      // Email Field
                      TextFormField(
                        controller: emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: _inputDecoration('Email Address', Icons.email_outlined),
                        validator: (v) => v?.contains('@') != true ? 'Enter a valid email' : null,
                      ),
                      const SizedBox(height: 12),

                      // Password Field
                      TextFormField(
                        controller: passCtrl,
                        obscureText: obscurePass,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: InputDecoration(
                          labelText: 'Initial Password',
                          labelStyle: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 13),
                          prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppTheme.duckYellow, size: 18),
                          suffixIcon: IconButton(
                            icon: Icon(obscurePass ? Icons.visibility_off : Icons.visibility, color: AppTheme.darkTextMuted, size: 18),
                            onPressed: () => setModalState(() => obscurePass = !obscurePass),
                          ),
                          filled: true,
                          fillColor: const Color(0xFF1E283C),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (v) => (v?.length ?? 0) < 6 ? 'Password must be at least 6 characters' : null,
                      ),
                      const SizedBox(height: 12),

                      // Phone Field
                      TextFormField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: _inputDecoration('Phone Number (+60...)', Icons.phone_outlined),
                        validator: (v) => v?.trim().isEmpty == true ? 'Enter phone number' : null,
                      ),
                      const SizedBox(height: 12),

                      // Role Selector
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => setModalState(() => selectedRole = UserRole.caretaker),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: selectedRole == UserRole.caretaker
                                      ? AppTheme.duckYellow.withValues(alpha: 0.2)
                                      : const Color(0xFF1E283C),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selectedRole == UserRole.caretaker ? AppTheme.duckYellow : const Color(0xFF26334D),
                                  ),
                                ),
                                child: const Column(
                                  children: [
                                    Icon(Icons.engineering_rounded, color: AppTheme.duckYellow, size: 20),
                                    SizedBox(height: 4),
                                    Text('Caretaker Staff', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: InkWell(
                              onTap: () => setModalState(() => selectedRole = UserRole.farmManager),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: selectedRole == UserRole.farmManager
                                      ? AppTheme.primaryTeal.withValues(alpha: 0.2)
                                      : const Color(0xFF1E283C),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selectedRole == UserRole.farmManager ? AppTheme.primaryTeal : const Color(0xFF26334D),
                                  ),
                                ),
                                child: const Column(
                                  children: [
                                    Icon(Icons.admin_panel_settings_rounded, color: AppTheme.primaryTeal, size: 20),
                                    SizedBox(height: 4),
                                    Text('Farm Manager', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Biodata Notes
                      TextFormField(
                        controller: biodataCtrl,
                        maxLines: 2,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: _inputDecoration('Staff Biodata & Responsibilities', Icons.notes_rounded),
                      ),
                      const SizedBox(height: 18),

                      // Submit Button
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.duckYellow,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            try {
                              await context.read<AuthProvider>().registerStaff(
                                email: emailCtrl.text,
                                password: passCtrl.text,
                                displayName: nameCtrl.text,
                                role: selectedRole,
                                phone: phoneCtrl.text,
                                biodata: biodataCtrl.text,
                                assignedCoopId: selectedCoop,
                                staffId: staffIdCtrl.text,
                              );
                              if (ctx.mounted) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    backgroundColor: AppTheme.primaryEmerald,
                                    content: Text('Staff enrolled successfully.'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (ctx.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: AppTheme.dangerRose,
                                    content: Text(e.toString().replaceAll('Exception: ', '')),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            }
                          }
                        },
                        child: const Text('Confirm & Enroll Staff', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
            ),
          ),
        );
      },
    );
  }

  // Dialog: Edit Staff Biodata & Password
  void _showEditStaffDialog(BuildContext context, AppUser staff) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: staff.displayName);
    final phoneCtrl = TextEditingController(text: staff.phone ?? '');
    final biodataCtrl = TextEditingController(text: staff.biodata ?? '');
    final staffIdCtrl = TextEditingController(text: staff.staffId ?? '');
    final newPassCtrl = TextEditingController();
    UserRole selectedRole = staff.role;
    String selectedCoop = staff.assignedCoopId ?? 'coop_alpha';
    bool obscurePass = true;

    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: const Color(0xFF141A27),
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFF26334D)),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: StatefulBuilder(
              builder: (context, setModalState) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Edit ${staff.displayName}',
                            style: const TextStyle(
                              color: AppTheme.darkTextPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, color: AppTheme.darkTextMuted),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: nameCtrl,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: _inputDecoration('Full Name / Username', Icons.person_outline),
                        validator: (v) => v?.trim().isEmpty == true ? 'Enter full name' : null,
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: _inputDecoration('Phone Number', Icons.phone_outlined),
                      ),
                      const SizedBox(height: 12),

                      // Reset Password Field (Optional)
                      TextFormField(
                        controller: newPassCtrl,
                        obscureText: obscurePass,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: InputDecoration(
                          labelText: 'Reset Password (leave empty to keep current)',
                          labelStyle: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 12),
                          prefixIcon: const Icon(Icons.lock_reset_rounded, color: AppTheme.duckYellow, size: 18),
                          suffixIcon: IconButton(
                            icon: Icon(obscurePass ? Icons.visibility_off : Icons.visibility, color: AppTheme.darkTextMuted, size: 18),
                            onPressed: () => setModalState(() => obscurePass = !obscurePass),
                          ),
                          filled: true,
                          fillColor: const Color(0xFF1E283C),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: biodataCtrl,
                        maxLines: 2,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: _inputDecoration('Biodata & Coop Responsibilities', Icons.notes_rounded),
                      ),
                      const SizedBox(height: 18),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.duckYellow,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            try {
                              await context.read<AuthProvider>().updateStaffBiodata(
                                uid: staff.uid,
                                displayName: nameCtrl.text,
                                phone: phoneCtrl.text,
                                biodata: biodataCtrl.text,
                                assignedCoopId: selectedCoop,
                                role: selectedRole,
                                staffId: staffIdCtrl.text,
                                newPassword: newPassCtrl.text.isNotEmpty ? newPassCtrl.text : null,
                              );
                              if (ctx.mounted) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    backgroundColor: AppTheme.primaryEmerald,
                                    content: Text('Employee biodata and credentials updated.'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (ctx.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: AppTheme.dangerRose,
                                    content: Text(e.toString().replaceAll('Exception: ', '')),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            }
                          }
                        },
                        child: const Text('Save Changes', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
            ),
          ),
        );
      },
    );
  }

  void _confirmDeleteStaff(BuildContext context, AppUser staff, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF161E2E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text('Remove ${staff.displayName}?', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          content: Text(
            'Are you sure you want to delete ${staff.displayName} (${staff.email}) from the farm directory? This will revoke their access to the DuskSense platform.',
            style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: AppTheme.darkTextMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerRose),
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await auth.deleteStaff(staff.uid);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppTheme.primaryEmerald,
                        content: Text('${staff.displayName} was removed from the directory.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppTheme.dangerRose,
                        content: Text(e.toString().replaceAll('Exception: ', '')),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                }
              },
              child: const Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
            ),
          ],
        );
      },
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 13),
      prefixIcon: Icon(icon, color: AppTheme.duckYellow, size: 18),
      filled: true,
      fillColor: const Color(0xFF1E283C),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF26334D))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF26334D))),
    );
  }
}
