/// OpenWeather's condition families, from the condition code's first digit.
enum ConditionGroup {
  /// Code 800.
  clear,

  /// Codes 801–804.
  clouds,

  /// Codes 5xx.
  rain,

  /// Codes 3xx.
  drizzle,

  /// Codes 2xx.
  thunderstorm,

  /// Codes 6xx.
  snow,

  /// Codes 7xx: mist, fog, haze, dust, squalls, tornado.
  atmosphere;

  /// The group for an OpenWeather condition [code].
  ///
  /// Unknown codes fall back to [clouds], matching `WeatherIconMapper`.
  static ConditionGroup fromCode(int code) => switch (code) {
    >= 200 && < 300 => thunderstorm,
    >= 300 && < 400 => drizzle,
    >= 500 && < 600 => rain,
    >= 600 && < 700 => snow,
    >= 700 && < 800 => atmosphere,
    800 => clear,
    _ => clouds,
  };

  /// How bad the weather is, for breaking ties when D5 picks a day's
  /// dominant condition: the worse group wins.
  int get severity => switch (this) {
    thunderstorm => 6,
    snow => 5,
    rain => 4,
    drizzle => 3,
    atmosphere => 2,
    clouds => 1,
    clear => 0,
  };
}
