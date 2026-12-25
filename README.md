# flutter_doctor_ai

[![pub package](https://img.shields.io/pub/v/flutter_doctor_ai.svg)](https://pub.dev/packages/flutter_doctor_ai)
[![pub points](https://img.shields.io/pub/points/flutter_doctor_ai)](https://pub.dev/packages/flutter_doctor_ai/score)
[![Dart SDK](https://img.shields.io/badge/dart-%3E%3D3.0.0-blue)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

**A health check for your Flutter codebase.** One command finds Flutter-specific problems that `dart analyze` doesn't flag, such as leaked controllers, `setState` after `await` and oversized `build()` methods, scores the project from 0 to 100, and can ask an AI model of your choice for a concrete fix.

```bash
dart pub global activate flutter_doctor_ai
flutter_doctor_ai analyze path/to/your_app
```

<details open>
<summary><b>What you get</b> (trimmed; numbers are illustrative)</summary>

```
🔍 Analyzing Flutter project...

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📊  CODE STATISTICS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Files:          42
  Lines of code:  8,500
  Classes:        67
  Widgets:        30
  Avg lines/file: 202

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔎  ISSUES FOUND
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Found 7 issue(s)

  Summary:
    ❌ Errors:   0
    ⚠️  Warnings: 7
    ℹ️  Info:     0

  By Rule:
    • large_build_method        3 issues (3 files)
    • missing_dispose           2 issues (1 file)
    • missing_mounted_check     1 issue (1 file)
    • print_statement           1 issue (1 file)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🚨  TOP OFFENDERS (Large Build Methods)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  • home_screen.dart — 187 lines
  • checkout_page.dart — 96 lines
  • profile_screen.dart — 64 lines

  💡 Run with --verbose to see all issues
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
💯  HEALTH SCORE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

       🌟  98/100 (Grade: A)

  Excellent! Your code is in great shape.
  Issues per 1K lines: 0.8
```

</details>

---

## Why flutter_doctor_ai?

Flutter's built-in analyzer catches type errors and lint warnings, but it doesn't understand Flutter-specific patterns. `flutter_doctor_ai` fills that gap:

| Problem | flutter_doctor_ai rule |
|---|---|
| `build()` method growing to hundreds of lines | `large_build_method` |
| `AnimationController` leaking after widget unmounts | `missing_dispose` |
| Debug `print()` shipping to production | `print_statement` |
| `setState()` crashing on unmounted widgets | `missing_mounted_check` |
| `setState(() {})` causing silent unnecessary rebuilds | `empty_setstate` |

Beyond static rules, it gives you a single **health score** so you can track code quality over time and gate CI/CD pipelines — and when you need more than a rule description, it calls your AI provider of choice for a concrete, context-aware fix.

---

## Table of Contents

- [Why flutter\_doctor\_ai?](#why-flutter_doctor_ai)
- [Features](#features)
- [Installation](#installation)
  - [Global CLI](#global-cli)
  - [Library dependency](#library-dependency)
- [Quick Start](#quick-start)
- [CLI Usage](#cli-usage)
  - [Basic analysis](#basic-analysis)
  - [Flags and options](#flags-and-options)
  - [AI suggestions](#ai-suggestions)
  - [JSON output](#json-output)
- [What AI suggestions need](#what-ai-suggestions-need)
- [AI Providers](#ai-providers)
  - [Groq](#groq)
  - [Gemini](#gemini)
  - [OpenAI](#openai)
  - [Anthropic](#anthropic)
- [Library API](#library-api)
  - [Scan a project](#scan-a-project)
  - [Run analysis](#run-analysis)
  - [Health scoring](#health-scoring)
- [Analysis Rules](#analysis-rules)
- [Custom Rules](#custom-rules)
- [JSON Output Schema](#json-output-schema)
- [Health Score](#health-score)
- [Example](#example)
- [Contributing](#contributing)
- [License](#license)

---

## Features

- **5 built-in static rules** covering common Flutter anti-patterns
- **Project health score** (0–100) with letter grade, normalised by lines of code
- **AI-powered fix suggestions** from Groq, Gemini, OpenAI, or Anthropic
- **Automatic model fallback** — if your chosen model is unavailable, the next one is tried automatically
- **JSON output** for CI/CD pipelines and custom tooling
- **Extensible** — implement `BaseRule` to add your own checks
- **Zero Flutter SDK required** — pure Dart, works anywhere the Dart SDK is installed

---

## Installation

### Global CLI

Install the tool globally to use it from any directory:

```bash
dart pub global activate flutter_doctor_ai
```

Then run it anywhere:

```bash
flutter_doctor_ai analyze /path/to/your/flutter/project
```

### Library dependency

Add the package to your `pubspec.yaml` to use it programmatically:

```yaml
dependencies:
  flutter_doctor_ai: ^0.2.1
```

```bash
dart pub get
```

---

## Quick Start

```bash
# Analyze the current directory
flutter_doctor_ai analyze .

# Analyze a specific project
flutter_doctor_ai analyze /path/to/my_app

# Verbose output (shows every individual issue)
flutter_doctor_ai analyze . --verbose

# Get AI suggestions for the top 3 issues (interactive setup)
flutter_doctor_ai analyze . --ai

# Non-interactive: pass provider and key directly
flutter_doctor_ai analyze . --ai --provider groq --api-key gsk_...

# Machine-readable JSON output
flutter_doctor_ai analyze . --json
```

---

## CLI Usage

### Basic analysis

```
flutter_doctor_ai analyze [project_path] [options]
```

If `project_path` is omitted, the current directory is used. The path must contain a `pubspec.yaml`.

### Flags and options

| Flag / Option | Short | Default | Description |
|---|---|---|---|
| `--verbose` | `-v` | `false` | Show every individual issue with file and line number |
| `--json` | `-j` | `false` | Output results as a JSON document (suppresses all other output) |
| `--ai` | | `false` | Fetch AI-generated fix suggestions for the top 3 issues |
| `--provider` | `-p` | `groq` | AI provider: `groq`, `gemini`, `openai`, `anthropic` |
| `--api-key` | | | API key for the chosen provider (skips interactive prompt) |
| `--model` | `-m` | provider default | Override the AI model (falls back to provider defaults if unavailable) |

### AI suggestions

When `--ai` is passed without `--api-key`, the tool starts an interactive setup that asks you to pick a provider, then a model from that provider's list, then your API key. `--provider` and `--model` only apply when you also pass `--api-key`.

To run non-interactively (useful in scripts):

```bash
flutter_doctor_ai analyze . \
  --ai \
  --provider anthropic \
  --api-key sk-ant-... \
  --model claude-3-5-haiku-20241022
```

Suggestions are fetched for the **top 3 issues**, sorted by severity (errors first, then warnings, then info). AI suggestions are only requested when issues are found, and are not part of `--json` output.

### JSON output

Use `--json` to emit a single JSON document to `stdout`. All human-readable output is suppressed, making it easy to pipe into `jq` or a CI step:

```bash
flutter_doctor_ai analyze . --json | jq '.healthScore'
```

See [JSON Output Schema](#json-output-schema) for the full structure.

---

## What AI suggestions need

Static analysis and the health score work fully offline. Only `--ai` contacts a provider, and it needs:

- **An API key** for one of the four supported providers. Groq and Gemini offer free tiers; OpenAI and Anthropic are paid.
- **A key in the expected format.** The tool checks it before calling the API: Groq keys start with `gsk_`, OpenAI keys with `sk-`, Anthropic keys with `sk-ant-`, and Gemini keys must be at least 20 characters.
- **Network access** to the provider's API.

For each of the top 3 issues, the tool sends the issue message, the file path and about 11 lines of source around the flagged line. Nothing else from your project leaves your machine. Keys come from the flag or the prompt and are not saved to disk.

If the model you pick is unavailable, the tool tries the provider's other models in turn. An invalid key or a rate limit stops the run with a clear error instead of retrying.

---

## AI Providers

### Groq

Fast, free tier available. Best for quick iteration.

```bash
flutter_doctor_ai analyze . --ai --provider groq --api-key gsk_...
```

**Default model:** `llama-3.3-70b-versatile`

| Model | Notes |
|---|---|
| `llama-3.3-70b-versatile` | Default, recommended |
| `llama-3.1-70b-versatile` | Fallback |
| `llama-3.1-8b-instant` | Fastest |
| `mixtral-8x7b-32768` | Long context |

Get an API key at [console.groq.com](https://console.groq.com).

---

### Gemini

Google's multimodal models. Free tier available via Google AI Studio.

```bash
flutter_doctor_ai analyze . --ai --provider gemini --api-key AIza...
```

**Default model:** `gemini-2.5-flash`

| Model | Notes |
|---|---|
| `gemini-2.5-flash` | Default, fast and capable |
| `gemini-2.5-pro` | Most capable |
| `gemini-2.0-flash` | Stable release |
| `gemini-1.5-flash-latest` | Older fallback |

Get an API key at [aistudio.google.com](https://aistudio.google.com).

---

### OpenAI

GPT models via the OpenAI API.

```bash
flutter_doctor_ai analyze . --ai --provider openai --api-key sk-...
```

**Default model:** `gpt-4o-mini`

| Model | Notes |
|---|---|
| `gpt-4o-mini` | Default, fast and cost-efficient |
| `gpt-4o` | Most capable GPT-4 class model |
| `gpt-4-turbo` | Long context |
| `gpt-3.5-turbo` | Fastest, lowest cost |

Get an API key at [platform.openai.com](https://platform.openai.com).

---

### Anthropic

Claude models, known for strong code analysis and explanation quality.

```bash
flutter_doctor_ai analyze . --ai --provider anthropic --api-key sk-ant-...
```

**Default model:** `claude-sonnet-4-20250514`

| Model | Notes |
|---|---|
| `claude-sonnet-4-20250514` | Default |
| `claude-3-5-sonnet-20241022` | Fallback |
| `claude-3-5-haiku-20241022` | Fastest |

Get an API key at [console.anthropic.com](https://console.anthropic.com).

---

## Library API

### Scan a project

`ProjectScanner` recursively finds all `.dart` files under `lib/` and collects metadata from `pubspec.yaml`.

```dart
import 'package:flutter_doctor_ai/flutter_doctor_ai.dart';

Future<void> main() async {
  final scanner = ProjectScanner();
  final projectInfo = await scanner.scan('/path/to/my_app');

  print('Project: ${projectInfo.name} v${projectInfo.version}');
  print('Files:   ${projectInfo.totalFiles}');
  print('Lines:   ${projectInfo.totalLinesOfCode}');
  print('Flutter: ${projectInfo.isFlutterProject}');
}
```

### Run analysis

`AnalysisEngine` parses each file **once** and runs all rules against the resulting AST, then returns both findings and codebase statistics in a single `ProjectAnalysisResult`.

```dart
import 'package:flutter_doctor_ai/flutter_doctor_ai.dart';

Future<void> main() async {
  final scanner = ProjectScanner();
  final projectInfo = await scanner.scan('/path/to/my_app');

  final engine = AnalysisEngine();
  final result = engine.analyzeProject(projectInfo.files);

  print('Issues:   ${result.findings.length}');
  print('Classes:  ${result.totalClasses}');
  print('Widgets:  ${result.totalWidgets}');
  print('  StatelessWidget: ${result.statelessCount}');
  print('  StatefulWidget:  ${result.statefulCount}');

  for (final finding in result.findings) {
    print('[${finding.severity.name.toUpperCase()}] ${finding.rule}');
    print('  ${finding.filePath}:${finding.lineNumber}');
    print('  ${finding.message}');
    if (finding.suggestion != null) {
      print('  Suggestion: ${finding.suggestion}');
    }
  }
}
```

#### Analyze a single file

```dart
import 'dart:io';
import 'package:flutter_doctor_ai/flutter_doctor_ai.dart';

Future<void> main() async {
  final content = await File('lib/main.dart').readAsString();
  final file = DartFile(
    name: 'main.dart',
    path: 'lib/main.dart',
    content: content,
    linesOfCode: content.split('\n').length,
  );

  final findings = AnalysisEngine().analyzeFile(file);
  print('${findings.length} issue(s) in ${file.name}');
}
```

#### Use a custom set of rules

```dart
final engine = AnalysisEngine(rules: [
  LargeBuildRule(),
  MissingDisposeRule(),
  MyCustomRule(),
]);
```

### Health scoring

`HealthScorer` produces a normalised 0–100 score and letter grade based on issue density (weighted issues per 1 000 lines of code).

```dart
import 'package:flutter_doctor_ai/flutter_doctor_ai.dart';

Future<void> main() async {
  final projectInfo = await ProjectScanner().scan('/path/to/my_app');
  final result = AnalysisEngine().analyzeProject(projectInfo.files);

  final scorer = HealthScorer(
    totalLines: projectInfo.totalLinesOfCode,
    findings: result.findings,
  );

  final health = scorer.calculate();

  print('Score: ${health.score}/100 (${health.grade})');
  print('${health.emoji} ${health.message}');
  print('Issues/KLOC: ${health.issuesPerKLOC.toStringAsFixed(1)}');
}
```

---

## Analysis Rules

All rules ship with the default `AnalysisEngine` and all report at **warning** severity. The scanner reads every `.dart` file under your project's `lib/` folder. Each finding includes the rule name, file path, line number, a message and a suggested fix.

The examples below show how each finding appears with `--verbose`.

### `large_build_method`

Fires when a `build` method is longer than 50 lines. Long build methods are hard to read, test and maintain. The limit is configurable from the library with `LargeBuildRule(maxLines: 80)`.

```
  ⚠️ home_screen.dart:12
     Build method is 87 lines long, which exceeds the maximum of 50 lines.
     💡 Extract parts into separate widget classes or helper methods.
```

---

### `empty_setstate`

Fires when `setState(() {})` is called with an empty closure. An empty `setState` triggers a rebuild with no state change.

```
  ⚠️ counter.dart:34
     setState has an empty body
     💡 Add state changes inside setState or remove it.
```

---

### `print_statement`

Fires on `print()` calls. Files inside a `cli` or `bin` folder, and files named `helpers.dart`, are skipped, since printing is intentional there.

```
  ⚠️ auth_service.dart:56
     Avoid using print statements in production code
     💡 Consider using a logging package like logger or flutter_logs for better control over logging.
```

---

### `missing_mounted_check`

Fires when `setState` is called after an `await` in an async method or closure without an `if (mounted)` or `if (!mounted) return;` check since the last `await`. Calling `setState` on an unmounted widget throws at runtime.

```
  ⚠️ detail_screen.dart:78
     setState called after await without checking if widget is still mounted.
     💡 Add "if (!mounted) return;" before calling setState after an await.
```

---

### `missing_dispose`

Looks at `State` subclasses with fields whose type looks disposable: any type name containing `Controller`, `Stream`, `Subscription`, `Animation` or `FocusNode` (for example `AnimationController`, `TextEditingController`, `ScrollController`, `StreamSubscription`). It fires when:

1. The class has **no `dispose()` method** at all, or
2. `dispose()` does **not call `.dispose()`, `.close()` or `.cancel()`** on every such field, or
3. `dispose()` does **not call `super.dispose()`**.

```
  ⚠️ profile_screen.dart:10
     Field "_tabController" is not disposed in dispose() method.
     💡 Add _tabController.dispose() inside the dispose() method.
  ⚠️ profile_screen.dart:10
     super.dispose() is not called in dispose() method.
     💡 Add super.dispose() at the end of dispose() method.
```

---

## Custom Rules

Extend `BaseRule` to add your own checks. Pass your rules to `AnalysisEngine` at construction time.

```dart
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:flutter_doctor_ai/flutter_doctor_ai.dart';

class NoDebuggerRule extends BaseRule {
  @override
  String get name => 'no_debugger';

  @override
  String get description => 'Disallows debugger() calls in production code.';

  @override
  Severity get severity => Severity.error;

  @override
  List<Finding> analyze(CompilationUnit unit, String filePath) {
    final visitor = _DebuggerVisitor(filePath, unit.lineInfo);
    unit.visitChildren(visitor);
    return visitor.findings;
  }
}

class _DebuggerVisitor extends RecursiveAstVisitor<void> {
  final String filePath;
  final lineInfo;
  final findings = <Finding>[];

  _DebuggerVisitor(this.filePath, this.lineInfo);

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name == 'debugger' && node.target == null) {
      findings.add(Finding(
        rule: 'no_debugger',
        filePath: filePath,
        lineNumber: lineInfo.getLocation(node.offset).lineNumber,
        message: 'Remove debugger() before shipping to production.',
        severity: Severity.error,
      ));
    }
    super.visitMethodInvocation(node);
  }
}

// Use it:
final engine = AnalysisEngine(rules: [
  ...AnalysisEngine().rules, // keep the defaults
  NoDebuggerRule(),
]);
```

---

## JSON Output Schema

When `--json` is passed, the tool writes a single JSON object to `stdout`. The schema is stable across patch versions.

```json
{
  "project": {
    "name": "my_app",
    "version": "1.0.0",
    "path": "/Users/me/my_app",
    "isFlutterProject": true,
    "scanTimeMs": "120ms"
  },
  "statistics": {
    "totalFiles": 42,
    "totalLinesOfCode": 8500,
    "totalClasses": 67,
    "totalWidgets": 30,
    "statelessWidgets": 18,
    "statefulWidgets": 12
  },
  "summary": {
    "total": 7,
    "errors": 0,
    "warnings": 7,
    "info": 0
  },
  "healthScore": {
    "score": 98,
    "grade": "A",
    "issuesPerKLOC": 0.82
  },
  "findings": [
    {
      "rule": "missing_dispose",
      "message": "Field \"_controller\" is not disposed in dispose() method.",
      "filePath": "/Users/me/my_app/lib/screens/home.dart",
      "lineNumber": 12,
      "severity": "warning",
      "suggestion": "Add _controller.dispose() inside the dispose() method."
    }
  ]
}
```

### CI/CD integration example

The command exits with `0` whenever the analysis runs, even if issues are found, and with `1` on errors such as a missing `pubspec.yaml`. To fail a build on code quality, check the health score:

```yaml
# .github/workflows/analysis.yml
- name: Run flutter_doctor_ai
  run: |
    dart pub global activate flutter_doctor_ai
    flutter_doctor_ai analyze . --json > analysis.json
    score=$(jq '.healthScore.score' analysis.json)
    echo "Health score: $score"
    if [ "$score" -lt 70 ]; then
      echo "Health score below threshold (70). Failing build."
      exit 1
    fi
```

---

## Health Score

The health score is a single number from **0 to 100** that summarises code quality relative to project size.

### Formula

```
weightedIssues = (errors × 3) + (warnings × 1) + (info × 0.25)
kloc           = max(totalLines / 1000, 1.0)
issuesPerKLOC  = weightedIssues / kloc
score          = clamp(100 − issuesPerKLOC × 2.5, 0, 100)
```

### Grade table

| Score | Grade | Meaning |
|---|---|---|
| 90–100 | A | Excellent — code is in great shape |
| 80–89 | B | Good — minor improvements possible |
| 70–79 | C | Fair — consider addressing some issues |
| 60–69 | D | Needs attention — several issues found |
| 0–59 | F | Critical — major issues require attention |

Errors are weighted **3×** and info findings **0.25×** to reflect their relative impact on maintainability. The score is normalised by KLOC so it stays comparable across projects of different sizes.

---

## Example

A complete working example is available in the [`example/`](example/) directory. It demonstrates:

- Scanning a project with `ProjectScanner`
- Running all built-in rules with `AnalysisEngine`
- Printing findings grouped by severity
- Reading the `ProjectAnalysisResult` statistics

```bash
# Run the example against any Flutter project
dart example/main.dart /path/to/your/flutter/project
```

---

## Contributing

Contributions are welcome! Please open an issue before submitting a pull request for large changes.

1. Fork the repository
2. Create a feature branch: `git checkout -b feat/my-rule`
3. Write your change and add tests under `test/`
4. Run the test suite: `dart test`
5. Submit a pull request

Report bugs and request features at the [issue tracker](https://github.com/ashwanisng/flutter_doctor_ai/issues).

---

## License

MIT — see [LICENSE](LICENSE) for the full text.