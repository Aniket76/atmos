// coverage:ignore-file
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// Navigation tab: the weather for the current or home city.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Navigation tab: the saved cities list.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get tabFavorites;

  /// Navigation tab: app settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// Onboarding screen title.
  ///
  /// In en, this message translates to:
  /// **'Weather for where you are'**
  String get onboardingTitle;

  /// Onboarding primary button: asks for location permission.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get onboardingUseLocation;

  /// Onboarding secondary button: skips location and opens city search.
  ///
  /// In en, this message translates to:
  /// **'Search a city instead'**
  String get onboardingSearchInstead;

  /// Onboarding body under the title: why the app asks for location.
  ///
  /// In en, this message translates to:
  /// **'Allow location access to see the forecast for your current spot. You can always search for any city instead.'**
  String get onboardingBody;

  /// Onboarding caption under the buttons: what happens to the user's location. 'OpenWeather' is a product name; don't translate it.
  ///
  /// In en, this message translates to:
  /// **'Your location is only sent to OpenWeather as coordinates to fetch weather.'**
  String get onboardingPrivacyNote;

  /// Hero line with the apparent temperature. The value is already formatted with its unit.
  ///
  /// In en, this message translates to:
  /// **'Feels like {temp}'**
  String feelsLike({required String temp});

  /// Today's high and low temperatures, already formatted.
  ///
  /// In en, this message translates to:
  /// **'H {high} · L {low}'**
  String highLow({required String high, required String low});

  /// Section header above the hourly forecast strip.
  ///
  /// In en, this message translates to:
  /// **'Next 24 hours'**
  String get next24Hours;

  /// Section header above the daily forecast list.
  ///
  /// In en, this message translates to:
  /// **'5-day forecast'**
  String get fiveDayForecast;

  /// Section header above the weather details grid.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// Detail tile label: relative humidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// Detail tile label: wind speed and direction.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get wind;

  /// Detail tile label: air pressure.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get pressure;

  /// Detail tile label: how far you can see.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get visibility;

  /// Detail tile label: percentage of the sky covered by cloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud cover'**
  String get cloudCover;

  /// Detail tile label: sunrise time.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// Detail tile label: sunset time.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get sunset;

  /// Card title for the air quality index.
  ///
  /// In en, this message translates to:
  /// **'Air quality'**
  String get airQuality;

  /// First tile of the hourly strip: the current hour.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// First row of the daily list: the current day.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// How long ago the weather was fetched.
  ///
  /// In en, this message translates to:
  /// **'Updated {minutes} min ago'**
  String updatedAgo({required int minutes});

  /// Banner shown while the device has no connection and cached data is on screen.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline · Showing saved weather'**
  String get offlineBanner;

  /// Button: tries the failed request again.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Hint text in the city search field.
  ///
  /// In en, this message translates to:
  /// **'Search for a city'**
  String get searchHint;

  /// Section header above the recent searches list.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// Button in the recent searches header: removes every recent search.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// Search header title in pick mode (onboarding home city).
  ///
  /// In en, this message translates to:
  /// **'Choose your city'**
  String get chooseYourCity;

  /// Search helper line under the pick-mode title.
  ///
  /// In en, this message translates to:
  /// **'This city will be used when location is off'**
  String get chooseCityHelper;

  /// Tooltip and screen reader label of the clear (x) button in the search field.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// Search empty state title when there are no recent searches.
  ///
  /// In en, this message translates to:
  /// **'Search any city in the world'**
  String get searchEmptyTitle;

  /// Search empty state body when there are no recent searches.
  ///
  /// In en, this message translates to:
  /// **'Type a city name. Your recent searches will show up here.'**
  String get searchEmptyBody;

  /// Search no-results title. The curly quotes are literal characters.
  ///
  /// In en, this message translates to:
  /// **'No cities match “{query}”'**
  String searchNoResultsTitle({required String query});

  /// Search no-results body.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling or try a nearby larger city.'**
  String get searchNoResultsBody;

  /// Search offline notice title, shown after a search fails without a connection.
  ///
  /// In en, this message translates to:
  /// **'Can\'t search while offline'**
  String get searchOfflineTitle;

  /// Search offline notice body.
  ///
  /// In en, this message translates to:
  /// **'Your recent cities still open with their saved weather.'**
  String get searchOfflineBody;

  /// Search error body. Replaces errorGenericBody in the search context.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t search right now. Please try again.'**
  String get searchErrorBody;

  /// Title of the confirm dialog for Clear all in recent searches.
  ///
  /// In en, this message translates to:
  /// **'Clear recent searches?'**
  String get clearRecentsTitle;

  /// Body of the clear recent searches dialog.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This removes 1 recent city.} other{This removes all {count} recent cities.}}'**
  String clearRecentsBody({required int count});

  /// Destructive button in the clear recent searches dialog.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// A place's subtitle: state, then country code. Without a state only the code shows.
  ///
  /// In en, this message translates to:
  /// **'{state}, {country}'**
  String placeStateCountry({required String state, required String country});

  /// Favourites header counter: saved cities out of the maximum allowed.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String favoritesCount({required int count, required int max});

  /// Tooltip and screen reader label of the outline star on City weather: saves the city.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get addToFavorites;

  /// Tooltip and screen reader label of the filled star on City weather: removes the city from favourites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get removeFromFavorites;

  /// Snackbar when the user taps the star with the maximum number of favourites saved.
  ///
  /// In en, this message translates to:
  /// **'You can save up to {max} cities'**
  String favoritesLimitReached({required int max});

  /// Snackbar after a favourite city is swiped away.
  ///
  /// In en, this message translates to:
  /// **'{city} removed'**
  String cityRemoved({required String city});

  /// Snackbar action: restores what was just removed.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// Empty state title on the Favourites tab.
  ///
  /// In en, this message translates to:
  /// **'No favourite cities yet'**
  String get favoritesEmptyTitle;

  /// Empty state body on the Favourites tab.
  ///
  /// In en, this message translates to:
  /// **'Save cities to check their weather at a glance.'**
  String get favoritesEmptyBody;

  /// Screen reader label of the Favourites header counter.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} cities saved'**
  String favoritesCountSemanticLabel({required int count, required int max});

  /// Favourite tile subtitle: country code and weather condition.
  ///
  /// In en, this message translates to:
  /// **'{country} · {condition}'**
  String favoriteSubtitle({required String country, required String condition});

  /// Screen reader label of a favourite tile with weather.
  ///
  /// In en, this message translates to:
  /// **'{city}, {country}, {temp} degrees, {condition}'**
  String favoriteTileSemanticLabel({
    required String city,
    required String country,
    required String temp,
    required String condition,
  });

  /// Screen reader label of a favourite tile followed by its status line.
  ///
  /// In en, this message translates to:
  /// **'{label}, {status}'**
  String favoriteTileStatusSemanticLabel({
    required String label,
    required String status,
  });

  /// Screen reader label of a favourite tile whose weather is loading.
  ///
  /// In en, this message translates to:
  /// **'{city}, loading weather'**
  String favoriteLoadingSemanticLabel({required String city});

  /// Favourite tile line when there is no weather to show.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load weather'**
  String get favoriteLoadFailed;

  /// Favourite tile status line for stale weather. [age] is a phrase like '25 min ago'.
  ///
  /// In en, this message translates to:
  /// **'Saved {age}'**
  String favoriteSavedAgo({required String age});

  /// Favourite tile status line after a failed refresh. [age] is a phrase like '3 h ago'.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh · saved {age}'**
  String favoriteRefreshFailed({required String age});

  /// Short age phrase for under an hour.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String ageMinutes({required int minutes});

  /// Short age phrase for under a day.
  ///
  /// In en, this message translates to:
  /// **'{hours} h ago'**
  String ageHours({required int hours});

  /// Short age phrase for a day or more.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day ago} other{{days} days ago}}'**
  String ageDays({required int days});

  /// Screen reader action on a favourite tile: removes the city.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// Label of the drag handle on a favourite tile.
  ///
  /// In en, this message translates to:
  /// **'Reorder {city}'**
  String reorderCity({required String city});

  /// Settings tile: metric or imperial units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// Settings tile: system, light or dark theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Settings tile: app language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Settings tile: the city shown when location is off.
  ///
  /// In en, this message translates to:
  /// **'Home city'**
  String get homeCity;

  /// Settings section header: units, theme and language.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// Settings section header: the home city.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get settingsLocation;

  /// Settings section header: version, flavor and licences.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// Settings section header for dev-flavor tools; shown only in the dev build.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get settingsDeveloper;

  /// Units sheet row: metric system.
  ///
  /// In en, this message translates to:
  /// **'Metric'**
  String get unitsMetric;

  /// Units sheet row: imperial system.
  ///
  /// In en, this message translates to:
  /// **'Imperial'**
  String get unitsImperial;

  /// Settings tile value when units are metric.
  ///
  /// In en, this message translates to:
  /// **'Metric (°C)'**
  String get unitsMetricValue;

  /// Settings tile value when units are imperial.
  ///
  /// In en, this message translates to:
  /// **'Imperial (°F)'**
  String get unitsImperialValue;

  /// Units sheet subtitle listing the metric units.
  ///
  /// In en, this message translates to:
  /// **'°C · km/h · hPa · km'**
  String get unitsMetricDetail;

  /// Units sheet subtitle listing the imperial units.
  ///
  /// In en, this message translates to:
  /// **'°F · mph · inHg · mi'**
  String get unitsImperialDetail;

  /// Settings tile value when the theme follows the device.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Theme sheet row: follow the device setting.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystemDefault;

  /// Theme sheet subtitle for the system default row.
  ///
  /// In en, this message translates to:
  /// **'Follows your device setting'**
  String get themeSystemDetail;

  /// Theme name: light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Theme name: dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// The language's own name; same in every locale.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNameEnglish;

  /// The language's own name; same in every locale.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get languageNameHindi;

  /// Language sheet subtitle: English, written in the current UI language.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Language sheet subtitle: Hindi, written in the current UI language.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get languageHindi;

  /// Settings tile value when no home city is saved.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get homeCityNotSet;

  /// Settings → About row label.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// Settings → About version text, such as 1.0.0 (1).
  ///
  /// In en, this message translates to:
  /// **'{version} ({build})'**
  String versionValue({required String version, required String build});

  /// Settings → About row label; the value is the build flavor id (dev or prod), not translated.
  ///
  /// In en, this message translates to:
  /// **'Flavor'**
  String get flavor;

  /// Settings → About row that opens the licences page.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get openSourceLicences;

  /// The app's display name, as on the home screen; not translated.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get appName;

  /// Dev log viewer: row label and page title.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logs;

  /// Dev tools row that throws a test crash.
  ///
  /// In en, this message translates to:
  /// **'Force crash'**
  String get forceCrash;

  /// Force crash dialog title.
  ///
  /// In en, this message translates to:
  /// **'Force a test crash?'**
  String get forceCrashTitle;

  /// Force crash dialog body (dev only). The app does not close; the error is logged and reported.
  ///
  /// In en, this message translates to:
  /// **'This throws a test error and reports it as a crash.'**
  String get forceCrashBody;

  /// Force crash dialog confirm button.
  ///
  /// In en, this message translates to:
  /// **'Crash now'**
  String get forceCrashConfirm;

  /// Dev tools row that clears cached weather.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get clearCache;

  /// Clear cache dialog title.
  ///
  /// In en, this message translates to:
  /// **'Clear cached weather?'**
  String get clearCacheTitle;

  /// Clear cache dialog body.
  ///
  /// In en, this message translates to:
  /// **'Saved forecasts are removed. Favourites, recent searches and settings stay.'**
  String get clearCacheBody;

  /// Snackbar after the weather cache is cleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get cacheCleared;

  /// Screen reader label for a settings row or header followed by its value or badge.
  ///
  /// In en, this message translates to:
  /// **'{label}, {value}'**
  String settingsValueSemanticLabel({
    required String label,
    required String value,
  });

  /// Weather condition: clear sky (OpenWeather code 800).
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get condClear;

  /// Weather condition: few or scattered clouds (codes 801–802).
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get condPartlyCloudy;

  /// Weather condition: broken or overcast clouds (codes 803–804).
  ///
  /// In en, this message translates to:
  /// **'Cloudy'**
  String get condCloudy;

  /// Weather condition: drizzle (codes 3xx).
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get condDrizzle;

  /// Weather condition: light or moderate rain (codes 5xx).
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get condRain;

  /// Weather condition: heavy or extreme rain (codes 5xx).
  ///
  /// In en, this message translates to:
  /// **'Heavy rain'**
  String get condHeavyRain;

  /// Weather condition: thunderstorm (codes 2xx).
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get condThunderstorm;

  /// Weather condition: snow or sleet (codes 6xx).
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get condSnow;

  /// Weather condition: mist (code 701).
  ///
  /// In en, this message translates to:
  /// **'Mist'**
  String get condMist;

  /// Weather condition: haze (code 721).
  ///
  /// In en, this message translates to:
  /// **'Haze'**
  String get condHaze;

  /// Weather condition: fog (code 741).
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get condFog;

  /// Weather condition: dust, sand or ash in the air (codes 731, 751, 761, 762).
  ///
  /// In en, this message translates to:
  /// **'Dust'**
  String get condDust;

  /// Weather condition: smoke (code 711).
  ///
  /// In en, this message translates to:
  /// **'Smoke'**
  String get condSmoke;

  /// Error title: no connection and nothing cached (NetworkFailure).
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get errorNetworkTitle;

  /// Error body for NetworkFailure.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to load the forecast.'**
  String get errorNetworkBody;

  /// Error title: the weather service rejected the app's key (UnauthorizedFailure, 401). Doesn't blame the user.
  ///
  /// In en, this message translates to:
  /// **'Weather service unavailable'**
  String get errorUnauthorizedTitle;

  /// Error body for UnauthorizedFailure.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t connect to the weather service. Please try again later.'**
  String get errorUnauthorizedBody;

  /// Dev flavor only: hint under the UnauthorizedFailure error. Keep the key name and file path unchanged.
  ///
  /// In en, this message translates to:
  /// **'401 — check OPENWEATHER_API_KEY in env/dev.json'**
  String get errorUnauthorizedDevHint;

  /// Error title: the service has no data for this place (NotFoundFailure, 404).
  ///
  /// In en, this message translates to:
  /// **'City not found'**
  String get errorNotFoundTitle;

  /// Error body for NotFoundFailure.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find weather for this place.'**
  String get errorNotFoundBody;

  /// Error title: the service's rate limit was hit (RateLimitFailure, 429).
  ///
  /// In en, this message translates to:
  /// **'Too many requests'**
  String get errorRateLimitTitle;

  /// Error body for RateLimitFailure.
  ///
  /// In en, this message translates to:
  /// **'Please wait a minute and try again.'**
  String get errorRateLimitBody;

  /// Error title for ServerFailure and UnknownFailure.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGenericTitle;

  /// Error body for ServerFailure and UnknownFailure.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the weather. Please try again.'**
  String get errorGenericBody;

  /// Error title: the device's location services are turned off (LocationServiceDisabledFailure).
  ///
  /// In en, this message translates to:
  /// **'Location services are off'**
  String get errorLocationServiceDisabledTitle;

  /// Error body for LocationServiceDisabledFailure.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to see weather where you are.'**
  String get errorLocationServiceDisabledBody;

  /// Error title: the user declined location access but can be asked again (LocationPermissionDeniedFailure).
  ///
  /// In en, this message translates to:
  /// **'Location access needed'**
  String get errorLocationPermissionDeniedTitle;

  /// Error body for LocationPermissionDeniedFailure.
  ///
  /// In en, this message translates to:
  /// **'Allow location to see weather where you are, or search for a city.'**
  String get errorLocationPermissionDeniedBody;

  /// Error title: location permission was denied for good (LocationPermanentlyDeniedFailure).
  ///
  /// In en, this message translates to:
  /// **'Location access is off'**
  String get errorLocationPermanentlyDeniedTitle;

  /// Error body for LocationPermanentlyDeniedFailure. 'Weather' is the app's name as shown in the system settings.
  ///
  /// In en, this message translates to:
  /// **'Allow location for Weather in Settings, or search for a city.'**
  String get errorLocationPermanentlyDeniedBody;

  /// Button: closes a dialog without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Button: goes back to city search after a city wasn't found.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get searchAgain;

  /// Button: opens the system settings page for this app.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// Button: opens the system location settings.
  ///
  /// In en, this message translates to:
  /// **'Turn on location'**
  String get turnOnLocation;

  /// Button: opens city search.
  ///
  /// In en, this message translates to:
  /// **'Search a city'**
  String get searchCity;

  /// Button: asks the system for location permission again.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get allowLocation;

  /// Home empty state title when there is no location and no saved city.
  ///
  /// In en, this message translates to:
  /// **'Where should we look?'**
  String get homeNoLocationTitle;

  /// Home empty state body under the title.
  ///
  /// In en, this message translates to:
  /// **'Turn on location or pick a city to see the forecast.'**
  String get homeNoLocationBody;

  /// Home empty state primary button: asks for location access.
  ///
  /// In en, this message translates to:
  /// **'Enable location'**
  String get enableLocation;

  /// Snackbar when a refresh fails offline and saved weather stays on screen.
  ///
  /// In en, this message translates to:
  /// **'No connection. Showing saved weather'**
  String get noConnectionShowingSaved;

  /// Footer: the weather was fetched less than a minute ago.
  ///
  /// In en, this message translates to:
  /// **'Updated just now'**
  String get updatedJustNow;

  /// Footer: how many hours ago the weather was fetched.
  ///
  /// In en, this message translates to:
  /// **'Updated {hours} h ago'**
  String updatedHoursAgo({required int hours});

  /// Footer: how many days ago the weather was fetched.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Updated 1 day ago} other{Updated {days} days ago}}'**
  String updatedDaysAgo({required int days});

  /// Hero caption under the city name: the country code and the local date.
  ///
  /// In en, this message translates to:
  /// **'{country} · {date}'**
  String heroCaption({required String country, required String date});

  /// Hero line with the apparent temperature and today's high and low.
  ///
  /// In en, this message translates to:
  /// **'Feels like {feelsLike} · H {high} · L {low}'**
  String feelsLikeHighLow({
    required String feelsLike,
    required String high,
    required String low,
  });

  /// Screen reader label for the whole hero card.
  ///
  /// In en, this message translates to:
  /// **'{city}, {temp} degrees, {condition}, feels like {feelsLike}, high {high}, low {low}'**
  String heroSemanticLabel({
    required String city,
    required String temp,
    required String condition,
    required String feelsLike,
    required String high,
    required String low,
  });

  /// Screen reader label for an hourly forecast tile.
  ///
  /// In en, this message translates to:
  /// **'{time}, {temp} degrees, {condition}'**
  String hourlySemanticLabel({
    required String time,
    required String temp,
    required String condition,
  });

  /// Screen reader label for an hourly tile with a chance of rain.
  ///
  /// In en, this message translates to:
  /// **'{time}, {temp} degrees, {condition}, {percent} percent chance of rain'**
  String hourlySemanticLabelWithRain({
    required String time,
    required String temp,
    required String condition,
    required int percent,
  });

  /// Screen reader label for a day row in the 5-day forecast.
  ///
  /// In en, this message translates to:
  /// **'{day}, high {high}, low {low}, {condition}, opens details'**
  String dailySemanticLabel({
    required String day,
    required String high,
    required String low,
    required String condition,
  });

  /// Screen reader label for the air quality card.
  ///
  /// In en, this message translates to:
  /// **'Air quality {aqi} of 5, {label}'**
  String aqiSemanticLabel({required int aqi, required String label});

  /// Air quality level 1.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get aqiGood;

  /// Air quality level 2.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get aqiFair;

  /// Air quality level 3.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get aqiModerate;

  /// Air quality level 4.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get aqiPoor;

  /// Air quality level 5.
  ///
  /// In en, this message translates to:
  /// **'Very poor'**
  String get aqiVeryPoor;

  /// Pollutant name: fine particles.
  ///
  /// In en, this message translates to:
  /// **'PM2.5'**
  String get pollutantPm25;

  /// Pollutant name: coarse particles.
  ///
  /// In en, this message translates to:
  /// **'PM10'**
  String get pollutantPm10;

  /// Pollutant name: ozone.
  ///
  /// In en, this message translates to:
  /// **'O₃'**
  String get pollutantO3;

  /// Pollutant name: nitrogen dioxide.
  ///
  /// In en, this message translates to:
  /// **'NO₂'**
  String get pollutantNo2;

  /// Unit for pollutant concentrations.
  ///
  /// In en, this message translates to:
  /// **'µg/m³'**
  String get unitMicrogramsPerCubicMetre;

  /// Screen reader label for the wind tile. units is metric or imperial; direction is the long compass name.
  ///
  /// In en, this message translates to:
  /// **'Wind {speed} {units, select, imperial{miles per hour} other{kilometres per hour}} from {direction}'**
  String windSemanticLabel({
    required String speed,
    required String units,
    required String direction,
  });

  /// Short compass direction. direction is n, ne, e, se, s, sw, w or nw.
  ///
  /// In en, this message translates to:
  /// **'{direction, select, n{N} ne{NE} e{E} se{SE} s{S} sw{SW} w{W} other{NW}}'**
  String compassShort({required String direction});

  /// Long compass direction, for screen readers. direction is n, ne, e, se, s, sw, w or nw.
  ///
  /// In en, this message translates to:
  /// **'{direction, select, n{north} ne{north-east} e{east} se{south-east} s{south} sw{south-west} w{west} other{north-west}}'**
  String compassLong({required String direction});

  /// Screen reader label for the sunrise and sunset tile.
  ///
  /// In en, this message translates to:
  /// **'Sunrise {sunrise}, sunset {sunset}'**
  String sunriseSunsetSemanticLabel({
    required String sunrise,
    required String sunset,
  });

  /// A temperature value with the degree sign.
  ///
  /// In en, this message translates to:
  /// **'{value}°'**
  String degreesValue({required String value});

  /// A percentage value.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percentValue({required String value});

  /// Unit: degrees Celsius.
  ///
  /// In en, this message translates to:
  /// **'°C'**
  String get unitCelsius;

  /// Unit: degrees Fahrenheit.
  ///
  /// In en, this message translates to:
  /// **'°F'**
  String get unitFahrenheit;

  /// Unit: kilometres per hour.
  ///
  /// In en, this message translates to:
  /// **'km/h'**
  String get unitKmh;

  /// Unit: miles per hour.
  ///
  /// In en, this message translates to:
  /// **'mph'**
  String get unitMph;

  /// Unit: hectopascals.
  ///
  /// In en, this message translates to:
  /// **'hPa'**
  String get unitHpa;

  /// Unit: inches of mercury.
  ///
  /// In en, this message translates to:
  /// **'inHg'**
  String get unitInHg;

  /// Unit: kilometres.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get unitKm;

  /// Unit: miles.
  ///
  /// In en, this message translates to:
  /// **'mi'**
  String get unitMi;

  /// A value followed by its unit.
  ///
  /// In en, this message translates to:
  /// **'{value} {unit}'**
  String valueWithUnit({required String value, required String unit});

  /// Section header above the 3-hour slots on Day detail.
  ///
  /// In en, this message translates to:
  /// **'Every 3 hours'**
  String get everyThreeHours;

  /// Screen reader label for the Day detail summary. high and low are numbers without the degree sign; condition is lower case.
  ///
  /// In en, this message translates to:
  /// **'{day}, {date}, {condition}, high {high}, low {low}'**
  String daySummarySemanticLabel({
    required String day,
    required String date,
    required String condition,
    required String high,
    required String low,
  });

  /// Screen reader label for one 3-hour slot on Day detail. units is metric or imperial.
  ///
  /// In en, this message translates to:
  /// **'{time}, {temp} degrees, {condition}, {rain} percent chance of rain, wind {speed} {units, select, imperial{miles per hour} other{kilometres per hour}}, humidity {humidity} percent'**
  String daySlotSemanticLabel({
    required String time,
    required String temp,
    required String condition,
    required int rain,
    required String speed,
    required String units,
    required int humidity,
  });

  /// Screen reader label for a skeleton placeholder while content loads.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// Corner ribbon on internal dev builds. Kept as the Latin 'DEV' in every language; it is a build marker, not prose.
  ///
  /// In en, this message translates to:
  /// **'DEV'**
  String get devRibbon;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
