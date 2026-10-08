import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/enrollment/data/models/registration_capacity.dart';

void main() {
  RegistrationCapacity event(int count, {int capacity = 30}) =>
      RegistrationCapacity.fromJson({
        'section_id': 'B1',
        'registered_count': count,
        'capacity': capacity,
        // Actual table events have no available_seats field.
      });

  test('table event derives seats without view-only fields', () {
    final snapshot = event(29);
    expect(snapshot.sectionId, 'B1');
    expect(snapshot.registeredCount, 29);
    expect(snapshot.availableSeats, 1);
  });

  test('last-seat event makes section unavailable', () {
    expect(event(29).availableSeats, 1);
    expect(event(30).availableSeats, 0);
  });

  test(
    'capacity changes and over-capacity snapshots never grant fake seats',
    () {
      expect(event(29, capacity: 29).availableSeats, 0);
      expect(event(31).availableSeats, 0);
      expect(event(1, capacity: 31).availableSeats, 30);
    },
  );

  test('malformed event is rejected rather than fabricated', () {
    expect(() => event(-1), throwsFormatException);
    expect(() => event(0, capacity: 0), throwsFormatException);
    expect(
      () => RegistrationCapacity.fromJson({'section_id': 'B1'}),
      throwsFormatException,
    );
  });
}
