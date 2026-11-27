import '../models.dart';

class PregnancyProgress {
  const PregnancyProgress({
    required this.weeks,
    required this.days,
    required this.trimester,
    required this.daysToHpl,
    required this.progress,
    required this.fetalLengthCm,
    required this.fetalWeightG,
    required this.sizeLabel,
    required this.comparisonObject,
    required this.developmentDescription,
    required this.fetalStage,
  });

  final int weeks;
  final int days;
  final int trimester;
  final int daysToHpl;
  final double progress;
  final double fetalLengthCm;
  final int fetalWeightG;
  final String sizeLabel;
  final String comparisonObject;
  final String developmentDescription;
  final int fetalStage;

  String get ageLabel => '$weeks minggu $days hari';
  int get totalWeeks => weeks;
}

class PregnancyCalculator {
  const PregnancyCalculator();

  static DateTime hplFromHpht(DateTime hpht) =>
      dateOnly(hpht).add(const Duration(days: 280));

  static DateTime hphtFromHpl(DateTime hpl) =>
      dateOnly(hpl).subtract(const Duration(days: 280));

  static int gestationalDays(DateTime hpht, DateTime today) =>
      dateOnly(today).difference(dateOnly(hpht)).inDays;

  static int trimesterForWeeks(int weeks) {
    if (weeks <= 13) return 1;
    if (weeks <= 27) return 2;
    return 3;
  }

  static PregnancyProgress progress({
    required DateTime hpht,
    required DateTime hpl,
    DateTime? today,
  }) {
    final now = dateOnly(today ?? DateTime.now());
    final days = gestationalDays(hpht, now);
    final safeDays = days < 0 ? 0 : days;
    final weeks = safeDays ~/ 7;
    final remainder = safeDays % 7;
    final totalDays = 280.0;
    final progress = (safeDays / totalDays).clamp(0.0, 1.0).toDouble();
    final fetal = _fetalForWeek(weeks);
    return PregnancyProgress(
      weeks: weeks,
      days: remainder,
      trimester: trimesterForWeeks(weeks),
      daysToHpl: dateOnly(hpl).difference(now).inDays,
      progress: progress,
      fetalLengthCm: fetal.$1,
      fetalWeightG: fetal.$2,
      sizeLabel: fetal.$3,
      comparisonObject: fetal.$4,
      developmentDescription: fetal.$5,
      fetalStage: fetal.$6,
    );
  }

  static (double, int, String, String, String, int) _fetalForWeek(int weeks) {
    const sizes = <int, (double, int, String, String, String, int)>{
      4: (0.2, 1, 'sebesar biji poppy', 'Biji Poppy', 'Embrio mulai menempel di dinding rahim. Plasenta mulai terbentuk.', 0),
      5: (0.3, 1, 'sebesar biji wijen', 'Biji Wijen', 'Jantung primitif mulai berdetak. Tabung saraf terbentuk.', 1),
      6: (0.6, 2, 'sebesar biji kacang hijau', 'Biji Kacang Hijau', 'Hidung, mulut, dan telinga mulai terbentuk. Jantung berdetak teratur.', 1),
      7: (1.0, 2, 'sebesar kacang blueberry', 'Blueberry', 'Otak berkembang pesat. Tangan dan kaki mulai tumbuh.', 1),
      8: (1.6, 2, 'sebesar raspberry', 'Raspberry', 'Jari tangan dan kaki mulai terbentuk. Semua organ utama sudah ada.', 2),
      9: (2.3, 3, 'sebesar buah ceri', 'Buah Ceri', 'Embrio resmi disebut janin. Tulang mulai mengeras.', 2),
      10: (3.1, 4, 'sebesar stroberi', 'Stroberi', 'Organ vital berfungsi. Janin mulai bergerak kecil.', 2),
      11: (4.1, 7, 'sebesar buah ara', 'Buah Ara', 'Wajah sudah terbentuk sempurna. Kuku mulai tumbuh.', 2),
      12: (5.4, 14, 'sebesar jeruk nipis', 'Jeruk Nipis', 'Refleks menghisap muncul. Risiko keguguran menurun.', 3),
      13: (7.4, 23, 'sebesar peapod', 'Peapod', 'Sidik jari terbentuk. Janin bisa meringis.', 3),
      14: (8.7, 43, 'sebesar lemon', 'Lemon', 'Lanugo (rambut halus) mulai tumbuh di seluruh tubuh.', 3),
      16: (11.6, 100, 'sebesar alpukat', 'Alpukat', 'Mata mulai peka cahaya. Sistem saraf berkembang pesat.', 3),
      18: (14.2, 190, 'sebesar paprika', 'Paprika', 'Ibu mulai merasakan gerakan janin (quickening).', 4),
      20: (25.6, 300, 'sebesar pisang', 'Pisang', 'Janin bisa mendengar suara. Vernix caseosa melapisi kulit.', 4),
      22: (27.8, 430, 'sebesar pepaya kecil', 'Pepaya Kecil', 'Paru-paru mulai memproduksi surfaktan.', 4),
      24: (30.0, 600, 'sebesar jagung', 'Jagung', 'Janin memiliki siklus tidur-bangun. Paru-paru terus matang.', 5),
      26: (35.6, 760, 'sebesar wortel besar', 'Wortel Besar', 'Mata mulai terbuka. Otak berkembang sangat cepat.', 5),
      28: (37.6, 1000, 'sebesar terong', 'Terong', 'Janin bisa bermimpi (fase REM). Lemak mulai menumpuk.', 5),
      30: (39.9, 1300, 'sebesar kubis', 'Kubis', 'Sumsum tulang memproduksi sel darah merah.', 6),
      32: (42.4, 1700, 'sebesar labu kecil', 'Labu Kecil', 'Kuku sudah tumbuh sempurna. Tulang mengeras tapi tengkorak tetap lunak.', 6),
      34: (45.0, 2100, 'sebesar nanas', 'Nanas', 'Paru-paru hampir matang. Janin memiliki imunitas sendiri.', 6),
      36: (47.4, 2600, 'sebesar selada besar', 'Selada Besar', 'Posisi kepala biasanya sudah di bawah. Lemak terus bertambah.', 7),
      38: (49.0, 3000, 'sebesar melon', 'Melon', 'Organ sudah matang sempurna. Siap lahir kapan saja.', 7),
      40: (51.2, 3400, 'sebesar semangka kecil', 'Semangka Kecil', 'Perkembangan sempurna. Siap untuk dilahirkan.', 7),
    };
    if (sizes.containsKey(weeks)) return sizes[weeks]!;
    final keys = sizes.keys.toList()..sort();
    if (weeks <= keys.first) return sizes[keys.first]!;
    if (weeks >= keys.last) return sizes[keys.last]!;
    var lower = keys.first;
    for (final k in keys) {
      if (k <= weeks) lower = k;
    }
    final upper = keys.firstWhere((k) => k >= weeks, orElse: () => lower);
    if (upper == lower) return sizes[lower]!;
    final t = (weeks - lower) / (upper - lower);
    final a = sizes[lower]!;
    final b = sizes[upper]!;
    return (
      a.$1 + (b.$1 - a.$1) * t,
      (a.$2 + (b.$2 - a.$2) * t).round(),
      t < 0.5 ? a.$3 : b.$3,
      t < 0.5 ? a.$4 : b.$4,
      t < 0.5 ? a.$5 : b.$5,
      t < 0.5 ? a.$6 : b.$6,
    );
  }

  static String trimesterLabel(int trimester) => switch (trimester) {
    1 => 'Trimester 1',
    2 => 'Trimester 2',
    _ => 'Trimester 3',
  };
}
