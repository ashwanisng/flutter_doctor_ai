// Keeps the dartdoc examples in lib/flutter_doctor_ai.dart and
// lib/src/analyzer/rules/base_rule.dart compiling against the real API.
// If one of these tests stops compiling, update the matching doc example.
import 'dart:io';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:flutter_doctor_ai/flutter_doctor_ai.dart';
import 'package:test/test.dart';

/// Same as the custom rule example in base_rule.dart.
class MyCustomRule extends BaseRule {
  @override
  String get name => 'my_custom_rule';

  @override
  String get description => 'Checks for my custom pattern';

  @override
  Severity get severity => Severity.warning;

  @override
  List<Finding> analyze(CompilationUnit unit, String filePath) {
    final findings = <Finding>[];
    // ... visit `unit` and add a Finding for each match
    return findings;
  }
}

/// Same calls as the AI Integration example. Type-checked by
/// `dart analyze`, never run, so no network or API key is needed.
Future<String> aiExample(ProjectAnalysisResult result) async {
  final ai = AIFactory.create('groq', 'your-api-key');
  final finding = result.findings.first;
  final suggestion = await ai.getSuggestion(
    issue: finding.message,
    code: File(finding.filePath).readAsStringSync(),
    filePath: finding.filePath,
  );
  return suggestion;
}

void main() {
  late Directory projectDir;

  setUp(() {
    projectDir = Directory.systemTemp.createTempSync('doc_example_');
    File('${projectDir.path}/pubspec.yaml')
        .writeAsStringSync('name: sample\nversion: 1.0.0\n');
    Directory('${projectDir.path}/lib').createSync();
    File('${projectDir.path}/lib/sample.dart').writeAsStringSync('''
void greet() {
  print('hello');
}
''');
  });

  tearDown(() => projectDir.deleteSync(recursive: true));

  test('quick start example works with the real API', () async {
    final scanner = ProjectScanner();
    final projectInfo = await scanner.scan(projectDir.path);

    final engine = AnalysisEngine();
    final result = engine.analyzeProject(projectInfo.files);

    expect(result.findings, isNotEmpty);
    expect(result.totalWidgets, 0);
    for (final finding in result.findings) {
      expect(finding.severity.name, isNotEmpty);
      expect(finding.filePath, endsWith('sample.dart'));
      expect(finding.lineNumber, greaterThan(0));
    }
    expect(result.findings.map((f) => f.rule), contains('print_statement'));
  });

  test('AI example builds a provider without calling it', () {
    final ai = AIFactory.create('groq', 'your-api-key');
    expect(ai.name, 'Groq');
  });

  test('custom rule example plugs into AnalysisEngine', () async {
    final projectInfo = await ProjectScanner().scan(projectDir.path);
    final engine = AnalysisEngine(rules: [MyCustomRule()]);
    final result = engine.analyzeProject(projectInfo.files);
    expect(result.findings, isEmpty);
  });
}
