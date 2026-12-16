import 'package:flutter/material.dart';

import 'castaway_beach_preview.dart';
import 'castaway_salt_stage.dart';
import 'castaway_script.dart';
import 'castaway_speech_frame.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('엘리아 표류기 · 개발 미리보기'),
        actions: [
          IconButton(
            key: const ValueKey('castaway-beach-open'),
            tooltip: '해변 이동 시험',
            icon: const Icon(Icons.explore_outlined),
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
      backgroundColor: const Color(0xffedf5f2),
      body: SafeArea(
        child: FutureBuilder<Map<String, CastawayScene>>(
          future: _script,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              final error = snapshot.error;
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text('대본을 불러오지 못했어요.'),
                  if (error is FormatException) Text(error.message),
                ],
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final scene = snapshot.requireData[_id]!;
            final current = scene.lines[_line];
            final isLast = _line == scene.lines.length - 1;
            final hasObservation = CastawaySaltStage.hasObservation(_id);
            final inlineNext =
                !isLast && !current.usesBubble && !hasObservation;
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
            final content = ListView(
              key: ValueKey('castaway-story-$_id'),
              padding: const EdgeInsets.all(18),
              children: [
                Text(
                  scene.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  '엘리아 호감도 $_affinity',
                  key: const ValueKey('castaway-affinity'),
                ),
                const SizedBox(height: 12),
                if (_saltCollected)
                  const Text(
                    '소금 한 꼬집 획득 (게임 속 미리보기)',
                    key: ValueKey('castaway-salt-reward'),
                  ),
                if (_done)
                  const Text('소금까지의 개발 미리보기를 마쳤어요.')
                else ...[
                  CastawaySpeechFrame(
                    line: current,
                    sceneId: _id,
                    onInlineNext: inlineNext
                        ? () => setState(() => _line++)
                        : null,
                  ),
                  if (hasObservation) ...[
                    const SizedBox(height: 8),
                    CastawaySaltStage(sceneId: _id),
                  ],
                  if (!hasObservation) ...[
                    const SizedBox(height: 12),
                    ...actions,
                  ],
                ],
              ],
            );
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 660),
                child: hasObservation && !_done
                    ? Column(
                        children: [
                          Expanded(child: content),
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
          },
        ),
      ),
    );
  }
}
