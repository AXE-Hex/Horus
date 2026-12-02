import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import '../../application/media/chat_image_annotations.dart';
import '../../application/media/chat_image_processor.dart';
import 'chat_crop_selection.dart';
import 'chat_image_drawing.dart';
import 'chat_image_text.dart';

export '../../application/media/chat_image_processor.dart'
    show ChatImageEdit, editChatImage;

class ChatImageEditor extends StatefulWidget {
  const ChatImageEditor({
    super.key,
    required this.bytes,
    required this.authorized,
  });
  final Uint8List bytes;

  /// Called after asynchronous edits and before returning private pixels.
  final bool Function() authorized;
  @override
  State<ChatImageEditor> createState() => _ChatImageEditorState();
}

class _ChatImageEditorState extends State<ChatImageEditor> {
  late final _history = <Uint8List>[widget.bytes];
  int _cursor = 0;
  Size? _textSize;
  final _text = TextEditingController();
  Offset _textPosition = const Offset(.1, .1);
  ChatImageText _annotation() {
    final theme = Theme.of(context);
    return ChatImageText(
      text: _text.text,
      position: _textPosition,
      color: theme.colorScheme.onPrimaryContainer,
      background: theme.colorScheme.primaryContainer,
      fontFamily: theme.textTheme.bodyLarge?.fontFamily,
      direction: Directionality.of(context),
    );
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _beginText() async {
    if (_busy ||
        _cropSize != null ||
        _drawingSize != null ||
        !widget.authorized()) {
      return;
    }
    final operation = ++_operation;
    setState(() => _busy = true);
    try {
      final size = await chatImageDimensions(_history[_cursor]);
      if (_currentOperation(operation)) {
        setState(() {
          _textSize = size;
          _text.clear();
          _textPosition = const Offset(.1, .1);
        });
      }
    } catch (_) {
      if (_currentOperation(operation)) setState(() => _failed = true);
    } finally {
      if (mounted && operation == _operation) setState(() => _busy = false);
    }
  }

  int _operation = 0;
  bool _currentOperation(int operation) =>
      mounted && operation == _operation && widget.authorized();
  void _cancelMode() {
    _operation++;
    setState(() {
      _busy = false;
      _failed = false;
      _textSize = null;
      _text.clear();
      _cropSize = null;
      _drawingSize = null;
      _strokes = [];
    });
  }

  Size? _cropSize;
  Size? _drawingSize;
  List<ChatImageStroke> _strokes = [];
  Future<void> _beginDrawing() async {
    if (_busy ||
        _textSize != null ||
        _cropSize != null ||
        !widget.authorized()) {
      return;
    }
    final operation = ++_operation;
    setState(() => _busy = true);
    try {
      final size = await chatImageDimensions(_history[_cursor]);
      if (_currentOperation(operation)) {
        setState(() {
          _drawingSize = size;
          _strokes = [];
        });
      }
    } catch (_) {
      if (_currentOperation(operation)) setState(() => _failed = true);
    } finally {
      if (mounted && operation == _operation) setState(() => _busy = false);
    }
  }

  Rect _crop = const Rect.fromLTRB(.1, .1, .9, .9);
  Future<void> _beginCrop() async {
    if (_busy ||
        _textSize != null ||
        _drawingSize != null ||
        !widget.authorized()) {
      return;
    }
    final operation = ++_operation;
    setState(() => _busy = true);
    try {
      final size = await chatImageDimensions(_history[_cursor]);
      if (_currentOperation(operation)) {
        setState(() {
          _cropSize = size;
          _crop = const Rect.fromLTRB(.1, .1, .9, .9);
        });
      }
    } catch (_) {
      if (_currentOperation(operation)) setState(() => _failed = true);
    } finally {
      if (mounted && operation == _operation) setState(() => _busy = false);
    }
  }

  bool _busy = false, _failed = false;
  Future<void> _edit(ChatImageEdit edit) async {
    if (_busy || !widget.authorized()) return;
    final operation = ++_operation;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final edited = await editChatImage(
        _history[_cursor],
        edit,
        selection: _crop,
        annotation: edit == ChatImageEdit.text ? _annotation() : null,
        strokes: _strokes,
      );
      if (!_currentOperation(operation)) return;
      if (_history.first.length + edited.length > 32 * 1024 * 1024) {
        throw StateError('Image edit history exceeds budget');
      }
      setState(() {
        _textSize = null;
        _text.clear();
        _cropSize = null;
        _drawingSize = null;
        _strokes = [];
        _history.removeRange(_cursor + 1, _history.length);
        _history.add(edited);
        // Retain the original plus a bounded recent history (32 MiB).
        while (_history.length > 2 &&
            (_history.length > 8 ||
                _history.fold<int>(0, (sum, bytes) => sum + bytes.length) >
                    32 * 1024 * 1024)) {
          _history.removeAt(1);
        }
        _cursor = _history.length - 1;
      });
    } catch (_) {
      if (_currentOperation(operation)) setState(() => _failed = true);
    } finally {
      if (mounted && operation == _operation) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = t.messaging.media;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: t.shared.close,
          icon: const Icon(Icons.close),
          onPressed: () {
            if (_textSize != null ||
                _drawingSize != null ||
                _cropSize != null) {
              _cancelMode();
            } else {
              _operation++;
              Navigator.pop(context);
            }
          },
        ),
        title: Text(
          labels.edit_image,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            key: const ValueKey('chat-image-apply'),
            tooltip: labels.apply_edits,
            icon: const Icon(Icons.check),
            onPressed: _busy || (_textSize != null && _text.text.trim().isEmpty)
                ? null
                : () {
                    if (_textSize != null) {
                      _edit(ChatImageEdit.text);
                    } else if (_drawingSize != null) {
                      _edit(ChatImageEdit.draw);
                    } else if (_cropSize != null) {
                      _edit(ChatImageEdit.crop);
                    } else if (widget.authorized()) {
                      Navigator.pop(context, _history[_cursor]);
                    }
                  },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        key: const ValueKey('chat-image-undo'),
                        tooltip: labels.undo_edit,
                        onPressed:
                            _busy || _textSize != null || _cropSize != null
                            ? null
                            : _drawingSize != null
                            ? (_strokes.isEmpty
                                  ? null
                                  : () => setState(
                                      () =>
                                          _strokes = List.of(_strokes)
                                            ..removeLast(),
                                    ))
                            : (_cursor == 0
                                  ? null
                                  : () => setState(() => _cursor--)),
                        icon: const Icon(Icons.undo),
                      ),
                      IconButton(
                        key: const ValueKey('chat-image-redo'),
                        tooltip: labels.redo_edit,
                        onPressed:
                            _busy ||
                                _textSize != null ||
                                _drawingSize != null ||
                                _cropSize != null ||
                                _cursor == _history.length - 1
                            ? null
                            : () => setState(() => _cursor++),
                        icon: const Icon(Icons.redo),
                      ),
                      IconButton(
                        key: const ValueKey('chat-image-crop'),
                        tooltip: labels.crop_image,
                        onPressed:
                            _busy ||
                                _textSize != null ||
                                _drawingSize != null ||
                                _cropSize != null
                            ? null
                            : _beginCrop,
                        icon: const Icon(Icons.crop),
                      ),
                      IconButton(
                        key: const ValueKey('chat-image-draw'),
                        tooltip: labels.draw_image,
                        onPressed:
                            _busy ||
                                _textSize != null ||
                                _drawingSize != null ||
                                _cropSize != null
                            ? null
                            : _beginDrawing,
                        icon: const Icon(Icons.draw_outlined),
                      ),
                      IconButton(
                        key: const ValueKey('chat-image-text'),
                        tooltip: labels.text_on_image,
                        onPressed:
                            _busy ||
                                _textSize != null ||
                                _cropSize != null ||
                                _drawingSize != null
                            ? null
                            : _beginText,
                        icon: const Icon(Icons.text_fields),
                      ),
                      for (final (edit, label, icon) in [
                        (
                          ChatImageEdit.rotate,
                          labels.rotate_image,
                          Icons.rotate_right,
                        ),
                        (ChatImageEdit.mirror, labels.mirror_image, Icons.flip),
                        (
                          ChatImageEdit.square,
                          labels.crop_square,
                          Icons.crop_square,
                        ),
                      ])
                        IconButton(
                          key: ValueKey('chat-image-${edit.name}'),
                          tooltip: label,
                          onPressed:
                              _busy ||
                                  _textSize != null ||
                                  _drawingSize != null ||
                                  _cropSize != null
                              ? null
                              : () => _edit(edit),
                          icon: Icon(icon),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (_busy) const LinearProgressIndicator(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: _textSize != null
                    ? ChatImageTextCanvas(
                        bytes: _history[_cursor],
                        source: _textSize!,
                        annotation: _annotation(),
                        onMoved: (position) =>
                            setState(() => _textPosition = position),
                      )
                    : _drawingSize != null
                    ? ChatImageDrawing(
                        bytes: _history[_cursor],
                        source: _drawingSize!,
                        strokes: _strokes,
                        onChanged: (strokes) =>
                            setState(() => _strokes = strokes),
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : _cropSize != null
                    ? ChatCropSelection(
                        bytes: _history[_cursor],
                        source: _cropSize!,
                        selection: _crop,
                        onChanged: (rect) => setState(() => _crop = rect),
                      )
                    : Image.memory(
                        _history[_cursor],
                        fit: BoxFit.contain,
                        semanticLabel: labels.preview,
                      ),
              ),
            ),
            if (_textSize != null)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: TextField(
                  key: const ValueKey('chat-image-annotation-input'),
                  controller: _text,
                  maxLength: 500,
                  maxLines: 2,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(labelText: labels.text_on_image),
                ),
              ),
            if (_failed)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Text(labels.selection_error, maxLines: 3),
              ),
          ],
        ),
      ),
    );
  }
}
