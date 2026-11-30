import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';

const _sampleEnglish =
    'Hello. This is a sample sentence for checking the voice.';
const _sampleKorean = '안녕하세요. 목소리 확인을 위한 예시 문장입니다.';

const _preferredLocaleKeys = <String>['en-us', 'en-gb', 'ko-kr'];

/// 개발자 계정 전용. 기기의 TTS 목소리를 목록으로 듣고, 이름·locale을 확인할 수 있다.
/// 여기서 고른 목소리는 앱 기본 음성에 적용하지 않는다.
class DeveloperTtsVoicesScreen extends ConsumerStatefulWidget {
  const DeveloperTtsVoicesScreen({super.key});

  @override
  ConsumerState<DeveloperTtsVoicesScreen> createState() =>
      _DeveloperTtsVoicesScreenState();
}

class _DeveloperTtsVoicesScreenState
    extends ConsumerState<DeveloperTtsVoicesScreen> {
  final _tts = FlutterTts();
  final _searchCtrl = TextEditingController();
  final _textCtrl = TextEditingController(text: _sampleEnglish);

  var _ready = false;
  var _loading = true;
  var _speaking = false;
  String? _error;
  String? _filterLocaleKey;
  double _rate = 0.45;
  double _pitch = 1.0;
  _TtsVoice? _selected;
  _TtsVoice? _defaultVoice;
  List<_TtsVoice> _voices = const [];

  @override
  void initState() {
    super.initState();
    _initAndLoad();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _textCtrl.dispose();
    _tts.stop();
    super.dispose();
  }

  Future<void> _initAndLoad() async {
    await _initTts();
    await _loadVoices();
  }

  Future<void> _initTts() async {
    try {
      await _tts.awaitSpeakCompletion(true);
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _tts.setSharedInstance(true);
        await _tts.setIosAudioCategory(
          IosTextToSpeechAudioCategory.playback,
          const [IosTextToSpeechAudioCategoryOptions.duckOthers],
          IosTextToSpeechAudioMode.spokenAudio,
        );
      }
      await _tts.setVolume(1.0);
      await _tts.setSpeechRate(_rate);
      await _tts.setPitch(_pitch);
      _tts.setStartHandler(() {
        if (mounted) setState(() => _speaking = true);
      });
      _tts.setCompletionHandler(() {
        if (mounted) setState(() => _speaking = false);
      });
      _tts.setCancelHandler(() {
        if (mounted) setState(() => _speaking = false);
      });
      _tts.setErrorHandler((_) {
        if (mounted) setState(() => _speaking = false);
      });
      _ready = true;
    } catch (e) {
      debugPrint('DeveloperTtsVoicesScreen init: $e');
    }
  }

  Future<void> _loadVoices() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (!_ready) await _initTts();
      final raw = await _tts.getVoices;
      _TtsVoice? defaultVoice;
      try {
        defaultVoice = _parseOneVoice(await _tts.getDefaultVoice);
      } catch (_) {
        defaultVoice = null;
      }
      if (!mounted) return;
      final voices = _parseVoices(raw);
      setState(() {
        _voices = voices;
        _defaultVoice = defaultVoice;
        _loading = false;
        if (_selected != null) {
          final current = _selected!;
          _TtsVoice? match;
          for (final v in voices) {
            if (v.name == current.name && v.locale == current.locale) {
              match = v;
              break;
            }
          }
          _selected = match ?? current;
        }
      });
    } catch (e) {
      debugPrint('DeveloperTtsVoicesScreen voices: $e');
      if (!mounted) return;
      setState(() {
        _error = '목소리 목록을 불러오지 못했어요.';
        _loading = false;
      });
    }
  }

  List<_TtsVoice> get _filtered {
    final query = _searchCtrl.text.trim().toLowerCase();
    return _voices
        .where((v) {
          if (_filterLocaleKey != null && v.localeKey != _filterLocaleKey) {
            return false;
          }
          if (query.isEmpty) return true;
          return v.name.toLowerCase().contains(query) ||
              v.locale.toLowerCase().contains(query) ||
              v.prettyLocale.toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  Map<String, int> get _counts {
    final map = <String, int>{};
    for (final v in _voices) {
      map[v.localeKey] = (map[v.localeKey] ?? 0) + 1;
    }
    return map;
  }

  List<String> get _localeChipKeys {
    final rest =
        _counts.keys.where((k) => !_preferredLocaleKeys.contains(k)).toList()
          ..sort();
    return [..._preferredLocaleKeys, ...rest];
  }

  Future<void> _selectAndSpeak(_TtsVoice voice) async {
    setState(() => _selected = voice);
    await _speak(voice);
  }

  Future<void> _speak(_TtsVoice? voice) async {
    final text = _textCtrl.text.trim();
    if (voice == null || text.isEmpty) return;
    if (!_ready) await _initTts();
    if (!_ready) return;
    try {
      await _tts.stop();
      await _tts.setSpeechRate(_rate);
      await _tts.setPitch(_pitch);
      await _tts.setVoice(voice.voiceMap);
      await _tts.speak(text);
    } catch (e) {
      debugPrint('DeveloperTtsVoicesScreen speak: $e');
      if (!mounted) return;
      setState(() => _speaking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('재생에 실패했어요. 다른 목소리를 시도해 보세요.')),
      );
    }
  }

  Future<void> _stop() async {
    await _tts.stop();
    if (mounted) setState(() => _speaking = false);
  }

  Future<void> _copySelected() async {
    final voice = _selected;
    if (voice == null) return;
    await Clipboard.setData(ClipboardData(text: voice.copyText));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('이름과 locale을 복사했어요.')));
  }

  void _fillSample(String text) {
    _textCtrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(googleAccountProvider);
    final allowed = AdminConfig.isAdminEmail(account?.email);

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('관리자 · TTS 목소리 확인'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                Navigator.of(context).maybePop();
              }
            },
          ),
          actions: [
            if (allowed)
              IconButton(
                tooltip: '다시 불러오기',
                icon: const Icon(Icons.refresh),
                onPressed: _loading ? null : _loadVoices,
              ),
          ],
        ),
        body: SafeArea(
          child: !allowed
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      '이 창은 개발자 Google 계정으로만 열 수 있습니다.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                )
              : _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 11, child: _buildListPane()),
        const VerticalDivider(width: 1, color: Colors.white24),
        Expanded(flex: 9, child: _buildTestPane()),
      ],
    );
  }

  Widget _buildListPane() {
    final filtered = _filtered;
    final counts = _counts;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _loading ? '목소리를 불러오는 중…' : '전체 ${_voices.length}개',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          if (_defaultVoice != null) ...[
            const SizedBox(height: 2),
            Text(
              '기기 기본: ${_defaultVoice!.name} (${_defaultVoice!.prettyLocale})',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            _countSummary(counts),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: const InputDecoration(
              isDense: true,
              labelText: '검색 (이름·locale)',
              labelStyle: TextStyle(color: Colors.white54, fontSize: 12),
              prefixIcon: Icon(Icons.search, size: 18, color: Colors.white54),
              prefixIconConstraints: BoxConstraints(
                minWidth: 32,
                minHeight: 32,
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _LocaleChip(
                  label: '전체 ${_voices.length}',
                  selected: _filterLocaleKey == null,
                  onSelected: () => setState(() => _filterLocaleKey = null),
                ),
                const SizedBox(width: 6),
                for (final key in _localeChipKeys) ...[
                  _LocaleChip(
                    label:
                        '${_prettyLocaleKey(key, _voices)} ${counts[key] ?? 0}',
                    selected: _filterLocaleKey == key,
                    onSelected: () => setState(() => _filterLocaleKey = key),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(child: _buildVoiceList(filtered)),
        ],
      ),
    );
  }

  Widget _buildVoiceList(List<_TtsVoice> filtered) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 12),
              StarBurstButton(
                onPressed: _loadVoices,
                scale: ButtonScale.small,
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      );
    }
    if (filtered.isEmpty) {
      return const Center(
        child: Text(
          '조건에 맞는 목소리가 없어요.',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }
    return ListView.separated(
      itemCount: filtered.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 1, color: Colors.white12),
      itemBuilder: (context, i) {
        final v = filtered[i];
        final selected =
            _selected != null &&
            _selected!.name == v.name &&
            _selected!.locale == v.locale;
        final isDefault =
            _defaultVoice != null &&
            _defaultVoice!.name == v.name &&
            _defaultVoice!.locale == v.locale;
        final extras = <String>[
          v.prettyLocale,
          if (v.gender != null && v.gender!.isNotEmpty) v.gender!,
          if (v.quality != null && v.quality!.isNotEmpty) v.quality!,
          if (isDefault) '기본',
        ];
        return ListTile(
          dense: true,
          selected: selected,
          selectedTileColor: Colors.white.withValues(alpha: 0.08),
          title: Text(
            v.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
          subtitle: Text(
            extras.join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white60, fontSize: 11),
          ),
          trailing: selected && _speaking
              ? const Icon(Icons.volume_up, color: Colors.amberAccent, size: 18)
              : null,
          onTap: () => _selectAndSpeak(v),
        );
      },
    );
  }

  Widget _buildTestPane() {
    final selected = _selected;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('테스트', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: selected == null
                ? const Text(
                    '왼쪽 목록에서 목소리를 누르면 이 문장으로 재생됩니다.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        selected.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SelectableText(
                        selected.copyText,
                        style: const TextStyle(
                          color: Colors.amberAccent,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: StarBurstButton(
                          onPressed: _copySelected,
                          scale: ButtonScale.small,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          borderRadius: 16,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          child: const Text('이름·locale 복사'),
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              StarBurstButton(
                onPressed: () => _fillSample(_sampleEnglish),
                scale: ButtonScale.small,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                borderRadius: 16,
                backgroundColor: Colors.white.withValues(alpha: 0.08),
                child: const Text('영어 예문'),
              ),
              StarBurstButton(
                onPressed: () => _fillSample(_sampleKorean),
                scale: ButtonScale.small,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                borderRadius: 16,
                backgroundColor: Colors.white.withValues(alpha: 0.08),
                child: const Text('한국어 예문'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _textCtrl,
            minLines: 2,
            maxLines: 4,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.35,
            ),
            decoration: const InputDecoration(
              isDense: true,
              labelText: '테스트 문장',
              labelStyle: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          _SliderRow(
            label: '속도',
            value: _rate,
            min: 0.1,
            max: 1.0,
            onChanged: (v) => setState(() => _rate = v),
          ),
          _SliderRow(
            label: '음높이',
            value: _pitch,
            min: 0.5,
            max: 2.0,
            onChanged: (v) => setState(() => _pitch = v),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: StarBurstButton(
                  onPressed: selected == null || _textCtrl.text.trim().isEmpty
                      ? null
                      : () => _speak(selected),
                  scale: ButtonScale.small,
                  child: Text(_speaking ? '재생 중…' : '재생'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StarBurstButton(
                  onPressed: _speaking ? _stop : null,
                  scale: ButtonScale.small,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  child: const Text('정지'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            '여기서 고른 목소리는 아직 앱 기본 음성에 적용되지 않아요. '
            '이름과 locale을 복사해 두면 나중에 넣을 수 있어요.',
            style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 44,
          child: Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max).toDouble(),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 40,
          child: Text(
            value.toStringAsFixed(2),
            textAlign: TextAlign.right,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ),
      ],
    );
  }
}

class _LocaleChip extends StatelessWidget {
  const _LocaleChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      selected: selected,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      onSelected: (_) => onSelected(),
    );
  }
}

class _TtsVoice {
  const _TtsVoice({
    required this.name,
    required this.locale,
    this.gender,
    this.quality,
    this.identifier,
  });

  final String name;
  final String locale;
  final String? gender;
  final String? quality;
  final String? identifier;

  String get localeKey => _localeKey(locale);

  String get prettyLocale => _prettyLocale(locale);

  Map<String, String> get voiceMap {
    final map = <String, String>{'name': name, 'locale': locale};
    if (identifier != null && identifier!.isNotEmpty) {
      map['identifier'] = identifier!;
    }
    return map;
  }

  String get copyText {
    final id = identifier;
    if (id != null && id.isNotEmpty) {
      return '{"name":"$name","locale":"$locale","identifier":"$id"}';
    }
    return '{"name":"$name","locale":"$locale"}';
  }
}

List<_TtsVoice> _parseVoices(dynamic raw) {
  if (raw is! List) return const [];
  final out = <_TtsVoice>[];
  for (final item in raw) {
    final voice = _parseOneVoice(item);
    if (voice != null) out.add(voice);
  }
  out.sort((a, b) {
    final byLocale = a.localeKey.compareTo(b.localeKey);
    if (byLocale != 0) return byLocale;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return out;
}

_TtsVoice? _parseOneVoice(dynamic raw) {
  if (raw is! Map) return null;
  String? read(String key) {
    final value = raw[key];
    if (value == null) return null;
    final text = '$value'.trim();
    return text.isEmpty ? null : text;
  }

  final name = read('name');
  final locale = read('locale');
  if (name == null || locale == null) return null;
  return _TtsVoice(
    name: name,
    locale: locale,
    gender: read('gender'),
    quality: read('quality'),
    identifier: read('identifier'),
  );
}

String _localeKey(String raw) => raw.trim().replaceAll('_', '-').toLowerCase();

String _prettyLocale(String raw) {
  final parts = raw
      .trim()
      .replaceAll('_', '-')
      .split('-')
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return raw;
  if (parts.length == 1) return parts.first.toLowerCase();
  return '${parts.first.toLowerCase()}-'
      '${parts.skip(1).map((p) => p.toUpperCase()).join('-')}';
}

String _prettyLocaleKey(String key, List<_TtsVoice> voices) {
  for (final v in voices) {
    if (v.localeKey == key) return v.prettyLocale;
  }
  return _prettyLocale(key);
}

String _countSummary(Map<String, int> counts) {
  if (counts.isEmpty) return '이 기기에 등록된 목소리가 없어요.';
  final preferred = _preferredLocaleKeys.where(counts.containsKey);
  final rest =
      counts.keys.where((k) => !_preferredLocaleKeys.contains(k)).toList()
        ..sort((a, b) => (counts[b] ?? 0).compareTo(counts[a] ?? 0));
  return [
    ...preferred,
    ...rest,
  ].map((k) => '${_prettyLocale(k)} ${counts[k]}').join(' · ');
}
