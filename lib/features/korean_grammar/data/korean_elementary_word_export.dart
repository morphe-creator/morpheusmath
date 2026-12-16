import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_exporter.dart';

/// 초등 1~4학년군 문법 콘텐츠를 Word(.docx)로 저장한다.
Future<File> saveKoreanElementaryGrammarWord() async {
  final directory = await MathWorksheetExporter.preferredSaveDirectory();
  if (!await directory.exists()) await directory.create(recursive: true);
  final file = File(
    '${directory.path}${Platform.pathSeparator}'
    '초등국어_문법학습소_1-4학년군_개념문제A.docx',
  );
  await file.writeAsBytes(buildKoreanElementaryGrammarDocx(), flush: true);
  return file;
}

/// 현재 등록된 초등 문법 주제와 개념문제 A를 하나의 Word 문서로 만든다.
List<int> buildKoreanElementaryGrammarDocx() {
  final body = StringBuffer();
  body.writeln(
    _paragraph(
      '초등 국어 문법학습소 1~4학년군',
      bold: true,
      size: 34,
      color: '1F4E79',
      align: 'center',
    ),
  );
  body.writeln(
    _paragraph(
      '개념 설명 · 개념문제 A · 정답 해설',
      size: 20,
      color: '666666',
      align: 'center',
    ),
  );
  body.writeln(
    _paragraph(
      '기준: 교육부 고시 제2022-33호 [별책 5] 국어과 교육과정 · NCIC 대조용',
      size: 18,
      color: '666666',
      align: 'center',
    ),
  );
  body.writeln(_paragraph(''));

  for (final band in KoreanElementaryGradeBand.values) {
    body.writeln(_paragraph(band.label, bold: true, size: 28, color: '1F4E79'));
    body.writeln(
      _paragraph(
        band == KoreanElementaryGradeBand.grade1to2
            ? '쉬운 말과 짧은 예시로 기초 개념을 익혀 봐.'
            : '기초 개념을 실제 문장과 국어생활에 적용해 봐.',
        size: 20,
      ),
    );

    for (final topic in KoreanElementaryGrammar.topicsFor(band)) {
      body.writeln(
        _paragraph(
          '${topic.order}. ${topic.title}',
          bold: true,
          size: 24,
          color: '2F5597',
        ),
      );
      body.writeln(_paragraph(topic.subtitle, italic: true, size: 19));
      body.writeln(_paragraph('배울 내용: ${topic.learningGoal}', size: 19));
      body.writeln(
        _paragraph('교과서 연결 예시: ${topic.textbookAliases.join(' · ')}', size: 18),
      );
      body.writeln(
        _paragraph('검증 기준: ${topic.officialBasis}', size: 16, color: '666666'),
      );

      for (final page in topic.conceptPages) {
        body.writeln(
          _paragraph(page.title, bold: true, size: 21, color: '333333'),
        );
        body.writeln(_paragraph(page.body, size: 19));
        for (final example in page.examples) {
          body.writeln(_paragraph('예시: $example', size: 18));
        }
      }
      if (topic.commonMistakes.isNotEmpty) {
        body.writeln(
          _paragraph('헷갈리기 쉬운 점', bold: true, size: 21, color: 'C55A11'),
        );
        for (final mistake in topic.commonMistakes) {
          body.writeln(_paragraph('• $mistake', size: 18));
        }
      }

      final questions = KoreanElementaryGrammar.questionsForTopic(topic.id);
      for (var i = 0; i < questions.length; i++) {
        final question = questions[i];
        body.writeln(
          _paragraph('개념문제 A-${i + 1}', bold: true, size: 21, color: 'C55A11'),
        );
        body.writeln(_paragraph(question.question, size: 19));
        for (
          var choiceIndex = 0;
          choiceIndex < question.choices.length;
          choiceIndex++
        ) {
          body.writeln(
            _paragraph(
              '${choiceIndex + 1}. ${question.choices[choiceIndex]}',
              size: 18,
            ),
          );
        }
        body.writeln(
          _paragraph('정답: ${question.correctIndex + 1}번', bold: true, size: 18),
        );
        body.writeln(_paragraph('해설: ${question.explanation}', size: 18));
        body.writeln(_paragraph(''));
      }
      final practices = KoreanElementaryGrammar.practiceForTopic(topic.id);
      if (practices.isNotEmpty) {
        body.writeln(_paragraph('연습문제', bold: true, size: 22, color: '7F6000'));
        for (var i = 0; i < practices.length; i++) {
          final practice = practices[i];
          body.writeln(
            _paragraph('연습문제 ${i + 1}', bold: true, size: 20, color: '7F6000'),
          );
          body.writeln(_paragraph(practice.question, size: 18));
          for (
            var choiceIndex = 0;
            choiceIndex < practice.choices.length;
            choiceIndex++
          ) {
            body.writeln(
              _paragraph(
                '${choiceIndex + 1}. ${practice.choices[choiceIndex]}',
                size: 18,
              ),
            );
          }
          body.writeln(
            _paragraph(
              '정답: ${practice.correctIndex + 1}번',
              bold: true,
              size: 18,
            ),
          );
          body.writeln(_paragraph('해설: ${practice.explanation}', size: 18));
        }
      }
    }
    body.writeln(_pageBreak());
  }
  body.writeln(
    MorpheClosingNotice.koreanGrammar(unitTitle: '초등 국어 문법학습소').bodyTableXml(),
  );
  return _zipDocx(body.toString());
}


String _paragraph(
  String text, {
  bool bold = false,
  bool italic = false,
  int size = 20,
  String color = '000000',
  String align = 'left',
}) {
  final alignment = switch (align) {
    'center' => 'center',
    'right' => 'right',
    _ => 'left',
  };
  final style = StringBuffer()
    ..write('<w:rPr>')
    ..write(
      '<w:rFonts w:ascii="Malgun Gothic" w:hAnsi="Malgun Gothic" w:eastAsia="Malgun Gothic"/>',
    )
    ..write('<w:sz w:val="$size"/>')
    ..write('<w:color w:val="$color"/>');
  if (bold) style.write('<w:b/>');
  if (italic) style.write('<w:i/>');
  style.write('</w:rPr>');
  return '<w:p><w:pPr><w:jc w:val="$alignment"/></w:pPr><w:r>$style<w:t xml:space="preserve">${_xml(text)}</w:t></w:r></w:p>';
}

String _pageBreak() => '<w:p><w:r><w:br w:type="page"/></w:r></w:p>';

String _xml(String value) => const HtmlEscape(
  HtmlEscapeMode(name: 'element', escapeLtGt: true),
).convert(value);

List<int> _zipDocx(String documentXml) {
  final contentTypes =
      '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
<Default Extension="xml" ContentType="application/xml"/>
<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
</Types>''';
  final rels = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>''';
  final document =
      '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
<w:body>
 $documentXml
<w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1000" w:right="1100" w:bottom="1000" w:left="1100"/></w:sectPr>
</w:body></w:document>''';
  final archive = Archive()
    ..addFile(ArchiveFile('[Content_Types].xml', 0, utf8.encode(contentTypes)))
    ..addFile(ArchiveFile('_rels/.rels', 0, utf8.encode(rels)))
    ..addFile(ArchiveFile('word/document.xml', 0, utf8.encode(document)));
  return ZipEncoder().encode(archive)!;
}

/// 초등 과정 전체 Word 저장을 여는 공통 버튼.
class KoreanElementaryGrammarWordSaveButton extends StatelessWidget {
  const KoreanElementaryGrammarWordSaveButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: '초등 문법 Word 받기',
      icon: const Icon(Icons.description_outlined, size: 21),
      color: const Color(0xFF1F4E5F),
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xFFFFFBF4),
        side: const BorderSide(color: Color(0xFFD4C4A8)),
      ),
      onPressed: () => showKoreanElementaryGrammarWordDialog(context),
    );
  }
}

Future<void> showKoreanElementaryGrammarWordDialog(BuildContext context) async {
  var exporting = false;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) {
        Future<void> run() async {
          setState(() => exporting = true);
          try {
            final file = await saveKoreanElementaryGrammarWord();
            if (!dialogContext.mounted) return;
            await showDocumentSavedDialog(
              context: dialogContext,
              filePath: file.path,
              shareText: '초등 국어 문법학습소 1~4학년군',
              bullets: const [
                '1~2학년군과 3~4학년군 주제',
                '개념문제 A와 정답 해설',
                '교육과정 대조용 기준 정보',
              ],
            );
            if (dialogContext.mounted) Navigator.pop(dialogContext);
          } catch (error) {
            if (dialogContext.mounted) {
              ScaffoldMessenger.of(
                dialogContext,
              ).showSnackBar(SnackBar(content: Text('Word 저장 실패: $error')));
            }
          } finally {
            if (dialogContext.mounted) setState(() => exporting = false);
          }
        }

        return AlertDialog(
          backgroundColor: const Color(0xFF2A1A0E),
          title: const Text(
            '초등 문법 Word 받기',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          content: const Text(
            '현재 작성된 초등 1~4학년군 주제와 개념문제 A를 Word 파일로 저장할까요?',
            style: TextStyle(color: Colors.white70, height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: exporting ? null : () => Navigator.pop(dialogContext),
              child: const Text('닫기'),
            ),
            TextButton(
              onPressed: exporting ? null : run,
              child: Text(exporting ? '저장 중…' : '워드 받기'),
            ),
          ],
        );
      },
    ),
  );
}
