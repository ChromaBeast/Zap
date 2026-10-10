// Migrates user-facing Dart expressions to the ARB catalog. Run without
// --apply to refresh the inventory, then translate app_hi.arb before applying.
import 'dart:convert';
import 'dart:io';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

const importLine = "import 'package:zap/l10n/app_copy.dart';\n";
const names = {
  'title',
  'titleText',
  'subtitle',
  'label',
  'labelText',
  'hint',
  'hintText',
  'tooltip',
  'semanticLabel',
  'errorText',
  'description',
  'detail',
  'body',
  'message',
  'contentText',
  'primaryLabel',
  'secondaryLabel',
  'confirmLabel',
  'fallbackTitle',
  'fallbackDetail',
  'summaryText',
  'subText',
  'progressText',
  'initialNotificationTitle',
  'initialNotificationContent'
};

String keyFor(String text) {
  var hash = 2166136261;
  for (final c in utf8.encode(text)) {
    hash = ((hash ^ c) * 16777619) & 0xffffffff;
  }
  return 'ui${hash.toRadixString(16)}';
}

void writeAtomic(File file, String text) {
  final temporary = File('${file.path}.localize-tmp');
  temporary.writeAsStringSync(text);
  temporary.renameSync(file.path);
}

class Candidate {
  Candidate(this.node, this.template, this.args);
  final StringLiteral node;
  final String template;
  final List<String> args;
}

class Scan extends RecursiveAstVisitor<void> {
  final candidates = <Candidate>[];
  final Set<int> handled = {};
  bool visible(AstNode node) {
    for (AstNode? owner = node; owner != null; owner = owner.parent) {
      if (owner is Annotation ||
          owner is EnumConstantDeclaration ||
          owner is DartPattern) return false;
      if (owner.toSource().startsWith('AppCopy.text(')) return false;
      if (owner is BinaryExpression &&
          {'==', '!='}.contains(owner.operator.lexeme)) return false;
      if (owner is MapLiteralEntry &&
          owner.key.offset <= node.offset &&
          node.end <= owner.key.end) return false;
    }
    AstNode? parent = node.parent;
    while (parent != null) {
      if (parent is Annotation || parent is EnumConstantDeclaration)
        return false;
      if (parent is NamedArgument) return names.contains(parent.name.lexeme);
      if (parent is RecordLiteralNamedField)
        return names.contains(parent.name.lexeme);
      if (parent is MethodInvocation) {
        final target = parent.target?.toSource();
        if (target == 'AppCopy' || target == 'Zap' || target == 'Uri')
          return false;
        if (target == 'AppToast') return true;
        final name = parent.methodName.name;
        return {
          'Text',
          'SelectableText',
          '_buildSectionTitle',
          '_buildDetailRow',
          '_confirm',
          '_section',
          '_empty',
          '_buildInfoRow'
        }.contains(name);
      }
      if (parent is NamedFunctionInvocation) {
        return {
          'Text',
          'SelectableText',
          '_buildSectionTitle',
          '_buildDetailRow',
          '_confirm',
          '_section',
          '_empty',
          '_buildInfoRow'
        }.contains(parent.name.lexeme);
      }
      if (parent is InstanceCreationExpression) {
        return {'Text', 'SelectableText', 'Tooltip', 'TextSpan'}
            .contains(parent.constructorName.type.name.lexeme);
      }
      if (parent is MethodDeclaration) {
        return parent.name.lexeme == 'validate' ||
            parent.isGetter &&
                {
                  'label',
                  'title',
                  'subtitle',
                  'description',
                  'nextStepHint',
                  'routeLabel'
                }.contains(parent.name.lexeme);
      }
      if (parent is VariableDeclaration) {
        return {
          'title',
          'subtitle',
          'hint',
          'body',
          'message',
          '_message',
          '_error',
          'routingLabel',
          'badgeLabel',
          'baseBody',
          'baseBigText',
          'statusText',
          'subtitleText'
        }.contains(parent.name.lexeme);
      }
      if (parent is FunctionExpression) {
        final arg = parent.parent;
        return arg is NamedArgument && arg.name.lexeme == 'validator';
      }
      parent = parent.parent;
    }
    return false;
  }

  void collect(StringLiteral node) {
    if (node.parent is StringLiteral ||
        !handled.add(node.offset) ||
        !visible(node)) return;
    var template = '';
    final args = <String>[];
    void append(StringLiteral literal) {
      if (literal is SimpleStringLiteral) {
        template += literal.value;
      }
      if (literal is AdjacentStrings) {
        for (final item in literal.strings) {
          append(item);
        }
      }
      if (literal is StringInterpolation) {
        for (final element in literal.elements) {
          if (element is InterpolationString) template += element.value;
          if (element is InterpolationExpression) {
            template += '{p${args.length}}';
            args.add(element.expression.toSource());
          }
        }
      }
    }

    append(node);
    if (!RegExp(r'[A-Za-z]{2}').hasMatch(template) ||
        template.startsWith('http') ||
        template.contains('package:') ||
        template.length > 1500) return;
    candidates.add(Candidate(node, template, args));
  }

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) {
    collect(node);
  }

  @override
  void visitStringInterpolation(StringInterpolation node) {
    collect(node);
  }

  @override
  void visitAdjacentStrings(AdjacentStrings node) {
    collect(node);
  }
}

void main(List<String> arguments) {
  final apply = arguments.contains('--apply');
  final englishFile = File('lib/l10n/app_en.arb');
  final hindiFile = File('lib/l10n/app_hi.arb');
  final english =
      jsonDecode(englishFile.readAsStringSync()) as Map<String, dynamic>;
  final hindi =
      jsonDecode(hindiFile.readAsStringSync()) as Map<String, dynamic>;
  final sources = <String, String>{};
  var changed = 0;
  for (final file
      in Directory('lib').listSync(recursive: true).whereType<File>()) {
    final path = file.path.replaceAll('\\', '/');
    if (!path.endsWith('.dart') ||
        path.contains('/l10n/') ||
        RegExp(r'\.(g|freezed|mocks)\.dart$').hasMatch(path)) continue;
    final content = file.readAsStringSync();
    final unit = parseString(content: content).unit;
    final scan = Scan();
    unit.accept(scan);
    final edits = <int, (int, String)>{};
    for (final candidate in scan.candidates) {
      final key = keyFor(candidate.template);
      english[key] = candidate.template;
      sources[key] = candidate.template;
      if (candidate.args.isNotEmpty) {
        english['@$key'] = {
          'placeholders': {
            for (var i = 0; i < candidate.args.length; i++)
              'p$i': {'type': 'String'},
          }
        };
      }
      if (!apply || !hindi.containsKey(key)) continue;
      final args = candidate.args.isEmpty
          ? ''
          : ', [${candidate.args.map((arg) => "($arg).toString()").join(', ')}]';
      edits[candidate.node.offset] =
          (candidate.node.length, "AppCopy.text('$key'$args)");
      AstNode? ancestor = candidate.node.parent;
      while (ancestor != null) {
        if (ancestor is InstanceCreationExpression &&
            ancestor.keyword?.lexeme == 'const') {
          edits[ancestor.keyword!.offset] = (ancestor.keyword!.length, '');
        }
        if (ancestor is TypedLiteral && ancestor.constKeyword != null) {
          edits[ancestor.constKeyword!.offset] =
              (ancestor.constKeyword!.length, '');
        }
        if (ancestor is VariableDeclarationList &&
            ancestor.keyword?.lexeme == 'const') {
          edits[ancestor.keyword!.offset] = (ancestor.keyword!.length, 'final');
        }
        ancestor = ancestor.parent;
      }
    }
    if (edits.isEmpty) continue;
    var result = content;
    final offsets = edits.keys.toList()..sort((a, b) => b.compareTo(a));
    for (final offset in offsets) {
      final edit = edits[offset]!;
      result = result.replaceRange(offset, offset + edit.$1, edit.$2);
    }
    if (!result.contains(importLine.trim())) {
      final partOf = unit.directives.whereType<PartOfDirective>().firstOrNull;
      if (partOf != null) {
        // A part inherits imports from its entry library.
        final uri = partOf.uri?.stringValue;
        if (uri != null) {
          final owner = File('${file.parent.path}/$uri');
          final ownerText = owner.readAsStringSync();
          if (!ownerText.contains(importLine.trim()))
            writeAtomic(owner, '$importLine$ownerText');
        }
      } else {
        result = '$importLine$result';
      }
    }
    writeAtomic(file, result);
    changed++;
  }
  const encoder = JsonEncoder.withIndent('  ');
  writeAtomic(englishFile, '${encoder.convert(english)}\n');
  // Translation inventory is an editable catalog, not a command-output dump.
  File('scripts/ui_translation_inventory.json')
      .writeAsStringSync('${encoder.convert(sources)}\n');
  print('${sources.length} messages; $changed source files migrated.');
}
