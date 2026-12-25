import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/sail_sound.dart';
import '../data/sail_companion_progress.dart';
import '../domain/sail_companion_stats.dart';
import '../domain/sail_engine.dart';
import '../domain/sail_town.dart';
import '../domain/sail_lodging.dart';
import '../domain/sail_crew_dialogue.dart';
import 'sail_crew_line.dart';
import '../domain/sail_world.dart';
import '../domain/sail_curve.dart';
import 'sail_controller.dart';
import 'sail_theme.dart';

enum _TownPage { town, books, warehouse, shop, lodging }

class SailTownDialog extends StatefulWidget {
  const SailTownDialog({super.key, required this.c, this.warehouse = false});
  final SailController c;
  final bool warehouse;

  static Future<void> open(
    BuildContext context,
    SailController c, {
    bool warehouse = false,
  }) => showDialog<void>(
    context: context,
    builder: (_) => SailTownDialog(c: c, warehouse: warehouse),
  );

  @override
  State<SailTownDialog> createState() => _SailTownDialogState();
}

class _SailTownDialogState extends State<SailTownDialog> {
  late _TownPage _page = widget.warehouse
      ? _TownPage.warehouse
      : _TownPage.town;
  SailTownShop? _shop;
  SailCompanion? _companion;
  Map<String, SailCompanionProgress> _crewProgress = const {};
  String? _lodgingMessage;
  String? _story;
  SailTownBook? _book;
  SailTradeResult? _message;
  late final String _port = widget.c.portId;
  final _cart = <String, int>{};
  SailController get c => widget.c;

  void _go(_TownPage page) {
    c.sound?.play(SailSfx.tap);
    if (page == _TownPage.lodging) {
      _crewProgress = SailCompanionProgress.read(c.repo.prefs);
      c.refreshStudy();
    }
    setState(() {
      _page = page;
      _book = null;
      _message = null;
    });
  }

  void _qty(String id, int delta) {
    final n = (_cart[id] ?? 0) + delta;
    if (n < 0 || n > 50) return;
    setState(() {
      if (n == 0) {
        _cart.remove(id);
      } else {
        _cart[id] = n;
      }
      _message = null;
    });
  }

  Future<void> _checkout(SailTownShop shop) async {
    final items = Map<String, int>.unmodifiable(_cart);
    if (items.isEmpty || c.portId != _port) return;
    final order = c.state.merchantOrders[shop.id] ?? 0;
    final question = sailTownQuestion(shop, order, c.state.seed);
    final choice = await showDialog<({int? answer, int paid})>(
      context: context,
      builder: (_) => _CheckoutDialog(
        c: c,
        port: _port,
        shop: shop,
        items: items,
        question: question,
        order: order,
      ),
    );
    if (!mounted || choice == null || c.portId != _port) return;
    final result = c.checkoutTownCart(
      shop.id,
      items,
      expectedOrder: order,
      expectedPaid: choice.paid,
      answer: choice.answer,
    );
    setState(() {
      _message = result;
      if (result.ok) _cart.clear();
    });
  }

  SailCompanionProgress _progress(SailCompanion member) =>
      _crewProgress[member.id] ?? SailCompanionProgress.notConnected;

  Widget _portrait(String role, String rank) {
    const fallback = SizedBox(
      width: 56,
      height: 76,
      child: Icon(Icons.person_outline, color: SailColors.holo),
    );
    Widget asset(String path, Widget Function() onMissing) => Image.asset(
      path,
      width: 56,
      height: 76,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => onMissing(),
    );
    Widget atRank(String grade, Widget Function() last) {
      final regular = sailCompanionPortrait(role, grade);
      final supplied = role == 'secretary' ? sailVioletPortrait(grade) : null;
      return supplied == null ? asset(regular, last) : asset(supplied, () => asset(regular, last));
    }
    // 등급별 그림이 없으면 역할 기본 그림(accountant.webp·guard.webp 등)으로 대신해요.
    final base = 'assets/images/social_sim/sail/crew/$role.webp';
    return atRank(
      rank,
      () => rank == 'C'
          ? asset(base, () => fallback)
          : atRank('C', () => asset(base, () => fallback)),
    );
  }

  List<Widget> _lodging() {
    final companion = _companion;
    final progress = companion == null ? SailCompanionProgress.notConnected : _progress(companion);
    return [
      if (companion == null) ...[
        Image.asset(
          sailLisbonLodgingArt,
          height: 120,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
        _line('동료마다 하루 두 번 이야기할 수 있어요. 처음 듣는 이야기는 호감도가 올라요.'),
        _line('바이올렛이나 이네스와 이야기하면 오늘 상인의 질문에서 조언을 구할 수 있어요.'),
        for (final member in sailCompanions)
          _button(
            '${member.name} · ${member.role} · ${_rosterStatus(member)} · 호감도 ${c.engine.lodgingAffinity(member)}',
            () => setState(() {
              _companion = member;
              _lodgingMessage = null;
              _story = null;
            }),
            key: 'sail-lodging-${member.id}',
          ),
      ] else ...[
        Row(
          children: [
            _portrait(companion.id, progress.grade),
            Expanded(child: _line('${companion.name} · ${companion.role} · ${progress.grade}등급 · 호감도 ${c.engine.lodgingAffinity(companion)}')),
          ],
        ),
        _line('오늘 남은 대화 ${2 - c.engine.lodgingConversations(companion.id, c.now())}회'),
        ..._companionStats(companion, progress),
        _button('동료 목록', () => setState(() => _companion = null), key: 'sail-lodging-companions'),
        if (_lodgingMessage != null)
          Semantics(liveRegion: true, child: _line(_lodgingMessage!)),
        if (_story != null) _line(_story!),
        for (var i = 0; i < companion.stories.length; i++)
          _button(
            '${companion.stories[i].$1}${c.engine.lodgingStoryRead(companion.id, i) ? ' · 다시 듣기' : ''}',
            () {
              final first = c.readLodgingStory(companion.id, i);
              setState(() {
                if (first == null) {
                  _lodgingMessage = '지금은 더 이야기할 수 없어요. 다음 날 다시 찾아와 주세요.';
                } else {
                  _story = companion.stories[i].$2;
                  _lodgingMessage = first ? '처음 들은 이야기 · 호감도 +1' : '다시 들은 이야기 · 호감도 유지';
                }
              });
            },
            key: 'sail-lodging-story-$i',
          ),
      ],
    ];
  }

  /// 동료 목록 한 줄: 고용 여부와 현재 능력치.
  String _rosterStatus(SailCompanion member) {
    final perk = sailCompanionPerk(member.id);
    final p = _progress(member);
    if (perk == null) return '${p.grade}등급';
    return c.engine.companionHired(member.id)
        ? '${p.grade}등급 · ${perk.statName} ${p.stat}'
        : '미고용(C등급 고용 가능)';
  }

  /// 동료 능력치 카드: 기본 능력치 + 학습 S 보너스 = 현재 능력치, 적용 중인 효과, C등급 고용 버튼.
  List<Widget> _companionStats(SailCompanion companion, SailCompanionProgress progress) {
    final perk = sailCompanionPerk(companion.id);
    if (perk == null) return const [];
    final hired = c.engine.companionHired(companion.id);
    final stat = progress.stat;
    final effect = SailCrewPerks.effectOf(companion.id, stat);
    final bonus = progress.studyBonus;
    final nextGrade = bonus < 4 ? ('B', 4 - bonus) : (bonus < 8 ? ('A', 8 - bonus) : null);
    return [
      Text(
        '${perk.statName}: 기본 $kSailCompanionBaseStat + 학습 S 보너스 +$bonus = 현재 $stat',
        key: ValueKey('sail-companion-stat-${companion.id}'),
        style: kSailBody.copyWith(fontWeight: FontWeight.w800, color: SailColors.gold),
      ),
      _line('연결 과목: ${perk.subject} S등급 ${progress.sCount}개 · S 1개마다 +1(최대 +$kSailCompanionStudyCap)'),
      if (nextGrade != null) _line('${nextGrade.$1}등급 외형까지 S등급 ${nextGrade.$2}개 더'),
      if (hired)
        Text(
          '적용 중인 효과: $effect',
          key: ValueKey('sail-companion-effect-${companion.id}'),
          style: kSailBody.copyWith(color: SailColors.good, fontWeight: FontWeight.w800),
        )
      else ...[
        _line('고용하면: $effect (능력치 1점당 ${perk.perPoint})'),
        _button(
          'C등급으로 고용 · ${sailFmt(kSailCompanionHireCost)}두캇',
          c.state.gold < kSailCompanionHireCost
              ? null
              : () {
                  final err = c.hireCompanion(companion.id);
                  setState(() => _lodgingMessage = err ?? '${companion.name}과(와) 함께하게 됐어요! 이제 ${perk.statName} 효과가 실제 거래·항해에 적용돼요.');
                },
          key: 'sail-hire-companion-${companion.id}',
          icon: Icons.handshake_outlined,
        ),
      ],
      if (companion.id == 'secretary')
        _line('바이올렛 정보 품질: C 소문 할인 · B 신선도·가격 범위 · A 뉴스·분쟁 선행 확인. 국어·영어 읽기·정보 해석으로 자라요.'),
      if (hired && c.engine.variableUnlocked(SailVariable.fatigue))
        _line(
          (c.state.companionFatigue[companion.id] ?? 0) > 0
              ? '피로도 ${c.state.companionFatigue[companion.id]!.round()} · 유효 능력치 ${c.engine.companionEffectiveStat(companion.id).toStringAsFixed(1)}. 정박·숙소 휴식으로 정상 성능까지 회복해요.'
              : '피로도 0 · 정상 컨디션이에요.',
          color: SailColors.textDim,
        ),
      _line('고용하지 않아도 매매·출항은 그대로 할 수 있어요. 공부하면 동료 능력치가 올라가요.', color: SailColors.textDim),
    ];
  }

  Widget _line(String text, {Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Text(
      text,
      style: kSailBody.copyWith(color: color ?? SailColors.text),
    ),
  );

  Widget _button(
    String label,
    VoidCallback? onPressed, {
    String? key,
    IconData? icon,
  }) => SailHoloButton(
    key: key == null ? null : ValueKey(key),
    label: label,
    icon: icon,
    onPressed: onPressed,
    dense: true,
    tapSound: true,
  );

  /// 마을 상인·행인 말풍선(Patch 4A). 마을을 오가는 짧은 반응이라
  /// 이 목록에만 띄우고, 확대 초상화 대화(숙소 동료 이야기)나
  /// 상점 초상화와는 함께 보여 주지 않아요.
  List<Widget> _townSignals() {
    final signals = c.engine.townSignals(_port, c.now());
    if (signals.isEmpty) return const [];
    final brief = c.engine.governmentBrief(_port, c.now());
    return [
      const SizedBox(height: 6),
      for (final sig in signals)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              key: ValueKey('sail-town-signal-${sig.speaker}'),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0x2243E0FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SailColors.holoDim),
              ),
              child: Text(
                '${sig.speaker}: “${sig.text}”'
                ' · 신뢰도 ${(sig.reliability * 100).round()}%',
                style: kSailBody.copyWith(fontSize: 12.5),
              ),
            ),
          ),
        ),
      if (brief.isNotEmpty)
        _line(brief, color: SailColors.gold),
    ];
  }

  List<Widget> _town() => [
    SailCrewLine(
      beat: sailCrewBeat(
        c.state.merchantOrders.values.any((n) => n > 0)
            ? SailCrewCue.townReturn
            : SailCrewCue.townFirstVisit,
        encounter: c.state.merchantOrders.values.fold(0, (sum, n) => sum + n),
      ),
    ),
    _line('상점마다 물건과 단골 신뢰도가 달라요.'),
    ..._townSignals(),
    const SizedBox(height: 10),
    for (final shop in sailLisbonShops)
      _button(
        '${shop.name} · ${shop.merchant}',
        () {
          _shop = shop;
          _cart.clear();
          _go(_TownPage.shop);
        },
        key: 'sail-town-shop-${shop.id}',
        icon: Icons.storefront_rounded,
      ),
    _button(
      '서점',
      () => _go(_TownPage.books),
      key: 'sail-town-books',
      icon: Icons.menu_book_rounded,
    ),
    _button(
      '창고 · 소지품',
      () => _go(_TownPage.warehouse),
      key: 'sail-town-inventory',
      icon: Icons.inventory_2_outlined,
    ),
    _button(
      '숙소',
      () => _go(_TownPage.lodging),
      key: 'sail-town-lodging',
      icon: Icons.bed_outlined,
    ),
  ];

  List<Widget> _books() {
    final owned = c.state.townBooks;
    final cargo = (c.state.warehouses[_port] ?? {}).entries.where(
      (e) => e.value.qty > 0,
    );
    final book = _book;
    if (book != null)
      return [
        _button(
          '목록으로',
          () => setState(() {
            _book = null;
            _message = null;
          }),
          icon: Icons.arrow_back,
        ),
        _line('《${book.title}》', color: SailColors.gold),
        if (!owned.contains(book.id)) ...[
          _line(book.preview),
          _line('미리 읽기: ${book.sections.first}'),
          _button(
            book.price == 0 ? '무료로 받기' : '구매 · ${book.price}두캇',
            () {
              final r = c.buyTownBook(book.id);
              setState(() => _message = r);
            },
            key: 'sail-book-buy-${book.id}',
            icon: Icons.shopping_bag_outlined,
          ),
        ] else ...[
          for (final section in book.sections) ...[
            _line(section),
            const SizedBox(height: 6),
          ],
          _line('자료: ${book.source}', color: SailColors.textDim),
        ],
      ];
    return [
      if (_page == _TownPage.books) _line('입문서는 무료예요. 미리 읽고 고른 책은 창고에 보관돼요.'),
      if (_page == _TownPage.warehouse) ...[
        _line('${sailPort(_port).name} 화물 창고', color: SailColors.gold),
        if (cargo.isEmpty) _line('보관 중인 화물이 없어요.'),
        for (final item in cargo)
          _line('${sailGood(item.key).name} ${item.value.qty}상자'),
        const Divider(color: SailColors.holoDim),
        _line('소지품 · 책', color: SailColors.gold),
        if (owned.isEmpty) _line('아직 소지품에 책이 없어요.'),
      ],
      for (final b in sailTownBooks)
        if (_page == _TownPage.books || owned.contains(b.id))
          ListTile(
            key: ValueKey('sail-book-${b.id}'),
            contentPadding: EdgeInsets.zero,
            title: Text(b.title, style: kSailBody),
            subtitle: Text(
              owned.contains(b.id)
                  ? '소지품에 있음 · 읽기'
                  : '${b.price == 0 ? '무료' : '${b.price}두캇'} · ${b.preview}',
              style: kSailDim,
            ),
            trailing: const Icon(Icons.chevron_right, color: SailColors.holo),
            onTap: () {
              c.sound?.play(SailSfx.tap);
              setState(() {
                _book = b;
                _message = null;
              });
            },
          ),
    ];
  }

  Widget _store(SailTownShop shop, double width) {
    final base = c.engine.previewTownCart(_port, shop.id, _cart, c.now());
    final goods = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _line(
          '${shop.merchant} · 단골 신뢰도 ${c.state.merchantTrust[shop.id] ?? 0}',
          color: SailColors.gold,
        ),
        Row(
          children: [
            Image.asset(
              sailCompanionPortrait(
                shop.id == 'lisbon_grocery' ? 'negotiator' : 'sailor',
                'C',
              ),
              width: 32,
              height: 44,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
            Expanded(child: _line(shop.id == 'lisbon_grocery'
                ? '“향신료는 산지부터 물어보세요. 같은 냄새를 내는 물건도 바다를 건너온 길은 다르거든요.”'
                : '“천은 가볍지만 도자기는 다르죠. 어디까지 실어 갈지 먼저 말씀해 보세요.”')),
          ],
        ),
        for (final id in shop.goods)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: SailGlass(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _line(
                    '${sailGood(id).name} · 상자당 ${c.engine.quote(_port, id, c.now()).buy ?? '미확인'}두캇',
                  ),
                  Wrap(
                    spacing: 7,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _button(
                        '−',
                        (_cart[id] ?? 0) == 0 ? null : () => _qty(id, -1),
                        key: 'sail-town-minus-$id',
                      ),
                      Text('${_cart[id] ?? 0}', style: kSailBody),
                      _button(
                        '+',
                        (_cart[id] ?? 0) == 50 ? null : () => _qty(id, 1),
                        key: 'sail-town-plus-$id',
                      ),
                      _button(
                        '시세 보기',
                        () => showDialog<void>(
                          context: context,
                          builder: (_) =>
                              _TownPriceDialog(c: c, port: _port, good: id),
                        ),
                        key: 'sail-town-price-$id',
                        icon: Icons.show_chart,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
    final basket = SailGlass(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _line('장바구니 · ${base.boxes}상자', color: SailColors.gold),
          if (_cart.isEmpty) _line('넣은 상품이 없어요.'),
          if (_cart.isNotEmpty) ...[
            SailCrewLine(
              compact: true,
              beat: sailCrewBeat(SailCrewCue.cartCheck,
                  encounter: c.state.merchantOrders[shop.id] ?? 0),
            ),
            _line(sailTownCartCaption(_cart)),
            _line('현재 매입 합계 ${sailFmt(base.paid)}두캇'),
          ],
          _button(
            '결제 확인',
            _cart.isEmpty ? null : () => _checkout(shop),
            key: 'sail-town-checkout',
            icon: Icons.shopping_cart_checkout,
          ),
        ],
      ),
    );
    return width >= 650
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: goods),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: basket),
            ],
          )
        : goods;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      final title = switch (_page) {
        _TownPage.town => '리스본 부두 마을',
        _TownPage.books => '리스본 서점',
        _TownPage.warehouse => '창고 · 소지품',
        _TownPage.shop => _shop!.name,
        _TownPage.lodging => '리스본 숙소',
      };
      final size = MediaQuery.sizeOf(context);
      final compactCart = _page == _TownPage.shop && size.width < 698
          ? c.engine.previewTownCart(_port, _shop!.id, _cart, c.now())
          : null;
      return Dialog(
        backgroundColor: SailColors.ink,
        insetPadding: const EdgeInsets.all(12),
        child: SizedBox(
          width: math.min(820, size.width - 24),
          height: math.min(610, size.height * .83),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Column(
              children: [
                Row(
                  children: [
                    if (_page != _TownPage.town && !widget.warehouse)
                      IconButton(
                        tooltip: '마을로',
                        onPressed: () => _go(_TownPage.town),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: SailColors.holo,
                        ),
                      ),
                    Expanded(
                      child: Text(
                        title,
                        style: kSailTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      tooltip: '닫기',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: SailColors.holo),
                    ),
                  ],
                ),
                if (_page != _TownPage.warehouse)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _line(
                      '보유 ${sailFmt(c.state.gold)}두캇',
                      color: SailColors.gold,
                    ),
                  ),
                if (_message case final r?)
                  Semantics(
                    liveRegion: true,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _line(
                        r.ok && _page == _TownPage.shop
                            ? '${r.message} · ${r.total}두캇 · 상인 신뢰도 +${r.trustGain}'
                            : r.message,
                        color: r.ok ? SailColors.good : SailColors.warn,
                      ),
                    ),
                  ),
                const SizedBox(height: 5),
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, box) => ListView(
                      key: ValueKey(
                        'town-page-${_page.name}-${_book?.id ?? ''}',
                      ),
                      children: switch (_page) {
                        _TownPage.town => _town(),
                        _TownPage.books || _TownPage.warehouse => _books(),
                        _TownPage.shop => [_store(_shop!, box.maxWidth)],
                        _TownPage.lodging => _lodging(),
                      },
                    ),
                  ),
                ),
                if (compactCart != null)
                  SizedBox(
                    width: double.infinity,
                    child: _button(
                      '장바구니 ${compactCart.boxes}상자 · ${sailFmt(compactCart.paid)}두캇',
                      _cart.isEmpty ? null : () => _checkout(_shop!),
                      key: 'sail-town-checkout',
                      icon: Icons.shopping_cart_checkout,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _CheckoutDialog extends StatefulWidget {
  const _CheckoutDialog({
    required this.c,
    required this.port,
    required this.shop,
    required this.items,
    required this.question,
    required this.order,
  });
  final SailController c;
  final String port;
  final SailTownShop shop;
  final Map<String, int> items;
  final SailTownQuestion? question;
  final int order;

  @override
  State<_CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<_CheckoutDialog> {
  int? get _lockedChoice => widget.c.state.merchantAnswers[widget.shop.id];
  bool get _answered => _lockedChoice != null;
  int? get _answer => _lockedChoice == -1 ? null : _lockedChoice;

  void _choose(int? answer) {
    if (widget.c.portId != widget.port) return;
    if (widget.c.lockTownAnswer(widget.shop.id, widget.order, answer)) {
      setState(() {});
    }
  }

  bool _askedCompanion = false;
  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final correct = q != null && _answer == q.correct;
    final price = widget.c.engine.previewTownCart(
      widget.port,
      widget.shop.id,
      widget.items,
      widget.c.now(),
      earnedDiscount: correct,
    );
    return AlertDialog(
      backgroundColor: SailColors.ink,
      scrollable: true,
      insetPadding: const EdgeInsets.all(12),
      title: Text('${widget.shop.merchant}와 거래', style: kSailTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(sailTownCartCaption(widget.items), style: kSailDim),
          const SizedBox(height: 8),
          if (q != null && !_answered) ...[
            Text(q.prompt, style: kSailBody),
            if (widget.c.engine.lodgingHelpActive(widget.c.now())) ...[
              if (_askedCompanion)
                Text(q.hint, style: kSailDim)
              else
                TextButton(
                  key: const ValueKey('sail-town-companion-hint'),
                  onPressed: () => setState(() => _askedCompanion = true),
                  child: const Text('동료에게 힌트 듣기', style: TextStyle(color: SailColors.holo)),
                ),
            ],
            for (var i = 0; i < q.options.length; i++)
              ListTile(
                key: ValueKey('sail-town-answer-$i'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('${i + 1}. ${q.options[i]}', style: kSailBody),
                onTap: () => _choose(i),
              ),
            TextButton(
              key: const ValueKey('sail-town-question-skip'),
              onPressed: () => _choose(null),
              child: const Text(
                '답하지 않고 계속',
                style: TextStyle(color: SailColors.holo),
              ),
            ),
          ] else ...[
            if (correct)
              const Text('“야, 믿을 만한 친구구만! 오늘은 좀 깎아 주지.”', style: kSailBody)
            else if (_answer != null)
              const Text(
                '“그 이야기는 다음에 또 하지.” 원래 가격으로 거래할 수 있어요.',
                style: kSailBody,
              ),
            if (correct)
              Text(
                '${price.subtotal} → ${price.paid}두캇 · 정답 할인 10%',
                style: kSailBody,
              ),
            if (_answered)
              const Text('이번 거래의 답변이 기록됐어요. 창을 다시 열어도 바뀌지 않아요.', style: kSailDim),
            if (price.error != null)
              Text(
                price.error!,
                style: const TextStyle(color: SailColors.warn),
              ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소', style: TextStyle(color: SailColors.holo)),
        ),
        if (q == null || _answered)
          SailHoloButton(
            key: const ValueKey('sail-town-pay'),
            label: '${price.paid}두캇 지불',
            dense: true,
            onPressed: price.error != null
                ? null
                : () => Navigator.pop(context, (
                    answer: _answer,
                    paid: price.paid,
                  )),
          ),
      ],
    );
  }
}

class _TownPriceDialog extends StatefulWidget {
  const _TownPriceDialog({
    required this.c,
    required this.port,
    required this.good,
  });
  final SailController c;
  final String port, good;
  @override
  State<_TownPriceDialog> createState() => _TownPriceDialogState();
}

class _TownPriceDialogState extends State<_TownPriceDialog> {
  String? _destination;
  int? _example;

  @override
  Widget build(BuildContext context) {
    final e = widget.c.engine, now = widget.c.now();
    final quote = e.quote(widget.port, widget.good, now);
    final news = e.newsAt(now);
    final affected =
        news != null && news.priceFactor(widget.port, widget.good) != 1;
    final parts = quote.parts;
    final goodName = sailGood(widget.good).name;
    final actual = parts == null
        ? null
        : sailCurveFor(
            goodId: widget.good,
            goodName: goodName,
            portName: sailPort(widget.port).name,
            role: quote.role,
            season: e.seasonAt(now),
            parts: parts,
            news: news,
            pressure: e.state
                .cell(widget.port, widget.good)
                .pressureAt(e.dayAt(now)),
          );
    final shown = _example == null
        ? actual
        : SailCurveModel(
            p0: parts?.raw ?? 40,
            goodName: goodName,
            factors: [
              SailCurveFactor(
                source: '학습 예시',
                side: _example == 1
                    ? SailCurveSide.demand
                    : SailCurveSide.supply,
                mul: _example == 1
                    ? 1.25
                    : _example == 2
                    ? 1.20
                    : 1.30,
                text: switch (_example) {
                  1 => '축제로 사려는 사람이 늘어 수요 곡선이 오른쪽으로 가요.',
                  2 => '약탈로 들어오는 화물이 줄어 이 항구의 공급 곡선이 왼쪽으로 가요.',
                  _ => '가뭄으로 수확이 줄어 공급 곡선이 왼쪽으로 가요.',
                },
              ),
            ],
          );
    final dest = _destination;
    final other = dest == null ? null : e.quote(dest, widget.good, now);
    final estimate = dest == null
        ? null
        : e.compareTownPrice(widget.port, dest, widget.good, now);
    final destNews =
        dest == null || news == null || news.priceFactor(dest, widget.good) == 1
        ? null
        : news;
    return AlertDialog(
      backgroundColor: SailColors.ink,
      scrollable: true,
      insetPadding: const EdgeInsets.all(12),
      title: Text(
        '${sailGood(widget.good).name} · 시세가 바뀐 이유',
        style: kSailTitle,
      ),
      content: SizedBox(
        width: 440,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('현재 매입가: ${quote.buy ?? '미확인'}두캇 / 상자', style: kSailBody),
            if (quote.seasonHint.isNotEmpty)
              Text(quote.seasonHint, style: kSailDim),
            if (quote.infoNote.isNotEmpty)
              Text(quote.infoNote, style: kSailDim),
            if (affected) Text(news.headline, style: kSailBody),
            if (quote.parts case final p?)
              Text(
                '산지·수요 기준 ${p.raw.round()} × 계절 ${p.season.toStringAsFixed(2)} × 소식 ${p.news.toStringAsFixed(2)} × 거래 압력 ${p.pressure.toStringAsFixed(2)} × 지역 상황 ${p.conflict.toStringAsFixed(2)}',
                style: kSailDim,
              ),
            Wrap(
              spacing: 5,
              runSpacing: 4,
              children: [
                for (final opt in <(String, int?)>[
                  ('현재', null),
                  ('가뭄 예시', 3),
                  ('약탈 예시', 2),
                  ('축제 예시', 1),
                ])
                  OutlinedButton(
                    onPressed: () => setState(() => _example = opt.$2),
                    child: Text(
                      opt.$1,
                      style: const TextStyle(color: SailColors.holo),
                    ),
                  ),
              ],
            ),
            if (_example != null)
              const Text('학습 예시이며 오늘 시세를 바꾸지 않아요.', style: kSailDim),
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text('세로축 가격 · 가로축 거래량', style: kSailDim),
            ),
            if (shown != null)
              SizedBox(
                height: 128,
                width: double.infinity,
                child: CustomPaint(painter: _MarketCurves(shown)),
              ),
            const Text(
              '하늘색: 수요 · 금색: 공급 · 점선: 변하기 전 · 실제 거래량은 아님',
              style: kSailDim,
            ),
            if (shown != null) ...[
              for (final note in shown.explain) Text(note, style: kSailBody),
            ] else
              const Text('실시간 시세를 알 수 없어 현재 곡선을 표시하지 않아요.', style: kSailDim),
            const Divider(color: SailColors.holoDim),
            const Text('비교할 도착 항구', style: kSailBody),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final port in sailNeighbors(widget.port))
                  OutlinedButton(
                    onPressed: () => setState(() => _destination = port),
                    child: Text(
                      sailPort(port).name,
                      style: const TextStyle(color: SailColors.holo),
                    ),
                  ),
              ],
            ),
            if (dest != null && other != null)
              Text(
                other.sell == null
                    ? '${sailPort(dest).name} 시세 미확인 · 세계지도에서 소문을 살 수 있어요.'
                    : '${sailPort(dest).name} 판매가 ${other.sell}두캇 / 상자 · ${other.known ? '현재 시세' : (other.infoAgeDays == null ? '소문 시세 · 신선도는 Lv2부터' : '${other.infoAgeDays!.floor()}일 전 소문')}',
                style: kSailBody,
              ),
            if (other?.sell != null && quote.buy != null)
              Text(
                '상자당 가격 차이 ${sailSigned(other!.sell! - quote.buy!)}두캇 (운송비·관세 전). 순이익은 출항 계획의 예상 정산서에서 확인해요.',
                style: kSailDim,
              ),
            if (estimate != null && estimate.revenueKnown) ...[
              Text(
                '이 상품 1상자만 운송할 때 예상 순이익: ${sailSigned(estimate.ledger.net)}두캇',
                style: kSailBody,
              ),
              Text(
                '항해 비용 ${sailFmt(estimate.ledger.totalCost - estimate.ledger.costOf('cargo'))}두캇 · 첫 해로·첫 정박선·최소 선원 기준. 합짐을 실으면 달라져요.',
                style: kSailDim,
              ),
            ],
            if (destNews != null)
              Text(
                '이 소식은 약 ${(destNews.endDay - e.dayAt(now)).ceil()}일 뒤 끝나요. 도착할 때 가격은 달라질 수 있어요.',
                style: kSailDim,
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('닫기', style: TextStyle(color: SailColors.holo)),
        ),
      ],
    );
  }
}

class _MarketCurves extends CustomPainter {
  const _MarketCurves(this.model);
  final SailCurveModel model;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 30 || size.height < 30) return;
    final plot = Rect.fromLTWH(16, 8, size.width - 26, size.height - 22);
    final qm = model.qMax, pm = model.pMax;
    Offset p(double q, double price) => Offset(
      plot.left + q / qm * plot.width,
      plot.bottom - price / pm * plot.height,
    );
    final axes = Paint()
      ..color = SailColors.textDim
      ..strokeWidth = 1;
    canvas.drawLine(plot.bottomLeft, plot.bottomRight, axes);
    canvas.drawLine(plot.bottomLeft, plot.topLeft, axes);
    canvas.save();
    canvas.clipRect(plot);
    void curve(double Function(double) y, Color color, {bool dashed = false}) {
      final a = p(0, y(0)), b = p(qm, y(qm));
      final stroke = Paint()
        ..color = dashed ? color.withValues(alpha: .65) : color
        ..strokeWidth = dashed ? 1.4 : 2.5;
      if (!dashed) {
        canvas.drawLine(a, b, stroke);
        return;
      }
      final v = b - a;
      for (double i = 0; i < v.distance; i += 9) {
        canvas.drawLine(
          a + v * (i / v.distance),
          a + v * (math.min(i + 5, v.distance) / v.distance),
          stroke,
        );
      }
    }

    if (model.demandMoved)
      curve(
        (q) => model.demandAt(q, shifted: false),
        SailColors.holo,
        dashed: true,
      );
    if (model.supplyMoved)
      curve(
        (q) => model.supplyAt(q, shifted: false),
        SailColors.gold,
        dashed: true,
      );
    curve(model.demandAt, SailColors.holo);
    curve(model.supplyAt, SailColors.gold);
    canvas.drawCircle(
      p(model.q1, model.p1),
      4,
      Paint()..color = SailColors.text,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MarketCurves old) => old.model != model;
}
