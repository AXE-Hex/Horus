import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';

/// Router branch identities, including the account utility branch.
enum HorusPrimaryDestination {
  feed,
  messages,
  courses,
  university,
  more,
  colleges,
}

/// Stable branch identities; presentation order is independent of branch index.
const primaryNavigationOrder = [
  HorusPrimaryDestination.feed,
  HorusPrimaryDestination.university,
  HorusPrimaryDestination.courses,
  HorusPrimaryDestination.colleges,
  HorusPrimaryDestination.messages,
];

extension HorusPrimaryDestinationProperties on HorusPrimaryDestination {
  String get location => switch (this) {
    HorusPrimaryDestination.feed => '/feed',
    HorusPrimaryDestination.messages => '/conversations',
    HorusPrimaryDestination.courses => '/courses',
    HorusPrimaryDestination.university => '/university',
    HorusPrimaryDestination.more => '/more',
    HorusPrimaryDestination.colleges => '/colleges-selection',
  };

  IconData get icon => switch (this) {
    HorusPrimaryDestination.feed => Icons.home_outlined,
    HorusPrimaryDestination.messages => Icons.forum_outlined,
    HorusPrimaryDestination.courses => Icons.menu_book_outlined,
    HorusPrimaryDestination.university => Icons.space_dashboard_outlined,
    HorusPrimaryDestination.more => Icons.person_outline,
    HorusPrimaryDestination.colleges => Icons.account_balance_outlined,
  };

  IconData get selectedIcon => switch (this) {
    HorusPrimaryDestination.feed => Icons.home,
    HorusPrimaryDestination.messages => Icons.forum,
    HorusPrimaryDestination.courses => Icons.menu_book,
    HorusPrimaryDestination.university => Icons.space_dashboard,
    HorusPrimaryDestination.more => Icons.person,
    HorusPrimaryDestination.colleges => Icons.account_balance,
  };

  String label(BuildContext context) => labelFromTranslations(context.t);

  String labelFromTranslations(Translations strings) => switch (this) {
    HorusPrimaryDestination.feed => strings.home.home,
    HorusPrimaryDestination.messages => strings.navigation.messages,
    HorusPrimaryDestination.courses => strings.navigation.courses,
    HorusPrimaryDestination.university => strings.navigation.workspace,
    HorusPrimaryDestination.colleges => strings.home.colleges,
    HorusPrimaryDestination.more => strings.navigation.account,
  };

  String semanticLabel(BuildContext context) => label(context);
}
