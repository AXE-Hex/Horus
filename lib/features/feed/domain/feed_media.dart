/// Classifies stored attachments by their path, including signed storage URLs.
/// Legacy records have no attachment MIME metadata; unknown paths are images.
bool isVideoMediaUrl(String url) {
  final path = Uri.tryParse(url)?.path.toLowerCase() ?? '';
  return const [
    '.mp4',
    '.mov',
    '.avi',
    '.m4v',
    '.webm',
    '.mkv',
  ].any(path.endsWith);
}
