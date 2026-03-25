import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// SMS/USSD fallback communication service for low-connectivity environments.
///
/// In production, this would integrate with an SMS gateway API
/// (e.g., Twilio, Africa's Talking) for server-side SMS dispatch.
/// Currently uses native SMS app and USSD dialer as fallback.
class SmsService {
  /// Emergency contact number (configurable).
  static const String emergencyNumber = '+1234567890';

  /// USSD code for roadside assistance service.
  static const String ussdCode = '*384*123#';

  /// Send an SMS with assistance request details.
  ///
  /// Uses the device's native SMS app as a fallback.
  Future<bool> sendSmsRequest({
    required String phoneNumber,
    required String message,
  }) async {
    try {
      final uri = Uri(
        scheme: 'sms',
        path: phoneNumber,
        queryParameters: {'body': message},
      );
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return true;
      }
      debugPrint('SMS not available on this device.');
      return false;
    } catch (e) {
      debugPrint('Error sending SMS: $e');
      return false;
    }
  }

  /// Format an emergency assistance SMS message.
  String formatEmergencyMessage({
    required String driverName,
    required String vehicleInfo,
    required double latitude,
    required double longitude,
    String? diagnosisResult,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('🚨 ROADSIDE ASSISTANCE REQUEST');
    buffer.writeln('Driver: $driverName');
    buffer.writeln('Vehicle: $vehicleInfo');
    buffer.writeln('Location: $latitude, $longitude');
    buffer.writeln(
        'Maps: https://maps.google.com/?q=$latitude,$longitude');
    if (diagnosisResult != null) {
      buffer.writeln('Issue: $diagnosisResult');
    }
    buffer.writeln('Time: ${DateTime.now().toIso8601String()}');
    return buffer.toString();
  }

  /// Dial a USSD code for fallback communication.
  Future<bool> dialUssd(String ussdCode) async {
    try {
      final uri = Uri(scheme: 'tel', path: ussdCode);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error dialing USSD: $e');
      return false;
    }
  }

  /// Send emergency request via SMS to the emergency contact.
  Future<bool> sendEmergencyRequest({
    required String driverName,
    required String vehicleInfo,
    required double latitude,
    required double longitude,
    String? diagnosisResult,
  }) async {
    final message = formatEmergencyMessage(
      driverName: driverName,
      vehicleInfo: vehicleInfo,
      latitude: latitude,
      longitude: longitude,
      diagnosisResult: diagnosisResult,
    );
    return sendSmsRequest(
      phoneNumber: emergencyNumber,
      message: message,
    );
  }

  /// Make a direct phone call to a service provider.
  Future<bool> callProvider(String phoneNumber) async {
    try {
      final uri = Uri(scheme: 'tel', path: phoneNumber);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error making call: $e');
      return false;
    }
  }
}
