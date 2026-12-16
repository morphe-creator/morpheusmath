import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:morpheusmath/features/english/services/english_docx_builder.dart';

/// 기존 docx 본문은 그대로 두고 바닥글에 저작권만 넣는다.
class DocxCopyrightFooter {
  DocxCopyrightFooter._();

  static const line =
      '${MorpheClosingNotice.shortFooter} / morpheschool · 문법학습소';

  static List<int> stamp(List<int> docxBytes, {String text = line}) {
    final archive = ZipDecoder().decodeBytes(docxBytes);
    final files = <String, ArchiveFile>{
      for (final f in archive.files) f.name.replaceAll('\\', '/'): f,
    };

    const typesName = '[Content_Types].xml';
    const relsName = 'word/_rels/document.xml.rels';
    const documentName = 'word/document.xml';

    var types = _utf8Of(files[typesName]);
    var rels = _utf8Of(files[relsName]);
    var document = _utf8Of(files[documentName]);
    if (types == null || rels == null || document == null) {
      return docxBytes;
    }

    final existing = RegExp(
      r'Id="([^"]+)"[^>]*Type="[^"]*/footer"[^>]*Target="([^"]+)"',
    ).firstMatch(rels);
    late final String rid;
    late final String footerPart;
    if (existing != null) {
      rid = existing.group(1)!;
      footerPart = _footerPartName(existing.group(2)!);
    } else {
      rid = _nextRid(rels);
      footerPart = 'word/footer1.xml';
      rels = rels.replaceFirst(
        '</Relationships>',
        '  <Relationship Id="$rid" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" '
        'Target="footer1.xml"/>\n</Relationships>',
      );
    }

    if (!types.contains(footerPart.replaceFirst('word/', '/word/'))) {
      types = types.replaceFirst(
        '</Types>',
        '  <Override PartName="/$footerPart" '
        'ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/>\n'
        '</Types>',
      );
    }

    if (!document.contains('w:footerReference')) {
      document = document.replaceAll(
        '<w:sectPr>',
        '<w:sectPr><w:footerReference w:type="default" r:id="$rid"/>',
      );
    }
    document = _appendBodyCopyright(
      document,
      MorpheClosingNotice.englishGrammar().blockText,
    );

    var footerXml = _utf8Of(files[footerPart]);
    footerXml = _ensureCopyrightParagraph(footerXml, text);

    final out = Archive();
    for (final entry in files.entries) {
      if (entry.key == typesName ||
          entry.key == relsName ||
          entry.key == documentName ||
          entry.key == footerPart) {
        continue;
      }
      out.addFile(entry.value);
    }
    out.addFile(ArchiveFile(typesName, 0, utf8.encode(types)));
    out.addFile(ArchiveFile(relsName, 0, utf8.encode(rels)));
    out.addFile(ArchiveFile(documentName, 0, utf8.encode(document)));
    out.addFile(ArchiveFile(footerPart, 0, utf8.encode(footerXml)));
    return ZipEncoder().encode(out)!;
  }

  static String _footerPartName(String target) {
    var t = target.replaceAll('\\', '/');
    if (t.startsWith('/word/')) t = t.substring(1);
    if (t.startsWith('word/')) return t;
    return 'word/$t';
  }

  static String _nextRid(String rels) {
    var max = 0;
    for (final m in RegExp(r'Id="rId(\d+)"').allMatches(rels)) {
      final n = int.tryParse(m.group(1)!) ?? 0;
      if (n > max) max = n;
    }
    return 'rId${max + 1}';
  }

  static String? _utf8Of(ArchiveFile? file) {
    if (file == null) return null;
    return utf8.decode(file.content as List<int>);
  }

  static String _ensureCopyrightParagraph(String? existing, String text) {
    if (existing != null && existing.contains(text)) return existing;
    final para =
        '<w:p><w:pPr><w:jc w:val="center"/><w:spacing w:before="40" w:after="0"/></w:pPr>'
        '<w:r><w:rPr><w:sz w:val="16"/><w:szCs w:val="16"/></w:rPr>'
        '<w:t xml:space="preserve">${EnglishDocxBuilder.escape(text)}</w:t></w:r></w:p>';
    if (existing == null || existing.trim().isEmpty) {
      return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
          '<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
          '$para</w:ftr>';
    }
    if (existing.contains('</w:ftr>')) {
      return existing.replaceFirst('</w:ftr>', '$para</w:ftr>');
    }
    return existing + para;
  }

  /// 문서 맨 끝(마지막 구역 설정 앞)에 저작권 문단을 둔다.
  static String _appendBodyCopyright(String document, String text) {
    if (document.contains(text)) return document;
    final para =
        '<w:p><w:pPr><w:jc w:val="center"/><w:spacing w:before="240" w:after="80"/></w:pPr>'
        '<w:r><w:rPr><w:sz w:val="18"/><w:szCs w:val="18"/><w:color w:val="666666"/></w:rPr>'
        '<w:t xml:space="preserve">${EnglishDocxBuilder.escape(text)}</w:t></w:r></w:p>';
    final lastSect = document.lastIndexOf('<w:sectPr>');
    if (lastSect >= 0) {
      return '${document.substring(0, lastSect)}$para${document.substring(lastSect)}';
    }
    final bodyEnd = document.lastIndexOf('</w:body>');
    if (bodyEnd >= 0) {
      return '${document.substring(0, bodyEnd)}$para${document.substring(bodyEnd)}';
    }
    return document + para;
  }
}
