/// The cache key for a place (D7): latitude and longitude rounded to two
/// decimals (about 1 km), so GPS jitter reuses the same row.
///
/// Rounding is for the key only. Requests always use the exact coordinates.
String weatherCacheKey(double lat, double lon) {
  // `-0.001` rounds to "-0.00", which would be a different key from 0.
  String two(double v) => v.toStringAsFixed(2).replaceFirst('-0.00', '0.00');
  return '${two(lat)},${two(lon)}';
}
