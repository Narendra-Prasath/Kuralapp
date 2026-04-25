import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/kural.dart';

/// Service that loads and provides access to the full Thirukkural dataset.
///
/// Call [init] once at startup, then use the getters and search methods.
class KuralsDataService {
  static final KuralsDataService _instance = KuralsDataService._internal();
  factory KuralsDataService() => _instance;
  KuralsDataService._internal();

  List<Kural> _kurals = [];
  bool _initialized = false;

  /// Whether the service has been initialized.
  bool get isInitialized => _initialized;

  /// All 1330 Kurals, sorted by number.
  List<Kural> get allKurals => _kurals;

  /// Total number of kurals loaded.
  int get length => _kurals.length;

  /// Initialize by loading from the bundled JSON asset.
  Future<void> init() async {
    if (_initialized) return;

    final jsonString =
        await rootBundle.loadString('assets/data/thirukkural.json');
    final List<dynamic> jsonList = json.decode(jsonString);

    _kurals = jsonList
        .map((item) => Kural.fromJson(item as Map<String, dynamic>))
        .toList();

    // Ensure sorted by number
    _kurals.sort((a, b) => a.number.compareTo(b.number));

    _initialized = true;
  }

  /// Get a kural by its 1-based number. Returns null if not found.
  Kural? getByNumber(int number) {
    if (number < 1 || number > _kurals.length) return null;
    return _kurals[number - 1];
  }

  /// Get kurals belonging to a specific chapter number.
  List<Kural> getByChapter(int chapterNo) {
    return _kurals.where((k) => k.chapterNo == chapterNo).toList();
  }

  /// Get kurals belonging to a specific section (English name).
  List<Kural> getBySection(String sectionEn) {
    return _kurals.where((k) => k.sectionEn == sectionEn).toList();
  }

  /// Search kurals by query across Tamil, English, tags, and chapter names.
  List<Kural> search(String query) {
    if (query.isEmpty) return _kurals;
    final q = query.toLowerCase();
    return _kurals.where((k) {
      return k.tamilVerse.toLowerCase().contains(q) ||
          k.englishTranslation.toLowerCase().contains(q) ||
          k.tamilMeaning.toLowerCase().contains(q) ||
          k.englishMeaning.toLowerCase().contains(q) ||
          k.chapter.toLowerCase().contains(q) ||
          k.chapterEn.toLowerCase().contains(q) ||
          k.number.toString().contains(q) ||
          k.tags.any((tag) => tag.toLowerCase().contains(q));
    }).toList();
  }

  /// Get all unique chapters grouped by section and group.
  /// Returns a map: sectionEn → groupEn → list of chapter info.
  Map<String, Map<String, List<ChapterInfo>>> getChapterHierarchy() {
    final Map<String, Map<String, List<ChapterInfo>>> hierarchy = {};

    for (final k in _kurals) {
      hierarchy
          .putIfAbsent(k.sectionEn, () => {})
          .putIfAbsent(k.groupEn, () => []);

      final chapters = hierarchy[k.sectionEn]![k.groupEn]!;
      if (chapters.isEmpty || chapters.last.chapterNo != k.chapterNo) {
        chapters.add(ChapterInfo(
          chapterNo: k.chapterNo,
          chapter: k.chapter,
          chapterEn: k.chapterEn,
          kurals: [k],
        ));
      } else {
        chapters.last.kurals.add(k);
      }
    }

    return hierarchy;
  }

  /// Get all unique chapters as a flat list.
  Map<String, ChapterInfo> getChaptersFlat() {
    final Map<String, ChapterInfo> chapters = {};
    for (final k in _kurals) {
      if (!chapters.containsKey(k.chapter)) {
        chapters[k.chapter] = ChapterInfo(
          chapterNo: k.chapterNo,
          chapter: k.chapter,
          chapterEn: k.chapterEn,
          kurals: [],
        );
      }
      chapters[k.chapter]!.kurals.add(k);
    }
    return chapters;
  }
}

/// Info about a single chapter.
class ChapterInfo {
  final int chapterNo;
  final String chapter;
  final String chapterEn;
  final List<Kural> kurals;

  ChapterInfo({
    required this.chapterNo,
    required this.chapter,
    required this.chapterEn,
    required this.kurals,
  });
}
