import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/ml_service.dart';
import '../../models/diagnosis_model.dart';
import '../../models/assistance_request_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/common_widgets.dart';

/// AI Diagnostic screen with symptom selection and results.
class DiagnosisScreen extends StatefulWidget {
  const DiagnosisScreen({super.key});

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  final Set<String> _selectedSymptoms = {};
  Diagnosis? _result;
  bool _isAnalyzing = false;
  final MLService _mlService = MLService();

  @override
  void initState() {
    super.initState();
    _mlService.initialize();
  }

  Future<void> _runDiagnosis() async {
    if (_selectedSymptoms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Select at least one symptom',
              style: GoogleFonts.inter()),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }
    setState(() => _isAnalyzing = true);
    
    final auth = Provider.of<AuthService>(context, listen: false);
    await Future.delayed(const Duration(seconds: 2));
    final diagnosis = _mlService.runDiagnosis(
      symptoms: _selectedSymptoms.toList(),
      vehicleId: 'pilot_vehicle',
      driverId: auth.currentUser?.uid ?? 'unknown',
    );

    try {
      final firestore = FirestoreService();
      await firestore.saveDiagnosis(diagnosis);
    } catch (e) {
      debugPrint('Error saving diagnosis: $e');
    }

    if (mounted) {
      setState(() {
        _result = diagnosis;
        _isAnalyzing = false;
      });
    }
  }

  void _requestAssistance() async {
    final auth = Provider.of<AuthService>(context, listen: false);
    final uid = auth.currentUser?.uid;
    if (uid == null) return;
    
    final firestore = FirestoreService();
    final req = AssistanceRequest(
      id: '',
      driverId: uid,
      diagnosisId: _result?.id,
      description: 'AI Diagnosis: ${_result?.predictedIssue}\n${_result?.symptoms.join(", ")}',
      latitude: auth.currentUser?.latitude ?? 0.0,
      longitude: auth.currentUser?.longitude ?? 0.0,
      createdAt: DateTime.now(),
    );
    
    try {
      await firestore.createRequest(req);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Assistance request sent!', style: GoogleFonts.inter()),
          backgroundColor: AppTheme.successColor,
        ),
      );
      Navigator.pop(context); // Go back to home
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to request assistance', style: GoogleFonts.inter()),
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
              Expanded(
                child: _result != null
                    ? _buildResults()
                    : _buildSymptomSelector(),
              ),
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
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.medical_services_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Text('AI Diagnostics',
              style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildSymptomSelector() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Select Symptoms',
                  style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
              StatusBadge(
                  label: '${_selectedSymptoms.length} selected',
                  color: AppTheme.primaryColor),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: MLService.availableSymptoms.length,
            itemBuilder: (context, index) {
              final symptom = MLService.availableSymptoms[index];
              final isSelected = _selectedSymptoms.contains(symptom);
              return _buildSymptomTile(symptom, isSelected);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: GradientButton(
            label: 'Analyze Symptoms',
            icon: Icons.psychology_rounded,
            isLoading: _isAnalyzing,
            onPressed: _isAnalyzing ? null : _runDiagnosis,
          ),
        ),
      ],
    );
  }

  Widget _buildSymptomTile(String symptom, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () => setState(() {
          isSelected
              ? _selectedSymptoms.remove(symptom)
              : _selectedSymptoms.add(symptom);
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primaryColor.withValues(alpha: 0.15)
                : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? AppTheme.primaryColor
                  : Colors.white.withValues(alpha: 0.08),
            ),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24, height: 24,
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                      color: isSelected ? AppTheme.primaryColor : AppTheme.textMuted),
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(symptom,
                    style: GoogleFonts.inter(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    final d = _result!;
    final color = _getSeverityColor(d.severity);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Result card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0.05)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Icon(_getSeverityIcon(d.severity), color: color, size: 48),
                const SizedBox(height: 16),
                Text(d.predictedIssue,
                    style: GoogleFonts.inter(
                        fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
                    textAlign: TextAlign.center),
                const SizedBox(height: 8),
                StatusBadge(label: d.severityLabel, color: color),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Confidence
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Confidence',
                    style: GoogleFonts.inter(
                        fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white70)),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: d.confidenceScore,
                        minHeight: 10,
                        backgroundColor: Colors.white.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation(
                            d.confidenceScore >= 0.7
                                ? AppTheme.successColor
                                : AppTheme.warningColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text('${(d.confidenceScore * 100).toInt()}%',
                      style: GoogleFonts.inter(
                          fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Recommendation
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.lightbulb, color: AppTheme.warningColor, size: 20),
                  const SizedBox(width: 8),
                  Text('Recommendation',
                      style: GoogleFonts.inter(
                          fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white70)),
                ]),
                const SizedBox(height: 12),
                Text(d.recommendation,
                    style: GoogleFonts.inter(
                        fontSize: 14, color: Colors.white, height: 1.6)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Symptoms analyzed
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Symptoms (${d.symptoms.length})',
                    style: GoogleFonts.inter(
                        fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white70)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: d.symptoms.map((s) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(s,
                        style: GoogleFonts.inter(
                            color: AppTheme.primaryLight, fontSize: 12)),
                  )).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Column(
            children: [
              GradientButton(
                label: 'Request Assistance Now',
                icon: Icons.sos,
                onPressed: _requestAssistance,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() {
                        _selectedSymptoms.clear();
                        _result = null;
                      }),
                      icon: const Icon(Icons.refresh),
                      label: const Text('New Diagnosis'),
                      style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, '/map'),
                      icon: const Icon(Icons.map),
                      label: const Text('Find Mechanic'),
                      style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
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

  IconData _getSeverityIcon(DiagnosisSeverity s) {
    switch (s) {
      case DiagnosisSeverity.low: return Icons.check_circle;
      case DiagnosisSeverity.medium: return Icons.warning_amber;
      case DiagnosisSeverity.high: return Icons.error_outline;
      case DiagnosisSeverity.critical: return Icons.dangerous;
    }
  }
}
