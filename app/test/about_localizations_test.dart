import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arman_vpn/app_settings.dart';
import 'package:arman_vpn/l10n/app_localizations.dart';

void main() {
  test('every supported language has the complete NOVA About copy', () async {
    for (final language in AppSettings.supportedLanguages) {
      final l = await AppLocalizations.delegate.load(
        AppSettings.localeOf(language),
      );
      for (final value in [
        l.aboutTagline,
        l.aboutIntroTitle,
        l.aboutIntroBody,
        l.aboutFeaturesTitle,
        l.aboutFeatureSimple,
        l.aboutFeatureReliable,
        l.aboutFeatureThemes,
        l.aboutFeatureControls,
        l.aboutTechnologyTitle,
        l.aboutTechnologyBody,
        l.aboutOpenSourceBody,
        l.aboutPrivacyTitle,
        l.aboutPrivacyBody,
        l.aboutPrivacyNote,
        l.aboutDeveloperTitle,
        l.aboutDeveloperLabel,
        l.aboutLicenseLabel,
      ]) {
        expect(value.trim(), isNotEmpty, reason: language);
      }
      expect(l.aboutIntroBody, contains('NOVA VPN'), reason: language);
      expect(l.aboutTechnologyBody, contains('Mozilla'), reason: language);
      expect(l.aboutTechnologyBody, contains('Fastly'), reason: language);
      expect(
        l.aboutTechnologyBody,
        contains('Firefox Account'),
        reason: language,
      );
      expect(l.aboutPrivacyBody, contains('Mozilla'), reason: language);
    }
  });
}
