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
import '../../models/driver_model.dart';
import '../../models/user_model.dart';
import '../../services/location_service.dart';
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
      floatingActionButton: _currentIndex == 2
          ? null
          : FloatingActionButton.extended(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.newRequest),
              backgroundColor: AppTheme.primaryColor,
              icon: const Icon(Icons.add_road, color: Colors.white),
              label: Text(
                'New request',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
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
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => setState(() => _currentIndex = 2),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person, color: Colors.white),
                    ),
                  ),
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
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.diagnosisHistory,
                  ),
                  child: Text(
                    'View all',
                    style: GoogleFonts.inter(
                      color: AppTheme.primaryColor,
                      fontSize: 13,
                    ),
                  ),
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
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.diagnosisHistory,
                        ),
                        borderRadius: BorderRadius.circular(16),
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
                              const Icon(Icons.chevron_right, color: AppTheme.textMuted, size: 20),
                            ],
                          ),
                        ),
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
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Activity',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.newRequest),
                icon: const Icon(Icons.add_circle_outline, size: 18),
                label: const Text('New request'),
                style: TextButton.styleFrom(foregroundColor: AppTheme.primaryColor),
              ),
            ],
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
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.newRequest),
                        icon: const Icon(Icons.add_road),
                        label: const Text('Create assistance request'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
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
          _buildProfileOption(
            Icons.directions_car,
            'My vehicles',
            onTap: () => _showMyVehiclesDialog(context, user),
          ),
          _buildProfileOption(
            Icons.history,
            'Diagnosis history',
            onTap: () => Navigator.pushNamed(context, AppRoutes.diagnosisHistory),
          ),
          _buildProfileOption(
            Icons.settings,
            'Settings',
            onTap: () {
              showModalBottomSheet<void>(
                context: context,
                backgroundColor: AppTheme.bgDarkSecondary,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                builder: (ctx) {
                  var notifyOn = true;
                  return StatefulBuilder(
                    builder: (context, setModal) {
                      return Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Settings',
                              style: GoogleFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                'Request status notifications',
                                style: GoogleFonts.inter(color: Colors.white),
                              ),
                              subtitle: Text(
                                'Show in-app reminders for active jobs',
                                style: GoogleFonts.inter(
                                  color: AppTheme.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                              value: notifyOn,
                              onChanged: (v) => setModal(() => notifyOn = v),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tip: enable location for accurate SOS and maps.',
                              style: GoogleFonts.inter(
                                color: AppTheme.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Done'),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
          _buildProfileOption(
            Icons.help_outline,
            'Help & FAQ',
            onTap: () {
              showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Help'),
                  content: const Text(
                    'Use Quick Actions for diagnosis, finding a mechanic, or emergency SMS. '
                    'For urgent danger, contact local emergency services.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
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

  void _showMyVehiclesDialog(BuildContext context, AppUser? user) {
    if (user is Driver) {
      final d = user;
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Your vehicle'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Plate: ${d.licensePlateNumber}', style: GoogleFonts.inter()),
                const SizedBox(height: 8),
                Text('Make: ${d.vehicleType}', style: GoogleFonts.inter()),
                if (d.vehicleBodyType.isNotEmpty)
                  Text('Type: ${d.vehicleBodyType}', style: GoogleFonts.inter()),
                if (d.vehicleModel != null && d.vehicleModel!.isNotEmpty)
                  Text('Model: ${d.vehicleModel}', style: GoogleFonts.inter()),
                if (d.vehicleColor != null && d.vehicleColor!.isNotEmpty)
                  Text('Color: ${d.vehicleColor}', style: GoogleFonts.inter()),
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
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('My vehicles'),
        content: const Text('Sign in as a driver to see saved vehicle details.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileOption(IconData icon, String label, {VoidCallback? onTap}) {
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

  Future<void> _sendEmergencySMS() async {
    final sms = SmsService();
    final auth = Provider.of<AuthService>(context, listen: false);
    final u = auth.currentUser;
    String vehicleInfo = 'Vehicle info not specified';
    if (u is Driver) {
      vehicleInfo =
          '${u.vehicleType} ${u.vehicleBodyType.isNotEmpty ? "(${u.vehicleBodyType}) " : ""}plate ${u.licensePlateNumber}';
    }
    double lat = u?.latitude ?? 0.0;
    double lng = u?.longitude ?? 0.0;
    final pos = await LocationService().getCurrentPosition();
    if (pos != null) {
      lat = pos.latitude;
      lng = pos.longitude;
    }
    sms.sendEmergencyRequest(
      driverName: u?.displayName ?? 'Unknown',
      vehicleInfo: vehicleInfo,
      latitude: lat,
      longitude: lng,
    );
    if (!mounted) return;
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening dialer…', style: GoogleFonts.inter()),
        backgroundColor: AppTheme.infoColor,
      ),
    );
  }
}
