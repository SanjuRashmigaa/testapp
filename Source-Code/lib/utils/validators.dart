import '../core/constants.dart';

abstract final class Validators {
  static String? validateTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a brief title for your request.';
    }
    if (trimmed.length < AppConstants.minTitleLength) {
      return 'Title must be at least ${AppConstants.minTitleLength} characters.';
    }
    if (trimmed.length > AppConstants.maxTitleLength) {
      return 'Title must be under ${AppConstants.maxTitleLength} characters.';
    }
    return null;
  }

  static String? validateDescription(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please describe what kind of help is needed.';
    }
    if (trimmed.length < AppConstants.minDescriptionLength) {
      return 'Add a few more details (at least ${AppConstants.minDescriptionLength} characters).';
    }
    if (trimmed.length > AppConstants.maxDescriptionLength) {
      return 'Description must be under ${AppConstants.maxDescriptionLength} characters.';
    }
    return null;
  }

  static String? validateNeighborhood(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your neighborhood or street area.';
    }
    if (trimmed.length > AppConstants.maxNeighborhoodLength) {
      return 'Area name must be under ${AppConstants.maxNeighborhoodLength} characters.';
    }
    return null;
  }

  static String? validateTimeframe(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please specify when help is needed.';
    }
    return null;
  }

  static String? validateOfferMessage(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Write a short note explaining how you can help.';
    }
    if (trimmed.length < 8) {
      return 'Please write at least 8 characters.';
    }
    if (trimmed.length > AppConstants.maxOfferMessageLength) {
      return 'Message must be under ${AppConstants.maxOfferMessageLength} characters.';
    }
    return null;
  }

  static String? validateContactNote(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > 80) {
      return 'Contact note must be under 80 characters.';
    }
    return null;
  }

  static String? validateDisplayName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Display name cannot be empty.';
    }
    if (trimmed.length < 2) {
      return 'Display name must be at least 2 characters.';
    }
    if (trimmed.length > 40) {
      return 'Display name must be under 40 characters.';
    }
    return null;
  }

  static String? validateBio(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > AppConstants.maxBioLength) {
      return 'Bio must be under ${AppConstants.maxBioLength} characters.';
    }
    return null;
  }

  static String? validatePhotoUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      return 'Enter a valid http(s) image URL or leave blank.';
    }
    return null;
  }

  static final RegExp _emailPattern =
      RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');
  static final RegExp _phonePattern = RegExp(r'^\+?[0-9\s\-]{7,15}$');

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address (e.g., name@example.com).';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your phone number.';
    }
    if (!_phonePattern.hasMatch(trimmed)) {
      return 'Enter a valid phone number (7–15 digits).';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Please enter a password.';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters long.';
    }
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Include at least one uppercase letter.';
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'Include at least one lowercase letter.';
    }
    if (!RegExp(r'\d').hasMatch(password)) {
      return 'Include at least one number.';
    }
    return null;
  }

  static String? validateLoginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password.';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != original) {
      return 'Passwords do not match.';
    }
    return null;
  }
}
