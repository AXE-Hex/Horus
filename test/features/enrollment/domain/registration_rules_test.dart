import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/enrollment/domain/registration_rules.dart';

void main() {
  group('registration credit policy', () {
    test('requires at least nine credits', () {
      expect(
        RegistrationRules.hasValidCreditLoad(
          selectedCredits: 8,
          cumulativeGpa: 3.2,
        ),
        isFalse,
      );
      expect(
        RegistrationRules.hasValidCreditLoad(
          selectedCredits: 9,
          cumulativeGpa: 3.2,
        ),
        isTrue,
      );
    });

    test('GPA 1.99 permits 12 and rejects 13 credits', () {
      expect(RegistrationRules.maximumCreditsForGpa(1.99), 12);
      expect(
        RegistrationRules.hasValidCreditLoad(
          selectedCredits: 12,
          cumulativeGpa: 1.99,
        ),
        isTrue,
      );
      expect(
        RegistrationRules.hasValidCreditLoad(
          selectedCredits: 13,
          cumulativeGpa: 1.99,
        ),
        isFalse,
      );
    });

    test('GPA 2.00 and above permit 18 and reject 19 credits', () {
      for (final gpa in [2.0, 3.8]) {
        expect(RegistrationRules.maximumCreditsForGpa(gpa), 18);
        expect(
          RegistrationRules.hasValidCreditLoad(
            selectedCredits: 18,
            cumulativeGpa: gpa,
          ),
          isTrue,
        );
        expect(
          RegistrationRules.hasValidCreditLoad(
            selectedCredits: 19,
            cumulativeGpa: gpa,
          ),
          isFalse,
        );
      }
    });
  });

  group('schedule interval boundaries', () {
    test('overlap uses open-ended interval boundaries', () {
      for (final span in [
        ('09:00', '10:30'),
        ('10:00', '11:00'),
        ('11:30', '13:00'),
        ('10:00', '12:00'),
      ]) {
        expect(
          RegistrationRules.overlaps(
            firstStart: '10:00',
            firstEnd: '12:00',
            secondStart: span.$1,
            secondEnd: span.$2,
          ),
          isTrue,
        );
      }
      expect(
        RegistrationRules.overlaps(
          firstStart: '10:00',
          firstEnd: '12:00',
          secondStart: '12:00',
          secondEnd: '14:00',
        ),
        isFalse,
      );
    });
  });

  group('priority presentation clock', () {
    final opensAt = DateTime.utc(2026, 10, 2, 10);
    final closesAt = DateTime.utc(2026, 10, 2, 11);

    test('remains locked before open and unlocks at the configured start', () {
      expect(
        RegistrationRules.priorityWindowIsOpen(
          now: opensAt.subtract(const Duration(seconds: 1)),
          opensAt: opensAt,
          closesAt: closesAt,
        ),
        isFalse,
      );
      expect(
        RegistrationRules.priorityWindowIsOpen(
          now: opensAt,
          opensAt: opensAt,
          closesAt: closesAt,
        ),
        isTrue,
      );
    });

    test(
      'stays open through later tiers and closes at the global boundary',
      () {
        expect(
          RegistrationRules.priorityWindowIsOpen(
            now: closesAt.subtract(const Duration(seconds: 1)),
            opensAt: opensAt,
            closesAt: closesAt,
          ),
          isTrue,
        );
        expect(
          RegistrationRules.priorityWindowIsOpen(
            now: closesAt,
            opensAt: opensAt,
            closesAt: closesAt,
          ),
          isFalse,
        );
      },
    );

    test(
      'countdown formats remaining time and clamps elapsed time to zero',
      () {
        expect(
          RegistrationRules.formatCountdown(
            const Duration(minutes: 8, seconds: 17),
          ),
          '00:08:17',
        );
        expect(
          RegistrationRules.formatCountdown(
            const Duration(days: 1, seconds: 2),
          ),
          '24:00:02',
        );
        expect(
          RegistrationRules.formatCountdown(const Duration(seconds: -1)),
          '00:00:00',
        );
      },
    );
  });
}
