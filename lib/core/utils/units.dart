/// The unit system the user sees temperatures and speeds in.
///
/// The app always fetches metric and converts only in presentation (D2), so
/// switching never triggers a fetch. The value's [name] is what is saved:
/// never rename a value.
enum Units {
  /// °C, m/s, km.
  metric,

  /// °F, mph, mi.
  imperial,
}
