import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/assistance_request_model.dart';
import '../../models/user_model.dart';
import '../../widgets/common_widgets.dart';

/// Admin dashboard with analytics and user management.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _currentIndex = 0;
  final TextEditingController _userSearchController = TextEditingController();
  /// 0 = all, 1 = drivers, 2 = mechanics, 3 = admins
  int _roleFilterIndex = 0;

  @override
  void dispose() {
    _userSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: SafeArea(
          child: _currentIndex == 0
              ? _buildOverviewTab()
              : _currentIndex == 1
                  ? _buildUsersTab()
                  : _buildSettingsTab(auth),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Admin Dashboard',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'System overview & analytics',
                    style: GoogleFonts.inter(
                        fontSize: 14, color: AppTheme.textMuted),
                  ),
                ],
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFFAB47BC)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.admin_panel_settings,
                    color: Colors.white, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Stats grid
          FutureBuilder<Map<String, int>>(
            future: FirestoreService().getDashboardStats(),
            builder: (context, snapshot) {
              final stats = snapshot.data ??
                  {
                    'totalUsers': 0,
                    'drivers': 0,
                    'mechanics': 0,
                    'totalRequests': 0,
                    'pendingApprovals': 0,
                  };
              return GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: [
                  StatCard(
                    title: 'Total Users',
                    value: '${stats['totalUsers']}',
                    icon: Icons.people_outline,
                    color: AppTheme.primaryColor,
                  ),
                  StatCard(
                    title: 'Drivers',
                    value: '${stats['drivers']}',
                    icon: Icons.directions_car,
                    color: AppTheme.successColor,
                  ),
                  StatCard(
                    title: 'Mechanics',
                    value: '${stats['mechanics']}',
                    icon: Icons.build,
                    color: AppTheme.accentColor,
                  ),
                  StatCard(
                    title: 'Requests',
                    value: '${stats['totalRequests']}',
                    icon: Icons.assignment,
                    color: AppTheme.warningColor,
                  ),
                  StatCard(
                    title: 'Pending apps',
                    value: '${stats['pendingApprovals'] ?? 0}',
                    icon: Icons.pending_actions,
                    color: const Color(0xFFFF9800),
                  ),
                ],
              );
            }
          ),
          const SizedBox(height: 24),

          Text(
            'Mechanic applications',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Approve or reject new mechanic registrations',
            style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 12),
          _buildMechanicApprovalsList(context),
          const SizedBox(height: 24),

          // System health
          Text(
            'System Health',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              children: [
                _buildHealthItem('Firebase Auth', 'Connected', true),
                const Divider(color: AppTheme.dividerDark),
                _buildHealthItem('Firestore DB', 'Connected', true),
                const Divider(color: AppTheme.dividerDark),
                _buildHealthItem('ML Model', 'Ready', true),
                const Divider(color: AppTheme.dividerDark),
                _buildHealthItem('SMS Gateway', 'Configured', true),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Recent activity
          Text(
            'Recent Activity',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          StreamBuilder<List<AssistanceRequest>>(
            stream: FirestoreService().streamAllRequests(limit: 12),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const GlassCard(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final reqs = snapshot.data ?? [];
              if (reqs.isEmpty) {
                return GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                  child: Center(
                    child: Text(
                      'No requests yet',
                      style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14),
                    ),
                  ),
                );
              }
              return Column(
                children: reqs.map((r) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.assignment_outlined,
                              color: AppTheme.warningColor, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  r.createdAt.toString().split('.')[0],
                                  style: GoogleFonts.inter(
                                    color: AppTheme.textMuted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            label: r.statusLabel,
                            color: _requestStatusColor(r.status),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMechanicApprovalsList(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final fs = FirestoreService();
    final adminUid = auth.currentUser?.uid ?? '';

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: fs.watchPendingApprovals(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return GlassCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Could not load mechanic applications',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${snapshot.error}',
                  style: GoogleFonts.inter(
                    color: AppTheme.textMuted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'If the error mentions a missing index, deploy indexes: '
                  'firebase deploy --only firestore:indexes',
                  style: GoogleFonts.inter(
                    color: AppTheme.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            child: Center(
              child: Text(
                'No pending mechanic applications',
                style: GoogleFonts.inter(
                  color: AppTheme.textMuted,
                  fontSize: 14,
                ),
              ),
            ),
          );
        }

        return Column(
          children: items.map((row) {
            final id = (row['id'] as String?) ??
                (row['mechanicId'] as String?) ??
                '';
            final name = row['displayName'] as String? ?? 'Unknown';
            final garage = row['garageName'] as String? ?? '';
            final spec = row['specialization'] as String? ?? '';
            final phone = row['phoneNumber'] as String? ?? '';
            final certUrl = row['rdbCertificateUrl'] as String?;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (garage.isNotEmpty)
                      Text(
                        garage,
                        style: GoogleFonts.inter(
                          color: AppTheme.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    Text(
                      '$spec · $phone',
                      style: GoogleFonts.inter(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    if (certUrl != null && certUrl.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final uri = Uri.tryParse(certUrl);
                            if (uri == null) return;
                            final ok = await launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            );
                            if (!ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Could not open certificate URL'),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.picture_as_pdf, size: 18),
                          label: const Text('View RDB certificate (PDF)'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primaryLight,
                            side: const BorderSide(color: AppTheme.primaryLight),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: GradientButton(
                            label: 'Approve',
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.successColor,
                                AppTheme.successColor.withValues(alpha: 0.85),
                              ],
                            ),
                            onPressed: adminUid.isEmpty
                                ? null
                                : () async {
                                    try {
                                      await fs.approveMechanic(id, adminUid);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text('Approved $name'),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text('Approve failed: $e'),
                                          ),
                                        );
                                      }
                                    }
                                  },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: adminUid.isEmpty
                                ? null
                                : () => _showRejectMechanicDialog(
                                      context,
                                      fs,
                                      id,
                                      name,
                                      adminUid,
                                    ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.errorColor,
                              side: const BorderSide(color: AppTheme.errorColor),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(
                              'Reject',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Future<void> _showRejectMechanicDialog(
    BuildContext context,
    FirestoreService fs,
    String mechanicId,
    String displayName,
    String adminUid,
  ) async {
    final reasonController = TextEditingController();
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Reject application'),
          content: TextField(
            controller: reasonController,
            decoration: const InputDecoration(
              labelText: 'Reason',
              hintText: 'Brief reason for rejection',
            ),
            maxLines: 3,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (reasonController.text.trim().isEmpty) return;
                Navigator.pop(ctx, true);
              },
              child: Text(
                'Reject',
                style: TextStyle(color: AppTheme.errorColor),
              ),
            ),
          ],
        ),
      );
      if (ok == true && reasonController.text.trim().isNotEmpty) {
        await fs.rejectMechanic(
          mechanicId: mechanicId,
          rejectionReason: reasonController.text.trim(),
          rejectedBy: adminUid,
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Rejected $displayName')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Reject failed: $e')),
        );
      }
    } finally {
      reasonController.dispose();
    }
  }

  Color _requestStatusColor(RequestStatus s) {
    switch (s) {
      case RequestStatus.pending:
        return AppTheme.warningColor;
      case RequestStatus.accepted:
        return AppTheme.successColor;
      case RequestStatus.inProgress:
        return AppTheme.primaryLight;
      case RequestStatus.completed:
        return AppTheme.successColor;
      case RequestStatus.cancelled:
        return AppTheme.errorColor;
    }
  }

  Widget _buildHealthItem(String name, String status, bool isHealthy) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name,
              style: GoogleFonts.inter(color: Colors.white, fontSize: 14)),
          StatusBadge(
            label: status,
            color: isHealthy ? AppTheme.successColor : AppTheme.errorColor,
            icon: isHealthy ? Icons.check_circle : Icons.error,
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'User Management',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Manage drivers, mechanics, and admins',
                style: GoogleFonts.inter(
                    fontSize: 14, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 24),

              // Search bar
              GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppTheme.textMuted),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _userSearchController,
                        onChanged: (_) => setState(() {}),
                        style: GoogleFonts.inter(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search users...',
                          hintStyle:
                              GoogleFonts.inter(color: AppTheme.textMuted),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Role filter
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildRoleFilterChip('All', Icons.people, 0),
                    _buildRoleFilterChip(
                        'Drivers', Icons.directions_car, 1),
                    _buildRoleFilterChip('Mechanics', Icons.build, 2),
                    _buildRoleFilterChip(
                        'Admins', Icons.admin_panel_settings, 3),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: StreamBuilder<List<AppUser>>(
            stream: FirestoreService().getAllUsers(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final allUsers = snapshot.data ?? [];
              final users = _filterUsersForAdmin(allUsers);
              if (allUsers.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_search, size: 48, color: AppTheme.textMuted),
                          const SizedBox(height: 16),
                          Text('No users registered yet', style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text('Users will appear here after registration', style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                );
              }
              if (users.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                    child: Center(
                      child: Text(
                        'No users match your search or filter',
                        style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14),
                      ),
                    ),
                  ),
                );
              }
              
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final u = users[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                u.displayName.isNotEmpty ? u.displayName[0].toUpperCase() : 'U', 
                                style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(u.displayName.isEmpty ? 'Unknown User' : u.displayName, 
                                    style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
                                Text(u.email, style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13)),
                              ],
                            ),
                          ),
                          StatusBadge(
                            label: u.role.name.toUpperCase(), 
                            color: u.role == UserRole.driver 
                                ? AppTheme.successColor 
                                : (u.role == UserRole.mechanic ? AppTheme.accentColor : AppTheme.errorColor),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  List<AppUser> _filterUsersForAdmin(List<AppUser> users) {
    final q = _userSearchController.text.trim().toLowerCase();
    return users.where((u) {
      if (_roleFilterIndex == 1 && u.role != UserRole.driver) return false;
      if (_roleFilterIndex == 2 && u.role != UserRole.mechanic) return false;
      if (_roleFilterIndex == 3 && u.role != UserRole.admin) return false;
      if (q.isEmpty) return true;
      return u.displayName.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q);
    }).toList();
  }

  Widget _buildRoleFilterChip(String label, IconData icon, int index) {
    final isSelected = _roleFilterIndex == index;
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 16,
                color:
                    isSelected ? Colors.white : AppTheme.textMuted),
            const SizedBox(width: 4),
            Text(label),
          ],
        ),
        selected: isSelected,
        selectedColor: AppTheme.primaryColor,
        backgroundColor: AppTheme.surfaceDark,
        labelStyle: GoogleFonts.inter(
          color: isSelected ? Colors.white : AppTheme.textMuted,
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
        onSelected: (_) => setState(() => _roleFilterIndex = index),
      ),
    );
  }

  Widget _buildSettingsTab(AuthService auth) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          _buildSettingsItem(
            Icons.notifications,
            'Notifications',
            onTap: () => _showSettingsMessage(
              'Notifications',
              'Admin alert preferences will be configured here.',
            ),
          ),
          _buildSettingsItem(
            Icons.security,
            'Security',
            onTap: () => _showSettingsMessage(
              'Security',
              'Session timeout and admin MFA can be configured here.',
            ),
          ),
          _buildSettingsItem(
            Icons.analytics,
            'Analytics config',
            onTap: () => _showSettingsMessage(
              'Analytics',
              'Export and dashboard integrations will be configured here.',
            ),
          ),
          _buildSettingsItem(
            Icons.sms,
            'SMS gateway',
            onTap: () => _showSettingsMessage(
              'SMS',
              'SMS provider credentials are managed in Firebase / backend.',
            ),
          ),
          _buildSettingsItem(
            Icons.map,
            'Map configuration',
            onTap: () => _showSettingsMessage(
              'Maps',
              'Ensure Maps SDK for Android is enabled and the API key in AndroidManifest matches your Google Cloud project.',
            ),
          ),
          _buildSettingsItem(
            Icons.info,
            'About',
            onTap: () => _showSettingsMessage(
              'Roadside Assist',
              'Admin console for approving mechanics and monitoring usage.',
            ),
          ),
          const SizedBox(height: 24),
          GlassCard(
            child: ListTile(
              leading: const Icon(Icons.logout, color: AppTheme.errorColor),
              title: Text('Sign Out',
                  style: GoogleFonts.inter(color: AppTheme.errorColor)),
              onTap: () async {
                await auth.signOut();
                if (mounted) {
                  Navigator.pushReplacementNamed(context, AppRoutes.login);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showSettingsMessage(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem(IconData icon, String label, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: AppTheme.primaryLight),
          title: Text(label,
              style: GoogleFonts.inter(color: Colors.white, fontSize: 15)),
          trailing:
              const Icon(Icons.chevron_right, color: AppTheme.textMuted),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgDarkSecondary,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: const Color(0xFF6C63FF),
        unselectedItemColor: AppTheme.textMuted,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded), label: 'Overview'),
          BottomNavigationBarItem(
              icon: Icon(Icons.people_rounded), label: 'Users'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings_rounded), label: 'Settings'),
        ],
      ),
    );
  }
}
