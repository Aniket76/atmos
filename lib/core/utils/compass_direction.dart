/// The eight compass points. The [name] is the ARB select key for
/// `compassShort` and `compassLong`.
enum CompassDirection {
  /// North.
  n,

  /// North-east.
  ne,

  /// East.
  e,

  /// South-east.
  se,

  /// South.
  s,

  /// South-west.
  sw,

  /// West.
  w,

  /// North-west.
  nw;

  /// The point nearest to [degrees], where 0 is north and 90 is east.
  static CompassDirection fromDegrees(num degrees) =>
      values[((degrees % 360) / 45).round() % 8];
}
