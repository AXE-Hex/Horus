/// Returns a safe, normalized HTTP(S) link suitable for storing and opening.
String? normalizePostLink(String value) {
  var candidate = value.trim().replaceFirst(RegExp(r'[.,!?;:،؛؟)\]}]+$'), '');
  if (candidate.isEmpty) return null;
  if (!candidate.contains('://')) candidate = 'https://$candidate';

  final uri = Uri.tryParse(candidate);
  if (uri == null ||
      !const {'http', 'https'}.contains(uri.scheme.toLowerCase()) ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  return uri.toString();
}

/// Finds the first explicit web address in user-authored post content.
String? extractPostLink(String content) {
  final match = RegExp(
    r'''(?:https?:\/\/|www\.)[^\s<>"']+''',
    caseSensitive: false,
  ).firstMatch(content);
  if (match == null) return null;
  return normalizePostLink(match.group(0)!);
}
