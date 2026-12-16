import 'dart:io';

import 'package:morpheusmath/features/english/domain/analysis_data_utils.dart';
import 'package:morpheusmath/features/english/domain/direct_reading_utils.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:morpheusmath/features/english/services/english_docx_builder.dart';

/// 지문 개념학습(분석) 데이터를 학습 순서대로 깔끔한 Word 정리본으로 내보낸다.
///
/// 순서:
/// 1. 지문 원문
/// 2. 전체 해석
/// 3. 정리 요약 (핵심 문법 → 문장별 요약 → 전체 요약)
/// 4. 문장별 학습 (영어 → 해석 → 어휘 → 문법 → 직독직해)
class EnglishAnalysisDocxExporter {
  static Future<File> export({
    required EnglishPassage passage,
    List<String>? sentences,
    List<String>? koreanTranslations,
    Map<int, Map<String, dynamic>>? analyses,
    Map<String, dynamic>? passageSummary,
    String? fileName,
    Directory? directory,
  }) async {
    final sents = sentences ?? passage.sentences;
    final kos = koreanTranslations ?? passage.koreanTranslations ?? const <String>[];
    final analysisMap = analyses ??
        AnalysisDataUtils.loadNormalizedAnalyses(
          passage,
          sentences: sents,
          koreanTranslations: kos,
        );

    Map<String, dynamic>? summary = passageSummary;
    if (summary == null) {
      final bank = passage.aiProblemBanks?['analysis'];
      if (bank is Map && bank['passageSummary'] is Map) {
        summary = Map<String, dynamic>.from(bank['passageSummary'] as Map);
      }
    }

    final title = passage.title.trim().isEmpty ? '지문' : passage.title.trim();
    final doc = EnglishDocxBuilder(title: title);

    // ── 표지 ──
    doc.heading1('영어 개념 학습 정리');
    doc.paragraph(title, bold: true, size: 24);
    doc.blank();

    // ── 1. 지문 원문 ──
    doc.heading2('1. 지문 원문');
    if (sents.isNotEmpty) {
      for (var i = 0; i < sents.length; i++) {
        doc.paragraph('${i + 1}. ${sents[i].trim()}');
      }
    } else {
      doc.paragraph(passage.displayText.trim());
    }
    doc.blank();

    // ── 2. 전체 해석 ──
    doc.heading2('2. 전체 해석');
    final hasKo = kos.any((k) => k.trim().isNotEmpty);
    if (hasKo) {
      for (var i = 0; i < sents.length; i++) {
        final ko = i < kos.length ? kos[i].trim() : '';
        if (ko.isEmpty) continue;
        doc.paragraph('${i + 1}. $ko');
      }
    } else {
      doc.paragraph('(해석 데이터 없음)');
    }
    doc.blank();

    // ── 3. 정리 요약 ──
    doc.heading2('3. 정리 요약');
    _writeSummary(doc, summary);
    doc.blank();

    // ── 4. 문장별 학습 ──
    doc.heading2('4. 문장별 학습');
    if (sents.isEmpty) {
      doc.paragraph('(문장 데이터 없음)');
    } else {
      for (var i = 0; i < sents.length; i++) {
        final en = sents[i].trim();
        final ko = i < kos.length ? kos[i].trim() : '';
        final a = analysisMap[i];

        doc.heading3('문장 ${i + 1}');
        doc.paragraph(en, bold: true);
        if (ko.isNotEmpty) {
          doc.paragraph('해석: $ko');
        }

        // 어휘
        final vocab = a?['vocab'] as List? ?? const [];
        if (vocab.isNotEmpty) {
          doc.paragraph('【어휘】', bold: true);
          for (final raw in vocab) {
            if (raw is! Map) continue;
            final m = Map<String, dynamic>.from(raw);
            final word = (m['word'] ?? '').toString().trim();
            final meaning = (m['meaning'] ?? '').toString().trim();
            if (word.isEmpty) continue;
            final line = meaning.isEmpty ? word : '$word — $meaning';
            doc.bullet(line);

            final syn = _formatWordList(m['synonyms'] as List?);
            final ant = _formatWordList(m['antonyms'] as List?);
            if (syn.isNotEmpty) doc.bullet('  유의어: $syn');
            if (ant.isNotEmpty) doc.bullet('  반의어: $ant');
          }
        }

        // 문법
        final grammar = a?['grammar'] as List? ?? const [];
        if (grammar.isNotEmpty) {
          doc.paragraph('【문법】', bold: true);
          for (final raw in grammar) {
            if (raw is! Map) continue;
            final m = Map<String, dynamic>.from(raw);
            final pattern = (m['pattern'] ?? '').toString().trim();
            final analysis = (m['analysis'] ?? '').toString().trim();
            final method = (m['interpretationMethod'] ?? '').toString().trim();
            if (pattern.isNotEmpty) doc.bullet(pattern);
            if (analysis.isNotEmpty) doc.paragraph('  $analysis');
            if (method.isNotEmpty) doc.paragraph('  해석 방법: $method');
          }
        }

        // 직독직해
        final rawDr = a?['directReading'] as List? ?? const [];
        final chunks = DirectReadingUtils.normalizeChunks(
          en,
          rawDr,
          koreanSentence: ko.isNotEmpty ? ko : null,
        );
        if (chunks.isNotEmpty) {
          doc.paragraph('【직독직해】', bold: true);
          for (final c in chunks) {
            final chunk = (c['chunk'] ?? '').toString().trim();
            final trans = (c['translation'] ?? '').toString().trim();
            if (chunk.isEmpty && trans.isEmpty) continue;
            if (trans.isEmpty) {
              doc.bullet(chunk);
            } else {
              doc.bullet('$chunk → $trans');
            }
          }
        }

        doc.blank();
      }
    }

    final safeName =
        '${title.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')}_개념학습.docx';
    doc.writeClosingNotice(
      MorpheClosingNotice.englishConcept(unitTitle: title),
    );
    return doc.save(fileName: fileName ?? safeName, directory: directory);
  }

  static void _writeSummary(EnglishDocxBuilder doc, Map<String, dynamic>? summary) {
    if (summary == null || summary.isEmpty) {
      doc.paragraph('(정리 요약 데이터 없음 — 개념학습에서 요약을 생성한 뒤 다시 내보내세요.)');
      return;
    }

    final keyGrammar = summary['keyGrammar'] as List? ?? const [];
    final sentenceSummaries = summary['sentenceSummaries'] as List? ?? const [];
    final overall = (summary['overallSummary'] ?? '').toString().trim();

    doc.heading3('3-1. 핵심 문법');
    if (keyGrammar.isEmpty) {
      doc.paragraph('(없음)');
    } else {
      for (final raw in keyGrammar) {
        if (raw is! Map) continue;
        final m = Map<String, dynamic>.from(raw);
        final pattern = (m['pattern'] ?? '').toString().trim();
        final desc = (m['description'] ?? '').toString().trim();
        if (pattern.isNotEmpty) doc.bullet(pattern);
        if (desc.isNotEmpty) doc.paragraph('  $desc');
      }
    }

    doc.heading3('3-2. 문장별 내용 요약');
    if (sentenceSummaries.isEmpty) {
      doc.paragraph('(없음)');
    } else {
      for (final raw in sentenceSummaries) {
        if (raw is! Map) continue;
        final m = Map<String, dynamic>.from(raw);
        final idx = m['index'] ?? '';
        final text = (m['summary'] ?? '').toString().trim();
        if (text.isEmpty) continue;
        doc.bullet('문장$idx $text');
      }
    }

    doc.heading3('3-3. 전체 내용 요약');
    if (overall.isEmpty) {
      doc.paragraph('(없음)');
    } else {
      doc.paragraph(overall);
    }
  }

  static String _formatWordList(List? list) {
    if (list == null || list.isEmpty) return '';
    final parts = <String>[];
    for (final e in list) {
      if (e is Map) {
        final w = (e['word'] ?? '').toString().trim();
        final m = (e['meaning'] ?? '').toString().trim();
        if (w.isEmpty) continue;
        parts.add(m.isEmpty ? w : '$w($m)');
      } else {
        final s = e.toString().trim();
        if (s.isNotEmpty) parts.add(s);
      }
    }
    return parts.join(', ');
  }
}
