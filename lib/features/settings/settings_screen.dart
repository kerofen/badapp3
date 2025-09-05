import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/strings.dart';
import '../../services/preferences.dart';
import '../../services/asr_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final language = ref.watch(languageProvider);
    final defaultCountry = ref.watch(defaultCountryProvider);
    final refereeTextEnabled = ref.watch(refereeTextEnabledProvider);
    final ttsEnabled = ref.watch(ttsEnabledProvider);
    final asrEnabled = ref.watch(asrEnabledProvider);
    final intervalEnabled = ref.watch(intervalEnabledProvider);
    final keepScreenOn = ref.watch(keepScreenOnProvider);
    final asrService = ref.watch(asrServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.settings),
      ),
      body: ListView(
        children: [
          Card(
            margin: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    s.language,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(s.language),
                  subtitle: Text(language == 'ja' ? s.japanese : s.english),
                  trailing: SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'ja',
                        label: Text('日本語'),
                      ),
                      ButtonSegment(
                        value: 'en',
                        label: Text('English'),
                      ),
                    ],
                    selected: {language},
                    onSelectionChanged: (Set<String> selected) {
                      ref.read(languageProvider.notifier).setLanguage(selected.first);
                    },
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.flag),
                  title: Text(s.defaultCountry),
                  subtitle: Text(_getCountryName(defaultCountry)),
                  onTap: () => _showCountryPicker(context, ref),
                ),
              ],
            ),
          ),
          Card(
            margin: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    '審判機能',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.text_fields),
                  title: Text(s.refereeText),
                  subtitle: Text('スコア記録画面に審判テキストを表示'),
                  value: refereeTextEnabled,
                  onChanged: (value) {
                    ref.read(refereeTextEnabledProvider.notifier).setValue(value);
                  },
                ),
                const Divider(),
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up),
                  title: Text(s.ttsSpeech),
                  subtitle: Text('音声でスコアをアナウンス'),
                  value: ttsEnabled,
                  onChanged: (value) {
                    ref.read(ttsEnabledProvider.notifier).setValue(value);
                  },
                ),
                const Divider(),
                if (!asrService.isAvailable) ...[
                  ListTile(
                    leading: const Icon(Icons.mic_off, color: Colors.grey),
                    title: Text(
                      s.voiceRecognition,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.voiceUnavailable,
                          style: const TextStyle(color: Colors.orange),
                        ),
                        Text(
                          s.voiceUnavailableDesc,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    trailing: Switch(
                      value: false,
                      onChanged: null,
                    ),
                  ),
                ] else ...[
                  SwitchListTile(
                    secondary: const Icon(Icons.mic),
                    title: Text(s.voiceRecognition),
                    subtitle: Text('音声コマンドでスコア入力'),
                    value: asrEnabled,
                    onChanged: (value) {
                      ref.read(asrEnabledProvider.notifier).setValue(value);
                    },
                  ),
                ],
                const Divider(),
                SwitchListTile(
                  secondary: const Icon(Icons.timer),
                  title: Text(s.intervalEnabled),
                  subtitle: Text('11点で1分間の休憩を自動表示'),
                  value: intervalEnabled,
                  onChanged: (value) {
                    ref.read(intervalEnabledProvider.notifier).setValue(value);
                  },
                ),
              ],
            ),
          ),
          Card(
            margin: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'その他',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.brightness_high),
                  title: Text(s.keepScreenOn),
                  subtitle: Text('試合中は画面を常時点灯'),
                  value: keepScreenOn,
                  onChanged: (value) {
                    ref.read(keepScreenOnProvider.notifier).setValue(value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            margin: const EdgeInsets.all(8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '音声コマンド一覧',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  if (language == 'ja') ...[
                    _buildCommandRow('得点', '「Aポイント」「B加点」「A1点」'),
                    _buildCommandRow('取り消し', '「取り消し」「アンドゥ」'),
                    _buildCommandRow('やり直し', '「やり直し」「リドゥ」'),
                    _buildCommandRow('入替', '「ローテーション」「入れ替え」'),
                    _buildCommandRow('サーブ', '「サーブ交代」'),
                  ] else ...[
                    _buildCommandRow('Score', '"A point", "B point", "Side A"'),
                    _buildCommandRow('Undo', '"Undo", "Cancel", "Back"'),
                    _buildCommandRow('Redo', '"Redo", "Forward"'),
                    _buildCommandRow('Rotation', '"Rotation", "Switch court"'),
                    _buildCommandRow('Serve', '"Serve change", "Change server"'),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildCommandRow(String label, String commands) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              commands,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  void _showCountryPicker(BuildContext context, WidgetRef ref) {
    final s = ref.read(stringsProvider);
    final currentCountry = ref.read(defaultCountryProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.defaultCountry),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: _getCountryList().map((country) {
              return ListTile(
                leading: Container(
                  width: 32,
                  height: 20,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Center(
                    child: Text(
                      country['code']!,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                title: Text(country['name']!),
                trailing: currentCountry == country['code']
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  ref.read(defaultCountryProvider.notifier)
                      .setCountry(country['code']!);
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
        ],
      ),
    );
  }

  String _getCountryName(String code) {
    final countries = {
      'JP': '日本',
      'CN': '中国',
      'KR': '韓国',
      'ID': 'インドネシア',
      'MY': 'マレーシア',
      'TH': 'タイ',
      'IN': 'インド',
      'DK': 'デンマーク',
      'TW': '台湾',
      'US': 'アメリカ',
      'GB': 'イギリス',
      'SG': 'シンガポール',
      'ES': 'スペイン',
      'FR': 'フランス',
      'DE': 'ドイツ',
    };
    return countries[code] ?? code;
  }

  List<Map<String, String>> _getCountryList() {
    return [
      {'code': 'JP', 'name': '日本'},
      {'code': 'CN', 'name': '中国'},
      {'code': 'KR', 'name': '韓国'},
      {'code': 'ID', 'name': 'インドネシア'},
      {'code': 'MY', 'name': 'マレーシア'},
      {'code': 'TH', 'name': 'タイ'},
      {'code': 'IN', 'name': 'インド'},
      {'code': 'DK', 'name': 'デンマーク'},
      {'code': 'TW', 'name': '台湾'},
      {'code': 'US', 'name': 'アメリカ'},
      {'code': 'GB', 'name': 'イギリス'},
      {'code': 'SG', 'name': 'シンガポール'},
      {'code': 'ES', 'name': 'スペイン'},
      {'code': 'FR', 'name': 'フランス'},
      {'code': 'DE', 'name': 'ドイツ'},
    ];
  }
}