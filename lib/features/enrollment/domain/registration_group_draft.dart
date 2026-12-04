enum RegistrationGroupIssue {
  groupName,
  groupCapacity,
  sectionCount,
  sectionName,
  duplicateSection,
  sectionCapacity,
  capacityTotal,
}

class RegistrationSectionDraft {
  const RegistrationSectionDraft({required this.name, required this.capacity});

  final String name;
  final int? capacity;
}

class RegistrationGroupDraft {
  RegistrationGroupDraft({
    required this.name,
    required this.capacity,
    required Iterable<RegistrationSectionDraft> sections,
  }) : sections = List.unmodifiable(sections);

  static const maxSections = 20;
  static const maxNameLength = 100;
  static const maxCapacity = 2147483647;

  final String name;
  final int? capacity;
  final List<RegistrationSectionDraft> sections;

  int get allocatedSeats =>
      sections.fold(0, (total, section) => total + (section.capacity ?? 0));

  static bool _validName(String value) =>
      value.trim().isNotEmpty && value.trim().runes.length <= maxNameLength;

  static bool validCapacity(int? value) =>
      value != null && value > 0 && value <= maxCapacity;

  RegistrationGroupIssue? get issue {
    if (!_validName(name)) return RegistrationGroupIssue.groupName;
    if (!validCapacity(capacity)) return RegistrationGroupIssue.groupCapacity;
    if (sections.isEmpty || sections.length > maxSections) {
      return RegistrationGroupIssue.sectionCount;
    }
    final seen = <String>{};
    for (final section in sections) {
      if (!_validName(section.name)) return RegistrationGroupIssue.sectionName;
      if (!seen.add(section.name.trim().toLowerCase())) {
        return RegistrationGroupIssue.duplicateSection;
      }
      if (!validCapacity(section.capacity)) {
        return RegistrationGroupIssue.sectionCapacity;
      }
    }
    if (allocatedSeats != capacity) return RegistrationGroupIssue.capacityTotal;
    return null;
  }

  static List<int>? evenAllocation(int? capacity, int sectionCount) {
    if (!validCapacity(capacity) ||
        sectionCount < 1 ||
        sectionCount > maxSections ||
        capacity! < sectionCount) {
      return null;
    }
    final base = capacity ~/ sectionCount;
    final remainder = capacity % sectionCount;
    return [
      for (var i = 0; i < sectionCount; i++) base + (i < remainder ? 1 : 0),
    ];
  }
}

/// Server snapshot for editing seat counts without changing group membership.
class RegistrationGroupAllocation {
  RegistrationGroupAllocation({
    required this.id,
    required this.draft,
    required Iterable<String> sectionIds,
  }) : sectionIds = List.unmodifiable(sectionIds);

  final String id;
  final RegistrationGroupDraft draft;
  final List<String> sectionIds;
}
