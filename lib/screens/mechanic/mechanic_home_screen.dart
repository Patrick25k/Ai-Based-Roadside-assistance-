import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/assistance_request_model.dart';
import '../../models/mechanic_model.dart';
import '../../models/user_model.dart';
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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthService>(context, listen: false);
      if (!mounted) return;
      setState(() => _isAvailable = auth.currentUser?.isAvailable ?? true);
    });
  }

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
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => setState(() => _currentIndex = 1),
              backgroundColor: AppTheme.accentColor,
              icon: const Icon(Icons.work_outline, color: Colors.white),
              label: Text(
                'My jobs',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  void _acceptRequest(AssistanceRequest req) async {
    final uid = Provider.of<AuthService>(context, listen: false).currentUser?.uid;
    if (uid == null) return;
    try {
      await FirestoreService().updateRequestStatus(
        req.id,
        RequestStatus.accepted,
        mechanicId: uid,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Job accepted!'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Accept failed: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  void _declineRequest(AssistanceRequest req) async {
    try {
      await FirestoreService().updateRequestStatus(req.id, RequestStatus.cancelled);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Decline failed: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }
  
  void _startJob(AssistanceRequest req) async {
    try {
      await FirestoreService().updateRequestStatus(req.id, RequestStatus.inProgress);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Started — you are on the way'), backgroundColor: AppTheme.successColor),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update job: $e'), backgroundColor: AppTheme.errorColor),
      );
    }
  }

  void _completeJob(AssistanceRequest req) async {
    try {
      await FirestoreService().updateRequestStatus(req.id, RequestStatus.completed);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Job marked as completed!'), backgroundColor: AppTheme.successColor),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not complete: $e'), backgroundColor: AppTheme.errorColor),
      );
    }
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
                          child: _statTap(
                            child: StatCard(
                              title: 'Active Jobs',
                              value: '$active',
                              icon: Icons.work_outline,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _statTap(
                            child: StatCard(
                              title: 'Completed',
                              value: '$completed',
                              icon: Icons.check_circle_outline,
                              color: AppTheme.successColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _statTap(
                            child: StatCard(
                              title: 'Rating',
                              value: '4.8',
                              icon: Icons.star_outline,
                              color: AppTheme.warningColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _statTap(
                            child: StatCard(
                              title: 'Earnings',
                              value: '\$${completed * 45}',
                              icon: Icons.attach_money,
                              color: AppTheme.accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.jobBoard),
                        icon: const Icon(Icons.dashboard_customize_outlined, size: 18),
                        label: const Text('Open job board'),
                        style: TextButton.styleFrom(foregroundColor: AppTheme.primaryLight),
                      ),
                    ),
                  ],
                );
              }
            ),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pending requests',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _currentIndex = 1),
                child: Text(
                  'My jobs',
                  style: GoogleFonts.inter(color: AppTheme.primaryLight, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          StreamBuilder<List<AssistanceRequest>>(
            stream: FirestoreService().getPendingRequests(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final allPending = snapshot.data ?? [];
              final pendingForMe = allPending
                  .where(
                    (r) =>
                        r.status == RequestStatus.pending &&
                        (r.mechanicId == null || r.mechanicId!.isEmpty),
                  )
                  .toList();
              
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
                          if (req.status == RequestStatus.accepted) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _startJob(req),
                                icon: const Icon(Icons.directions_car, size: 18),
                                label: const Text('Start job (on the way)'),
                                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                              ),
                            ),
                          ],
                          if (req.status == RequestStatus.inProgress) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _completeJob(req),
                                icon: const Icon(Icons.check_circle_outline, size: 18),
                                label: const Text('Mark as completed'),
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
          _buildSettingsItem(
            Icons.store,
            'Business profile',
            onTap: () => _showBusinessProfile(context, user),
          ),
          _buildSettingsItem(
            Icons.location_on,
            'Service area',
            onTap: () => _showInfoDialog(
              'Service area',
              'Service radius and coverage areas will be configurable here.',
            ),
          ),
          _buildSettingsItem(
            Icons.payment,
            'Payment settings',
            onTap: () => _showInfoDialog(
              'Payments',
              'Payout and payout methods will be configured here.',
            ),
          ),
          _buildSettingsItem(
            Icons.settings,
            'App settings',
            onTap: () => _showInfoDialog(
              'App settings',
              'Notifications and preferences will be available here.',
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

  void _showBusinessProfile(BuildContext context, AppUser? user) {
    if (user is Mechanic) {
      final m = user;
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Business profile'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Garage: ${m.garageName}', style: GoogleFonts.inter()),
                const SizedBox(height: 8),
                Text('Specialization: ${m.specialization}', style: GoogleFonts.inter()),
                const SizedBox(height: 8),
                Text('Experience: ${m.yearsOfExperience} years', style: GoogleFonts.inter()),
                const SizedBox(height: 8),
                Text('Email: ${m.email}', style: GoogleFonts.inter()),
                const SizedBox(height: 8),
                Text('Phone: ${m.phoneNumber}', style: GoogleFonts.inter()),
                const SizedBox(height: 8),
                Text(
                  'Status: ${m.approvalStatus.name}',
                  style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        ),
      );
      return;
    }
    _showInfoDialog(
      'Business profile',
      'Workshop details appear when you are signed in as a mechanic.',
    );
  }

  void _showInfoDialog(String title, String body) {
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

  Widget _statTap({required Widget child}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _currentIndex = 1),
        borderRadius: BorderRadius.circular(16),
        child: child,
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
