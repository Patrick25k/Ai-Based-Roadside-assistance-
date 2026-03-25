import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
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
              final stats = snapshot.data ?? {'totalUsers': 0, 'drivers': 0, 'mechanics': 0, 'totalRequests': 0};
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
                ],
              );
            }
          ),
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
          GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.analytics_outlined,
                      size: 48, color: AppTheme.textMuted),
                  const SizedBox(height: 16),
                  Text(
                    'Activity logs will appear here',
                    style: GoogleFonts.inter(
                        color: AppTheme.textMuted, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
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
                    _buildRoleFilterChip('All', Icons.people, true),
                    _buildRoleFilterChip(
                        'Drivers', Icons.directions_car, false),
                    _buildRoleFilterChip('Mechanics', Icons.build, false),
                    _buildRoleFilterChip(
                        'Admins', Icons.admin_panel_settings, false),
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
              final users = snapshot.data ?? [];
              if (users.isEmpty) {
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

  Widget _buildRoleFilterChip(
      String label, IconData icon, bool isSelected) {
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
        onSelected: (_) {},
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
          _buildSettingsItem(Icons.notifications, 'Notifications'),
          _buildSettingsItem(Icons.security, 'Security'),
          _buildSettingsItem(Icons.analytics, 'Analytics Config'),
          _buildSettingsItem(Icons.sms, 'SMS Gateway Config'),
          _buildSettingsItem(Icons.map, 'Map Configuration'),
          _buildSettingsItem(Icons.info, 'About'),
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

  Widget _buildSettingsItem(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ListTile(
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
