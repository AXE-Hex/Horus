import 'package:horus/core/data/db_row.dart';

/// Snapshot emitted by the published registration_capacity_events table.
/// Seats are derived here; available_seats exists only on the read view.
class RegistrationCapacity {
  const RegistrationCapacity({
    required this.sectionId,
    required this.registeredCount,
    required this.capacity,
  });

  final String sectionId;
  final int registeredCount;
  final int capacity;

  int get availableSeats => (capacity - registeredCount).clamp(0, capacity);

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
    );
  }
}
