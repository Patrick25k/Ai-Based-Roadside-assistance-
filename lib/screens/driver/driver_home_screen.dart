import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/sms_service.dart';
import '../../services/firestore_service.dart';
import '../../models/assistance_request_model.dart';
import '../../models/diagnosis_model.dart';
import '../../models/user_model.dart';
import '../../widgets/common_widgets.dart';

/// Driver home screen with quick actions and status overview.
class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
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
              ? _buildHomeTab(user?.displayName ?? 'Driver', user)
              : _currentIndex == 1
                  ? _buildActivityTab()
                  : _buildProfileTab(auth),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHomeTab(String name, AppUser? user) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _animController, curve: Curves.easeIn),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, $name 👋',
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'How can we help you today?',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Emergency SOS button
            _buildSOSButton(),
            const SizedBox(height: 24),

            // Quick actions grid
            Text(
              'Quick Actions',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _buildActionCard(
                  icon: Icons.medical_services_rounded,
                  label: 'AI Diagnosis',
                  subtitle: 'Diagnose vehicle issues',
                  color: AppTheme.primaryColor,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.diagnosis),
                ),
                _buildActionCard(
                  icon: Icons.map_rounded,
                  label: 'Find Mechanic',
                  subtitle: 'Nearby service providers',
                  color: AppTheme.successColor,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.map),
                ),
                _buildActionCard(
                  icon: Icons.sms_rounded,
                  label: 'SMS Help',
                  subtitle: 'Send emergency SMS',
                  color: AppTheme.warningColor,
                  onTap: _sendEmergencySMS,
                ),
                _buildActionCard(
                  icon: Icons.dialpad_rounded,
                  label: 'USSD Help',
                  subtitle: 'Dial for assistance',
                  color: AppTheme.accentColor,
                  onTap: _dialUSSD,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Recent activity placeholder
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Diagnoses',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _currentIndex = 1),
                  child: Text('View All', 
                    style: GoogleFonts.inter(color: AppTheme.primaryColor, fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            StreamBuilder<List<Diagnosis>>(
              stream: user?.uid != null 
                  ? FirestoreService().getDriverDiagnoses(user!.uid) 
                  : const Stream.empty(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final diagnoses = snapshot.data ?? [];
                if (diagnoses.isEmpty) {
                  return GlassCard(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.infoColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.info_outline, color: AppTheme.infoColor),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Run your first AI diagnosis to see results here.',
                            style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                
                final recent = diagnoses.take(3).toList();
                return Column(
                  children: recent.map((d) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            d.severity == DiagnosisSeverity.critical ? Icons.dangerous : Icons.warning_amber,
                            color: _getSeverityColor(d.severity),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d.predictedIssue, 
                                    style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
                                Text(d.createdAt.toString().split('.')[0], 
                                    style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 12)),
                              ],
                            ),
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
      ),
    );
  }

  Widget _buildSOSButton() {
    return GestureDetector(
      onTap: _sendEmergencySMS,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF1744), Color(0xFFFF5252)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF1744).withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Column(
              children: [
                Text(
                  'EMERGENCY SOS',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
                Text(
                  'Tap to send immediate help request',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const Spacer(),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityTab() {
    final auth = Provider.of<AuthService>(context, listen: false);
    final uid = auth.currentUser?.uid;
    
    if (uid == null) {
      return Center(
        child: Text('Please log in', style: GoogleFonts.inter(color: Colors.white)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Activity History',
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<AssistanceRequest>>(
            stream: FirestoreService().getDriverRequests(uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final requests = snapshot.data ?? [];
              
              if (requests.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 64, color: AppTheme.textMuted),
                      const SizedBox(height: 16),
                      Text(
                        'No recent activity',
                        style: GoogleFonts.inter(
                          color: AppTheme.textMuted,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your assistance requests will appear here',
                        style: GoogleFonts.inter(
                          color: AppTheme.textMuted.withValues(alpha: 0.6),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                );
              }
              
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: requests.length,
                itemBuilder: (context, index) {
                  final req = requests[index];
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
                                color: _getStatusColor(req.status),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(req.description, 
                              style: GoogleFonts.inter(color: Colors.white, fontSize: 14)),
                          if (req.mechanicId != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.build, color: AppTheme.primaryLight, size: 14),
                                const SizedBox(width: 6),
                                Text('Mechanic Assigned', 
                                    style: GoogleFonts.inter(color: AppTheme.primaryLight, fontSize: 13)),
                              ],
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

  Color _getSeverityColor(DiagnosisSeverity s) {
    switch (s) {
      case DiagnosisSeverity.low: return AppTheme.successColor;
      case DiagnosisSeverity.medium: return AppTheme.warningColor;
      case DiagnosisSeverity.high: return AppTheme.accentColor;
      case DiagnosisSeverity.critical: return AppTheme.errorColor;
    }
  }

  Color _getStatusColor(RequestStatus s) {
    switch (s) {
      case RequestStatus.pending: return AppTheme.warningColor;
      case RequestStatus.accepted: return AppTheme.successColor;
      case RequestStatus.inProgress: return AppTheme.primaryLight;
      case RequestStatus.completed: return AppTheme.successColor;
      case RequestStatus.cancelled: return AppTheme.errorColor;
    }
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
              gradient: AppTheme.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                user?.displayName.isNotEmpty == true
                    ? user!.displayName[0].toUpperCase()
                    : 'D',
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
            user?.displayName ?? 'Driver',
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          Text(
            user?.email ?? '',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 32),
          _buildProfileOption(Icons.directions_car, 'My Vehicles'),
          _buildProfileOption(Icons.history, 'Diagnosis History'),
          _buildProfileOption(Icons.settings, 'Settings'),
          _buildProfileOption(Icons.help_outline, 'Help & FAQ'),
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

  Widget _buildProfileOption(IconData icon, String label) {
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
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textMuted,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment_rounded), label: 'Activity'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }

  void _sendEmergencySMS() {
    final sms = SmsService();
    final auth = Provider.of<AuthService>(context, listen: false);
    sms.sendEmergencyRequest(
      driverName: auth.currentUser?.displayName ?? 'Unknown',
      vehicleInfo: 'Vehicle info not specified',
      latitude: auth.currentUser?.latitude ?? 0.0,
      longitude: auth.currentUser?.longitude ?? 0.0,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening SMS app...', style: GoogleFonts.inter()),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  void _dialUSSD() {
    final sms = SmsService();
    sms.dialUssd(SmsService.ussdCode);
  }
}
