// coverage:ignore-file

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabHome => 'Home';

  @override
  String get tabFavorites => 'Favourites';

  @override
  String get tabSettings => 'Settings';

  @override
  String get onboardingTitle => 'Weather for where you are';

  @override
  String get onboardingUseLocation => 'Use my location';

  @override
  String get onboardingSearchInstead => 'Search a city instead';

  @override
  String get onboardingBody =>
      'Allow location access to see the forecast for your current spot. You can always search for any city instead.';

  @override
  String get onboardingPrivacyNote =>
      'Your location is only sent to OpenWeather as coordinates to fetch weather.';

  @override
  String feelsLike({required String temp}) {
    return 'Feels like $temp';
  }

  @override
  String highLow({required String high, required String low}) {
    return 'H $high · L $low';
  }

  @override
  String get next24Hours => 'Next 24 hours';

  @override
  String get fiveDayForecast => '5-day forecast';

  @override
  String get details => 'Details';

  @override
  String get humidity => 'Humidity';

  @override
  String get wind => 'Wind';

  @override
  String get pressure => 'Pressure';

  @override
  String get visibility => 'Visibility';

  @override
  String get cloudCover => 'Cloud cover';

  @override
  String get sunrise => 'Sunrise';

  @override
  String get sunset => 'Sunset';

  @override
  String get airQuality => 'Air quality';

  @override
  String get now => 'Now';

  @override
  String get today => 'Today';

  @override
  String updatedAgo({required int minutes}) {
    return 'Updated $minutes min ago';
  }

  @override
  String get offlineBanner => 'You\'re offline · Showing saved weather';

  @override
  String get retry => 'Retry';

  @override
  String get searchHint => 'Search for a city';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get clearAll => 'Clear all';

  @override
  String favoritesCount({required int count, required int max}) {
    return '$count of $max';
  }

  @override
  String cityRemoved({required String city}) {
    return '$city removed';
  }

  @override
  String get undo => 'Undo';

  @override
  String get units => 'Units';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get homeCity => 'Home city';

  @override
  String get condClear => 'Clear';

  @override
  String get condPartlyCloudy => 'Partly cloudy';

  @override
  String get condCloudy => 'Cloudy';

  @override
  String get condDrizzle => 'Drizzle';

  @override
  String get condRain => 'Rain';

  @override
  String get condHeavyRain => 'Heavy rain';

  @override
  String get condThunderstorm => 'Thunderstorm';

  @override
  String get condSnow => 'Snow';

  @override
  String get condMist => 'Mist';

  @override
  String get condHaze => 'Haze';

  @override
  String get condFog => 'Fog';

  @override
  String get condDust => 'Dust';

  @override
  String get condSmoke => 'Smoke';

  @override
  String get errorNetworkTitle => 'You\'re offline';

  @override
  String get errorNetworkBody =>
      'Connect to the internet to load the forecast.';

  @override
  String get errorUnauthorizedTitle => 'Weather service unavailable';

  @override
  String get errorUnauthorizedBody =>
      'We couldn\'t connect to the weather service. Please try again later.';

  @override
  String get errorUnauthorizedDevHint =>
      '401 — check OPENWEATHER_API_KEY in env/dev.json';

  @override
  String get errorNotFoundTitle => 'City not found';

  @override
  String get errorNotFoundBody => 'We couldn\'t find weather for this place.';

  @override
  String get errorRateLimitTitle => 'Too many requests';

  @override
  String get errorRateLimitBody => 'Please wait a minute and try again.';

  @override
  String get errorGenericTitle => 'Something went wrong';

  @override
  String get errorGenericBody =>
      'We couldn\'t load the weather. Please try again.';

  @override
  String get errorLocationServiceDisabledTitle => 'Location services are off';

  @override
  String get errorLocationServiceDisabledBody =>
      'Turn on location to see weather where you are.';

  @override
  String get errorLocationPermissionDeniedTitle => 'Location access needed';

  @override
  String get errorLocationPermissionDeniedBody =>
      'Allow location to see weather where you are, or search for a city.';

  @override
  String get errorLocationPermanentlyDeniedTitle => 'Location access is off';

  @override
  String get errorLocationPermanentlyDeniedBody =>
      'Allow location for Weather in Settings, or search for a city.';

  @override
  String get cancel => 'Cancel';

  @override
  String get searchAgain => 'Search again';

  @override
  String get openSettings => 'Open settings';

  @override
  String get turnOnLocation => 'Turn on location';

  @override
  String get searchCity => 'Search a city';

  @override
  String get allowLocation => 'Allow location';

  @override
  String get loading => 'Loading';

  @override
  String get devRibbon => 'DEV';
}
