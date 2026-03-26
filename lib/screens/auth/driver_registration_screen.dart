import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import '../../services/auth_service.dart';
import '../../utils/validation_utils.dart';
import '../../widgets/common_widgets.dart';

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
  final _licensePlateController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _vehicleColorController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _selectedVehicleMake;
  String? _selectedVehicleBodyType;
  final vehicleMakes = [
    'Toyota',
    'Honda',
    'Nissan',
    'BMW',
    'Mercedes',
    'Ford',
    'Mazda',
    'Volkswagen',
    'Other',
  ];
  final vehicleBodyTypes = [
    'Sedan',
    'Hatchback',
    'SUV',
    'Pickup',
    'Van',
    'Motorcycle',
    'Truck',
    'Bus',
    'Other',
  ];

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _licensePlateController.dispose();
    _vehicleModelController.dispose();
    _vehicleColorController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
        vehicleType: _selectedVehicleMake ?? vehicleMakes.first,
        vehicleBodyType: _selectedVehicleBodyType ?? vehicleBodyTypes.first,
        licensePlateNumber: _licensePlateController.text.trim().toUpperCase(),
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        vehicleModel: _vehicleModelController.text.trim().isEmpty ? null : _vehicleModelController.text.trim(),
        vehicleColor: _vehicleColorController.text.trim().isEmpty ? null : _vehicleColorController.text.trim(),
        password: _passwordController.text,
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
    const driverAccent = AppTheme.successColor;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: driverAccent.withValues(alpha: 0.12),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: driverAccent.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.directions_car_rounded, color: driverAccent, size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              'Driver sign-up',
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
                    'Register as a driver',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This form is only for motorists. You will add your plate number and type of car below.',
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
                      color: driverAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: driverAccent.withValues(alpha: 0.35)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: driverAccent, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Mechanics must use the separate workshop registration (RDB certificate).',
                            style: GoogleFonts.inter(color: Colors.white70, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Personal details',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: driverAccent,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Full Name
                  _buildFormField(
                    controller: _fullNameController,
                    label: 'Full name',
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

                  // Email (required for Firebase account)
                  _buildFormField(
                    controller: _emailController,
                    label: 'Email',
                    hint: 'john@example.com',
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
                  const SizedBox(height: 28),

                  GlassCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.pin_drop_rounded, color: driverAccent, size: 22),
                            const SizedBox(width: 8),
                            Text(
                              'Vehicle details',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Plate number and type of car are required.',
                          style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted),
                        ),
                        const SizedBox(height: 16),
                        _buildFormField(
                          controller: _licensePlateController,
                          label: 'Plate number',
                          hint: 'e.g. RAB 123 A',
                          icon: Icons.confirmation_number_outlined,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Plate number is required';
                            }
                            if (value.length < 4) {
                              return 'Enter a valid plate number';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Type of car *',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildDropdown(
                          value: _selectedVehicleBodyType,
                          items: vehicleBodyTypes,
                          onChanged: (value) {
                            setState(() => _selectedVehicleBodyType = value);
                          },
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Vehicle make (brand) *',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildDropdown(
                          value: _selectedVehicleMake,
                          items: vehicleMakes,
                          onChanged: (value) {
                            setState(() => _selectedVehicleMake = value);
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildFormField(
                          controller: _vehicleModelController,
                          label: 'Model (optional)',
                          hint: 'Corolla / Civic',
                          icon: Icons.badge_outlined,
                        ),
                        const SizedBox(height: 16),
                        _buildFormField(
                          controller: _vehicleColorController,
                          label: 'Color (optional)',
                          hint: 'Red / Blue',
                          icon: Icons.palette_outlined,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: PrimaryButton(
                      text: _isLoading ? 'Registering...' : 'Register as driver',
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
