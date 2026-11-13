# -*- coding: utf-8 -*-
"""Convert monologue calculus theory pages to DualPaneText encoding."""
from __future__ import annotations

import re
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[1]
DATA = ROOT / "lib" / "features" / "math_training" / "data"


def mono_to_dual(mono: str) -> str:
    mono = mono.strip()
    if mono.startswith("__DIAGRAM:"):
        return mono
    m = re.match(r"【([^】]+)】\s*\n*(.*)", mono, re.S)
    if not m:
        lines = [l for l in mono.split("\n") if l.strip()]
        left = lines[0] if lines else mono
        return f"<<<LEFT>>>\n{left}\n<<<RIGHT>>>\n{mono}"
    title, body = m.group(1), (m.group(2) or "").strip()
    body_lines = body.split("\n")
    key: list[str] = []
    for line in body_lines:
        if len(key) >= 10:
            break
        if line.strip() == "" and len(key) >= 4:
            break
        key.append(line)
    left = f"【{title}】\n" + "\n".join(key).strip()
    rest = "\n".join(body_lines[len(key) :]).strip()
    right = rest if len(rest) > 20 else body
    if not right:
        right = body or left
    return f"<<<LEFT>>>\n{left.strip()}\n<<<RIGHT>>>\n{right.strip()}"


def dart_escape(s: str) -> str:
    return (
        s.replace("\\", "\\\\")
        .replace("'", "\\'")
        .replace("\r\n", "\n")
        .replace("\n", "\\n")
        .replace("$", "\\$")
    )


def parse_list_items(body: str) -> list[str]:
    items: list[str] = []
    i = 0
    n = len(body)
    while i < n:
        while i < n and body[i] in " \t\n\r,":
            i += 1
        if i >= n:
            break
        parts: list[str] = []
        while i < n:
            while i < n and body[i] in " \t\n\r+":
                i += 1
            if i >= n or body[i] == ",":
                break
            if body[i] != "'":
                break
            i += 1
            s: list[str] = []
            while i < n:
                if body[i] == "\\" and i + 1 < n:
                    nxt = body[i + 1]
                    if nxt == "n":
                        s.append("\n")
                        i += 2
                        continue
                    if nxt == "'":
                        s.append("'")
                        i += 2
                        continue
                    if nxt == "\\":
                        s.append("\\")
                        i += 2
                        continue
                    if nxt == "$":
                        s.append("$")
                        i += 2
                        continue
                    s.append(body[i])
                    i += 1
                    continue
                if body[i] == "'":
                    i += 1
                    break
                s.append(body[i])
                i += 1
            parts.append("".join(s))
        if parts:
            items.append("".join(parts))
    return items


def extract_methods(src: str, pattern: str) -> list[tuple[str, list[str]]]:
    methods = re.findall(pattern, src, re.S)
    out = []
    for name, body in methods:
        out.append((name, parse_list_items(body)))
    return out


def convert_der_int():
    der_path = DATA / "high_calculus_derivative_theory_pages.dart"
    src = der_path.read_text(encoding="utf-8")
    methods = extract_methods(
        src, r"static List<String> (_der\d+)\(\) => \[(.*?)\];"
    )
    assert len(methods) == 12, methods

    titles = {
        1: "미분1 — 미분계수의 뜻",
        2: "미분2 — 도함수",
        3: "미분3 — 미분가능과 연속",
        4: "미분4 — 다항함수의 미분법",
        5: "미분5 — 곱의 미분법",
        6: "미분6 — 몫의 미분법",
        7: "미분7 — 합성함수의 미분법",
        8: "미분8 — 접선의 방정식",
        9: "미분9 — 평균값 정리",
        10: "미분10 — 증가·감소와 극대·극소",
        11: "미분11 — 그래프·방정식·부등식 활용",
        12: "미분12 — 속도·가속도 · 종합",
    }

    lines = [
        "import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';",
        "",
        "/// 고등 미분 H-DER-01~12 개념 정리 — dual (고2 수학Ⅱ).",
        "class HighCalculusDerivativeTheoryPages {",
        "  HighCalculusDerivativeTheoryPages._();",
        "",
        "  static String d(String left, String right) => DualPaneText.encode(left, right);",
        "",
        "  static bool hasTheory(String levelId) {",
        "    if (!levelId.startsWith('H-DER-')) return false;",
        "    final n = int.tryParse(levelId.substring(6));",
        "    return n != null && n >= 1 && n <= 12;",
        "  }",
        "",
        "  static List<String> pagesFor(String levelId) {",
        "    final n = int.tryParse(levelId.substring('H-DER-'.length)) ?? 0;",
        "    return switch (n) {",
    ]
    for i in range(1, 13):
        lines.append(f"      {i} => _der{i:02d}(),")
    lines += [
        "      _ => const <String>[],",
        "    };",
        "  }",
        "",
        "  static String? titleFor(String levelId) {",
        "    final n = int.tryParse(levelId.substring('H-DER-'.length)) ?? 0;",
        "    const titles = {",
    ]
    for k, v in titles.items():
        lines.append(f"      {k}: '{v} (개념 정리)',")
    lines += [
        "    };",
        "    return titles[n];",
        "  }",
        "",
        "  static String headerTitle(String levelId) =>",
        "      titleFor(levelId) ?? '미분 — 개념 정리';",
        "",
    ]

    for name, pages in methods:
        num = int(re.search(r"\d+", name).group())
        lines.append(f"  // ── H-DER-{num:02d} ──")
        lines.append(f"  static List<String> _der{num:02d}() => [")
        for p in pages:
            dual = mono_to_dual(p)
            if dual.startswith("__DIAGRAM:"):
                lines.append(f"        '{dart_escape(dual)}',")
            else:
                # dual already has markers; store as raw dual string
                lines.append(f"        '{dart_escape(dual)}',")
        lines.append("      ];")
        lines.append("")

    lines.append("}")
    der_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("wrote", der_path, "methods", len(methods))

    int_path = DATA / "high_calculus_integral_theory_pages.dart"
    src = int_path.read_text(encoding="utf-8")
    methods = extract_methods(
        src, r"static List<String> (_int\d+)\(\) => \[(.*?)\];"
    )
    assert len(methods) == 12, [m[0] for m in methods]

    ititles = {
        1: "적분1 — 부정적분의 뜻",
        2: "적분2 — 다항함수의 부정적분",
        3: "적분3 — 부정적분의 성질",
        4: "적분4 — 정적분의 뜻",
        5: "적분5 — 다항함수의 정적분",
        6: "적분6 — 미적분학의 기본정리",
        7: "적분7 — 정적분의 성질",
        8: "적분8 — 정적분으로 정의된 함수",
        9: "적분9 — 곡선과 x축 사이 넓이",
        10: "적분10 — 두 곡선 사이 넓이",
        11: "적분11 — 속도와 거리",
        12: "적분12 — 적분 종합",
    }

    lines = [
        "import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';",
        "",
        "/// 고등 적분 H-INT-01~12 개념 정리 — dual (고2 수학Ⅱ).",
        "class HighCalculusIntegralTheoryPages {",
        "  HighCalculusIntegralTheoryPages._();",
        "",
        "  static String d(String left, String right) => DualPaneText.encode(left, right);",
        "",
        "  static bool hasTheory(String levelId) {",
        "    if (!levelId.startsWith('H-INT-')) return false;",
        "    final n = int.tryParse(levelId.substring(6));",
        "    return n != null && n >= 1 && n <= 12;",
        "  }",
        "",
        "  static List<String> pagesFor(String levelId) {",
        "    final n = int.tryParse(levelId.substring('H-INT-'.length)) ?? 0;",
        "    return switch (n) {",
    ]
    for i in range(1, 13):
        lines.append(f"      {i} => _int{i:02d}(),")
    lines += [
        "      _ => const <String>[],",
        "    };",
        "  }",
        "",
        "  static String? titleFor(String levelId) {",
        "    final n = int.tryParse(levelId.substring('H-INT-'.length)) ?? 0;",
        "    const titles = {",
    ]
    for k, v in ititles.items():
        lines.append(f"      {k}: '{v} (개념 정리)',")
    lines += [
        "    };",
        "    return titles[n];",
        "  }",
        "",
        "  static String headerTitle(String levelId) =>",
        "      titleFor(levelId) ?? '적분 — 개념 정리';",
        "",
    ]

    for name, pages in methods:
        num = int(re.search(r"\d+", name).group())
        lines.append(f"  // ── H-INT-{num:02d} ──")
        lines.append(f"  static List<String> _int{num:02d}() => [")
        for p in pages:
            dual = mono_to_dual(p)
            lines.append(f"        '{dart_escape(dual)}',")
        lines.append("      ];")
        lines.append("")

    lines.append("}")
    int_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("wrote", int_path, "methods", len(methods))


if __name__ == "__main__":
    convert_der_int()
