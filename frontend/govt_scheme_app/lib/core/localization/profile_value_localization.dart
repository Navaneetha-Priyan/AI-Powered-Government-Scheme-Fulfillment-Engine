import '../../l10n/generated/app_localizations.dart';

/// Localized presentation of application-controlled categorical profile
/// values (backend enums and controlled pickers).
///
/// Only values the application itself controls — the `gender` enum, known
/// states, known occupations — are mapped here, and always through
/// [AppLocalizations] so the active locale decides the output. Arbitrary
/// backend strings (names, community codes, free-text occupations, ...) are
/// never translated: each method returns `null` for unknown values so the
/// caller can fall back to the original data untouched.
extension ProfileValueLocalization on AppLocalizations {
  /// Lower-cases, trims and turns `_` into spaces so enum-style values such
  /// as `prefer_not_to_say` and display-style values such as `Prefer not to
  /// say` normalize to the same lookup key.
  static String _normalize(String? raw) =>
      (raw ?? '').trim().toLowerCase().replaceAll('_', ' ');

  /// Localized gender for backend enum values
  /// (`male`, `female`, `other`, `prefer_not_to_say`), or `null` when [raw]
  /// is not a known controlled value.
  String? localizedGender(String? raw) {
    switch (_normalize(raw)) {
      case 'male':
        return genderMale;
      case 'female':
        return genderFemale;
      case 'other':
        return genderOther;
      case 'prefer not to say':
        return genderPreferNotToSay;
      default:
        return null;
    }
  }

  /// Localized state name for known states, or `null` for any other
  /// (arbitrary) state string, which is then shown unchanged.
  String? localizedState(String? raw) {
    switch (_normalize(raw)) {
      case 'tamil nadu':
        return stateTamilNadu;
      default:
        return null;
    }
  }

  /// Localized district name for known districts, or `null` for any other
  /// (arbitrary) district string, which is then shown unchanged.
  String? localizedDistrict(String? raw) {
    switch (_normalize(raw)) {
      case 'virudhunagar':
        return districtVirudhunagar;
      default:
        return null;
    }
  }

  /// Localized occupation for known controlled occupations, or `null` so
  /// free-text backend occupations pass through untouched.
  String? localizedOccupation(String? raw) {
    switch (_normalize(raw)) {
      case 'farmer':
        return farmer;
      default:
        return null;
    }
  }

  /// User-friendly localized language name for a stored language code, so
  /// raw codes such as `en` / `ta` are never shown to the user.
  String localizedLanguageName(String? code) {
    switch ((code ?? '').trim().toLowerCase()) {
      case 'en':
        return languageEnglishName;
      case 'ta':
        return languageTamil;
      default:
        return unknown;
    }
  }
}