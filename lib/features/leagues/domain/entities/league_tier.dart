enum LeagueTier {
  bronze('Bronze'),
  silver('Silver'),
  gold('Gold'),
  sapphire('Sapphire'),
  ruby('Ruby'),
  emerald('Emerald'),
  diamond('Diamond');

  const LeagueTier(this.label);

  final String label;

  LeagueTier get promoted =>
      index + 1 < values.length ? values[index + 1] : this;

  LeagueTier get demoted => index > 0 ? values[index - 1] : this;

  static LeagueTier forTotalXp(int totalXp) {
    if (totalXp >= 3000) return LeagueTier.diamond;
    if (totalXp >= 2000) return LeagueTier.emerald;
    if (totalXp >= 1200) return LeagueTier.ruby;
    if (totalXp >= 600) return LeagueTier.sapphire;
    if (totalXp >= 250) return LeagueTier.gold;
    if (totalXp >= 80) return LeagueTier.silver;
    return LeagueTier.bronze;
  }
}

enum LeagueZone { promotion, safe, demotion }
