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
  String get chooseYourCity => 'Choose your city';

  @override
  String get chooseCityHelper => 'This city will be used when location is off';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get searchEmptyTitle => 'Search any city in the world';

  @override
  String get searchEmptyBody =>
      'Type a city name. Your recent searches will show up here.';

  @override
  String searchNoResultsTitle({required String query}) {
    return 'No cities match “$query”';
  }

  @override
  String get searchNoResultsBody =>
      'Check the spelling or try a nearby larger city.';

  @override
  String get searchOfflineTitle => 'Can\'t search while offline';

  @override
  String get searchOfflineBody =>
      'Your recent cities still open with their saved weather.';

  @override
  String get searchErrorBody =>
      'We couldn\'t search right now. Please try again.';

  @override
  String get clearRecentsTitle => 'Clear recent searches?';

  @override
  String clearRecentsBody({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This removes all $count recent cities.',
      one: 'This removes 1 recent city.',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Clear';

  @override
  String placeStateCountry({required String state, required String country}) {
    return '$state, $country';
  }

  @override
  String favoritesCount({required int count, required int max}) {
    return '$count of $max';
  }

  @override
  String get addToFavorites => 'Add to favourites';

  @override
  String get removeFromFavorites => 'Remove from favourites';

  @override
  String favoritesLimitReached({required int max}) {
    return 'You can save up to $max cities';
  }

  @override
  String cityRemoved({required String city}) {
    return '$city removed';
  }

  @override
  String get undo => 'Undo';

  @override
  String get favoritesEmptyTitle => 'No favourite cities yet';

  @override
  String get favoritesEmptyBody =>
      'Save cities to check their weather at a glance.';

  @override
  String favoritesCountSemanticLabel({required int count, required int max}) {
    return '$count of $max cities saved';
  }

  @override
  String favoriteSubtitle({
    required String country,
    required String condition,
  }) {
    return '$country · $condition';
  }

  @override
  String favoriteTileSemanticLabel({
    required String city,
    required String country,
    required String temp,
    required String condition,
  }) {
    return '$city, $country, $temp degrees, $condition';
  }

  @override
  String favoriteTileStatusSemanticLabel({
    required String label,
    required String status,
  }) {
    return '$label, $status';
  }

  @override
  String favoriteLoadingSemanticLabel({required String city}) {
    return '$city, loading weather';
  }

  @override
  String get favoriteLoadFailed => 'Couldn\'t load weather';

  @override
  String favoriteSavedAgo({required String age}) {
    return 'Saved $age';
  }

  @override
  String favoriteRefreshFailed({required String age}) {
    return 'Couldn\'t refresh · saved $age';
  }

  @override
  String ageMinutes({required int minutes}) {
    return '$minutes min ago';
  }

  @override
  String ageHours({required int hours}) {
    return '$hours h ago';
  }

  @override
  String ageDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get remove => 'Remove';

  @override
  String reorderCity({required String city}) {
    return 'Reorder $city';
  }

  @override
  String get units => 'Units';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get homeCity => 'Home city';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsLocation => 'Location';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsDeveloper => 'Developer';

  @override
  String get unitsMetric => 'Metric';

  @override
  String get unitsImperial => 'Imperial';

  @override
  String get unitsMetricValue => 'Metric (°C)';

  @override
  String get unitsImperialValue => 'Imperial (°F)';

  @override
  String get unitsMetricDetail => '°C · km/h · hPa · km';

  @override
  String get unitsImperialDetail => '°F · mph · inHg · mi';

  @override
  String get themeSystem => 'System';

  @override
  String get themeSystemDefault => 'System default';

  @override
  String get themeSystemDetail => 'Follows your device setting';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageNameEnglish => 'English';

  @override
  String get languageNameHindi => 'हिन्दी';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get homeCityNotSet => 'Not set';

  @override
  String get version => 'Version';

  @override
  String versionValue({required String version, required String build}) {
    return '$version ($build)';
  }

  @override
  String get flavor => 'Flavor';

  @override
  String get openSourceLicences => 'Open-source licences';

  @override
  String get appName => 'Weather';

  @override
  String get logs => 'Logs';

  @override
  String get forceCrash => 'Force crash';

  @override
  String get forceCrashTitle => 'Force a test crash?';

  @override
  String get forceCrashBody =>
      'This throws a test error and reports it as a crash.';

  @override
  String get forceCrashConfirm => 'Crash now';

  @override
  String get clearCache => 'Clear cache';

  @override
  String get clearCacheTitle => 'Clear cached weather?';

  @override
  String get clearCacheBody =>
      'Saved forecasts are removed. Favourites, recent searches and settings stay.';

  @override
  String get cacheCleared => 'Cache cleared';

  @override
  String settingsValueSemanticLabel({
    required String label,
    required String value,
  }) {
    return '$label, $value';
  }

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
  String get homeNoLocationTitle => 'Where should we look?';

  @override
  String get homeNoLocationBody =>
      'Turn on location or pick a city to see the forecast.';

  @override
  String get enableLocation => 'Enable location';

  @override
  String get noConnectionShowingSaved => 'No connection. Showing saved weather';

  @override
  String get updatedJustNow => 'Updated just now';

  @override
  String updatedHoursAgo({required int hours}) {
    return 'Updated $hours h ago';
  }

  @override
  String updatedDaysAgo({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Updated $days days ago',
      one: 'Updated 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String heroCaption({required String country, required String date}) {
    return '$country · $date';
  }

  @override
  String feelsLikeHighLow({
    required String feelsLike,
    required String high,
    required String low,
  }) {
    return 'Feels like $feelsLike · H $high · L $low';
  }

  @override
  String heroSemanticLabel({
    required String city,
    required String temp,
    required String condition,
    required String feelsLike,
    required String high,
    required String low,
  }) {
    return '$city, $temp degrees, $condition, feels like $feelsLike, high $high, low $low';
  }

  @override
  String hourlySemanticLabel({
    required String time,
    required String temp,
    required String condition,
  }) {
    return '$time, $temp degrees, $condition';
  }

  @override
  String hourlySemanticLabelWithRain({
    required String time,
    required String temp,
    required String condition,
    required int percent,
  }) {
    return '$time, $temp degrees, $condition, $percent percent chance of rain';
  }

  @override
  String dailySemanticLabel({
    required String day,
    required String high,
    required String low,
    required String condition,
  }) {
    return '$day, high $high, low $low, $condition, opens details';
  }

  @override
  String aqiSemanticLabel({required int aqi, required String label}) {
    return 'Air quality $aqi of 5, $label';
  }

  @override
  String get aqiGood => 'Good';

  @override
  String get aqiFair => 'Fair';

  @override
  String get aqiModerate => 'Moderate';

  @override
  String get aqiPoor => 'Poor';

  @override
  String get aqiVeryPoor => 'Very poor';

  @override
  String get pollutantPm25 => 'PM2.5';

  @override
  String get pollutantPm10 => 'PM10';

  @override
  String get pollutantO3 => 'O₃';

  @override
  String get pollutantNo2 => 'NO₂';

  @override
  String get unitMicrogramsPerCubicMetre => 'µg/m³';

  @override
  String windSemanticLabel({
    required String speed,
    required String units,
    required String direction,
  }) {
    String _temp0 = intl.Intl.selectLogic(units, {
      'imperial': 'miles per hour',
      'other': 'kilometres per hour',
    });
    return 'Wind $speed $_temp0 from $direction';
  }

  @override
  String compassShort({required String direction}) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'n': 'N',
      'ne': 'NE',
      'e': 'E',
      'se': 'SE',
      's': 'S',
      'sw': 'SW',
      'w': 'W',
      'other': 'NW',
    });
    return '$_temp0';
  }

  @override
  String compassLong({required String direction}) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'n': 'north',
      'ne': 'north-east',
      'e': 'east',
      'se': 'south-east',
      's': 'south',
      'sw': 'south-west',
      'w': 'west',
      'other': 'north-west',
    });
    return '$_temp0';
  }

  @override
  String sunriseSunsetSemanticLabel({
    required String sunrise,
    required String sunset,
  }) {
    return 'Sunrise $sunrise, sunset $sunset';
  }

  @override
  String degreesValue({required String value}) {
    return '$value°';
  }

  @override
  String percentValue({required String value}) {
    return '$value%';
  }

  @override
  String get unitCelsius => '°C';

  @override
  String get unitFahrenheit => '°F';

  @override
  String get unitKmh => 'km/h';

  @override
  String get unitMph => 'mph';

  @override
  String get unitHpa => 'hPa';

  @override
  String get unitInHg => 'inHg';

  @override
  String get unitKm => 'km';

  @override
  String get unitMi => 'mi';

  @override
  String valueWithUnit({required String value, required String unit}) {
    return '$value $unit';
  }

  @override
  String get everyThreeHours => 'Every 3 hours';

  @override
  String daySummarySemanticLabel({
    required String day,
    required String date,
    required String condition,
    required String high,
    required String low,
  }) {
    return '$day, $date, $condition, high $high, low $low';
  }

  @override
  String daySlotSemanticLabel({
    required String time,
    required String temp,
    required String condition,
    required int rain,
    required String speed,
    required String units,
    required int humidity,
  }) {
    String _temp0 = intl.Intl.selectLogic(units, {
      'imperial': 'miles per hour',
      'other': 'kilometres per hour',
    });
    return '$time, $temp degrees, $condition, $rain percent chance of rain, wind $speed $_temp0, humidity $humidity percent';
  }

  @override
  String get loading => 'Loading';

  @override
  String get devRibbon => 'DEV';
}
