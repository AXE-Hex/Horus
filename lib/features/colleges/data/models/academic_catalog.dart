import 'dart:convert';

enum AcademicEntryKind { department, program, specialization, track }

/// Frontend reference data only; these IDs are never database identifiers.
class AcademicCatalogEntry {
  const AcademicCatalogEntry({
    required this.id,
    required this.facultyId,
    required this.kind,
    required this.nameEn,
    required this.nameAr,
    required this.sourceIds,
    required this.status,
    this.parentId,
    this.note,
    this.educationalContent,
    this.detailsEn = const [],
    this.detailsAr = const [],
  });

  final String id;
  final String facultyId;
  final AcademicEntryKind kind;
  final String nameEn;
  final String nameAr;
  final List<String> sourceIds;
  final String status;
  final String? parentId;
  final String? note;
  final AcademicEducationalContent? educationalContent;
  final List<String> detailsEn;
  final List<String> detailsAr;
  List<String> details(bool arabic) =>
      arabic && detailsAr.isNotEmpty ? detailsAr : detailsEn;

  String name(bool arabic) => arabic ? nameAr : nameEn;
  bool matches(String query) =>
      _normalize('$nameEn $nameAr').contains(_normalize(query));

  static String _normalize(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp('[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp('[\u0622\u0623\u0625]'), '\u0627');
}

class AcademicCatalogSource {
  const AcademicCatalogSource({required this.title, this.url});
  final String title;
  final String? url;
}

class AcademicCatalog {
  const AcademicCatalog({
    required this.entries,
    required this.sources,
    this.facultyContent = const {},
  });
  final List<AcademicCatalogEntry> entries;
  final Map<String, AcademicCatalogSource> sources;
  final Map<String, AcademicEducationalContent> facultyContent;

  AcademicCatalogEntry? entry(String? id, {required String facultyId}) =>
      entries
          .where((entry) => entry.id == id && entry.facultyId == facultyId)
          .firstOrNull;

  List<AcademicCatalogEntry> departments(String facultyId) => entries
      .where(
        (entry) =>
            entry.facultyId == facultyId &&
            entry.kind == AcademicEntryKind.department,
      )
      .toList();

  List<AcademicCatalogEntry> offerings(String facultyId, {String? parentId}) =>
      entries
          .where(
            (entry) =>
                entry.facultyId == facultyId &&
                entry.kind != AcademicEntryKind.department &&
                (parentId == null || entry.parentId == parentId),
          )
          .toList();

  factory AcademicCatalog.parse(String text) {
    final json = jsonDecode(text) as Map<String, dynamic>;
    if (json['schemaVersion'] != 1 || json['scope'] != 'frontend-local') {
      throw const FormatException('Unsupported academic catalog');
    }
    final sourceRows = json['sources'] as Map<String, dynamic>;
    final sources = {
      for (final row in sourceRows.entries)
        row.key: AcademicCatalogSource(
          title: row.value['title'] as String,
          url: row.value['url'] as String?,
        ),
    };
    final entries = [
      for (final row in json['entries'] as List)
        AcademicCatalogEntry(
          id: row['id'] as String,
          facultyId: row['facultyId'] as String,
          kind: AcademicEntryKind.values.byName(row['kind'] as String),
          nameEn: row['nameEn'] as String,
          nameAr: row['nameAr'] as String,
          sourceIds: List<String>.from(row['sourceIds'] as List),
          status: row['status'] as String,
          parentId: row['parentId'] as String?,
          note: row['note'] as String?,
          educationalContent: AcademicEducationalContent.parse(
            row['educationalContent'],
          ),
          detailsEn: List<String>.unmodifiable(
            row['detailsEn'] as List? ?? const [],
          ),
          detailsAr: List<String>.unmodifiable(
            row['detailsAr'] as List? ?? const [],
          ),
        ),
    ];
    final facultyIds = {
      for (final row in json['faculties'] as List) row['id'] as String,
    };
    final byId = {for (final entry in entries) entry.id: entry};
    if (byId.length != entries.length) {
      throw const FormatException('Duplicate catalog IDs');
    }
    for (final entry in entries) {
      if (!facultyIds.contains(entry.facultyId) ||
          entry.nameEn.trim().isEmpty ||
          entry.nameAr.trim().isEmpty ||
          entry.sourceIds.isEmpty ||
          entry.sourceIds.any((id) => !sources.containsKey(id))) {
        throw const FormatException('Invalid academic catalog entry');
      }
      if (entry.parentId != null) {
        final parent = byId[entry.parentId];
        if (parent == null ||
            parent.facultyId != entry.facultyId ||
            parent.kind != AcademicEntryKind.department) {
          throw const FormatException('Invalid academic parent relationship');
        }
      }
    }
    return AcademicCatalog(
      entries: List.unmodifiable(entries),
      sources: Map.unmodifiable(sources),
      facultyContent: Map.unmodifiable({
        for (final row in json['faculties'] as List)
          row['id'] as String: ?AcademicEducationalContent.parse(
            row['educationalContent'],
          ),
      }),
    );
  }
}

/// HORUS-authored discipline information, distinct from institutional facts.
class AcademicEducationalContent {
  const AcademicEducationalContent({
    required this.revision,
    required this.en,
    required this.ar,
  });
  final int revision;
  final AcademicEducationalText en;
  final AcademicEducationalText ar;
  AcademicEducationalText text(bool arabic) => arabic ? ar : en;

  static AcademicEducationalContent? parse(dynamic value) {
    if (value == null) return null;
    final data = value as Map<String, dynamic>;
    if (data['revision'] is! int ||
        (data['revision'] as int) < 1 ||
        data['authorship'] != 'HORUS') {
      throw const FormatException(
        'Invalid academic educational content revision',
      );
    }
    return AcademicEducationalContent(
      revision: data['revision'] as int,
      en: AcademicEducationalText.parse(data['en'] as Map<String, dynamic>),
      ar: AcademicEducationalText.parse(data['ar'] as Map<String, dynamic>),
    );
  }
}

class AcademicEducationalText {
  const AcademicEducationalText({
    required this.introduction,
    required this.knowledgeAreas,
    required this.skills,
    required this.activities,
    required this.careerDirections,
  });
  final String introduction;
  final List<String> knowledgeAreas;
  final List<String> skills;
  final List<String> activities;
  final List<String> careerDirections;

  factory AcademicEducationalText.parse(Map<String, dynamic> data) {
    final introduction = data['introduction'] as String;
    if (introduction.trim().isEmpty) {
      throw const FormatException('Empty academic introduction');
    }
    List<String> items(String key) =>
        List<String>.unmodifiable(data[key] as List? ?? const []);
    return AcademicEducationalText(
      introduction: introduction,
      knowledgeAreas: items('knowledgeAreas'),
      skills: items('skills'),
      activities: items('activities'),
      careerDirections: items('careerDirections'),
    );
  }
}
