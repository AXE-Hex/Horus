abstract final class RegistrationRules {
  static const minimumCredits = 9;

  static bool priorityWindowIsOpen({
    required DateTime now,
    required DateTime opensAt,
    required DateTime closesAt,
  }) => !now.isBefore(opensAt) && now.isBefore(closesAt);

  static String formatCountdown(Duration remaining) {
    final seconds = remaining.inSeconds;
    if (seconds <= 0) return '00:00:00';
    final hours = seconds ~/ Duration.secondsPerHour;
    final minutes = (seconds ~/ Duration.secondsPerMinute) % 60;
    final remainder = seconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${remainder.toString().padLeft(2, '0')}';
  }

  static int maximumCreditsForGpa(num? cumulativeGpa) =>
      (cumulativeGpa ?? 0) < 2 ? 12 : 18;

  static bool hasValidCreditLoad({
    required int selectedCredits,
    required num? cumulativeGpa,
  }) =>
      selectedCredits >= minimumCredits &&
      selectedCredits <= maximumCreditsForGpa(cumulativeGpa);

  static bool overlaps({
    required String firstStart,
    required String firstEnd,
    required String secondStart,
    required String secondEnd,
  }) =>
      firstStart.compareTo(secondEnd) < 0 &&
      firstEnd.compareTo(secondStart) > 0;
}
