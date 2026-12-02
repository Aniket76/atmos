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

  /// Favourites header counter: saved cities out of the maximum allowed.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String favoritesCount({required int count, required int max});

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
