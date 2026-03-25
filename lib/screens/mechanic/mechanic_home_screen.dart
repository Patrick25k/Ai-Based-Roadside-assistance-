import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/assistance_request_model.dart';
import '../../widgets/common_widgets.dart';

/// Mechanic home screen with job queue and availability toggle.
class MechanicHomeScreen extends StatefulWidget {
  const MechanicHomeScreen({super.key});

  @override
  State<MechanicHomeScreen> createState() => _MechanicHomeScreenState();
}

class _MechanicHomeScreenState extends State<MechanicHomeScreen> {
  int _currentIndex = 0;
  bool _isAvailable = true;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUser;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: SafeArea(
          child: _currentIndex == 0
              ? _buildDashboard(user?.displayName ?? 'Mechanic')
              : _currentIndex == 1
                  ? _buildJobsTab()
                  : _buildProfileTab(auth),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  void _acceptRequest(AssistanceRequest req) async {
    final uid = Provider.of<AuthService>(context, listen: false).currentUser?.uid;
    if (uid == null) return;
    await FirestoreService().updateRequestStatus(req.id, RequestStatus.accepted, mechanicId: uid);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job accepted!'), backgroundColor: AppTheme.successColor));
  }

  void _declineRequest(AssistanceRequest req) async {
    await FirestoreService().updateRequestStatus(req.id, RequestStatus.cancelled);
  }
  
  void _completeJob(AssistanceRequest req) async {
    await FirestoreService().updateRequestStatus(req.id, RequestStatus.completed);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job marked as completed!'), backgroundColor: AppTheme.successColor));
  }

  Widget _buildDashboard(String name) {
    final uid = Provider.of<AuthService>(context, listen: false).currentUser?.uid;
    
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
                    'Hi, $name 🔧',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your workshop dashboard',
                    style: GoogleFonts.inter(
                        fontSize: 14, color: AppTheme.textMuted),
                  ),
                ],
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.build, color: Colors.white, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Availability toggle
          GlassCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isAvailable
                            ? AppTheme.successColor
                            : AppTheme.textMuted,
                        boxShadow: _isAvailable
                            ? [
                                BoxShadow(
                                  color: AppTheme.successColor
                                      .withValues(alpha: 0.5),
                                  blurRadius: 8,
                                ),
                              ]
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isAvailable ? 'Available' : 'Offline',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          _isAvailable
                              ? 'Accepting new jobs'
                              : 'Not accepting jobs',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Switch(
                  value: _isAvailable,
                  onChanged: (val) {
                    setState(() => _isAvailable = val);
                    final auth =
                        Provider.of<AuthService>(context, listen: false);
                    auth.toggleAvailability();
                  },
                  activeColor: AppTheme.successColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Stats from Firestore
          if (uid != null)
            StreamBuilder<List<AssistanceRequest>>(
              stream: FirestoreService().getMechanicRequests(uid),
              builder: (context, snapshot) {
                final myJobs = snapshot.data ?? [];
                final active = myJobs.where((r) => r.status == RequestStatus.accepted || r.status == RequestStatus.inProgress).length;
                final completed = myJobs.where((r) => r.status == RequestStatus.completed).length;

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'Active Jobs',
                            value: '$active',
                            icon: Icons.work_outline,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            title: 'Completed',
                            value: '$completed',
                            icon: Icons.check_circle_outline,
                            color: AppTheme.successColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'Rating',
                            value: '4.8',
                            icon: Icons.star_outline,
                            color: AppTheme.warningColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            title: 'Earnings',
                            value: '\$${completed * 45}',
                            icon: Icons.attach_money,
                            color: AppTheme.accentColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }
            ),
          const SizedBox(height: 24),

          // Pending requests
          Text(
            'Pending Requests',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          StreamBuilder<List<AssistanceRequest>>(
            stream: FirestoreService().getPendingRequests(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final allPending = snapshot.data ?? [];
              final pendingForMe = allPending.where((r) => r.mechanicId == null || r.mechanicId == uid).toList();
              
              if (pendingForMe.isEmpty) {
                return _buildEmptyState(
                  icon: Icons.inbox_rounded,
                  message: 'No pending requests',
                  subtitle: 'New requests from drivers will appear here',
                );
              }

              return Column(
                children: pendingForMe.map((req) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(req.createdAt.toString().split('.')[0], 
                                style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 12)),
                            StatusBadge(label: 'Pending', color: AppTheme.warningColor),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(req.description, 
                            style: GoogleFonts.inter(color: Colors.white, fontSize: 14)),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _declineRequest(req),
                                style: OutlinedButton.styleFrom(foregroundColor: AppTheme.errorColor),
                                child: const Text('Decline'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _acceptRequest(req),
                                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successColor),
                                child: const Text('Accept'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildJobsTab() {
    final uid = Provider.of<AuthService>(context, listen: false).currentUser?.uid;
    if (uid == null) return const Center(child: Text('Please log in'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'My Jobs',
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<AssistanceRequest>>(
            stream: FirestoreService().getMechanicRequests(uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final jobs = snapshot.data ?? [];
              if (jobs.isEmpty) {
                return _buildEmptyState(
                  icon: Icons.assignment_outlined,
                  message: 'No jobs yet',
                  subtitle: 'Your accepted jobs will be listed here',
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: jobs.length,
                itemBuilder: (context, index) {
                  final req = jobs[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(req.createdAt.toString().split('.')[0], 
                                  style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 12)),
                              StatusBadge(
                                label: req.statusLabel,
                                color: req.status == RequestStatus.completed ? AppTheme.successColor : AppTheme.primaryLight,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(req.description, 
                              style: GoogleFonts.inter(color: Colors.white, fontSize: 14)),
                          if (req.status == RequestStatus.accepted || req.status == RequestStatus.inProgress) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _completeJob(req),
                                icon: const Icon(Icons.check_circle_outline, size: 18),
                                label: const Text('Mark as Completed'),
                                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successColor),
                              ),
                            ),
                          ],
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

  Widget _buildProfileTab(AuthService auth) {
    final user = auth.currentUser;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: AppTheme.accentGradient,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                user?.displayName.isNotEmpty == true
                    ? user!.displayName[0].toUpperCase()
                    : 'M',
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user?.displayName ?? 'Mechanic',
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          const StatusBadge(
            label: 'Mechanic',
            color: AppTheme.accentColor,
            icon: Icons.build,
          ),
          const SizedBox(height: 32),
          _buildSettingsItem(Icons.store, 'Business Profile'),
          _buildSettingsItem(Icons.location_on, 'Service Area'),
          _buildSettingsItem(Icons.payment, 'Payment Settings'),
          _buildSettingsItem(Icons.settings, 'App Settings'),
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

  // ignore: unused_element
  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: AppTheme.primaryColor,
        backgroundColor: AppTheme.surfaceDark,
        labelStyle: GoogleFonts.inter(
          color: isSelected ? Colors.white : AppTheme.textMuted,
          fontWeight: FontWeight.w500,
        ),
        onSelected: (_) {},
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String message,
    required String subtitle,
  }) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 48, color: AppTheme.textMuted),
            const SizedBox(height: 16),
            Text(message,
                style: GoogleFonts.inter(
                    color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(subtitle,
                style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13)),
          ],
        ),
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
          trailing: const Icon(Icons.chevron_right, color: AppTheme.textMuted),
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
        selectedItemColor: AppTheme.accentColor,
        unselectedItemColor: AppTheme.textMuted,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.work_rounded), label: 'Jobs'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
