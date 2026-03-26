import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../config/app_theme.dart';
import '../../models/assistance_request_model.dart';
import '../../models/service_provider_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/location_service.dart';
import '../../services/sms_service.dart';
import '../../widgets/common_widgets.dart';

/// Map screen: real Google Map on mobile/desktop; web shows a compact notice.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final SmsService _smsService = SmsService();
  final FirestoreService _firestoreService = FirestoreService();
  final LocationService _locationService = LocationService();

  GoogleMapController? _mapController;
  LatLng _center = const LatLng(-1.2921, 36.8219);
  LatLng? _userPin;
  bool _locating = true;

  @override
  void initState() {
    super.initState();
    _loadUserLocation();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _loadUserLocation() async {
    if (kIsWeb) {
      setState(() => _locating = false);
      return;
    }
    setState(() => _locating = true);
    final pos = await _locationService.getCurrentPosition();
    if (!mounted) return;
    if (pos != null) {
      final ll = LatLng(pos.latitude, pos.longitude);
      setState(() {
        _center = ll;
        _userPin = ll;
        _locating = false;
      });
      _mapController?.animateCamera(CameraUpdate.newLatLngZoom(ll, 13));
    } else {
      setState(() => _locating = false);
    }
  }

  Future<void> _requestService(ServiceProvider provider) async {
    final auth = Provider.of<AuthService>(context, listen: false);
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('You must be logged in', style: GoogleFonts.inter()),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    final lat = _userPin?.latitude ?? auth.currentUser?.latitude ?? _center.latitude;
    final lng = _userPin?.longitude ?? auth.currentUser?.longitude ?? _center.longitude;

    final req = AssistanceRequest(
      id: '',
      driverId: uid,
      mechanicId: provider.userId,
      description: 'Driver requested assistance from map.',
      latitude: lat,
      longitude: lng,
      createdAt: DateTime.now(),
    );

    try {
      await _firestoreService.createRequest(req);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Request sent to ${provider.businessName}',
            style: GoogleFonts.inter(),
          ),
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

  Set<Marker> _buildMarkers(List<ServiceProvider> providers) {
    final markers = <Marker>{};
    if (_userPin != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('me'),
          position: _userPin!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: const InfoWindow(title: 'Your location'),
        ),
      );
    }
    for (var i = 0; i < providers.length; i++) {
      final p = providers[i];
      markers.add(
        Marker(
          markerId: MarkerId('sp_$i'),
          position: LatLng(p.latitude, p.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: InfoWindow(title: p.businessName, snippet: p.specialization),
        ),
      );
    }
    return markers;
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
              Expanded(
                child: StreamBuilder<List<ServiceProvider>>(
                  stream: _firestoreService.getAvailableProviders(),
                  builder: (context, snapshot) {
                    final providers = snapshot.data ?? [];
                    if (kIsWeb) {
                      return _buildWebMapNotice(providers);
                    }
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: SizedBox(
                          height: 240,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              children: [
                                GoogleMap(
                                  initialCameraPosition: CameraPosition(
                                    target: _center,
                                    zoom: 12,
                                  ),
                                  myLocationEnabled: true,
                                  myLocationButtonEnabled: false,
                                  markers: _buildMarkers(providers),
                                  onMapCreated: (c) {
                                    _mapController = c;
                                    if (_userPin != null) {
                                      c.animateCamera(
                                        CameraUpdate.newLatLngZoom(_userPin!, 13),
                                      );
                                    }
                                  },
                                  onCameraMove: (pos) => _center = pos.target,
                                ),
                                if (_locating)
                                  Container(
                                    color: Colors.black26,
                                    child: const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  ),
                                Positioned(
                                  right: 12,
                                  bottom: 12,
                                  child: FloatingActionButton.small(
                                    heroTag: 'recenter',
                                    backgroundColor: AppTheme.primaryColor,
                                    onPressed: _loadUserLocation,
                                    child: const Icon(Icons.my_location, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(child: _buildProvidersList(providers)),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWebMapNotice(List<ServiceProvider> providers) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.map_outlined, color: AppTheme.primaryLight),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Interactive Google Maps runs on Android/iOS. On web, use the provider list below.',
                    style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(child: _buildProvidersList(providers)),
      ],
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
            child: const Icon(Icons.map_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            'Nearby Mechanics',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProvidersList(List<ServiceProvider> providers) {
    if (providers.isEmpty) {
      return Center(
        child: Text(
          'No providers loaded',
          style: GoogleFonts.inter(color: AppTheme.textMuted),
        ),
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Service providers',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              StatusBadge(
                label: '${providers.length} available',
                color: AppTheme.successColor,
              ),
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
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.successColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.build, color: AppTheme.successColor, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.businessName.isEmpty ? 'Mechanic' : provider.businessName,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        provider.specialization.isEmpty ? 'General repair' : provider.specialization,
                        style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star, color: AppTheme.warningColor, size: 14),
                        const SizedBox(width: 2),
                        Text(
                          '${provider.rating > 0 ? provider.rating : 4.5}',
                          style: GoogleFonts.inter(color: Colors.white, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _smsService.callProvider(provider.phoneNumber),
                    icon: const Icon(Icons.phone, size: 16),
                    label: const Text('Call'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _requestService(provider),
                    icon: const Icon(Icons.handyman, size: 16),
                    label: const Text('Request'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
