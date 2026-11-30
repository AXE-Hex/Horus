import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:http/http.dart' as http;

import 'course_pdf_document.dart';

typedef _PdfScope = ({
  String fileId,
  AuthenticatedUiScope scope,
  bool isAudienceScoped,
});

bool _canPreview(AuthState actor, bool isAudienceScoped) => isAudienceScoped
    ? actor.isReady
    : actor.hasPermission(RolePermission.uploadMaterials);

final _documentProvider = FutureProvider.autoDispose
    .family<CoursePdfDocument?, _PdfScope>((ref, query) async {
      bool current() =>
          ref.mounted &&
          ref.read(authenticatedUiScopeProvider) == query.scope &&
          _canPreview(ref.read(authControllerProvider), query.isAudienceScoped);

      if (!current()) return null;
      final transport = http.Client();
      CoursePdfDocument? document;
      ref.onDispose(() {
        transport.close();
        unawaited(document?.close().catchError((Object _) {}));
      });
      final repository = ref.read(academicDraftFolderRepositoryProvider);
      final load = query.isAudienceScoped
          ? repository.previewMaterialPdf
          : repository.previewPdf;
      final bytes = await load(
        query.fileId,
        transport: transport,
        isCurrent: current,
      );
      if (!current()) return null;
      final opened = await openCoursePdfDocument(bytes);
      if (!current()) {
        await opened.close();
        return null;
      }
      document = opened;
      return document;
    }, retry: (attempt, error) => null);

class CourseDraftPdfPreview extends ConsumerStatefulWidget {
  const CourseDraftPdfPreview({
    super.key,
    required this.file,
    required this.scope,
    required this.onDownload,
    this.isAudienceScoped = false,
  });

  final AcademicDraftFile file;
  final AuthenticatedUiScope scope;
  final Future<bool> Function() onDownload;
  final bool isAudienceScoped;

  @override
  ConsumerState<CourseDraftPdfPreview> createState() =>
      _CourseDraftPdfPreviewState();
}

class _CourseDraftPdfPreviewState extends ConsumerState<CourseDraftPdfPreview> {
  bool _downloading = false;
  bool _downloadFailed = false;

  Future<void> _download() async {
    setState(() {
      _downloading = true;
      _downloadFailed = false;
    });
    final downloaded = await widget.onDownload();
    if (mounted) {
      setState(() {
        _downloading = false;
        _downloadFailed = !downloaded;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final allowed =
        ref.watch(authenticatedUiScopeProvider) == widget.scope &&
        _canPreview(ref.watch(authControllerProvider), widget.isAudienceScoped);
    final state = _documentProvider((
      fileId: widget.file.id,
      scope: widget.scope,
      isAudienceScoped: widget.isAudienceScoped,
    ));
    final unavailable = Center(
      child: Text(t.resource_errors.course_file_unavailable),
    );
    return Dialog.fullscreen(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        allowed
                            ? widget.file.title
                            : t.course_workspace.preview_pdf,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  if (allowed)
                    IconButton(
                      onPressed: _downloading ? null : _download,
                      tooltip: t.course_workspace.download_material,
                      icon: const Icon(Icons.file_download_outlined),
                    ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: t.shared.close,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            if (allowed && _downloading) const LinearProgressIndicator(),
            if (allowed && _downloadFailed)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(t.course_workspace.file_action_failed),
              ),
            const Divider(height: 1),
            Expanded(
              child: allowed
                  ? ref
                        .watch(state)
                        .when(
                          skipLoadingOnRefresh: false,
                          loading: () => const HorusLoadingState(),
                          error: (_, _) => HorusErrorState(
                            message: t.course_workspace.pdf_preview_error,
                            onRetry: () => ref.invalidate(state),
                          ),
                          data: (document) => document == null
                              ? unavailable
                              : _PdfPages(
                                  key: ObjectKey(document),
                                  document: document,
                                  scope: widget.scope,
                                ),
                        )
                  : unavailable,
            ),
          ],
        ),
      ),
    );
  }
}

class _PdfPages extends StatefulWidget {
  const _PdfPages({super.key, required this.document, required this.scope});

  final CoursePdfDocument document;
  final AuthenticatedUiScope scope;

  @override
  State<_PdfPages> createState() => _PdfPagesState();
}

class _PdfPagesState extends State<_PdfPages> {
  final _transform = TransformationController();
  bool _fitWidth = false;
  bool _searching = false;
  bool _noMatch = false;
  int _page = 1;
  String _lastQuery = '';
  late Future<Uint8List> _rendered = widget.document.render(_page);

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _openPage(int page) {
    setState(() {
      _page = page;
      _rendered = widget.document.render(page);
      _transform.value = Matrix4.identity();
    });
  }

  void _changeFit() {
    setState(() => _fitWidth = !_fitWidth);
    _transform.value = Matrix4.identity();
  }

  void _zoom(double delta) {
    final current = _transform.value.getMaxScaleOnAxis();
    final next = (current + delta).clamp(.5, 4.0).toDouble();
    _transform.value = Matrix4.diagonal3Values(next, next, 1);
  }

  Future<void> _jump() async {
    final answer = await showHorusDialog<String>(
      context: context,
      builder: (_) => _PdfInput(
        label: t.course_workspace.pdf_go_to_page,
        scope: widget.scope,
        initial: '$_page',
        totalPages: widget.document.pageCount,
      ),
    );
    if (!mounted || answer == null) return;
    final page = int.tryParse(answer);
    if (page != null && page > 0 && page <= widget.document.pageCount) {
      _openPage(page);
    }
  }

  Future<void> _search() async {
    final answer = await showHorusDialog<String>(
      context: context,
      builder: (_) => _PdfInput(
        label: t.course_workspace.pdf_search,
        initial: _lastQuery,
        scope: widget.scope,
      ),
    );
    if (!mounted || answer == null || answer.trim().isEmpty) return;
    setState(() {
      _searching = true;
      _noMatch = false;
    });
    try {
      final match = await widget.document.find(
        answer.trim(),
        answer.trim() == _lastQuery ? _page : 0,
      );
      if (!mounted) return;
      _lastQuery = answer.trim();
      if (match > 0) {
        _openPage(match);
      } else {
        setState(() => _noMatch = true);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _noMatch = true);
      }
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = t.course_workspace;
    final pageLabel = labels.pdf_page_count(
      current: '$_page',
      total: '${widget.document.pageCount}',
    );
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton(
              onPressed: _page > 1 ? () => _openPage(_page - 1) : null,
              tooltip: t.extracted.previous,
              icon: const Icon(Icons.navigate_before),
            ),
            TextButton(onPressed: _jump, child: Text(pageLabel)),
            IconButton(
              onPressed: _page < widget.document.pageCount
                  ? () => _openPage(_page + 1)
                  : null,
              tooltip: t.extracted.next,
              icon: const Icon(Icons.navigate_next),
            ),
            IconButton(
              onPressed: () => _zoom(-.25),
              tooltip: labels.pdf_zoom_out,
              icon: const Icon(Icons.zoom_out),
            ),
            IconButton(
              onPressed: () => _zoom(.25),
              tooltip: labels.pdf_zoom_in,
              icon: const Icon(Icons.zoom_in),
            ),
            IconButton(
              onPressed: _changeFit,
              tooltip: _fitWidth ? labels.pdf_fit_page : labels.pdf_fit_width,
              icon: Icon(_fitWidth ? Icons.fit_screen : Icons.width_full),
            ),
            IconButton(
              onPressed: _searching ? null : _search,
              tooltip: labels.pdf_search,
              icon: const Icon(Icons.search),
            ),
          ],
        ),
        if (_searching) const LinearProgressIndicator(),
        if (_noMatch)
          Semantics(liveRegion: true, child: Text(labels.pdf_no_match)),
        Expanded(
          child: FutureBuilder<Uint8List>(
            future: _rendered,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const HorusLoadingState();
              }
              final bytes = snapshot.data;
              if (bytes == null || snapshot.hasError) {
                return HorusErrorState(
                  message: labels.pdf_preview_error,
                  onRetry: () => _openPage(_page),
                );
              }
              return InteractiveViewer(
                transformationController: _transform,
                minScale: .5,
                maxScale: 4,
                child: _PdfBitmap(
                  key: ObjectKey(bytes),
                  bytes: bytes,
                  label: pageLabel,
                  fitWidth: _fitWidth,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PdfInput extends ConsumerStatefulWidget {
  const _PdfInput({
    required this.label,
    required this.initial,
    required this.scope,
    this.totalPages,
  });

  final String label;
  final String initial;
  final AuthenticatedUiScope scope;
  final int? totalPages;

  @override
  ConsumerState<_PdfInput> createState() => _PdfInputState();
}

class _PdfInputState extends ConsumerState<_PdfInput> {
  late final _value = TextEditingController(text: widget.initial);
  bool _invalid = false;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _submit() {
    if (ref.read(authenticatedUiScopeProvider) != widget.scope) return;
    final value = _value.text.trim();
    final total = widget.totalPages;
    final page = int.tryParse(value);
    if (value.isEmpty ||
        (total != null && (page == null || page < 1 || page > total))) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final allowed =
        ref.watch(authenticatedUiScopeProvider) == widget.scope &&
        ref
            .watch(authControllerProvider)
            .hasPermission(RolePermission.uploadMaterials);
    if (!allowed) {
      return HorusDialog(
        content: Text(t.resource_errors.course_file_unavailable),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(t.shared.close),
          ),
        ],
      );
    }
    return HorusDialog(
      title: Text(widget.label),
      content: TextField(
        controller: _value,
        autofocus: true,
        maxLength: widget.totalPages == null ? 120 : 8,
        keyboardType: widget.totalPages == null
            ? TextInputType.text
            : TextInputType.number,
        inputFormatters: widget.totalPages == null
            ? null
            : [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          labelText: widget.label,
          errorText: _invalid ? t.course_workspace.pdf_invalid_input : null,
        ),
        onChanged: (_) {
          if (_invalid) setState(() => _invalid = false);
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.shared.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.label)),
      ],
    );
  }
}

class _PdfBitmap extends StatefulWidget {
  const _PdfBitmap({
    super.key,
    required this.bytes,
    required this.label,
    required this.fitWidth,
  });

  final Uint8List bytes;
  final String label;
  final bool fitWidth;

  @override
  State<_PdfBitmap> createState() => _PdfBitmapState();
}

class _PdfBitmapState extends State<_PdfBitmap> {
  late final _image = MemoryImage(widget.bytes);

  @override
  void dispose() {
    unawaited(_image.evict());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final image = Image(
        image: _image,
        semanticLabel: widget.label,
        width: widget.fitWidth ? constraints.maxWidth : null,
        fit: widget.fitWidth ? BoxFit.fitWidth : BoxFit.contain,
      );
      return widget.fitWidth
          ? SingleChildScrollView(child: image)
          : Center(child: image);
    },
  );
}
