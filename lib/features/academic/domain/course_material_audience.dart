enum CourseMaterialAudience { course, section, group, student }

typedef CourseMaterialAudienceChoice = ({String id, String label});

enum CourseMaterialSort { recent, title, created, modified, size, type }

enum CourseMaterialKind { all, image, video, document }

typedef CourseMaterialFileDetails = ({
  String title,
  String mime,
  int? byteCount,
  DateTime availableAt,
  DateTime modifiedAt,
  CourseMaterialAudience? audience,
});
