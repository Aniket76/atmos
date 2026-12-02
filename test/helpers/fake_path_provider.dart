import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every path_provider call with [directory], so code that opens the
/// real database file (drift_flutter's `driftDatabase`) runs in a unit test.
///
/// Call it inside a test or `setUp`; [tearDownFakePathProvider] undoes it.
void fakePathProvider(String directory) {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, (_) async => directory);
}

/// Removes the handler installed by [fakePathProvider].
void tearDownFakePathProvider() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, null);
}

const _channel = MethodChannel('plugins.flutter.io/path_provider');
