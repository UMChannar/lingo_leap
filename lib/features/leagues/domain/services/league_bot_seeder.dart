import 'dart:math' as math;

import 'package:lingo_leap/features/leagues/domain/entities/league_member.dart';

class LeagueBotSeeder {
  const LeagueBotSeeder();

  static const List<(String name, String initials)> _botRoster = [
    ('Sofia M.', 'SM'),
    ('Mateo R.', 'MR'),
    ('Chloe K.', 'CK'),
    ('Liam T.', 'LT'),
    ('Elena V.', 'EV'),
    ('Noah P.', 'NP'),
    ('Aisha H.', 'AH'),
    ('Lucas D.', 'LD'),
    ('Maya S.', 'MS'),
    ('Diego F.', 'DF'),
    ('Zara N.', 'ZN'),
    ('Oliver B.', 'OB'),
    ('Hana Y.', 'HY'),
    ('Samir A.', 'SA'),
    ('Clara G.', 'CG'),
    ('Ethan W.', 'EW'),
    ('Nadia L.', 'NL'),
    ('Leo C.', 'LC'),
    ('Priya J.', 'PJ'),
    ('Tomas Q.', 'TQ'),
  ];

  List<LeagueMember> seedBots({required String weekStartKey}) {
    final seed = weekStartKey.codeUnits.fold<int>(0, (a, b) => a * 31 + b);
    final rng = math.Random(seed);
    return [
      for (var i = 0; i < _botRoster.length; i++)
        LeagueMember(
          id: 'bot_$i',
          name: _botRoster[i].$1,
          initials: _botRoster[i].$2,
          weeklyXp: (rng.nextInt(32) + 1) * 10,
        ),
    ];
  }
}
