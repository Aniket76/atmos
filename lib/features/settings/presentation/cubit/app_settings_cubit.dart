import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';

/// App-wide theme, units and language.
///
/// The state is the [AppSettings] entity. It starts from the settings that
/// `bootstrap` loaded before `runApp`, so the first frame already has the
/// saved theme and language (F1). Phase 4 adds the update use cases.
@injectable
class AppSettingsCubit extends Cubit<AppSettings> {
  /// Creates the cubit with the [initialState] settings loaded at start-up.
  new(@factoryParam super.initialState);
}
