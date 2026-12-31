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
}
