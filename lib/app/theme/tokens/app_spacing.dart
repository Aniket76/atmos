/// Atmos spacing scale on a 4-pt grid (DESIGN.md §3.5).
///
/// Names follow the token number, not the value: `s4` is `space-4` = 16.
abstract final class AppSpacing {
  /// 4: icon-to-label gap, tight stacks.
  static const double s1 = 4;

  /// 8: inside chips, between related lines.
  static const double s2 = 8;

  /// 12: list row internals, grid gaps.
  static const double s3 = 12;

  /// 16: phone screen padding, card padding.
  static const double s4 = 16;

  /// 20: hero card padding.
  static const double s5 = 20;

  /// 24: between sections, medium-width padding.
  static const double s6 = 24;

  /// 32: empty and onboarding blocks, tablet padding.
  static const double s8 = 32;

  /// 40: large vertical breathing room.
  static const double s10 = 40;

  /// 48: minimum tap target.
  static const double s12 = 48;
}
