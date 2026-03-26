import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../services/location_service.dart';
import '../../services/firestore_service.dart';
import '../../services/ml_service.dart';
import '../../services/auth_service.dart';
import '../../models/assistance_request_model.dart';
import '../../models/diagnosis_model.dart';
import '../../widgets/common_widgets.dart';

/// Screen for creating a new assistance request.
class NewRequestScreen extends StatefulWidget {
  const NewRequestScreen({super.key});

  @override
  State<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends State<NewRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  
  String? _locationDescription;
  Position? _currentPosition;
  LatLng? _mapPick;
  GoogleMapController? _mapController;
  bool _isLoading = false;
  String? _errorMessage;
  
  final List<String> _selectedSymptoms = [];
  Diagnosis? _diagnosisResult;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  LatLng? get _effectivePick {
    if (_mapPick != null) return _mapPick;
    if (_currentPosition != null) {
      return LatLng(_currentPosition!.latitude, _currentPosition!.longitude);
    }
    return null;
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    try {
      final position = await LocationService().getCurrentPosition();
      setState(() {
        _currentPosition = position;
        if (position != null) {
          _mapPick = LatLng(position.latitude, position.longitude);
        }
      });
      if (position != null) {
        await _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(position.latitude, position.longitude),
            15,
          ),
        );
      }
    } catch (e) {
      setState(() => _errorMessage = 'Failed to get location: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _runDiagnosis() async {
    if (_selectedSymptoms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one symptom')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final diagnosis = await MLService().diagnose(
        driverId: authService.currentUser?.uid ?? '',
        vehicleId: '', // Would come from vehicle selection
        symptoms: _selectedSymptoms,
      );
      setState(() {
        _diagnosisResult = diagnosis;
        _descriptionController.text =
            'Issue: ${diagnosis.predictedIssue} (${diagnosis.severity.name})';
      });
    } catch (e) {
      setState(() => _errorMessage = 'Diagnosis failed: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submitRequest() async {
    final pick = _effectivePick;
    if (!_formKey.currentState!.validate() || pick == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields and location')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final uid = authService.currentUser?.uid;
      if (uid == null) throw Exception('Not authenticated');

      final request = AssistanceRequest(
        id: '', // Firestore generates
        driverId: uid,
        description: _descriptionController.text,
        latitude: pick.latitude,
        longitude: pick.longitude,
        locationDescription: _locationDescription ?? '',
        createdAt: DateTime.now(),
        diagnosisId: _diagnosisResult?.id,
      );

      await FirestoreService().createRequest(request);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request created successfully!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _errorMessage = 'Failed to create request: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          'New Assistance Request',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Location Info
                if (_errorMessage != null)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.errorColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: AppTheme.errorColor),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current location',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Drag the pin or tap the map to adjust where help should meet you.',
                          style: GoogleFonts.inter(
                            color: AppTheme.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_effectivePick != null && !kIsWeb)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SizedBox(
                              height: 200,
                              child: GoogleMap(
                                initialCameraPosition: CameraPosition(
                                  target: _effectivePick!,
                                  zoom: 15,
                                ),
                                myLocationEnabled: true,
                                markers: {
                                  Marker(
                                    markerId: const MarkerId('req'),
                                    position: _effectivePick!,
                                    draggable: true,
                                    onDragEnd: (latLng) {
                                      setState(() => _mapPick = latLng);
                                    },
                                  ),
                                },
                                onTap: (latLng) {
                                  setState(() => _mapPick = latLng);
                                },
                                onMapCreated: (c) => _mapController = c,
                              ),
                            ),
                          ),
                        if (kIsWeb && _effectivePick != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              'Map picker is available in the Android/iOS app. Coordinates: '
                              '${_effectivePick!.latitude.toStringAsFixed(5)}, ${_effectivePick!.longitude.toStringAsFixed(5)}',
                              style: GoogleFonts.inter(
                                color: AppTheme.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        if (_currentPosition != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '📍 ${_effectivePick?.latitude.toStringAsFixed(4)}, ${_effectivePick?.longitude.toStringAsFixed(4)}',
                                style: GoogleFonts.inter(
                                  color: AppTheme.textLight,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 12),
                              GradientButton(
                                label: 'Refresh location',
                                icon: Icons.location_on,
                                onPressed: _getCurrentLocation,
                                isLoading: _isLoading,
                              ),
                            ],
                          )
                        else
                          Center(
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Text(
                                    'Getting location...',
                                    style: GoogleFonts.inter(
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                          ),
                      ],
                    ),
                  ),
                ),
                // Diagnosis Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Vehicle Diagnosis',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            if (_diagnosisResult != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.successColor.withValues(
                                    alpha: 0.2,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '✓ Diagnosed',
                                  style: GoogleFonts.inter(
                                    color: AppTheme.successColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children:
                              MLService.availableSymptoms.map((symptom) {
                            final isSelected = _selectedSymptoms.contains(symptom);
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (isSelected) {
                                    _selectedSymptoms.remove(symptom);
                                  } else {
                                    _selectedSymptoms.add(symptom);
                                  }
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppTheme.primaryColor
                                      : Colors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppTheme.primaryColor
                                        : Colors.white.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Text(
                                  symptom,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: isSelected
                                        ? Colors.white
                                        : AppTheme.textMuted,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        if (_selectedSymptoms.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          GradientButton(
                            label: 'Run Diagnosis',
                            icon: Icons.psychology,
                            onPressed: _runDiagnosis,
                            isLoading: _isLoading,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Description Form
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Form(
                    key: _formKey,
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Issue Description',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _descriptionController,
                            maxLines: 4,
                            style: GoogleFonts.inter(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText: 'Describe the issue you\'re experiencing',
                              hintStyle: TextStyle(color: AppTheme.textMuted),
                              border: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Colors.white24,
                                ),
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Please describe the issue';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          GradientButton(
                            label: 'Submit Request',
                            icon: Icons.send_rounded,
                            onPressed: _submitRequest,
                            isLoading: _isLoading,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
