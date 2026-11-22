import 'dart:ui';

enum HopGaze {
  center(Offset(38, 32), Offset(86, 32)),
  right(Offset(40, 30), Offset(88, 30)),
  left(Offset(32, 31), Offset(80, 31));

  const HopGaze(this.leftPupil, this.rightPupil);

  final Offset leftPupil;
  final Offset rightPupil;
}
