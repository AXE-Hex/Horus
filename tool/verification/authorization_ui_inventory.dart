import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:crypto/crypto.dart';

/// Source discovery only. Reachability, permissions and backend enforcement must
/// be traced independently before any row can be marked inspected or compliant.
List<Map<String, String>> discoverAuthorizationUi(String source, String path) {
  final parsed = parseString(content: source, throwIfDiagnostics: false);
  if (parsed.errors.isNotEmpty) {
    throw FormatException('Cannot inventory invalid Dart source: $path');
  }
  final visitor = _UiVisitor(
    path,
    (offset) => parsed.lineInfo.getLocation(offset).lineNumber,
  );
  parsed.unit.accept(visitor);
  return visitor.entries;
}

class _UiVisitor extends RecursiveAstVisitor<void> {
  _UiVisitor(this.path, this.lineAt);
  final String path;
  final int Function(int) lineAt;
  final entries = <Map<String, String>>[];

  void record(AstNode node, String kind, String symbol, String binding) {
    final owner = node.thisOrAncestorOfType<ClassDeclaration>();
    final method = node.thisOrAncestorOfType<MethodDeclaration>();
    entries.add({
      'entry_id': '$path:${lineAt(node.offset)}:$kind:$symbol',
      'entry_kind': kind,
      'source_path': path,
      'source_line': '${lineAt(node.offset)}',
      'owner': owner?.name.lexeme ?? '',
      'method': method?.name.lexeme ?? '',
      'symbol': symbol,
      'binding_candidate': binding,
      'inspection': 'NOT_INSPECTED',
      'permission_mapping': 'REQUIRES_ACTION_RESOURCE_REVIEW',
      'backend_enforcement': 'NOT_VERIFIED',
      'reachability': 'REQUIRES_ROUTE_AND_RUNTIME_REVIEW',
    });
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (RegExp(r'(Screen|Page|Dialog|Sheet)$').hasMatch(node.name.lexeme) &&
        (node.extendsClause?.superclass.toSource().contains('Widget') ??
            false)) {
      record(node, 'screen_candidate', node.name.lexeme, '');
    }
    super.visitClassDeclaration(node);
  }

  void inspectCall(AstNode node, String name, ArgumentList arguments) {
    if (name == 'GoRoute') {
      final paths = arguments.arguments.whereType<NamedExpression>().where(
        (argument) => argument.name.label.name == 'path',
      );
      final expression = paths.firstOrNull?.expression;
      record(
        node,
        'route_declaration',
        expression is StringLiteral
            ? expression.stringValue ?? 'DYNAMIC_PATH'
            : 'DYNAMIC_PATH',
        '',
      );
    }
    if ({'showDialog', 'showModalBottomSheet', 'showMenu'}.contains(name)) {
      record(node, 'overlay_entry', name, '');
    }
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    inspectCall(node, node.constructorName.type.toSource(), node.argumentList);
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    inspectCall(node, node.methodName.name, node.argumentList);
    super.visitMethodInvocation(node);
  }

  @override
  void visitNamedExpression(NamedExpression node) {
    final label = node.name.label.name;
    if (RegExp(r'^on[A-Z]').hasMatch(label) || label == 'validator') {
      final expression = node.expression;
      record(
        node,
        'control_candidate',
        node.name.label.name,
        expression is SimpleIdentifier
            ? expression.name
            : expression is NullLiteral
            ? 'DISABLED_LITERAL'
            : expression is FunctionExpression
            ? 'INLINE_CALLBACK'
            : 'EXPRESSION_REQUIRES_REVIEW',
      );
    }
    super.visitNamedExpression(node);
  }
}

String _csv(String cell) => '"${cell.replaceAll('"', '""')}"';

void main(List<String> arguments) {
  if (arguments.length != 2) {
    throw ArgumentError('Expected repository root and evidence CSV path.');
  }
  final root = Directory(arguments[0]).absolute;
  final rows = <Map<String, String>>[];
  var scanned = 0;
  for (final entity in Directory(
    '${root.path}/lib',
  ).listSync(recursive: true, followLinks: false)) {
    if (entity is! File ||
        !entity.path.endsWith('.dart') ||
        entity.path.endsWith('.g.dart') ||
        entity.path.endsWith('.freezed.dart')) {
      continue;
    }
    final bytes = entity.readAsBytesSync();
    final path = entity.path.substring(root.path.length + 1);
    final discovered = discoverAuthorizationUi(utf8.decode(bytes), path);
    final digest = sha256.convert(bytes).toString();
    rows.addAll(discovered.map((entry) => {...entry, 'source_sha256': digest}));
    scanned++;
  }
  rows.sort((left, right) => left['entry_id']!.compareTo(right['entry_id']!));
  if (rows.isEmpty) throw StateError('No UI declarations discovered.');
  writeAuthorizationUiEvidence(File(arguments[1]), rows);
  stdout.writeln(
    'Scanned $scanned first-party Dart files; discovered ${rows.length} UI candidates. None certified.',
  );
}

/// Refuse to overwrite prior manual inspection evidence. Refresh into a new
/// candidate file, then reconcile source hashes and reviewed rows explicitly.
void writeAuthorizationUiEvidence(File output, List<Map<String, String>> rows) {
  final columns = rows.first.keys.toList();
  output.createSync(exclusive: true);
  output.writeAsStringSync(
    [
      columns.map(_csv).join(','),
      ...rows.map(
        (row) => columns.map((column) => _csv(row[column]!)).join(','),
      ),
      '',
    ].join('\n'),
  );
}
