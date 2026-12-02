import 'dart:async';
import 'dart:io';

import 'package:alchemist/alchemist.dart';

/// Applies to every test under `test/`, including the `very_good test`
/// bundle, which lives in this folder.
///
/// Alchemist writes two sets of goldens: `ci/` (text drawn as blocks, the
/// same on every OS) and `macos/` (real fonts, for reviewing). CI compares
/// only the `ci/` set, because platform text rendering differs between OSes.
///
/// Golden scenarios host their own `MaterialApp` with the Atmos theme (see
/// `test/helpers/golden_frame.dart`), so no theme is set here.
Future<void> testExecutable(FutureOr<void> Function() testMain) {
  final isCi = Platform.environment.containsKey('CI');
  return AlchemistConfig.runWithConfig(
    config: AlchemistConfig(
      platformGoldensConfig: PlatformGoldensConfig(enabled: !isCi),
    ),
    run: () async {
      await testMain();
    },
  );
}
