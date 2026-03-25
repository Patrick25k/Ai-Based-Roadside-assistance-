import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import '../../services/auth_service.dart';
import '../../utils/validation_utils.dart';

/// Mechanic registration form screen.
/// Requires RDB certificate (PDF) upload for verification.
class MechanicRegistrationScreen extends StatefulWidget {
  const MechanicRegistrationScreen({super.key});

  @override
  State<MechanicRegistrationScreen> createState() =>
      _MechanicRegistrationScreenState();
}

class _MechanicRegistrationScreenState extends State<MechanicRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _garageNameController = TextEditingController();
  final _yearsController = TextEditingController();

  bool _isLoading = false;
  String? _selectedSpecialization;
  String? _selectedCertificateName;
  String? _selectedCertificateUrl;

  final specializations = [
    'Engine Repair',
    'Electrical Systems',
    'Transmission',
    'Brake Systems',
    'Suspension',
    'Tire Service',
    'General Maintenance',
    'Air Conditioning',
  ];

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _garageNameController.dispose();
    _yearsController.dispose();
    super.dispose();
  }

  Future<void> _selectPDFFile() async {
    // TODO: Implement file picker
    // In production, use file_picker package:
    // final result = await FilePicker.platform.pickFiles(
    //   type: FileType.custom,
    //   allowedExtensions: ['pdf'],
    // );
    // if (result != null) {
    //   setState(() {
    //     _selectedCertificateName = result.files.first.name;
    //     _selectedCertificateUrl = result.files.first.path;
    //   });
    // }

    // For demo:
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select RDB Certificate'),
        content: const Text('In production, this would open a file picker for PDF files.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _selectedCertificateName = 'rdb_certificate.pdf';
                _selectedCertificateUrl = 'gs://bucket/certificates/demo.pdf';
              });
              Navigator.pop(context);
            },
            child: const Text('Use Demo File'),
          ),
        ],
      ),
    );
  }

  Future<void> _registerMechanic() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields correctly')),
      );
      return;
    }

    if (_selectedCertificateUrl == null || _selectedCertificateName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('RDB Certificate is required')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final auth = Provider.of<AuthService>(context, listen: false);
      final mechanic = await auth.registerMechanic(
        fullName: _fullNameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        garageName: _garageNameController.text.trim(),
        specialization: _selectedSpecialization ?? specializations.first,
        yearsOfExperience: int.tryParse(_yearsController.text) ?? 0,
        rdbCertificateUrl: _selectedCertificateUrl!,
        rdbCertificateName: _selectedCertificateName!,
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
      );

      if (mechanic != null && mounted) {
        // Show success and approval message
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('✅ Registration Successful'),
            content: const Text(
              'Your mechanic account has been created!\n\n'
              'Your application is now under review by our admin team. '
              'You will receive an email once your account is approved.\n\n'
              'Thank you for your patience!',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.login,
                    (route) => false,
                  );
                },
                child: const Text('Back to Login'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.warningColor),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Mechanic Registration',
          style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    'Professional Registration',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Provide your professional details (requires verification)',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Warning Notice
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.warningColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.warningColor),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info, color: AppTheme.warningColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Your account will be reviewed before activation',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Full Name
                  _buildFormField(
                    controller: _fullNameController,
                    label: 'Full Name',
                    hint: 'John Mechanic',
                    icon: Icons.person,
                    validator: (value) =>
                        ValidationUtils.validateName(value),
                  ),
                  const SizedBox(height: 16),

                  // Phone Number
                  _buildFormField(
                    controller: _phoneController,
                    label: 'Phone Number',
                    hint: '+250780123456',
                    icon: Icons.phone,
                    keyboardType: TextInputType.phone,
                    validator: (value) =>
                        ValidationUtils.validatePhoneNumber(value),
                  ),
                  const SizedBox(height: 16),

                  // Email (Optional)
                  _buildFormField(
                    controller: _emailController,
                    label: 'Email (Optional)',
                    hint: 'mechanic@garage.com',
                    icon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) return null;
                      return ValidationUtils.validateEmail(value);
                    },
                  ),
                  const SizedBox(height: 24),

                  // Garage Name
                  _buildFormField(
                    controller: _garageNameController,
                    label: 'Garage Name',
                    hint: 'John\'s Auto Repair',
                    icon: Icons.business,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Garage name is required';
                      }
                      if (value.length < 3) {
                        return 'Garage name must be at least 3 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Specialization
                  Text(
                    'Specialization *',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildDropdown(
                    value: _selectedSpecialization,
                    items: specializations,
                    onChanged: (value) {
                      setState(() => _selectedSpecialization = value);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Years of Experience
                  _buildFormField(
                    controller: _yearsController,
                    label: 'Years of Experience',
                    hint: '5',
                    icon: Icons.timeline,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Years of experience is required';
                      }
                      final years = int.tryParse(value);
                      if (years == null || years < 0 || years > 70) {
                        return 'Please enter a valid number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // RDB Certificate Upload
                  Text(
                    'RDB Certificate (PDF) *',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _selectPDFFile,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _selectedCertificateName != null
                              ? AppTheme.successColor
                              : AppTheme.borderColor,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        color: AppTheme.surfaceDark,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _selectedCertificateName != null
                                ? Icons.check_circle
                                : Icons.upload_file,
                            color: _selectedCertificateName != null
                                ? AppTheme.successColor
                                : AppTheme.primaryColor,
                            size: 32,
                          ),
                          const SizedBox(height: 12),
                          if (_selectedCertificateName == null)
                            Column(
                              children: [
                                Text(
                                  'Tap to upload PDF certificate',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'PDF files only, max 10MB',
                                  style: GoogleFonts.inter(
                                    color: AppTheme.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            )
                          else
                            Column(
                              children: [
                                Text(
                                  '✅ File Selected',
                                  style: GoogleFonts.inter(
                                    color: AppTheme.successColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _selectedCertificateName!,
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Register Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: PrimaryButton(
                      text: _isLoading ? 'Submitting...' : 'Submit for Review',
                      onPressed: _isLoading ? null : _registerMechanic,
                      isLoading: _isLoading,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Back to login
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Back to Login',
                        style: GoogleFonts.inter(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: AppTheme.primaryColor),
            filled: true,
            fillColor: AppTheme.surfaceDark,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2),
            ),
            hintStyle: GoogleFonts.inter(color: AppTheme.textMuted),
          ),
          style: GoogleFonts.inter(color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: DropdownButton<String>(
        value: value ?? items.first,
        isExpanded: true,
        underline: const SizedBox(),
        items: items
            .map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(
                    item,
                    style: GoogleFonts.inter(color: Colors.white),
                  ),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
