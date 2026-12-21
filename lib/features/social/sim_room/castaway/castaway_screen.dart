import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'castaway_bag_inventory.dart';
import 'castaway_beach_preview.dart';
import 'castaway_salt_stage.dart';
import 'castaway_script.dart';
import 'castaway_speech_frame.dart';
import 'castaway_shore_backdrop.dart';
import 'castaway_storm_backdrop.dart';

class CastawayScreen extends StatefulWidget {
  const CastawayScreen({super.key});
  static const scriptAsset = 'assets/story/castaway/episode_01.txt';
  static const saltAsset = 'assets/story/castaway/episode_02_salt.txt';

  @override
  State<CastawayScreen> createState() => _CastawayScreenState();
}

class _CastawayScreenState extends State<CastawayScreen> {
  late final Future<Map<String, CastawayScene>> _script = _loadScript();

  Future<Map<String, CastawayScene>> _loadScript() async {
    final assets = DefaultAssetBundle.of(context);
    final text = await Future.wait([
      assets.loadString(CastawayScreen.scriptAsset),
      assets.loadString(CastawayScreen.saltAsset),
    ]);
    return {
      ...CastawayScript.parse(text[0]),
      ...CastawayScript.parse(
        text[1],
        requiredScenes: CastawayScript.saltChoiceKeys,
      ),
    };
  }

  String _id = 'storm';
  int _line = 0;
  int _affinity = 0;
  bool _done = false;
  bool _saltCollected = false;

  void _choose(String choice) {
    unawaited(HapticFeedback.selectionClick());
    if (_id == 'salt_finish') {
      setState(() => _done = true);
      return;
    }
    final alternate = choice == 'B';
    final next = switch (_id) {
      'storm' => alternate ? 'bag' : 'beach',
      'beach' => 'bag',
      'bag' => alternate ? 'shared' : 'drank',
      'drank' || 'shared' => 'names',
      'names' => 'creek',
      'creek' => 'apple',
      'apple' => alternate ? 'stick_apple' : 'owl_apple',
      'owl_apple' || 'stick_apple' => 'snatch',
      'snatch' => 'rest',
      'rest' => 'first_fish',
      'first_fish' => alternate ? 'fish_watch' : 'fish_wait',
      'fish_watch' || 'fish_wait' => 'fish_dinner',
      'fish_dinner' => 'salt_predict',
      'salt_predict' => alternate ? 'salt_rethink' : 'salt_setup',
      'salt_rethink' => 'salt_setup',
      'salt_setup' => 'salt_later',
      'salt_later' => 'salt_crystals',
      'salt_crystals' => 'salt_equal',
      'salt_equal' => CastawaySaltStage.canCollectAt(_id) ? 'salt_finish' : _id,
      _ => throw StateError('잘못된 장면: $_id'),
    };
    setState(() {
      if (alternate && (_id == 'bag' || _id == 'apple')) _affinity++;
      if (!_saltCollected &&
          _id == 'salt_equal' &&
          CastawaySaltStage.canCollectAt(_id)) {
        _saltCollected = true;
      }
      _id = next;
      _line = 0;
    });
  }

  Widget _roundButton({
    required Key key,
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: const Color(0xE6112D36),
      shape: const CircleBorder(side: BorderSide(color: Color(0xFF9BBCAE))),
      child: IconButton(
        key: key,
        tooltip: tooltip,
        color: const Color(0xFFFFF7DB),
        onPressed: onPressed,
        icon: Icon(icon),
      ),
    );
  }

  /// 선택지·가방 카드를 화면 가운데 팝업으로 띄운다(가로 화면에서도 스크롤 없이 보이게).
  Widget _popupOverlay({
    required CastawayScene scene,
    required bool showBag,
    required List<Widget> choices,
    Widget? nextButton,
  }) {
    return Positioned.fill(
      key: const ValueKey('castaway-popup'),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ModalBarrier(dismissible: false, color: Color(0x7308141C)),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    builder: (context, t, child) => Opacity(
                      opacity: t,
                      child: Transform.scale(
                        scale: 0.96 + 0.04 * t,
                        child: child,
                      ),
                    ),
                    child: Material(
                      color: const Color(0xF7FBF5E5),
                      elevation: 10,
                      shadowColor: const Color(0x66000000),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: const BorderSide(color: Color(0xffdfc58d)),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (showBag) ...[
                              const CastawayBagInventory(),
                              if (choices.isNotEmpty)
                                const SizedBox(height: 10),
                            ] else if (choices.isNotEmpty) ...[
                              Text(
                                scene.title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xff2a3c3e),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            if (nextButton != null)
                              Align(
                                alignment: Alignment.centerRight,
                                child: nextButton,
                              ),
                            if (choices.length == 2)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: choices[0]),
                                  const SizedBox(width: 8),
                                  Expanded(child: choices[1]),
                                ],
                              )
                            else
                              ...choices,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _choiceButtons(CastawayScene scene) => [
    for (final key in ['A', 'B'])
      if (scene.choices.containsKey(key))
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: FilledButton(
            key: ValueKey('castaway-choice-$key'),
            onPressed: () => _choose(key),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xff1f4a63),
              foregroundColor: const Color(0xfffff7db),
              minimumSize: const Size(68, 46),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: Text(scene.choices[key]!, textAlign: TextAlign.center),
          ),
        ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffedf5f2),
      body: Stack(
        fit: StackFit.expand,
        children: [
          FutureBuilder<Map<String, CastawayScene>>(
            future: _script,
            builder: (context, snapshot) => _buildStory(context, snapshot),
          ),
          // 상단바 대신 모서리에 떠 있는 최소 버튼만 둔다.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _roundButton(
                    key: const ValueKey('castaway-preview-back'),
                    tooltip: '나가기',
                    icon: Icons.arrow_back_rounded,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  _roundButton(
                    key: const ValueKey('castaway-beach-open'),
                    tooltip: '해변 이동 시험',
                    icon: Icons.explore_outlined,
                    onPressed: () async {
                      final script = await _script;
                      if (!context.mounted) return;
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CastawayBeachPreview(script: script),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStory(
    BuildContext context,
    AsyncSnapshot<Map<String, CastawayScene>> snapshot,
  ) {
    if (snapshot.hasError) {
      final error = snapshot.error;
      return SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('대본을 불러오지 못했어요.'),
            if (error is FormatException) Text(error.message),
          ],
        ),
      );
    }
    if (!snapshot.hasData) {
      return const Center(child: CircularProgressIndicator());
    }
    final scene = snapshot.requireData[_id]!;
    final current = scene.lines[_line];
    final isLast = _line == scene.lines.length - 1;
    final hasObservation = CastawaySaltStage.hasObservation(_id);
    final inlineNext = !isLast && !current.usesBubble && !hasObservation;
    final actions = <Widget>[
      if (!isLast && !inlineNext)
        FilledButton(
          onPressed: () => setState(() => _line++),
          child: Text(hasObservation ? '대사 계속' : '다음'),
        )
      else if (isLast)
        for (final key in ['A', 'B'])
          if (scene.choices.containsKey(key))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FilledButton(
                key: ValueKey('castaway-choice-$key'),
                onPressed: () => _choose(key),
                child: Text(scene.choices[key]!),
              ),
            ),
    ];
    final showChoices = isLast && !_done && scene.choices.isNotEmpty;
    final showBag = !_done && _id == 'bag' && _line >= 2;
    final popup = (showChoices || showBag) && !_done
        ? _popupOverlay(
            scene: scene,
            showBag: showBag,
            choices: showChoices ? _choiceButtons(scene) : const [],
            // 가방을 보는 동안 대사가 더 남아 있으면 팝업 안에서 넘긴다.
            nextButton: showBag && !showChoices && !isLast
                ? FilledButton(
                    key: const ValueKey('castaway-popup-next'),
                    onPressed: () => setState(() => _line++),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xff1f4a63),
                      foregroundColor: const Color(0xfffff7db),
                      minimumSize: const Size(68, 44),
                    ),
                    child: const Text('다음'),
                  )
                : null,
          )
        : null;

    Widget framed(Widget body) =>
        Stack(fit: StackFit.expand, children: [body, ?popup]);

    if (_id == 'storm') {
      return framed(
        Stack(
          fit: StackFit.expand,
          children: [
            const CastawayStormBackdrop(),
            Align(
              alignment: Alignment.bottomCenter,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                builder: (context, progress, child) => Opacity(
                  opacity: progress,
                  child: Transform.translate(
                    offset: Offset(0, (1 - progress) * 12),
                    child: child,
                  ),
                ),
                child: SingleChildScrollView(
                  key: const ValueKey('castaway-story-storm'),
                  padding: const EdgeInsets.all(14),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Material(
                      borderRadius: BorderRadius.circular(18),
                      color: const Color(0xed102635),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              scene.title,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              current.text,
                              style: const TextStyle(
                                color: Color(0xffedf5fb),
                                height: 1.4,
                              ),
                            ),
                            if (!showChoices) ...[
                              const SizedBox(height: 10),
                              ...actions,
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    final shore = CastawayShoreBackdrop.sceneIds.contains(_id);
    // 밝은 배경 위에서도 읽히도록 짙은 글자 + 밝은 테두리 그림자.
    const titleShadows = [
      Shadow(color: Color(0xe6ffffff), blurRadius: 6),
      Shadow(color: Color(0xb3ffffff), blurRadius: 2),
    ];
    final content = ListView(
      key: ValueKey('castaway-story-$_id'),
      padding: const EdgeInsets.fromLTRB(18, 58, 18, 18),
      children: [
        Text(
          scene.title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: const Color(0xff17313a),
            fontWeight: FontWeight.w800,
            shadows: titleShadows,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '엘리아 호감도 $_affinity',
          key: const ValueKey('castaway-affinity'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xff1f3d47),
            fontWeight: FontWeight.w700,
            shadows: titleShadows,
          ),
        ),
        const SizedBox(height: 8),
        if (_saltCollected)
          const Text(
            '소금 한 꼬집 획득 (게임 속 미리보기)',
            key: ValueKey('castaway-salt-reward'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xff1f3d47),
              fontWeight: FontWeight.w700,
              shadows: titleShadows,
            ),
          ),
        if (_done)
          const Text(
            '소금까지의 개발 미리보기를 마쳤어요.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xff17313a),
              fontWeight: FontWeight.w700,
              shadows: titleShadows,
            ),
          )
        else ...[
          CastawaySpeechFrame(
            line: current,
            sceneId: _id,
            onInlineNext: inlineNext && !showBag
                ? () => setState(() => _line++)
                : null,
          ),
          if (hasObservation) ...[
            const SizedBox(height: 8),
            CastawaySaltStage(sceneId: _id),
          ],
          if (!hasObservation &&
              !showChoices &&
              !showBag &&
              actions.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...actions,
          ],
        ],
      ],
    );
    final foreground = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 660),
        child: hasObservation && !_done
            ? Column(
                children: [
                  Expanded(child: content),
                  if (!showChoices)
                    Padding(
                      key: const ValueKey('castaway-observation-actions'),
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: actions,
                      ),
                    ),
                ],
              )
            : content,
      ),
    );
    return framed(
      shore
          ? Stack(
              fit: StackFit.expand,
              children: [const CastawayShoreBackdrop(), foreground],
            )
          : foreground,
    );
  }
}
