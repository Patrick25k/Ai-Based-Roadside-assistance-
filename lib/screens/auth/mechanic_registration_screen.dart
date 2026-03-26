import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../config/app_routes.dart';
import '../../config/app_theme.dart';
import '../../services/auth_service.dart';
import '../../utils/validation_utils.dart';
import '../../widgets/common_widgets.dart';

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
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _selectedSpecialization;
  String? _selectedCertificateName;
  String? _selectedCertificateUrl;
  String? _certificateLocalPath;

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
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _selectPDFFile() async {
    final auth = Provider.of<AuthService>(context, listen: false);
    if (!auth.isDemoMode) {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (result != null && result.files.single.path != null) {
        setState(() {
          _certificateLocalPath = result.files.single.path;
          _selectedCertificateName = result.files.single.name;
          _selectedCertificateUrl = null;
        });
      }
      return;
    }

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
                _certificateLocalPath = null;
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

    final auth = Provider.of<AuthService>(context, listen: false);
    if (auth.isDemoMode) {
      if (_selectedCertificateUrl == null || _selectedCertificateName == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('RDB Certificate is required')),
        );
        return;
      }
    } else {
      if (_certificateLocalPath == null || _selectedCertificateName == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a PDF certificate')),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final mechanic = await auth.registerMechanic(
        fullName: _fullNameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        garageName: _garageNameController.text.trim(),
        specialization: _selectedSpecialization ?? specializations.first,
        yearsOfExperience: int.tryParse(_yearsController.text) ?? 0,
        rdbCertificateName: _selectedCertificateName!,
        password: _passwordController.text,
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        certificateFile: auth.isDemoMode || _certificateLocalPath == null
            ? null
            : File(_certificateLocalPath!),
        rdbCertificateUrl: auth.isDemoMode ? _selectedCertificateUrl : null,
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
    const mechanicAccent = AppTheme.accentColor;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: mechanicAccent.withValues(alpha: 0.12),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: mechanicAccent.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.handyman_rounded, color: mechanicAccent, size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              'Workshop sign-up',
              style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ],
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
                  Text(
                    'Register as a mechanic / workshop',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This form is not for drivers. You must upload an RDB registration certificate (PDF).',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      height: 1.35,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.warningColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.warningColor.withValues(alpha: 0.45)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.verified_user_outlined, color: AppTheme.warningColor, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Admin approval required before you can sign in. '
                            'Drivers should use the driver registration — not this screen.',
                            style: GoogleFonts.inter(color: Colors.white70, fontSize: 12, height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Personal & account',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: mechanicAccent,
                    ),
                  ),
                  const SizedBox(height: 16),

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

                  _buildFormField(
                    controller: _emailController,
                    label: 'Email',
                    hint: 'mechanic@garage.com',
                    icon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Email is required';
                      }
                      return ValidationUtils.validateEmail(value);
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildFormField(
                    controller: _passwordController,
                    label: 'Password',
                    hint: 'At least 6 characters',
                    icon: Icons.lock_outline,
                    obscureText: _obscurePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility : Icons.visibility_off,
                        color: AppTheme.textMuted,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password is required';
                      }
                      if (value.length < 6) {
                        return 'Use at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildFormField(
                    controller: _confirmPasswordController,
                    label: 'Confirm password',
                    hint: 'Repeat password',
                    icon: Icons.lock_outline,
                    obscureText: _obscurePassword,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Confirm your password';
                      }
                      if (value != _passwordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Workshop profile',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: mechanicAccent,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Garage Name
                  _buildFormField(
                    controller: _garageNameController,
                    label: 'Garage name',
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

                  Text(
                    'RDB certificate',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: mechanicAccent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedCertificateName != null
                              ? AppTheme.successColor.withValues(alpha: 0.8)
                              : mechanicAccent.withValues(alpha: 0.45),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.picture_as_pdf_rounded, color: mechanicAccent, size: 22),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Rwanda Development Board (RDB) certificate *',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Upload a PDF of your RDB business registration or mechanic certification. '
                            'This is not required for drivers.',
                            style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 12, height: 1.35),
                          ),
                          const SizedBox(height: 14),
                          GestureDetector(
                            onTap: _selectPDFFile,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: AppTheme.surfaceDark,
                                border: Border.all(
                                  color: _selectedCertificateName != null
                                      ? AppTheme.successColor
                                      : Colors.white24,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    _selectedCertificateName != null
                                        ? Icons.check_circle
                                        : Icons.upload_file,
                                    color: _selectedCertificateName != null
                                        ? AppTheme.successColor
                                        : mechanicAccent,
                                    size: 32,
                                  ),
                                  const SizedBox(height: 12),
                                  if (_selectedCertificateName == null)
                                    Column(
                                      children: [
                                        Text(
                                          'Tap to upload PDF',
                                          style: GoogleFonts.inter(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'PDF only · max 10MB',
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
                                          'File selected',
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
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: PrimaryButton(
                      text: _isLoading ? 'Submitting…' : 'Submit workshop application',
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
    bool obscureText = false,
    Widget? suffixIcon,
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
          obscureText: obscureText,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: AppTheme.primaryColor),
            suffixIcon: suffixIcon,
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
