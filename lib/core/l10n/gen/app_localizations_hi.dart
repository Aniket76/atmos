// coverage:ignore-file

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get tabHome => 'होम';

  @override
  String get tabFavorites => 'पसंदीदा';

  @override
  String get tabSettings => 'सेटिंग्स';

  @override
  String get onboardingTitle => 'जहाँ आप हैं, वहाँ का मौसम';

  @override
  String get onboardingUseLocation => 'मेरी लोकेशन इस्तेमाल करें';

  @override
  String get onboardingSearchInstead => 'इसके बजाय शहर खोजें';

  @override
  String get onboardingBody =>
      'अपनी मौजूदा जगह का पूर्वानुमान देखने के लिए लोकेशन की अनुमति दें। आप चाहें तो कभी भी कोई और शहर खोज सकते हैं।';

  @override
  String get onboardingPrivacyNote =>
      'मौसम लाने के लिए आपकी लोकेशन सिर्फ़ निर्देशांक के रूप में OpenWeather को भेजी जाती है।';

  @override
  String feelsLike({required String temp}) {
    return 'महसूस होता है $temp';
  }

  @override
  String highLow({required String high, required String low}) {
    return 'अधिकतम $high · न्यूनतम $low';
  }

  @override
  String get next24Hours => 'अगले 24 घंटे';

  @override
  String get fiveDayForecast => '5 दिन का पूर्वानुमान';

  @override
  String get details => 'विवरण';

  @override
  String get humidity => 'नमी';

  @override
  String get wind => 'हवा';

  @override
  String get pressure => 'दबाव';

  @override
  String get visibility => 'दृश्यता';

  @override
  String get cloudCover => 'बादल';

  @override
  String get sunrise => 'सूर्योदय';

  @override
  String get sunset => 'सूर्यास्त';

  @override
  String get airQuality => 'वायु गुणवत्ता';

  @override
  String get now => 'अभी';

  @override
  String get today => 'आज';

  @override
  String updatedAgo({required int minutes}) {
    return '$minutes मिनट पहले अपडेट हुआ';
  }

  @override
  String get offlineBanner => 'आप ऑफ़लाइन हैं · सहेजा गया मौसम दिख रहा है';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get searchHint => 'शहर खोजें';

  @override
  String get recentSearches => 'हाल की खोजें';

  @override
  String get clearAll => 'सब हटाएँ';

  @override
  String get chooseYourCity => 'अपना शहर चुनें';

  @override
  String get chooseCityHelper => 'लोकेशन बंद होने पर इस शहर का इस्तेमाल होगा';

  @override
  String get clearSearch => 'खोज साफ़ करें';

  @override
  String get searchEmptyTitle => 'दुनिया का कोई भी शहर खोजें';

  @override
  String get searchEmptyBody =>
      'शहर का नाम लिखें। आपकी हाल की खोजें यहाँ दिखेंगी।';

  @override
  String searchNoResultsTitle({required String query}) {
    return '“$query” से मेल खाता कोई शहर नहीं मिला';
  }

  @override
  String get searchNoResultsBody =>
      'वर्तनी जाँचें या पास का कोई बड़ा शहर खोजें।';

  @override
  String get searchOfflineTitle => 'ऑफ़लाइन होने पर खोज नहीं हो सकती';

  @override
  String get searchOfflineBody =>
      'आपके हाल के शहर सहेजे गए मौसम के साथ अब भी खुलते हैं।';

  @override
  String get searchErrorBody => 'अभी खोज नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get clearRecentsTitle => 'हाल की खोजें हटाएँ?';

  @override
  String clearRecentsBody({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इससे सभी $count हाल के शहर हट जाएँगे।',
      one: 'इससे 1 हाल का शहर हट जाएगा।',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'हटाएँ';

  @override
  String placeStateCountry({required String state, required String country}) {
    return '$state, $country';
  }

  @override
  String favoritesCount({required int count, required int max}) {
    return '$max में से $count';
  }

  @override
  String get addToFavorites => 'पसंदीदा में जोड़ें';

  @override
  String get removeFromFavorites => 'पसंदीदा से हटाएँ';

  @override
  String favoritesLimitReached({required int max}) {
    return 'आप ज़्यादा से ज़्यादा $max शहर सहेज सकते हैं';
  }

  @override
  String cityRemoved({required String city}) {
    return '$city हटाया गया';
  }

  @override
  String get undo => 'वापस लें';

  @override
  String get favoritesEmptyTitle => 'अभी कोई पसंदीदा शहर नहीं';

  @override
  String get favoritesEmptyBody => 'शहर सहेजें और एक नज़र में उनका मौसम देखें।';

  @override
  String favoritesCountSemanticLabel({required int count, required int max}) {
    return '$max में से $count शहर सहेजे गए';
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
    return '$city, $country, $temp डिग्री, $condition';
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
    return '$city, मौसम लोड हो रहा है';
  }

  @override
  String get favoriteLoadFailed => 'मौसम लोड नहीं हो सका';

  @override
  String favoriteSavedAgo({required String age}) {
    return '$age सहेजा गया';
  }

  @override
  String favoriteRefreshFailed({required String age}) {
    return 'रीफ़्रेश नहीं हो सका · $age सहेजा गया';
  }

  @override
  String ageMinutes({required int minutes}) {
    return '$minutes मिनट पहले';
  }

  @override
  String ageHours({required int hours}) {
    return '$hours घंटे पहले';
  }

  @override
  String ageDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन पहले',
      one: '1 दिन पहले',
    );
    return '$_temp0';
  }

  @override
  String get remove => 'हटाएँ';

  @override
  String reorderCity({required String city}) {
    return '$city का क्रम बदलें';
  }

  @override
  String get units => 'इकाइयाँ';

  @override
  String get theme => 'थीम';

  @override
  String get language => 'भाषा';

  @override
  String get homeCity => 'मुख्य शहर';

  @override
  String get settingsPreferences => 'प्राथमिकताएँ';

  @override
  String get settingsLocation => 'लोकेशन';

  @override
  String get settingsAbout => 'जानकारी';

  @override
  String get settingsDeveloper => 'डेवलपर';

  @override
  String get unitsMetric => 'मीट्रिक';

  @override
  String get unitsImperial => 'इंपीरियल';

  @override
  String get unitsMetricValue => 'मीट्रिक (°C)';

  @override
  String get unitsImperialValue => 'इंपीरियल (°F)';

  @override
  String get unitsMetricDetail => '°C · km/h · hPa · km';

  @override
  String get unitsImperialDetail => '°F · mph · inHg · mi';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeSystemDefault => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get themeSystemDetail => 'आपके डिवाइस की सेटिंग के अनुसार';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get languageNameEnglish => 'English';

  @override
  String get languageNameHindi => 'हिन्दी';

  @override
  String get languageEnglish => 'अंग्रेज़ी';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get homeCityNotSet => 'सेट नहीं है';

  @override
  String get version => 'वर्ज़न';

  @override
  String versionValue({required String version, required String build}) {
    return '$version ($build)';
  }

  @override
  String get flavor => 'फ्लेवर';

  @override
  String get openSourceLicences => 'ओपन-सोर्स लाइसेंस';

  @override
  String get appName => 'Weather';

  @override
  String get logs => 'लॉग';

  @override
  String get forceCrash => 'फ़ोर्स क्रैश';

  @override
  String get forceCrashTitle => 'टेस्ट क्रैश करें?';

  @override
  String get forceCrashBody =>
      'यह एक टेस्ट एरर देगा और उसे क्रैश के रूप में रिपोर्ट करेगा।';

  @override
  String get forceCrashConfirm => 'अभी क्रैश करें';

  @override
  String get clearCache => 'कैश साफ़ करें';

  @override
  String get clearCacheTitle => 'सहेजा गया मौसम हटाएँ?';

  @override
  String get clearCacheBody =>
      'सहेजे गए पूर्वानुमान हटा दिए जाएँगे। पसंदीदा, हाल की खोजें और सेटिंग्स बनी रहेंगी।';

  @override
  String get cacheCleared => 'कैश साफ़ हो गया';

  @override
  String settingsValueSemanticLabel({
    required String label,
    required String value,
  }) {
    return '$label, $value';
  }

  @override
  String get condClear => 'साफ़';

  @override
  String get condPartlyCloudy => 'आंशिक बादल';

  @override
  String get condCloudy => 'बादल छाए';

  @override
  String get condDrizzle => 'बूँदाबाँदी';

  @override
  String get condRain => 'बारिश';

  @override
  String get condHeavyRain => 'तेज़ बारिश';

  @override
  String get condThunderstorm => 'गरज के साथ तूफ़ान';

  @override
  String get condSnow => 'बर्फ़बारी';

  @override
  String get condMist => 'हल्का कोहरा';

  @override
  String get condHaze => 'धुंध';

  @override
  String get condFog => 'कोहरा';

  @override
  String get condDust => 'धूल';

  @override
  String get condSmoke => 'धुआँ';

  @override
  String get errorNetworkTitle => 'आप ऑफ़लाइन हैं';

  @override
  String get errorNetworkBody => 'पूर्वानुमान देखने के लिए इंटरनेट से जुड़ें।';

  @override
  String get errorUnauthorizedTitle => 'मौसम सेवा उपलब्ध नहीं है';

  @override
  String get errorUnauthorizedBody =>
      'हम मौसम सेवा से नहीं जुड़ पाए। कृपया बाद में फिर कोशिश करें।';

  @override
  String get errorUnauthorizedDevHint =>
      '401 — env/dev.json में OPENWEATHER_API_KEY जाँचें';

  @override
  String get errorNotFoundTitle => 'शहर नहीं मिला';

  @override
  String get errorNotFoundBody => 'हमें इस जगह का मौसम नहीं मिला।';

  @override
  String get errorRateLimitTitle => 'बहुत ज़्यादा अनुरोध';

  @override
  String get errorRateLimitBody => 'कृपया एक मिनट रुककर फिर कोशिश करें।';

  @override
  String get errorGenericTitle => 'कुछ गड़बड़ हो गई';

  @override
  String get errorGenericBody =>
      'हम मौसम लोड नहीं कर पाए। कृपया फिर कोशिश करें।';

  @override
  String get errorLocationServiceDisabledTitle => 'लोकेशन सेवाएँ बंद हैं';

  @override
  String get errorLocationServiceDisabledBody =>
      'जहाँ आप हैं, वहाँ का मौसम देखने के लिए लोकेशन चालू करें।';

  @override
  String get errorLocationPermissionDeniedTitle => 'लोकेशन की अनुमति चाहिए';

  @override
  String get errorLocationPermissionDeniedBody =>
      'जहाँ आप हैं, वहाँ का मौसम देखने के लिए लोकेशन की अनुमति दें, या कोई शहर खोजें।';

  @override
  String get errorLocationPermanentlyDeniedTitle => 'लोकेशन की अनुमति बंद है';

  @override
  String get errorLocationPermanentlyDeniedBody =>
      'सेटिंग्स में Weather को लोकेशन की अनुमति दें, या कोई शहर खोजें।';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get searchAgain => 'फिर से खोजें';

  @override
  String get openSettings => 'सेटिंग्स खोलें';

  @override
  String get turnOnLocation => 'लोकेशन चालू करें';

  @override
  String get searchCity => 'कोई शहर खोजें';

  @override
  String get allowLocation => 'लोकेशन की अनुमति दें';

  @override
  String get homeNoLocationTitle => 'हम कहाँ का मौसम देखें?';

  @override
  String get homeNoLocationBody =>
      'पूर्वानुमान देखने के लिए लोकेशन चालू करें या कोई शहर चुनें।';

  @override
  String get enableLocation => 'लोकेशन चालू करें';

  @override
  String get noConnectionShowingSaved =>
      'इंटरनेट कनेक्शन नहीं है। सहेजा गया मौसम दिख रहा है';

  @override
  String get updatedJustNow => 'अभी-अभी अपडेट हुआ';

  @override
  String updatedHoursAgo({required int hours}) {
    return '$hours घंटे पहले अपडेट हुआ';
  }

  @override
  String updatedDaysAgo({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन पहले अपडेट हुआ',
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
    return 'महसूस होता है $feelsLike · अधिकतम $high · न्यूनतम $low';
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
    return '$city, $temp डिग्री, $condition, महसूस होता है $feelsLike, अधिकतम $high, न्यूनतम $low';
  }

  @override
  String hourlySemanticLabel({
    required String time,
    required String temp,
    required String condition,
  }) {
    return '$time, $temp डिग्री, $condition';
  }

  @override
  String hourlySemanticLabelWithRain({
    required String time,
    required String temp,
    required String condition,
    required int percent,
  }) {
    return '$time, $temp डिग्री, $condition, बारिश की संभावना $percent प्रतिशत';
  }

  @override
  String dailySemanticLabel({
    required String day,
    required String high,
    required String low,
    required String condition,
  }) {
    return '$day, अधिकतम $high, न्यूनतम $low, $condition, विवरण खोलें';
  }

  @override
  String aqiSemanticLabel({required int aqi, required String label}) {
    return 'वायु गुणवत्ता 5 में से $aqi, $label';
  }

  @override
  String get aqiGood => 'अच्छा';

  @override
  String get aqiFair => 'ठीक';

  @override
  String get aqiModerate => 'मध्यम';

  @override
  String get aqiPoor => 'खराब';

  @override
  String get aqiVeryPoor => 'बहुत खराब';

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
      'imperial': 'मील प्रति घंटा',
      'other': 'किलोमीटर प्रति घंटा',
    });
    return 'हवा $speed $_temp0 $direction से';
  }

  @override
  String compassShort({required String direction}) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'n': 'उ',
      'ne': 'उपू',
      'e': 'पू',
      'se': 'दपू',
      's': 'द',
      'sw': 'दप',
      'w': 'प',
      'other': 'उप',
    });
    return '$_temp0';
  }

  @override
  String compassLong({required String direction}) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'n': 'उत्तर',
      'ne': 'उत्तर-पूर्व',
      'e': 'पूर्व',
      'se': 'दक्षिण-पूर्व',
      's': 'दक्षिण',
      'sw': 'दक्षिण-पश्चिम',
      'w': 'पश्चिम',
      'other': 'उत्तर-पश्चिम',
    });
    return '$_temp0';
  }

  @override
  String sunriseSunsetSemanticLabel({
    required String sunrise,
    required String sunset,
  }) {
    return 'सूर्योदय $sunrise, सूर्यास्त $sunset';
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
  String get unitKmh => 'किमी/घंटा';

  @override
  String get unitMph => 'मील/घंटा';

  @override
  String get unitHpa => 'hPa';

  @override
  String get unitInHg => 'inHg';

  @override
  String get unitKm => 'किमी';

  @override
  String get unitMi => 'मील';

  @override
  String valueWithUnit({required String value, required String unit}) {
    return '$value $unit';
  }

  @override
  String get everyThreeHours => 'हर 3 घंटे';

  @override
  String daySummarySemanticLabel({
    required String day,
    required String date,
    required String condition,
    required String high,
    required String low,
  }) {
    return '$day, $date, $condition, अधिकतम $high, न्यूनतम $low';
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
      'imperial': 'मील प्रति घंटा',
      'other': 'किलोमीटर प्रति घंटा',
    });
    return '$time, $temp डिग्री, $condition, बारिश की संभावना $rain प्रतिशत, हवा $speed $_temp0, नमी $humidity प्रतिशत';
  }

  @override
  String get loading => 'लोड हो रहा है';

  @override
  String get devRibbon => 'DEV';
}
