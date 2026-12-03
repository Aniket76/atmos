import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/domain/entities/recent_search.dart';

/// London, England.
const london = City(
  name: 'London',
  state: 'England',
  country: 'GB',
  lat: 51.5073219,
  lon: -0.1276474,
);

/// London, Ontario: same name as [london], different place.
const londonOntario = City(
  name: 'London',
  state: 'Ontario',
  country: 'CA',
  lat: 42.9832406,
  lon: -81.243372,
);

/// A city with no state.
const singapore = City(
  name: 'Singapore',
  country: 'SG',
  lat: 1.2899175,
  lon: 103.8519072,
);

/// A recent search of [city] at [at] (default 2026-12-03 06:00 UTC).
RecentSearch recentSearch(City city, {DateTime? at}) =>
    RecentSearch(city: city, searchedAt: at ?? DateTime.utc(2026, 12, 3, 6));
