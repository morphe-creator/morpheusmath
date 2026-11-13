import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

class ProductCountingTableData {
  const ProductCountingTableData({
    required this.rowTitle,
    required this.columnTitle,
    required this.rows,
    required this.columns,
  });

  final String rowTitle;
  final String columnTitle;
  final List<String> rows;
  final List<String> columns;

  int get total => rows.length * columns.length;
}

class ProductCountingTable extends StatelessWidget {
  const ProductCountingTable({super.key, required this.data});

  final ProductCountingTableData data;

  @override
  Widget build(BuildContext context) {
    final cellWidth = scaled(context, 54).clamp(42.0, 68.0).toDouble();
    final cellHeight = scaled(context, 34).clamp(28.0, 42.0).toDouble();
    final headerColor = Colors.white.withValues(alpha: 0.12);
    final borderColor = Colors.white.withValues(alpha: 0.18);
    final accent = const Color(0xFF80DEEA);

    Widget cell(
      String text, {
      bool header = false,
      Color? textColor,
      FontWeight fontWeight = FontWeight.w700,
    }) {
      return Container(
        width: cellWidth,
        height: cellHeight,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: header ? headerColor : Colors.white.withValues(alpha: 0.06),
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: textColor ?? Colors.white.withValues(alpha: 0.88),
            fontSize: scaled(context, header ? 12 : 11.5).clamp(10.5, 13.0),
            fontWeight: fontWeight,
          ),
        ),
      );
    }

    return Container(
      margin: EdgeInsets.only(top: scaledSpacing(context, 10)),
      padding: EdgeInsets.all(scaledSpacing(context, 10)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF17233D).withValues(alpha: 0.88),
            const Color(0xFF271A46).withValues(alpha: 0.82),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.36)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${data.rowTitle} ${data.rows.length}가지 × ${data.columnTitle} ${data.columns.length}가지 = ${data.total}가지',
            style: TextStyle(
              color: accent,
              fontSize: scaled(context, 12.5).clamp(11.0, 14.0),
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: scaledSpacing(context, 8)),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    cell('×', header: true, textColor: accent),
                    SizedBox(width: scaledSpacing(context, 4)),
                    for (final column in data.columns) ...[
                      cell(column, header: true, textColor: accent),
                      SizedBox(width: scaledSpacing(context, 4)),
                    ],
                  ],
                ),
                SizedBox(height: scaledSpacing(context, 4)),
                for (final row in data.rows) ...[
                  Row(
                    children: [
                      cell(row, header: true, textColor: accent),
                      SizedBox(width: scaledSpacing(context, 4)),
                      for (final column in data.columns) ...[
                        cell('$row$column', fontWeight: FontWeight.w600),
                        SizedBox(width: scaledSpacing(context, 4)),
                      ],
                    ],
                  ),
                  SizedBox(height: scaledSpacing(context, 4)),
                ],
              ],
            ),
          ),
          SizedBox(height: scaledSpacing(context, 4)),
          Text(
            '표의 한 칸이 가능한 조합 하나입니다.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.68),
              fontSize: scaled(context, 11).clamp(10.0, 12.0),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
