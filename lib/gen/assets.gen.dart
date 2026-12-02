// dart format width=80

/// GENERATED CODE - DO NOT MODIFY BY HAND
/// *****************************************************
///  FlutterGen
/// *****************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: deprecated_member_use,directives_ordering,implicit_dynamic_list_literal,unnecessary_import

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart' as _svg;
import 'package:vector_graphics/vector_graphics.dart' as _vg;

class $AssetsFontsGen {
  const $AssetsFontsGen();

  /// Directory path: assets/fonts/licenses
  $AssetsFontsLicensesGen get licenses => const $AssetsFontsLicensesGen();
}

class $AssetsIconsGen {
  const $AssetsIconsGen();

  /// Directory path: assets/icons/weather
  $AssetsIconsWeatherGen get weather => const $AssetsIconsWeatherGen();
}

class $AssetsFontsLicensesGen {
  const $AssetsFontsLicensesGen();

  /// File path: assets/fonts/licenses/ofl_anek_devanagari.txt
  String get oflAnekDevanagari =>
      'assets/fonts/licenses/ofl_anek_devanagari.txt';

  /// File path: assets/fonts/licenses/ofl_anek_latin.txt
  String get oflAnekLatin => 'assets/fonts/licenses/ofl_anek_latin.txt';

  /// File path: assets/fonts/licenses/ofl_mukta.txt
  String get oflMukta => 'assets/fonts/licenses/ofl_mukta.txt';

  /// List of all assets
  List<String> get values => [oflAnekDevanagari, oflAnekLatin, oflMukta];
}

class $AssetsIconsWeatherGen {
  const $AssetsIconsWeatherGen();

  /// File path: assets/icons/weather/clear_day.svg
  SvgGenImage get clearDay =>
      const SvgGenImage('assets/icons/weather/clear_day.svg');

  /// File path: assets/icons/weather/clear_night.svg
  SvgGenImage get clearNight =>
      const SvgGenImage('assets/icons/weather/clear_night.svg');

  /// File path: assets/icons/weather/clouds.svg
  SvgGenImage get clouds =>
      const SvgGenImage('assets/icons/weather/clouds.svg');

  /// File path: assets/icons/weather/drizzle.svg
  SvgGenImage get drizzle =>
      const SvgGenImage('assets/icons/weather/drizzle.svg');

  /// File path: assets/icons/weather/mist.svg
  SvgGenImage get mist => const SvgGenImage('assets/icons/weather/mist.svg');

  /// File path: assets/icons/weather/partly_cloudy_day.svg
  SvgGenImage get partlyCloudyDay =>
      const SvgGenImage('assets/icons/weather/partly_cloudy_day.svg');

  /// File path: assets/icons/weather/partly_cloudy_night.svg
  SvgGenImage get partlyCloudyNight =>
      const SvgGenImage('assets/icons/weather/partly_cloudy_night.svg');

  /// File path: assets/icons/weather/rain.svg
  SvgGenImage get rain => const SvgGenImage('assets/icons/weather/rain.svg');

  /// File path: assets/icons/weather/snow.svg
  SvgGenImage get snow => const SvgGenImage('assets/icons/weather/snow.svg');

  /// File path: assets/icons/weather/thunderstorm.svg
  SvgGenImage get thunderstorm =>
      const SvgGenImage('assets/icons/weather/thunderstorm.svg');

  /// List of all assets
  List<SvgGenImage> get values => [
    clearDay,
    clearNight,
    clouds,
    drizzle,
    mist,
    partlyCloudyDay,
    partlyCloudyNight,
    rain,
    snow,
    thunderstorm,
  ];
}

abstract final class Assets {
  static const $AssetsFontsGen fonts = $AssetsFontsGen();
  static const $AssetsIconsGen icons = $AssetsIconsGen();
}

class SvgGenImage {
  const SvgGenImage(this._assetName, {this.size, this.flavors = const {}})
    : _isVecFormat = false;

  const SvgGenImage.vec(this._assetName, {this.size, this.flavors = const {}})
    : _isVecFormat = true;

  final String _assetName;
  final Size? size;
  final Set<String> flavors;
  final bool _isVecFormat;

  _svg.SvgPicture svg({
    Key? key,
    bool matchTextDirection = false,
    AssetBundle? bundle,
    String? package,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    AlignmentGeometry alignment = Alignment.center,
    bool allowDrawingOutsideViewBox = false,
    WidgetBuilder? placeholderBuilder,
    String? semanticsLabel,
    bool excludeFromSemantics = false,
    _svg.SvgTheme? theme,
    _svg.ColorMapper? colorMapper,
    ColorFilter? colorFilter,
    Clip clipBehavior = Clip.hardEdge,
    @deprecated Color? color,
    @deprecated BlendMode colorBlendMode = BlendMode.srcIn,
    @deprecated bool cacheColorFilter = false,
  }) {
    final _svg.BytesLoader loader;
    if (_isVecFormat) {
      loader = _vg.AssetBytesLoader(
        _assetName,
        assetBundle: bundle,
        packageName: package,
      );
    } else {
      loader = _svg.SvgAssetLoader(
        _assetName,
        assetBundle: bundle,
        packageName: package,
        theme: theme,
        colorMapper: colorMapper,
      );
    }
    return _svg.SvgPicture(
      loader,
      key: key,
      matchTextDirection: matchTextDirection,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      allowDrawingOutsideViewBox: allowDrawingOutsideViewBox,
      placeholderBuilder: placeholderBuilder,
      semanticsLabel: semanticsLabel,
      excludeFromSemantics: excludeFromSemantics,
      colorFilter:
          colorFilter ??
          (color == null ? null : ColorFilter.mode(color, colorBlendMode)),
      clipBehavior: clipBehavior,
      cacheColorFilter: cacheColorFilter,
    );
  }

  String get path => _assetName;

  String get keyName => _assetName;
}
