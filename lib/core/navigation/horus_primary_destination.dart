import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';

/// The five stable product areas exposed by the Horus application shell.
enum HorusPrimaryDestination { feed, messages, courses, university, more }

extension HorusPrimaryDestinationProperties on HorusPrimaryDestination {
  String get location => switch (this) {
    HorusPrimaryDestination.feed => '/feed',
    HorusPrimaryDestination.messages => '/conversations',
    HorusPrimaryDestination.courses => '/courses',
    HorusPrimaryDestination.university => '/university',
    HorusPrimaryDestination.more => '/more',
  };

  IconData get icon => switch (this) {
    HorusPrimaryDestination.feed => Icons.dynamic_feed_outlined,
    HorusPrimaryDestination.messages => Icons.forum_outlined,
    HorusPrimaryDestination.courses => Icons.school_outlined,
    HorusPrimaryDestination.university => Icons.account_balance_outlined,
    HorusPrimaryDestination.more => Icons.person_outline,
  };

  IconData get selectedIcon => switch (this) {
    HorusPrimaryDestination.feed => Icons.dynamic_feed,
    HorusPrimaryDestination.messages => Icons.forum,
    HorusPrimaryDestination.courses => Icons.school,
    HorusPrimaryDestination.university => Icons.account_balance,
    HorusPrimaryDestination.more => Icons.person,
  };

  String label(BuildContext context) {
    final strings = context.t;
    return switch (this) {
      HorusPrimaryDestination.feed => strings.navigation.feed,
      HorusPrimaryDestination.messages => strings.navigation.messages,
      HorusPrimaryDestination.courses => strings.navigation.courses,
      HorusPrimaryDestination.university => strings.navigation.university,
      HorusPrimaryDestination.more => strings.navigation.more,
    };
  }

  String semanticLabel(BuildContext context) => label(context);
}
