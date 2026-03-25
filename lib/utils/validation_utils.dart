/// Validation utilities for form inputs and data.
class ValidationUtils {
  ValidationUtils._();

  /// Validate email format.
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value)) {
      return 'Invalid email format';
    }
    return null;
  }

  /// Validate password strength.
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain lowercase letters';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain uppercase letters';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain numbers';
    }
    return null;
  }

  /// Validate phone number.
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    final phoneRegex = RegExp(r'^[0-9+\-\(\)\s]+$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Invalid phone number format';
    }
    if (value.replaceAll(RegExp(r'[^\d]'), '').length < 10) {
      return 'Phone number must have at least 10 digits';
    }
    return null;
  }

  /// Validate non-empty text field.
  static String? validateNotEmpty(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    if (value.trim().isEmpty) {
      return '$fieldName cannot be empty';
    }
    return null;
  }

  /// Validate name format.
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.trim().isEmpty) {
      return 'Name cannot be empty';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (value.length > 100) {
      return 'Name must be less than 100 characters';
    }
    return null;
  }

  /// Validate minimum text length.
  static String? validateMinLength(
    String? value, {
    required int minLength,
    String fieldName = 'This field',
  }) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    if (value.length < minLength) {
      return '$fieldName must be at least $minLength characters';
    }
    return null;
  }
}

/// Format utilities for displaying data.
class FormatUtils {
  FormatUtils._();

  /// Format distance in kilometers.
  static String formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).toStringAsFixed(0)}m';
    }
    return '${distanceKm.toStringAsFixed(1)}km';
  }

  /// Format coordinates.
  static String formatCoordinates(double latitude, double longitude) {
    return '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
  }

  /// Format time difference as relative text.
  static String formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.month}/${dateTime.day}/${dateTime.year}';
    }
  }

  /// Format percentage value.
  static String formatPercentage(double value) {
    return '${(value * 100).toStringAsFixed(0)}%';
  }

  /// Format confidence score as readable text.
  static String formatConfidence(double score) {
    if (score < 0.3) return 'Low';
    if (score < 0.6) return 'Medium';
    if (score < 0.85) return 'High';
    return 'Very High';
  }
}

/// String utilities for common text operations.
class StringUtils {
  StringUtils._();

  /// Capitalize first letter of string.
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  /// Truncate text to a maximum length.
  static String truncate(String text, {int maxLength = 50}) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  /// Convert snake_case to readable text.
  static String snakeCaseToWords(String text) {
    return text
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => capitalize(word))
        .join(' ');
  }
}

/// Error handling utilities.
class ErrorUtils {
  ErrorUtils._();

  /// Human-readable error message from exception.
  static String getErrorMessage(dynamic error) {
    if (error is String) {
      return error;
    }
    if (error.toString().contains('FirebaseException')) {
      return _mapFirebaseError(error.toString());
    }
    if (error.toString().contains('socket')) {
      return 'Network error. Please check your connection.';
    }
    if (error.toString().contains('timeout')) {
      return 'Request timed out. Please try again.';
    }
    return error.toString().isNotEmpty
        ? error.toString()
        : 'An unexpected error occurred';
  }

  /// Map Firebase error codes to messages.
  static String _mapFirebaseError(String errorString) {
    if (errorString.contains('email-already-in-use')) {
      return 'This email is already registered.';
    }
    if (errorString.contains('invalid-email')) {
      return 'Invalid email address.';
    }
    if (errorString.contains('wrong-password')) {
      return 'Incorrect password.';
    }
    if (errorString.contains('user-not-found')) {
      return 'No account found with this email.';
    }
    if (errorString.contains('weak-password')) {
      return 'Password is too weak.';
    }
    if (errorString.contains('permission-denied')) {
      return 'You don\'t have permission to perform this action.';
    }
    return 'Firebase error occurred. Please try again.';
  }
}
