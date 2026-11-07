/// একজন সদস্যের একদিনের মিল। l/d = 0 বা 1, lg/dg = গেস্ট সংখ্যা।
class MealEntry {
  final int l; // দুপুর টিক
  final int lg; // দুপুরের গেস্ট
  final int d; // রাত টিক
  final int dg; // রাতের গেস্ট
  const MealEntry({this.l = 0, this.lg = 0, this.d = 0, this.dg = 0});

  int get total => l + lg + d + dg;

  MealEntry copyWith({int? l, int? lg, int? d, int? dg}) => MealEntry(
    l: l ?? this.l,
    lg: lg ?? this.lg,
    d: d ?? this.d,
    dg: dg ?? this.dg,
  );

  Map<String, dynamic> toMap() => {'l': l, 'lg': lg, 'd': d, 'dg': dg};

  static int _i(dynamic v) => (v as num?)?.toInt() ?? 0;

  factory MealEntry.fromMap(Map<String, dynamic> m) =>
      MealEntry(l: _i(m['l']), lg: _i(m['lg']), d: _i(m['d']), dg: _i(m['dg']));
}

/// একটি দিনের ডকুমেন্ট: meals/{yyyy-MM-dd}
class MealDay {
  final String date; // "yyyy-MM-dd" (ডক আইডি)
  final Map<String, MealEntry> entries; // uid -> মিল
  final String? lastHistoryId;
  const MealDay({
    required this.date,
    this.entries = const {},
    this.lastHistoryId,
  });

  int get totalMeals => entries.values.fold(0, (s, e) => s + e.total);

  Map<String, dynamic> toMap() => {
    'entries': {for (final e in entries.entries) e.key: e.value.toMap()},
    if (lastHistoryId != null) 'lastHistoryId': lastHistoryId,
  };

  factory MealDay.fromMap(String date, Map<String, dynamic> m) {
    final raw = (m['entries'] as Map?) ?? const {};
    return MealDay(
      date: date,
      entries: {
        for (final e in raw.entries)
          e.key as String: MealEntry.fromMap(
            Map<String, dynamic>.from(e.value as Map),
          ),
      },
      lastHistoryId: m['lastHistoryId'] as String?,
    );
  }
}
