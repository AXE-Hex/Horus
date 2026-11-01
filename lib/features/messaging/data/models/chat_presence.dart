enum ChatAvailability { online, away, offline, dnd }

class ChatPresence {
  const ChatPresence({
    required this.userId,
    required this.availability,
    this.lastSeen,
  });
  final String userId;
  final ChatAvailability availability;
  final DateTime? lastSeen;
  factory ChatPresence.fromJson(Map<String, dynamic> row) => ChatPresence(
    userId: row['user_id'] as String,
    availability: ChatAvailability.values.byName(row['status'] as String),
    lastSeen: DateTime.tryParse(row['last_seen_at'] as String? ?? ''),
  );
}

class ChatPresencePreferences {
  const ChatPresencePreferences({
    this.showOnline = true,
    this.showLastSeen = false,
    this.invisible = false,
    this.dndEnabled = false,
    this.dndUntil,
    this.dndStart,
    this.dndEnd,
    this.dndZone = 'UTC',
  });
  final bool showOnline;
  final bool showLastSeen;
  final bool invisible;
  final bool dndEnabled;
  final DateTime? dndUntil;
  final String? dndStart;
  final String? dndEnd;
  final String dndZone;
  factory ChatPresencePreferences.fromJson(Map<String, dynamic> row) =>
      ChatPresencePreferences(
        showOnline: row['show_online'] as bool,
        showLastSeen: row['show_last_seen'] as bool,
        invisible: row['invisible'] as bool,
        dndEnabled: row['dnd_enabled'] as bool,
        dndUntil: DateTime.tryParse(row['dnd_until'] as String? ?? ''),
        dndStart: row['dnd_start'] as String?,
        dndEnd: row['dnd_end'] as String?,
        dndZone: row['dnd_zone'] as String,
      );
  @override
  bool operator ==(Object other) =>
      other is ChatPresencePreferences &&
      other.showOnline == showOnline &&
      other.showLastSeen == showLastSeen &&
      other.invisible == invisible &&
      other.dndEnabled == dndEnabled &&
      other.dndUntil == dndUntil &&
      other.dndStart == dndStart &&
      other.dndEnd == dndEnd &&
      other.dndZone == dndZone;
  @override
  int get hashCode => Object.hash(
    showOnline,
    showLastSeen,
    invisible,
    dndEnabled,
    dndUntil,
    dndStart,
    dndEnd,
    dndZone,
  );
  Map<String, dynamic> parameters(String actor) => {
    'p_expected_actor': actor,
    'p_show_online': showOnline,
    'p_show_last_seen': showLastSeen,
    'p_invisible': invisible,
    'p_dnd_enabled': dndEnabled,
    'p_dnd_until': dndUntil?.toUtc().toIso8601String(),
    'p_dnd_start': dndStart,
    'p_dnd_end': dndEnd,
    'p_dnd_zone': dndZone,
  };
}
