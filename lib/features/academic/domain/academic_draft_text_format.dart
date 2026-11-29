enum AcademicDraftTextFormat {
  plain('txt', 'text/plain'),
  csv('csv', 'text/csv'),
  markdown('md', 'text/markdown');

  const AcademicDraftTextFormat(this.extension, this.mime);
  final String extension;
  final String mime;

  static const maxBytes = 512 * 1024;

  static AcademicDraftTextFormat? fromName(String name) {
    final separator = name.lastIndexOf('.');
    if (separator < 0) return null;
    final extension = name.substring(separator + 1).toLowerCase();
    return extension == 'markdown'
        ? markdown
        : values.where((format) => format.extension == extension).firstOrNull;
  }

  static AcademicDraftTextFormat? fromMime(String? mime) =>
      values.where((format) => format.mime == mime).firstOrNull;
}
