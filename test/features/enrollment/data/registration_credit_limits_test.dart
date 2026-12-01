import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';

RegistrationWindowStatus status(Map<String, Object?> policy) =>
    RegistrationWindowStatus.fromJson({
      'semester_id': 'term-1',
      'server_now': '2026-12-01T06:00:00Z',
      'status': 'open',
      'cumulative_gpa': 1.25,
      ...policy,
    });

void main() {
  test('first-year server limits override legacy GPA caps', () {
    final firstYear = status({'min_credits': 9, 'max_credits': 18});
    expect(firstYear.maximumCredits, 18);
    expect(firstYear.allowsCreditLoad(8), isFalse);
    expect(firstYear.allowsCreditLoad(9), isTrue);
    expect(firstYear.allowsCreditLoad(18), isTrue);
    expect(firstYear.allowsCreditLoad(19), isFalse);
  });

  test('the same server range controls minimum and maximum validation', () {
    final summer = status({'min_credits': 3, 'max_credits': 9});
    expect(summer.minimumCredits, 3);
    expect(summer.maximumCredits, 9);
    expect(summer.allowsCreditLoad(2), isFalse);
    expect(summer.allowsCreditLoad(3), isTrue);
    expect(summer.allowsCreditLoad(9), isTrue);
    expect(summer.allowsCreditLoad(10), isFalse);
  });

  test('a missing server cap or inverted range blocks confirmation', () {
    for (final invalid in [
      {'min_credits': 9, 'max_credits': null},
      {'min_credits': 18, 'max_credits': 9},
      {'max_credits': 18},
    ]) {
      final unconfigured = status(invalid);
      expect(unconfigured.canConfirm, isFalse);
      expect(unconfigured.maximumCredits, isNull);
      expect(unconfigured.allowsCreditLoad(9), isFalse);
    }
  });

  test('servers with no policy fields retain legacy behavior', () {
    final legacy = status({});
    expect(legacy.priorityApplies, isTrue);
    expect(legacy.canConfirm, isTrue);
    expect(legacy.maximumCredits, 12);
    expect(legacy.allowsCreditLoad(8), isFalse);
    expect(legacy.allowsCreditLoad(12), isTrue);
    expect(legacy.allowsCreditLoad(13), isFalse);
  });
}
