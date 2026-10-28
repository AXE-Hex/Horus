import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

void main() {
  final violations = checkDesignResources(Directory.current);
  if (violations.isNotEmpty) {
    stderr.writeln(violations.join('\n'));
    exitCode = 1;
    return;
  }
  stdout.writeln(
    'Design resources: no inline UI copy or colors; locale keys match.',
  );
}

List<String> checkDesignResources(Directory root) {
  final violations = <String>[];
  for (final file
      in Directory('${root.path}/lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (file) =>
                file.path.endsWith('.dart') && !file.path.endsWith('.g.dart'),
          )) {
    final relative = file.path.substring(root.path.length + 1);
    final parsed = parseString(content: file.readAsStringSync());
    parsed.unit.accept(
      _ResourceVisitor((offset, rule) {
        violations.add(
          '$relative:${parsed.lineInfo.getLocation(offset).lineNumber}: $rule',
        );
      }, allowPalette: relative == 'lib/core/theme/app_colors.dart'),
    );
  }
  violations.addAll(_localeViolations(root));
  return violations;
}

List<String> _localeViolations(Directory root) {
  final files = Directory('${root.path}/assets/translations')
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('.i18n.json'));
  final catalogs = {
    for (final file in files)
      file.path.split('/').last: _catalogLeaves(
        jsonDecode(file.readAsStringSync()),
      ),
  };
  if (catalogs.isEmpty) return ['No translation catalogs found.'];
  final base = catalogs['en.i18n.json']!;
  return [
    for (final entry in catalogs.entries) ...[
      if (entry.value.keys.toSet().difference(base.keys.toSet()).isNotEmpty ||
          base.keys.toSet().difference(entry.value.keys.toSet()).isNotEmpty)
        '${entry.key}: translation keys differ from English.',
      for (final key in base.keys)
        if (entry.value.containsKey(key) &&
            (_parameters(
                  entry.value[key]!,
                ).difference(_parameters(base[key]!)).isNotEmpty ||
                _parameters(
                  base[key]!,
                ).difference(_parameters(entry.value[key]!)).isNotEmpty))
          '${entry.key}: $key interpolation parameters differ from English.',
    ],
  ];
}

Map<String, String> _catalogLeaves(Object? node, [String prefix = '']) {
  if (node is String) {
    return {prefix: node};
  }
  if (node is List) {
    return {
      for (var i = 0; i < node.length; i++)
        ..._catalogLeaves(node[i], '$prefix.$i'),
    };
  }
  if (node is Map<String, dynamic>) {
    return {
      for (final entry in node.entries)
        if (!entry.key.startsWith('@'))
          ..._catalogLeaves(
            entry.value,
            prefix.isEmpty ? entry.key : '$prefix.${entry.key}',
          ),
    };
  }
  return {};
}

Set<String> _parameters(String text) =>
    RegExp(r'\$\{?(\w+)').allMatches(text).map((match) => match[1]!).toSet();

class _ResourceVisitor extends RecursiveAstVisitor<void> {
  _ResourceVisitor(this.report, {required this.allowPalette});

  final void Function(int offset, String rule) report;
  final bool allowPalette;
  static const _copyArguments = {
    'text',
    'label',
    'title',
    'subtitle',
    'description',
    'placeholder',
    'tooltip',
    'semanticLabel',
    'semanticsLabel',
    'labelText',
    'hintText',
    'helperText',
    'errorText',
    'barrierLabel',
    'titleText',
    'cancelText',
    'confirmText',
  };

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (!allowPalette && node.prefix.name == 'Colors') {
      report(
        node.offset,
        'Use AppColors or a semantic theme role instead of Colors.',
      );
    }
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final type = node.constructorName.type;
    final name =
        type.importPrefix?.name.lexeme == 'Color' &&
            {'from', 'fromARGB', 'fromRGBO'}.contains(type.name.lexeme)
        ? 'Color'
        : type.name.lexeme;
    _checkCall(name, node.argumentList, node.offset);
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (!allowPalette &&
        node.target?.toSource() == 'Color' &&
        !{'lerp', 'alphaBlend'}.contains(node.methodName.name)) {
      report(node.offset, 'Define color values in app_colors.dart.');
    }
    _checkCall(node.methodName.name, node.argumentList, node.offset);
    super.visitMethodInvocation(node);
  }

  void _checkCall(String name, ArgumentList arguments, int offset) {
    if (!allowPalette && name == 'Color') {
      report(offset, 'Define color values in app_colors.dart.');
    }
    if (name == 'Tooltip') {
      for (final argument in arguments.arguments.whereType<NamedExpression>()) {
        if (argument.name.label.name == 'message') {
          _checkCopy(argument.expression);
        }
      }
    }
    if (name == 'Text' && arguments.arguments.isNotEmpty) {
      _checkCopy(arguments.arguments.first);
    }
  }

  @override
  void visitMapLiteralEntry(MapLiteralEntry node) {
    if (node.key.toSource().startsWith('t.')) {
      report(node.offset, 'Keep data map keys independent of translations.');
    }
    super.visitMapLiteralEntry(node);
  }

  @override
  void visitNamedExpression(NamedExpression node) {
    if (_copyArguments.contains(node.name.label.name)) {
      _checkCopy(node.expression);
    }
    super.visitNamedExpression(node);
  }

  void _checkCopy(Expression expression) {
    if (expression is StringLiteral && _hasWords(expression)) {
      report(expression.offset, 'Move UI copy to assets/translations.');
    } else if (expression is ParenthesizedExpression) {
      _checkCopy(expression.expression);
    } else if (expression is ConditionalExpression) {
      _checkCopy(expression.thenExpression);
      _checkCopy(expression.elseExpression);
    } else if (expression is BinaryExpression) {
      if (expression.operator.lexeme == '+') {
        _checkCopy(expression.leftOperand);
        _checkCopy(expression.rightOperand);
      } else if (expression.operator.lexeme == '??') {
        _checkCopy(expression.rightOperand);
      }
    }
  }

  bool _hasWords(StringLiteral literal) {
    final text = literal is StringInterpolation
        ? literal.elements
              .whereType<InterpolationString>()
              .map((part) => part.value)
              .join()
        : literal.stringValue ?? '';
    return RegExp(r'[a-zA-Z\u0600-\u06FF\u4E00-\u9FFF]').hasMatch(text);
  }
}
