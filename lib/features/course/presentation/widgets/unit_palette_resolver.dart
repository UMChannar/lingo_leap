import 'package:lingo_leap/core/theme/course_colors.dart';
import 'package:lingo_leap/core/theme/unit_palette.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_color.dart';

extension UnitPaletteResolver on UnitColor {
  UnitPalette paletteOf(CourseColors colors) => switch (this) {
    UnitColor.leap => colors.unit1,
    UnitColor.unit2 => colors.unit2,
    UnitColor.unit3 => colors.unit3,
  };
}
