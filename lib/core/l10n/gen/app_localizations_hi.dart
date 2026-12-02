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
  String favoritesCount({required int count, required int max}) {
    return '$max में से $count';
  }

  @override
  String cityRemoved({required String city}) {
    return '$city हटाया गया';
  }

  @override
  String get undo => 'वापस लें';

  @override
  String get units => 'इकाइयाँ';

  @override
  String get theme => 'थीम';

  @override
  String get language => 'भाषा';

  @override
  String get homeCity => 'मुख्य शहर';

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
  String get loading => 'लोड हो रहा है';

  @override
  String get devRibbon => 'DEV';
}
