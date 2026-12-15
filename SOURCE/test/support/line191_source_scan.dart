// LOCK54 dependency-free source scan. No SDK/package mutation or rendering.
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';

class _Token {
  _Token(
    this.text,
    this.start,
    this.end, {
    this.template,
    this.interpolated = false,
    this.interpolationExpressions = const [],
    this.slotOffsets = const [],
  });
  final String text;
  final int start, end;
  final String? template;
  final bool interpolated;
  final List<String> interpolationExpressions;
  final List<int> slotOffsets;
}

/// Dart lexical boundaries, including nested comments and string interpolation.
/// This does not infer the ownership of arbitrary runtime strings.
class _Lexer {
  _Lexer(this.source);
  final String source;
  int cursor = 0;
  final tokens = <_Token>[];
  bool at(String value) => source.startsWith(value, cursor);
  bool identifier(String value) => RegExp(r'[A-Za-z0-9_$]').hasMatch(value);
  void comment() {
    if (at('//')) {
      cursor = source.indexOf('\n', cursor);
      if (cursor < 0) cursor = source.length;
    } else {
      cursor += 2;
      var depth = 1;
      while (cursor < source.length && depth > 0) {
        if (at('/*')) {
          depth++;
          cursor += 2;
        } else if (at('*/')) {
          depth--;
          cursor += 2;
        } else {
          cursor++;
        }
      }
      if (depth != 0) throw FormatException('Unclosed source comment');
    }
  }

  void interpolation() {
    var depth = 1;
    while (cursor < source.length && depth > 0) {
      if (at('//') || at('/*')) {
        comment();
        continue;
      }
      if (at("'") ||
          at('"') ||
          (at('r') &&
              cursor + 1 < source.length &&
              (source[cursor + 1] == "'" || source[cursor + 1] == '"'))) {
        string();
        continue;
      }
      if (at('{')) depth++;
      if (at('}')) depth--;
      cursor++;
    }
    if (depth != 0) throw FormatException('Unclosed source interpolation');
  }

  _Token string() {
    final start = cursor;
    final raw = at('r');
    if (raw) cursor++;
    final quote = source[cursor];
    final triple = source.startsWith('$quote$quote$quote', cursor);
    final delimiter = triple ? '$quote$quote$quote' : quote;
    cursor += delimiter.length;
    final value = StringBuffer();
    var slots = 0;
    final expressions = <String>[];
    final offsets = <int>[];
    while (cursor < source.length) {
      if (at(delimiter)) {
        cursor += delimiter.length;
        return _Token(
          source.substring(start, cursor),
          start,
          cursor,
          template: value.toString(),
          interpolated: slots > 0,
          interpolationExpressions: expressions,
          slotOffsets: offsets,
        );
      }
      if (!raw && at(r'\')) {
        cursor++;
        if (cursor >= source.length) break;
        final escaped = source[cursor++];
        const simple = {
          'n': '\n',
          'r': '\r',
          't': '\t',
          'b': '\b',
          'f': '\f',
          'v': '\x0b',
        };
        if (simple.containsKey(escaped)) {
          value.write(simple[escaped]);
          continue;
        }
        if (escaped == 'u' || escaped == 'x') {
          if (escaped == 'u' && at('{')) {
            cursor++;
            final end = source.indexOf('}', cursor);
            if (end < 0) throw FormatException('Unclosed Unicode escape');
            value.writeCharCode(
              int.parse(source.substring(cursor, end), radix: 16),
            );
            cursor = end + 1;
          } else {
            final length = escaped == 'u' ? 4 : 2;
            value.writeCharCode(
              int.parse(source.substring(cursor, cursor + length), radix: 16),
            );
            cursor += length;
          }
          continue;
        }
        value.write(escaped);
        continue;
      }
      if (!raw && at(r'$')) {
        if (source.startsWith(r'${', cursor)) {
          cursor += 2;
          final expressionStart = cursor;
          interpolation();
          expressions.add(source.substring(expressionStart, cursor - 1));
          offsets.add(value.length);
          value.write('{${slots++}}');
          continue;
        }
        if (cursor + 1 < source.length &&
            RegExp(r'[A-Za-z_$]').hasMatch(source[cursor + 1])) {
          final expressionStart = cursor + 1;
          cursor += 2;
          while (cursor < source.length &&
              source[cursor] != r'$' &&
              identifier(source[cursor])) {
            cursor++;
          }
          expressions.add(source.substring(expressionStart, cursor));
          offsets.add(value.length);
          value.write('{${slots++}}');
          continue;
        }
      }
      value.write(source[cursor++]);
    }
    throw FormatException('Unclosed source string at $start');
  }

  List<_Token> scan() {
    while (cursor < source.length) {
      if (RegExp(r'\s').hasMatch(source[cursor])) {
        cursor++;
        continue;
      }
      if (at('//') || at('/*')) {
        comment();
        continue;
      }
      if (at("'") ||
          at('"') ||
          (at('r') &&
              cursor + 1 < source.length &&
              (source[cursor + 1] == "'" || source[cursor + 1] == '"'))) {
        final token = string();
        if (tokens.isNotEmpty && tokens.last.template != null) {
          final before = tokens.removeLast();
          // Adjacent string literals are one Dart expression. Interpolated
          // spans remain templates; static keys are decoded without regexes.
          final joined = StringBuffer(before.template!);
          final offsets = [...before.slotOffsets];
          var previous = 0;
          for (var index = 0; index < token.slotOffsets.length; index++) {
            final offset = token.slotOffsets[index];
            joined.write(token.template!.substring(previous, offset));
            offsets.add(joined.length);
            joined.write('{${before.interpolationExpressions.length + index}}');
            previous = offset + '{$index}'.length;
          }
          joined.write(token.template!.substring(previous));
          tokens.add(
            _Token(
              source.substring(before.start, token.end),
              before.start,
              token.end,
              template: joined.toString(),
              interpolated: before.interpolated || token.interpolated,
              interpolationExpressions: [
                ...before.interpolationExpressions,
                ...token.interpolationExpressions,
              ],
              slotOffsets: offsets,
            ),
          );
        } else {
          tokens.add(token);
        }
        continue;
      }
      final start = cursor;
      if (RegExp(r'[A-Za-z_$]').hasMatch(source[cursor])) {
        cursor++;
        while (cursor < source.length && identifier(source[cursor])) {
          cursor++;
        }
      } else if (at('=>')) {
        cursor += 2;
      } else {
        cursor++;
      }
      tokens.add(_Token(source.substring(start, cursor), start, cursor));
    }
    return tokens;
  }
}

class _Range {
  _Range(this.name, this.start, this.end);
  final String name;
  final int start, end;
  bool contains(int offset) => start <= offset && offset < end;
}

class Scan {
  Scan(this.file, this.source) {
    final tokens = _Lexer(source).scan();
    final pairs = <int, int>{};
    final stack = <int>[];
    const closes = {')': '(', ']': '[', '}': '{'};
    for (var i = 0; i < tokens.length; i++) {
      final text = tokens[i].text;
      if ({'(', '[', '{'}.contains(text)) stack.add(i);
      if (closes.containsKey(text)) {
        if (stack.isEmpty || tokens[stack.last].text != closes[text]) {
          throw FormatException('Unbalanced source delimiters in $file');
        }
        final start = stack.removeLast();
        pairs[start] = i;
      }
    }
    if (stack.isNotEmpty) {
      throw FormatException('Unclosed source delimiter in $file');
    }
    final classes = <_Range>[];
    final methods = <_Range>[];
    for (var i = 0; i + 1 < tokens.length; i++) {
      if ({'class', 'enum', 'extension'}.contains(tokens[i].text)) {
        var body = i + 2;
        while (body < tokens.length && tokens[body].text != '{') {
          body++;
        }
        if (body < tokens.length && pairs.containsKey(body)) {
          classes.add(
            _Range(
              tokens[i + 1].text,
              tokens[body].start,
              tokens[pairs[body]!].end,
            ),
          );
        }
      }
      if (tokens[i].text == '(' && i > 0 && pairs.containsKey(i)) {
        final end = pairs[i]!;
        if (end + 1 >= tokens.length) continue;
        var body = end + 1;
        while (body < tokens.length &&
            {'async', 'sync', '*'}.contains(tokens[body].text)) {
          body++;
        }
        if (body >= tokens.length) continue;
        final after = tokens[body];
        final name = tokens[i - 1].text;
        if (!RegExp(r'^[A-Za-z_$]\w*$').hasMatch(name) ||
            {
              'if',
              'for',
              'while',
              'switch',
              'catch',
              'assert',
            }.contains(name)) {
          continue;
        }
        if (after.text == '{' && pairs.containsKey(body)) {
          methods.add(
            _Range(name, tokens[i - 1].start, tokens[pairs[body]!].end),
          );
        } else if (after.text == '=>') {
          var last = body + 1;
          while (last < tokens.length && tokens[last].text != ';') {
            if (pairs.containsKey(last)) last = pairs[last]!;
            last++;
          }
          if (last < tokens.length) {
            methods.add(_Range(name, tokens[i - 1].start, tokens[last].end));
          }
        }
      }
    }
    String owner(List<_Range> ranges, int offset) {
      final containing = ranges.where((r) => r.contains(offset)).toList()
        ..sort((a, b) => (a.end - a.start).compareTo(b.end - b.start));
      return containing.isEmpty ? '' : containing.first.name;
    }

    int line(int offset) =>
        '\n'.allMatches(source.substring(0, offset)).length + 1;
    final importsFound = <String>[];
    for (var i = 0; i + 1 < tokens.length; i++) {
      if ({'import', 'export', 'part'}.contains(tokens[i].text) &&
          tokens[i + 1].template != null) {
        importsFound.add(tokens[i + 1].template!);
      }
    }
    imports = importsFound;
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (token.text == 'static') {
        var end = i + 1;
        while (end < tokens.length &&
            !{';', '{', '=>'}.contains(tokens[end].text)) {
          end++;
        }
        final eq = tokens.sublist(i, end).indexWhere((t) => t.text == '=');
        if (eq > 0 && i + eq + 1 < end) {
          final value = tokens[i + eq + 1];
          final cls = owner(classes, token.start);
          if (value.template != null &&
              !value.interpolated &&
              cls.contains('Copy')) {
            keys['$cls.${tokens[i + eq - 1].text}'] = value.template!;
          }
        }
      }
      if (token.text != '(' || i == 0 || !pairs.containsKey(i)) continue;
      final end = pairs[i]!;
      if (!RegExp(r'^[A-Za-z_$]\w*$').hasMatch(tokens[i - 1].text)) continue;
      var name = tokens[i - 1].text;
      if (i > 2 &&
          tokens[i - 2].text == '.' &&
          RegExp(r'^[A-Z]').hasMatch(tokens[i - 3].text)) {
        name = '${tokens[i - 3].text}.$name';
      }
      final arguments = <Map<String, Object?>>[];
      var first = i + 1;
      while (first < end) {
        var last = first;
        while (last < end && tokens[last].text != ',') {
          if (pairs.containsKey(last)) last = pairs[last]!;
          last++;
        }
        if (first < last) {
          String? named;
          var valueIndex = first;
          if (first + 1 < last && tokens[first + 1].text == ':') {
            named = tokens[first].text;
            valueIndex += 2;
          }
          if (valueIndex < last) {
            arguments.add({
              'name': named,
              'expression': source.substring(
                tokens[valueIndex].start,
                tokens[last - 1].end,
              ),
              'offset': tokens[valueIndex].start,
              'end': tokens[last - 1].end,
            });
          }
        }
        first = last + 1;
      }
      final row = <String, Object?>{
        'name': name,
        'offset': tokens[i - 1].start,
        'end': tokens[end].end,
        'line': line(token.start),
        'class': owner(classes, token.start),
        'enclosing': owner(methods, token.start),
        'source': source.substring(tokens[i - 1].start, tokens[end].end),
        'arguments': arguments,
      };
      calls.add(row);
      if ({
        'Text',
        'SelectableText',
        'TextSpan',
        'ZyraAppText',
        'Text.rich',
        'RichText',
      }.contains(name)) {
        final positional = arguments.where((a) => a['name'] == null).toList();
        final text = positional.isNotEmpty
            ? positional.first
            : arguments.where((a) => a['name'] == 'text').firstOrNull;
        textSinks.add({
          'file': file,
          ...row,
          'constructor': name,
          'expression': text?['expression'] ?? '',
          'argument_offset': text?['offset'],
          'argument_end': text?['end'],
          'source': source.substring(tokens[i - 1].start, tokens[end].end),
        });
      }
    }
    for (final token in tokens.where((t) => t.template != null)) {
      final containing =
          calls
              .where(
                (c) =>
                    (c['offset'] as int) < token.start &&
                    token.end <= (c['end'] as int),
              )
              .toList()
            ..sort(
              (a, b) => ((a['end'] as int) - (a['offset'] as int)).compareTo(
                (b['end'] as int) - (b['offset'] as int),
              ),
            );
      final call = containing.firstOrNull;
      final args = (call?['arguments'] as List<Map<String, Object?>>?) ?? [];
      final argument = args
          .where(
            (a) =>
                (a['offset'] as int) <= token.start &&
                token.end <= (a['end'] as int),
          )
          .firstOrNull;
      literals.add({
        'file': file,
        'offset': token.start,
        'end': token.end,
        'line': line(token.start),
        'source': token.text,
        'template': token.template,
        'value': token.interpolated ? null : token.template,
        'interpolation': token.interpolated,
        'class': owner(classes, token.start),
        'placeholders': token.interpolationExpressions,
        'enclosing': owner(methods, token.start),
        'call': call?['name'] ?? '',
        'argument_expression': argument?['expression'],
        'owner_call_source': call == null
            ? null
            : source.substring(call['offset'] as int, call['end'] as int),
        'argument_index': argument == null ? null : args.indexOf(argument),
        'namedFields': [if (argument?['name'] != null) argument!['name']],
      });
    }
  }
  final String file, source;
  late final List<String> imports;
  final literals = <Map<String, Object?>>[];
  final calls = <Map<String, Object?>>[];
  final textSinks = <Map<String, Object?>>[];
  final keys = <String, String>{};
}

const line191CopyRoots = [
  'lib/dev/zyra_one_journey_concept_shell.dart',
  'lib/dev/zyra_email_templates.dart',
  'lib/state/zyra_developer_samples.dart',
  'lib/screens/onboarding/traffic_light_question_screen.dart',
  'lib/screens/profile/avatar_adjust_screen.dart',
  'lib/screens/profile/photo_crop_review_screen.dart',
  'lib/screens/profile/zyra_photo_batch_flow.dart',
  'lib/screens/profile/zyra_manage_profile_video.dart',
  'lib/screens/profile/zyra_profile_video_trim_screen.dart',
  'lib/screens/profile/seeker_profile_screen.dart',
  'lib/services/zyra_photo_service.dart',
  'lib/services/zyra_profile_video_service.dart',
];
const line191DeveloperFiles = {
  'lib/dev/zyra_developer_focus_presets.dart',
  'lib/dev/zyra_founder_launch_review.dart',
  'lib/dev/zyra_developer_inactivity_email.dart',
  'lib/dev/zyra_compatibility_demo.dart',
  'lib/dev/zyra_draft_compatibility_people.dart',
  'lib/dev/zyra_journey_icon_selection.dart',
  'lib/widgets/zyra_developer_title.dart',
  'lib/widgets/zyra_developer_panel.dart',
};

class Line191SourceInventory {
  Line191SourceInventory({
    required this.scans,
    required this.hashes,
    required this.parseErrors,
    required this.generatedKeys,
  });
  final Map<String, Scan> scans;
  final Map<String, String> hashes;
  final List<String> parseErrors;
  final Map<String, String> generatedKeys;
}

Line191SourceInventory line191Inventory(Directory source) {
  final root = source.absolute.path;
  final scans = <String, Scan>{};
  final hashes = <String, String>{};
  final errors = <String>[];
  final keys = <String, String>{};
  final reached = <String>{};
  final pending = [...line191CopyRoots];
  while (pending.isNotEmpty) {
    final file = pending.removeLast();
    if (!reached.add(file)) continue;
    final path = File('$root/$file');
    if (!path.existsSync()) {
      errors.add('Missing planned-app source: $file');
      continue;
    }
    final text = path.readAsStringSync();
    hashes[file] = sha256.convert(utf8.encode(text)).toString();
    try {
      final scan = Scan(file, text);
      scans[file] = scan;
      keys.addAll(scan.keys);
      for (final uri in scan.imports) {
        final target = uri.startsWith('package:zyra/')
            ? Uri.file('$root/lib/${uri.substring(13)}')
            : !uri.contains(':')
            ? path.uri.resolve(uri)
            : null;
        if (target == null || !target.path.startsWith('$root/lib/')) continue;
        final relative = target.path.substring(root.length + 1);
        if (relative.startsWith('lib/screens/') ||
            relative == 'lib/main.dart' ||
            relative.startsWith('lib/services/') ||
            relative.startsWith('lib/state/')) {
          continue;
        }
        pending.add(relative);
      }
    } on FormatException catch (error) {
      errors.add('$file: $error');
    }
  }
  return Line191SourceInventory(
    scans: scans,
    hashes: hashes,
    parseErrors: errors,
    generatedKeys: keys,
  );
}

/// An exact source-copy false branch is retained for ordinary legacy callers.
/// This admits only a known display flag, a direct zyraAppCopy true branch,
/// and the same decoded English value in the false branch. It never accepts a
/// different condition, untranslated true branch or arbitrary runtime value.
bool line191LocalizedFallback(
  Map<String, Object?> literal,
  Map<String, String> generatedKeys,
  Map<String, String> english,
) {
  final expression = literal['argument_expression'] as String?;
  if (expression == null) return false;
  String unparen(String value) {
    var result = value.trim();
    while (result.startsWith('(') && result.endsWith(')')) {
      final tokens = _Lexer(result).scan();
      var depth = 0;
      var whole = true;
      for (var i = 0; i < tokens.length; i++) {
        if (tokens[i].text == '(') depth++;
        if (tokens[i].text == ')') depth--;
        if (depth == 0 && i < tokens.length - 1) {
          whole = false;
          break;
        }
      }
      if (!whole) break;
      result = result.substring(1, result.length - 1).trim();
    }
    return result;
  }

  bool branch(String expression) {
    final value = unparen(expression);
    final tokens = _Lexer(value).scan();
    var depth = 0, nested = 0;
    int? question, colon;
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if ({'(', '[', '{'}.contains(token.text)) depth++;
      if ({')', ']', '}'}.contains(token.text)) depth--;
      if (depth != 0) continue;
      if (token.text == '?' &&
          (i + 1 >= tokens.length ||
              !{'.', '?'}.contains(tokens[i + 1].text)) &&
          (i == 0 || tokens[i - 1].text != '?')) {
        if (question == null) {
          question = i;
        } else {
          nested++;
        }
      }
      if (token.text == ':' && question != null) {
        if (nested > 0) {
          nested--;
          continue;
        }
        colon = i;
        break;
      }
    }
    if (question == null || colon == null) return false;
    final flag = value
        .substring(0, tokens[question].start)
        .replaceAll(RegExp(r'\s'), '');
    final translated = unparen(
      value.substring(tokens[question].end, tokens[colon].start),
    );
    final original = unparen(value.substring(tokens[colon].end));
    if ({
          'sourceCopy',
          'widget.sourceCopy',
          '_sourceCopy',
          'localizeCopy',
          'widget.localizeCopy',
        }.contains(flag) &&
        _Lexer(original).scan().any((t) => t.text == literal['source'])) {
      final scan = Scan('<source-copy-branch>', translated);
      for (final call in scan.calls.where((c) => c['name'] == 'zyraAppCopy')) {
        final arguments = (call['arguments'] as List)
            .cast<Map<String, Object?>>()
            .where((a) => a['name'] == null)
            .toList();
        if (arguments.length < 2) continue;
        final keyArgument = arguments[1];
        final keyLiteral = scan.literals
            .where(
              (l) =>
                  l['offset'] == keyArgument['offset'] &&
                  l['end'] == keyArgument['end'],
            )
            .firstOrNull;
        final key =
            generatedKeys[keyArgument['expression']] ??
            keyLiteral?['value'] as String?;
        if (key != null && english[key] == literal['template']) return true;
      }
    }
    return branch(translated) || branch(original);
  }

  return branch(expression);
}

/// A helper input is source metadata, a conditional of source metadata, or an
/// exact reviewed original/diagnostic expression. A String is never a key just
/// because its displayed value happens to occur in a catalog.
bool line191TaggedSourceInput(
  String expression,
  Set<String> originalExpressions,
) {
  String strip(String value) {
    var result = value.trim();
    while (result.startsWith('(') && result.endsWith(')')) {
      var depth = 0;
      var whole = true;
      final tokens = _Lexer(result).scan();
      for (var index = 0; index < tokens.length; index++) {
        if (tokens[index].text == '(') depth++;
        if (tokens[index].text == ')') depth--;
        if (depth == 0 && index < tokens.length - 1) {
          whole = false;
          break;
        }
      }
      if (!whole) break;
      result = result.substring(1, result.length - 1).trim();
    }
    return result;
  }

  final value = strip(expression);
  if (originalExpressions.contains(value)) return true;
  final tokens = _Lexer(value).scan();
  if (tokens.length == 1 &&
      tokens.single.template == '' &&
      !tokens.single.interpolated) {
    return true;
  }
  final start = value.startsWith('const ') ? value.substring(6).trim() : value;
  if (start.startsWith('ZyraSourceCopy(') ||
      start.startsWith('ZyraSourceCopy.capture(')) {
    final scan = Scan('<source-helper-input>', start);
    if (scan.calls.any(
      (call) =>
          {'ZyraSourceCopy', 'ZyraSourceCopy.capture'}.contains(call['name']) &&
          call['offset'] ==
              (start.startsWith('ZyraSourceCopy.capture')
                  ? 'ZyraSourceCopy.'.length
                  : 0) &&
          call['end'] == start.length,
    )) {
      return true;
    }
  }
  var depth = 0, nested = 0;
  int? question;
  for (var index = 0; index < tokens.length; index++) {
    final token = tokens[index];
    if ({'(', '[', '{'}.contains(token.text)) depth++;
    if ({')', ']', '}'}.contains(token.text)) depth--;
    if (depth != 0) continue;
    if (token.text == '?' &&
        (index + 1 >= tokens.length ||
            !{'.', '?'}.contains(tokens[index + 1].text)) &&
        (index == 0 || tokens[index - 1].text != '?')) {
      if (question == null) {
        question = index;
      } else {
        nested++;
      }
    }
    if (token.text == ':' && question != null) {
      if (nested > 0) {
        nested--;
        continue;
      }
      return line191TaggedSourceInput(
            value.substring(tokens[question].end, token.start),
            originalExpressions,
          ) &&
          line191TaggedSourceInput(
            value.substring(token.end),
            originalExpressions,
          );
    }
  }
  return false;
}

/// Resolve only literal/declared-constant source key leaves, including closed
/// conditionals and null fallbacks. Model fields are never matched by value.
List<String> line191StaticCopyKeys(
  String expression,
  Map<String, String> constants,
) {
  var value = expression.trim();
  var tokens = _Lexer(value).scan();
  while (value.startsWith('(') && value.endsWith(')')) {
    var depth = 0, closing = -1;
    for (var index = 0; index < tokens.length; index++) {
      if (tokens[index].text == '(') depth++;
      if (tokens[index].text == ')') depth--;
      if (depth == 0) {
        closing = index;
        break;
      }
    }
    if (closing != tokens.length - 1) break;
    value = value.substring(1, value.length - 1).trim();
    tokens = _Lexer(value).scan();
  }
  if (constants.containsKey(value)) return [constants[value]!];
  if (tokens.length == 1 && tokens.single.template != null) {
    if (tokens.single.interpolated) {
      throw const FormatException(
        'App-copy key contains runtime interpolation',
      );
    }
    return [tokens.single.template!];
  }
  var depth = 0, nested = 0;
  int? question;
  for (var index = 0; index < tokens.length; index++) {
    final token = tokens[index];
    if ({'(', '[', '{'}.contains(token.text)) depth++;
    if ({')', ']', '}'}.contains(token.text)) depth--;
    if (depth != 0) continue;
    if (question == null &&
        token.text == '?' &&
        index + 1 < tokens.length &&
        tokens[index + 1].text == '?') {
      return [
        ...line191StaticCopyKeys(value.substring(0, token.start), constants),
        ...line191StaticCopyKeys(
          value.substring(tokens[index + 1].end),
          constants,
        ),
      ];
    }
    if (token.text == '?' &&
        (index + 1 >= tokens.length || tokens[index + 1].text != '.') &&
        (index == 0 || tokens[index - 1].text != '?')) {
      if (question == null) {
        question = index;
      } else {
        nested++;
      }
    }
    if (token.text == ':' && question != null) {
      if (nested > 0) {
        nested--;
        continue;
      }
      return [
        ...line191StaticCopyKeys(
          value.substring(tokens[question].end, token.start),
          constants,
        ),
        ...line191StaticCopyKeys(value.substring(token.end), constants),
      ];
    }
  }
  return const [];
}

/// A new private helper cannot hide a literal from the direct-sink gate merely
/// by forwarding a String/Object parameter straight into Text. Only exact
/// parameter forwarding is followed; arbitrary member/model expressions are
/// never inferred to be app copy.
List<Map<String, Object?>> line191DirectHelperLiterals(Scan scan) {
  final parameterSinks = <String, Set<int>>{};
  for (final declaration in scan.calls) {
    final name = declaration['name'] as String;
    if (!name.startsWith('_')) continue;
    final arguments = (declaration['arguments'] as List)
        .cast<Map<String, Object?>>()
        .where((arg) => arg['name'] == null)
        .toList();
    for (var index = 0; index < arguments.length; index++) {
      final match = RegExp(
        r'^(?:String|Object)\??\s+([A-Za-z_]\w*)$',
      ).firstMatch(arguments[index]['expression'] as String);
      if (match == null) continue;
      final visible = scan.textSinks.any(
        (sink) =>
            sink['class'] == declaration['class'] &&
            sink['enclosing'] == name &&
            {
              'Text',
              'SelectableText',
              'TextSpan',
            }.contains(sink['constructor']) &&
            sink['expression'] == match[1],
      );
      if (visible) {
        parameterSinks
            .putIfAbsent('${declaration['class']}::$name', () => <int>{})
            .add(index);
      }
    }
  }
  return [
    for (final row in scan.literals)
      if (parameterSinks['${row['class']}::${row['call']}']?.contains(
            row['argument_index'],
          ) ??
          false)
        {
          ...row,
          'boundary': 'Literal forwarded by a private helper directly to Text',
        },
  ];
}
