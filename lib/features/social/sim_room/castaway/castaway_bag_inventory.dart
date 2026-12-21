import 'package:flutter/material.dart';

/// The old bag frame shows a shallow dish and no lens; this inventory panel
/// deliberately illustrates the revised props rather than reusing that frame.
class CastawayBagInventory extends StatelessWidget {
  const CastawayBagInventory({super.key});

  static const _items = <(String, String, IconData)>[
    ('물병', '물이 조금 남았어요.', Icons.water_drop_outlined),
    ('작은 금속 냄비', '손잡이가 달려 있어요.', Icons.soup_kitchen_outlined),
    ('옷감', '접어 둔 천이에요.', Icons.layers_outlined),
    ('작은 돋보기', '가방 안쪽 주머니에 있었어요.', Icons.search),
  ];

  @override
  Widget build(BuildContext context) => DecoratedBox(
    key: const ValueKey('castaway-bag-inventory'),
    decoration: BoxDecoration(
      color: const Color(0xfffbf5e5),
      border: Border.all(color: const Color(0xffdfc58d)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final twoColumns = constraints.maxWidth >= 400;
          final tileWidth = twoColumns
              ? (constraints.maxWidth - 8) / 2
              : constraints.maxWidth;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '가방에서 찾은 것',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xff2a3c3e),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (title, note, icon) in _items)
                    SizedBox(
                      width: tileWidth,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xfffffcf2),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(9),
                          child: Row(
                            children: [
                              Icon(
                                icon,
                                size: 28,
                                color: const Color(0xff215270),
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: const TextStyle(
                                        color: Color(0xff223d42),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      note,
                                      style: const TextStyle(
                                        color: Color(0xff405356),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    ),
  );
}
