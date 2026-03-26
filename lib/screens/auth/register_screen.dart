import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import '../../widgets/common_widgets.dart';

/// Entry point for sign-up: **driver**, **mechanic**, and **admin** each use a
/// dedicated screen. This page only routes; it does not collect account data.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      'Create an account',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Choose how you will use Roadside Assist',
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pick your role — each flow uses a different form (vehicle details, '
                  'RDB certificate, or admin invite code).',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    height: 1.4,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 28),

                _RoleCard(
                  title: 'Driver',
                  subtitle: 'Roadside help for your vehicle',
                  bullet1: 'Plate number & type of car',
                  bullet2: 'Personal details & password',
                  icon: Icons.directions_car_rounded,
                  accent: AppTheme.successColor,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.driverRegistration),
                ),
                const SizedBox(height: 16),
                _RoleCard(
                  title: 'Mechanic / workshop',
                  subtitle: 'Offer services after approval',
                  bullet1: 'RDB certificate (PDF)',
                  bullet2: 'Garage & professional details',
                  icon: Icons.handyman_rounded,
                  accent: AppTheme.accentColor,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.mechanicRegistration),
                ),
                const SizedBox(height: 16),
                _RoleCard(
                  title: 'Administrator',
                  subtitle: 'Manage users & approvals',
                  bullet1: 'Valid invite code required',
                  bullet2: 'Email, phone & password',
                  icon: Icons.admin_panel_settings_rounded,
                  accent: const Color(0xFF6C63FF),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.adminRegistration),
                ),

                const SizedBox(height: 32),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Already have an account? Sign in',
                      style: GoogleFonts.inter(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.bullet1,
    required this.bullet2,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String bullet1;
  final String bullet2;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: GlassCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: accent.withValues(alpha: 0.5)),
                ),
                child: Icon(icon, color: accent, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _Bullet(accent, bullet1),
                    const SizedBox(height: 6),
                    _Bullet(accent, bullet2),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          'Continue',
                          style: GoogleFonts.inter(
                            color: accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Icon(Icons.chevron_right, color: accent, size: 20),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.color, this.text);

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.inter(fontSize: 13, color: Colors.white70),
          ),
        ),
      ],
    );
  }
}
