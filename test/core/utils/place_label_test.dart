import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/place_label.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  test('joins state and country', () {
    expect(
      PlaceLabel.of(state: 'Maharashtra', country: 'IN', l10n: en),
      'Maharashtra, IN',
    );
  });

  test('shows only the country without a state', () {
    expect(PlaceLabel.of(state: null, country: 'SG', l10n: en), 'SG');
  });

  test('treats an empty state as none', () {
    expect(PlaceLabel.of(state: '', country: 'SG', l10n: en), 'SG');
  });

  test('uses the Hindi pattern', () {
    final hi = lookupAppLocalizations(const Locale('hi'));

    expect(
      PlaceLabel.of(state: 'Maharashtra', country: 'IN', l10n: hi),
      hi.placeStateCountry(state: 'Maharashtra', country: 'IN'),
    );
  });
}
