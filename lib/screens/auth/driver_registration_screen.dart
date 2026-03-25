import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import '../../services/auth_service.dart';
import '../../utils/validation_utils.dart';

/// Driver registration form screen.
/// Collects vehicle information and creates a driver account.
class DriverRegistrationScreen extends StatefulWidget {
  const DriverRegistrationScreen({super.key});

  @override
  State<DriverRegistrationScreen> createState() =>
      _DriverRegistrationScreenState();
}

class _DriverRegistrationScreenState extends State<DriverRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _vehicleTypeController = TextEditingController();
  final _licensePlateController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _vehicleColorController = TextEditingController();

  bool _isLoading = false;
  String? _selectedVehicleType;
  final vehicleTypes = ['Toyota', 'Honda', 'Nissan', 'BMW', 'Mercedes', 'Ford', 'Mazda', 'Other'];

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _vehicleTypeController.dispose();
    _licensePlateController.dispose();
    _vehicleModelController.dispose();
    _vehicleColorController.dispose();
    super.dispose();
  }

  Future<void> _registerDriver() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields correctly')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final auth = Provider.of<AuthService>(context, listen: false);
      final driver = await auth.registerDriver(
        fullName: _fullNameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        vehicleType: _selectedVehicleType ?? vehicleTypes.first,
        licensePlateNumber: _licensePlateController.text.trim().toUpperCase(),
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        vehicleModel: _vehicleModelController.text.trim().isEmpty ? null : _vehicleModelController.text.trim(),
      );

      if (driver != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Registration successful! Logging you in...'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.driverHome,
          (route) => false,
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
          'Driver Registration',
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
                    'Let\'s Register Your Vehicle',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Provide your details and vehicle information',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Full Name
                  _buildFormField(
                    controller: _fullNameController,
                    label: 'Full Name',
                    hint: 'John Doe',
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
                    hint: 'john@example.com',
                    icon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) return null;
                      return ValidationUtils.validateEmail(value);
                    },
                  ),
                  const SizedBox(height: 24),

                  // Vehicle Type Dropdown
                  Text(
                    'Vehicle Type *',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildDropdown(
                    value: _selectedVehicleType,
                    items: vehicleTypes,
                    onChanged: (value) {
                      setState(() => _selectedVehicleType = value);
                    },
                  ),
                  const SizedBox(height: 16),

                  // License Plate Number
                  _buildFormField(
                    controller: _licensePlateController,
                    label: 'License Plate Number',
                    hint: 'RAJ 123 AA',
                    icon: Icons.directions_car,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'License plate is required';
                      }
                      if (value.length < 4) {
                        return 'License plate must be at least 4 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Vehicle Model (Optional)
                  _buildFormField(
                    controller: _vehicleModelController,
                    label: 'Vehicle Model (Optional)',
                    hint: 'Corolla / Civic',
                    icon: Icons.badge,
                  ),
                  const SizedBox(height: 16),

                  // Vehicle Color (Optional)
                  _buildFormField(
                    controller: _vehicleColorController,
                    label: 'Vehicle Color (Optional)',
                    hint: 'Red / Blue',
                    icon: Icons.palette,
                  ),
                  const SizedBox(height: 32),

                  // Register Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: PrimaryButton(
                      text: _isLoading ? 'Registering...' : 'Complete Registration',
                      onPressed: _isLoading ? null : _registerDriver,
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
