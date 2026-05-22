/// PAGASA-style wet/dry months for Eastern Visayas (Leyte).
class SeasonCalendarService {
  static const wetMonths = [5, 6, 7, 8, 9, 10];
  static const dryMonths = [1, 2, 3, 4, 11, 12];

  static List<bool> wetSeasonFlags() =>
      List.generate(12, (i) => wetMonths.contains(i + 1));

  static List<bool> drySeasonFlags() =>
      List.generate(12, (i) => dryMonths.contains(i + 1));

  static String currentSeasonLabel() {
    final month = DateTime.now().month;
    return wetMonths.contains(month) ? 'Wet Season' : 'Dry Season';
  }
}
