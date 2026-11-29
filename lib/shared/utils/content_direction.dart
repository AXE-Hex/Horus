import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show Bidi;

/// Chooses a reading direction for external content, retaining the UI direction
/// when the content contains no strong directional characters.
TextDirection contentDirection(String content, TextDirection fallback) {
  if (!Bidi.hasAnyLtr(content) && !Bidi.hasAnyRtl(content)) return fallback;
  return Bidi.detectRtlDirectionality(content)
      ? TextDirection.rtl
      : TextDirection.ltr;
}
