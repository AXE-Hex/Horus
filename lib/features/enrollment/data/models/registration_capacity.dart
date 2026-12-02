import 'package:horus/core/data/db_row.dart';

/// Snapshot emitted by the published registration_capacity_events table.
/// Seats are derived here; available_seats exists only on the read view.
class RegistrationCapacity {
  const RegistrationCapacity({
    required this.sectionId,
    required this.registeredCount,
    required this.capacity,
    this.updatedAt,
  });

  final String sectionId;
  final int registeredCount;
  final int capacity;
  final DateTime? updatedAt;

  int get availableSeats => (capacity - registeredCount).clamp(0, capacity);

  bool isOlderThan(RegistrationCapacity current) {
    final previous = current.updatedAt;
    final incoming = updatedAt;
    return previous != null && incoming != null && incoming.isBefore(previous);
  }

  factory RegistrationCapacity.fromJson(Map<String, dynamic> json) {
    final row = DbRow(json, context: 'registration_capacity_events');
    final count = row.requiredInt('registered_count');
    final capacity = row.requiredInt('capacity');
    if (count < 0 || capacity <= 0) {
      throw const FormatException('Invalid registration capacity snapshot');
    }
    return RegistrationCapacity(
      sectionId: row.requiredString('section_id'),
      registeredCount: count,
      capacity: capacity,
      updatedAt: row.optionalDateTime('updated_at'),
    );
  }
}
