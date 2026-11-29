import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;

import 'course_pdf_document.dart';

const _sandbox = '/usr/bin/bwrap';
const _runtimeRoot = String.fromEnvironment('HORUS_LINUX_PDF_RUNTIME_ROOT');
const _mounts = <String, ({String target, String sha})>{
  'bin/pdfinfo': (
    target: '/horus/bin/pdfinfo',
    sha: '3d708d07660d712cfe976d31c4531343e07c4b5d165e783e64062d654fdd5366',
  ),
  'bin/pdftoppm': (
    target: '/horus/bin/pdftoppm',
    sha: 'e1788a5ac4387d9b9008573eebebe643fd05e5fd1fe6d5f74c484b46d28979ac',
  ),
  'bin/pdftotext': (
    target: '/horus/bin/pdftotext',
    sha: '530cd1f5e948557aacea33ec227bbfa9c2543cf8f260a2fc9a9e28024da51b03',
  ),
  'lib64/libpoppler.so.156.0.0': (
    target: '/horus/lib64/libpoppler.so.156',
    sha: '6809921def6990b4cdfb28a6d9b82beb8377392f22a6b70a9d469848b3a2fe1c',
  ),
};

final bool canOpenCoursePdfDocument =
    Platform.isLinux &&
    _runtimeRoot.startsWith('/') &&
    File(_sandbox).existsSync() &&
    File('/usr/bin/prlimit').existsSync() &&
    _mounts.keys.every((path) => File('$_runtimeRoot/$path').existsSync());

Future<void> _verifyRuntime() async {
  for (final mount in _mounts.entries) {
    final file = File('$_runtimeRoot/${mount.key}');
    if (await file.length() > 6 * 1024 * 1024 ||
        (await sha256.bind(file.openRead()).first).toString() !=
            mount.value.sha) {
      throw const FormatException('Unexpected Linux PDF runtime');
    }
  }
}

Future<CoursePdfDocument> openCoursePdfDocument(Uint8List data) async {
  if (!canOpenCoursePdfDocument) throw UnsupportedError('Missing PDF sandbox');
  if (data.isEmpty || data.length > 5 * 1024 * 1024) {
    throw const FormatException('PDF exceeds the offline preview limit');
  }
  await _verifyRuntime();
  final document = _LinuxPdfDocument(data.asUnmodifiableView());
  try {
    await document.initialize();
    return document;
  } catch (_) {
    await document.close();
    rethrow;
  }
}

class _LinuxPdfDocument implements CoursePdfDocument {
  _LinuxPdfDocument(this._bytes);

  Uint8List? _bytes;
  final _processes = <Process>{};
  int _pages = 0;
  Future<List<String>>? _searchText;
  Future<void> _renderQueue = Future<void>.value();
  Process? _activeRender;
  int _renderRevision = 0;

  @override
  int get pageCount => _pages;

  Future<void> initialize() async {
    final details = utf8.decode(
      await _run(['/horus/bin/pdfinfo', '-'], limit: 32 * 1024),
      allowMalformed: true,
    );
    final pages = RegExp(
      r'^Pages: +([0-9]+) *$',
      multiLine: true,
    ).allMatches(details).singleOrNull;
    final encryption = RegExp(
      r'^Encrypted: +([^\n]+)$',
      multiLine: true,
    ).allMatches(details).singleOrNull;
    final count = int.tryParse(pages?.group(1) ?? '');
    if (count == null ||
        count < 1 ||
        count > 500 ||
        encryption?.group(1)?.trim() != 'no') {
      throw const FormatException('Unsupported PDF document');
    }
    _pages = count;
  }

  @override
  Future<Uint8List> render(int page) {
    RangeError.checkValueInInterval(page, 1, pageCount);
    final revision = ++_renderRevision;
    _activeRender?.kill(ProcessSignal.sigkill);
    final result = _renderQueue.then((_) {
      if (revision != _renderRevision) {
        throw StateError('PDF request superseded');
      }
      return _run(
        [
          '/horus/bin/pdftoppm',
          '-q',
          '-f',
          '$page',
          '-l',
          '$page',
          '-scale-to',
          '1600',
          '-png',
          '-',
        ],
        limit: 12 * 1024 * 1024,
        renderRevision: revision,
      ).then(_validPage);
    });
    _renderQueue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Uint8List _validPage(Uint8List bytes) {
    const signature = [137, 80, 78, 71, 13, 10, 26, 10];
    if (bytes.length < 33) throw const FormatException('Incomplete PDF page');
    for (var index = 0; index < signature.length; index++) {
      if (bytes[index] != signature[index]) {
        throw const FormatException('Invalid PDF page signature');
      }
    }
    final header = ByteData.sublistView(bytes);
    final width = header.getUint32(16);
    final height = header.getUint32(20);
    if (header.getUint32(8) != 13 ||
        header.getUint32(12) != 0x49484452 ||
        width < 1 ||
        height < 1 ||
        width > 1600 ||
        height > 1600) {
      throw const FormatException('Invalid PDF page dimensions');
    }
    return bytes;
  }

  @override
  Future<int> find(String query, int startAfter) async {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty || needle.length > 512) return 0;
    final job = _searchText ??= _readSearchText();
    try {
      final content = await job;
      if (_bytes == null) throw StateError('PDF document is closed');
      for (var offset = 0; offset < pageCount; offset++) {
        final page = (startAfter + offset) % pageCount;
        if (page < content.length && content[page].contains(needle)) {
          return page + 1;
        }
      }
      return 0;
    } catch (_) {
      if (identical(job, _searchText)) _searchText = null;
      rethrow;
    }
  }

  Future<List<String>> _readSearchText() async => utf8
      .decode(
        await _run([
          '/horus/bin/pdftotext',
          '-q',
          '-',
          '-',
        ], limit: 2 * 1024 * 1024),
        allowMalformed: true,
      )
      .toLowerCase()
      .split('\f');

  Future<Uint8List> _run(
    List<String> command, {
    required int limit,
    int? renderRevision,
  }) async {
    final bytes = _bytes;
    if (bytes == null) throw StateError('PDF document is closed');
    final process = await Process.start(_sandbox, [
      '--unshare-all',
      '--unshare-user',
      '--disable-userns',
      '--die-with-parent',
      '--new-session',
      '--clearenv',
      '--setenv',
      'LANG',
      'C.UTF-8',
      '--setenv',
      'LD_LIBRARY_PATH',
      '/horus/lib64',
      '--ro-bind',
      '/usr',
      '/usr',
      '--symlink',
      'usr/lib64',
      '/lib64',
      '--symlink',
      'usr/lib',
      '/lib',
      '--ro-bind-try',
      '/etc/fonts',
      '/etc/fonts',
      for (final mount in _mounts.entries) ...[
        '--ro-bind',
        '$_runtimeRoot/${mount.key}',
        mount.value.target,
      ],
      '--proc',
      '/proc',
      '--dev',
      '/dev',
      '--tmpfs',
      '/tmp',
      '--chdir',
      '/tmp',
      '/usr/bin/prlimit',
      '--as=402653184',
      '--cpu=5',
      '--nofile=64',
      '--fsize=0',
      '--',
      ...command,
    ]);
    if (_bytes == null ||
        (renderRevision != null && renderRevision != _renderRevision)) {
      process.kill(ProcessSignal.sigkill);
      await process.exitCode;
      throw StateError('PDF request ended before opening');
    }
    _processes.add(process);
    if (renderRevision != null) _activeRender = process;
    final deadline = Timer(
      const Duration(seconds: 10),
      () => process.kill(ProcessSignal.sigkill),
    );
    try {
      final output = await Future.wait<Object?>([
        _readStdout(process, limit),
        process.stderr.drain<Object?>(),
        _writeInput(process, bytes).then<Object?>((_) => null),
        process.exitCode,
      ], eagerError: true);
      if (output.last != 0 || _bytes == null) {
        throw const FormatException(
          'PDF sandbox could not process the document',
        );
      }
      return output.first! as Uint8List;
    } finally {
      deadline.cancel();
      process.kill(ProcessSignal.sigkill);
      await process.exitCode;
      _processes.remove(process);
      if (identical(_activeRender, process)) _activeRender = null;
    }
  }

  Future<void> _writeInput(Process process, Uint8List bytes) async {
    final sink = process.stdin;
    await Future.wait<void>([
      sink.done.then<void>((_) {}),
      () async {
        await sink.addStream(Stream.value(bytes));
        await sink.close();
      }(),
    ], eagerError: true);
  }

  Future<Uint8List> _readStdout(Process process, int limit) async {
    final result = BytesBuilder(copy: false);
    await for (final chunk in process.stdout) {
      if (chunk.length > limit - result.length) {
        throw const FormatException('PDF sandbox output exceeds the limit');
      }
      result.add(chunk);
    }
    return result.takeBytes();
  }

  @override
  Future<void> close() async {
    _bytes = null;
    _searchText = null;
    _renderRevision++;
    final active = _processes.toList(growable: false);
    for (final process in active) {
      process.kill(ProcessSignal.sigkill);
    }
    await Future.wait(active.map((process) => process.exitCode));
    await _renderQueue;
  }
}
