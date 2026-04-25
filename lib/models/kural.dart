class Kural {
  final int number;
  final String chapter;
  final String chapterEn;
  final int chapterNo;
  final String section;
  final String sectionEn;
  final String group;
  final String groupEn;
  final String tamilVerse;
  final String englishTranslation;
  final String tamilMeaning;
  final String englishMeaning;
  final List<String> tags;

  const Kural({
    required this.number,
    required this.chapter,
    required this.chapterEn,
    required this.chapterNo,
    required this.section,
    required this.sectionEn,
    required this.group,
    required this.groupEn,
    required this.tamilVerse,
    required this.englishTranslation,
    required this.tamilMeaning,
    required this.englishMeaning,
    this.tags = const [],
  });

  factory Kural.fromJson(Map<String, dynamic> json) {
    final classification = json['classification'] as Map<String, dynamic>;
    final meaning = json['meaning'] as Map<String, dynamic>;

    return Kural(
      number: json['number'] as int,
      chapter: classification['chapter'] as String,
      chapterEn: classification['chapter_en'] as String,
      chapterNo: classification['chapter_no'] as int,
      section: classification['section'] as String,
      sectionEn: classification['section_en'] as String,
      group: classification['group'] as String,
      groupEn: classification['group_en'] as String,
      tamilVerse: json['tamil'] as String,
      englishTranslation: json['translation'] as String,
      tamilMeaning: meaning['tamil'] as String,
      englishMeaning: meaning['english'] as String,
      tags: (json['tags'] as List<dynamic>?)
              ?.map((t) => t as String)
              .toList() ??
          const [],
    );
  }
}
