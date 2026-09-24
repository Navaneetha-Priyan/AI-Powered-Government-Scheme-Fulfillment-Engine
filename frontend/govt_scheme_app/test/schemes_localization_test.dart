import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:govt_scheme_app/core/utils/presentation_text.dart';
import 'package:govt_scheme_app/l10n/generated/app_localizations.dart';
import 'package:govt_scheme_app/l10n/generated/app_localizations_en.dart';
import 'package:govt_scheme_app/l10n/generated/app_localizations_ta.dart';
import 'package:govt_scheme_app/models/eligibility.dart';
import 'package:govt_scheme_app/models/government_scheme.dart';
import 'package:govt_scheme_app/providers/eligibility_provider.dart';
import 'package:govt_scheme_app/providers/scheme_provider.dart';
import 'package:govt_scheme_app/repositories/eligibility_repository.dart';
import 'package:govt_scheme_app/repositories/scheme_repository.dart';
import 'package:govt_scheme_app/screens/schemes/scheme_detail_screen.dart';
import 'package:govt_scheme_app/screens/schemes/schemes_screen.dart';

part 'schemes_localization_test.strings.dart';
part 'schemes_localization_test.tamil.dart';
part 'schemes_localization_test.widgets.dart';

/// Entry point: the actual assertions live in the part files so this file
/// stays small and reviewable.
void main() {
  assertSchemeChromeStrings();
  assertSchemeTamilStrings();
  assertSchemeLocaleWidgets();
}

