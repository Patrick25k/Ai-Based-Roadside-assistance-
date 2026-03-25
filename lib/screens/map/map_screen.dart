import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/app_theme.dart';
import '../../services/sms_service.dart';
import '../../services/firestore_service.dart';
import '../../models/service_provider_model.dart';
import '../../models/assistance_request_model.dart';
import '../../services/auth_service.dart';
import 'package:provider/provider.dart';
import '../../widgets/common_widgets.dart';

/// Map screen for finding nearby service providers.
/// Uses a simulated map view (Mapbox integration point).
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final SmsService _smsService = SmsService();
  final FirestoreService _firestoreService = FirestoreService();

  void _requestService(ServiceProvider provider) async {
    final auth = Provider.of<AuthService>(context, listen: false);
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('You must be logged in', style: GoogleFonts.inter()),
            backgroundColor: AppTheme.warningColor),
      );
      return;
    }
    
    final req = AssistanceRequest(
      id: '',
      driverId: uid,
      mechanicId: provider.userId,
      description: 'Driver requested assistance from map.',
      latitude: auth.currentUser?.latitude ?? 0.0,
      longitude: auth.currentUser?.longitude ?? 0.0,
      createdAt: DateTime.now(),
    );
    
    try {
      await _firestoreService.createRequest(req);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Request sent to ${provider.businessName}', style: GoogleFonts.inter()),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to request service', style: GoogleFonts.inter()),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              _buildMapPlaceholder(),
              _buildProvidersList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.successColor, Color(0xFF00E676)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.map_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Text('Nearby Mechanics',
              style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildMapPlaceholder() {
    return Container(
      height: 220,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2E3E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Stack(
        children: [
          // Grid lines for map feel
          ...List.generate(5, (i) => Positioned(
            top: i * 44.0,
            left: 0, right: 0,
            child: Divider(
                color: Colors.white.withValues(alpha: 0.03)),
          )),
          ...List.generate(5, (i) => Positioned(
            left: i * 80.0,
            top: 0, bottom: 0,
            child: VerticalDivider(
                color: Colors.white.withValues(alpha: 0.03)),
          )),
          // Center marker
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppTheme.primaryColor, width: 2),
                  ),
                  child: const Icon(Icons.my_location,
                      color: AppTheme.primaryColor, size: 24),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.bgDark.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Your Location',
                    style: GoogleFonts.inter(
                        color: Colors.white70, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          // Provider markers
          Positioned(
            top: 40, left: 60,
            child: _buildMarker(AppTheme.successColor),
          ),
          Positioned(
            top: 80, right: 50,
            child: _buildMarker(AppTheme.successColor),
          ),
          Positioned(
            bottom: 50, left: 100,
            child: _buildMarker(AppTheme.textMuted),
          ),
          Positioned(
            bottom: 40, right: 80,
            child: _buildMarker(AppTheme.successColor),
          ),
          // Mapbox badge
          Positioned(
            bottom: 8, right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text('🗺️ Mapbox',
                  style: GoogleFonts.inter(
                      color: Colors.white54, fontSize: 10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarker(Color color) {
    return Container(
      width: 14, height: 14,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6),
        ],
      ),
    );
  }

  Widget _buildProvidersList() {
    return Expanded(
      child: StreamBuilder<List<ServiceProvider>>(
        stream: _firestoreService.getAvailableProviders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading mechanics', style: GoogleFonts.inter(color: Colors.white)));
          }
          final providers = snapshot.data ?? [];
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Service Providers',
                        style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                    StatusBadge(
                        label: '${providers.length} available',
                        color: AppTheme.successColor),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: providers.length,
                  itemBuilder: (_, i) => _buildProviderCard(providers[i]),
                ),
              ),
            ],
          );
        }
      ),
    );
  }

  Widget _buildProviderCard(ServiceProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.successColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.build,
                      color: AppTheme.successColor,
                      size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(provider.businessName.isEmpty ? 'Mechanic' : provider.businessName,
                          style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                      Text(provider.specialization.isEmpty ? 'General Repair' : provider.specialization,
                          style: GoogleFonts.inter(
                              color: AppTheme.textMuted, fontSize: 12)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(children: [
                      const Icon(Icons.star,
                          color: AppTheme.warningColor, size: 14),
                      const SizedBox(width: 2),
                      Text('${provider.rating > 0 ? provider.rating : 4.5}',
                          style: GoogleFonts.inter(
                              color: Colors.white, fontSize: 13)),
                    ]),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _smsService.callProvider(provider.phoneNumber),
                  icon: const Icon(Icons.phone, size: 16),
                  label: const Text('Call'),
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _requestService(provider),
                  icon: const Icon(Icons.handyman, size: 16),
                  label: const Text('Request'),
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10)),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
