import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_refresh_policy.dart';

void main() {
  final now = DateTime.utc(2026, 12, 2, 12);

  bool silent({
    DateTime? verifiedAt,
    DateTime? roleExpiresAt,
    bool sameReadyIdentity = true,
    bool sessionValid = true,
  }) => canRefreshAuthorizationSilently(
    now: now,
    verifiedAt: verifiedAt,
    roleExpiresAt: roleExpiresAt,
    sameReadyIdentity: sameReadyIdentity,
    sessionValid: sessionValid,
  );

  test('routine same-account verification can run without a loading gate', () {
    expect(silent(verifiedAt: now), isTrue);
    expect(
      silent(verifiedAt: now.subtract(const Duration(seconds: 30))),
      isTrue,
    );
  });

  test('unverified, stale, future and expired identities fail closed', () {
    expect(silent(), isFalse);
    expect(
      silent(verifiedAt: now.subtract(authorizationFreshness)),
      isFalse,
    );
    expect(silent(verifiedAt: now.add(const Duration(seconds: 1))), isFalse);
    expect(silent(verifiedAt: now, sameReadyIdentity: false), isFalse);
    expect(silent(verifiedAt: now, sessionValid: false), isFalse);
    expect(silent(verifiedAt: now, roleExpiresAt: now), isFalse);
    expect(
      silent(
        verifiedAt: now,
        roleExpiresAt: now.add(const Duration(seconds: 1)),
      ),
      isTrue,
    );
  });
}
