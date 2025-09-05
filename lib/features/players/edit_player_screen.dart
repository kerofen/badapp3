import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' as drift;
import '../../l10n/strings.dart';
import '../../data/db.dart';

class EditPlayerScreen extends ConsumerStatefulWidget {
  final int? playerId;

  const EditPlayerScreen({super.key, this.playerId});

  @override
  ConsumerState<EditPlayerScreen> createState() => _EditPlayerScreenState();
}

class _EditPlayerScreenState extends ConsumerState<EditPlayerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _selectedCountry;
  Player? _player;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.playerId != null) {
      _loadPlayer();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadPlayer() async {
    setState(() => _isLoading = true);
    final db = ref.read(databaseProvider);
    final player = await db.playersDao.getPlayerById(widget.playerId!);
    if (player != null && mounted) {
      setState(() {
        _player = player;
        _nameController.text = player.name;
        _selectedCountry = player.countryCode;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.playerId == null ? s.addPlayer : s.editPlayer),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                labelText: s.playerName,
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.person),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return '名前を入力してください';
                                }
                                if (value.length > 100) {
                                  return '100文字以内で入力してください';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              value: _selectedCountry,
                              decoration: InputDecoration(
                                labelText: s.country,
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.flag),
                              ),
                              items: [
                                const DropdownMenuItem<String>(
                                  value: null,
                                  child: Text('なし'),
                                ),
                                ..._getCountryList().map((country) {
                                  return DropdownMenuItem(
                                    value: country['code'],
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 24,
                                          height: 16,
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                                color: Colors.grey.shade400),
                                            borderRadius:
                                                BorderRadius.circular(2),
                                          ),
                                          child: Center(
                                            child: Text(
                                              country['code']!,
                                              style:
                                                  const TextStyle(fontSize: 10),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(country['name']!),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedCountry = value;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => context.pop(),
                            child: Text(s.cancel),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _save,
                            child: Text(s.save),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final db = ref.read(databaseProvider);
      
      if (widget.playerId == null) {
        await db.playersDao.insertPlayer(PlayersCompanion.insert(
          name: _nameController.text.trim(),
          countryCode: drift.Value(_selectedCountry),
        ));
      } else {
        await db.playersDao.updatePlayer(_player!.copyWith(
          name: _nameController.text.trim(),
          countryCode: _selectedCountry,
        ));
      }

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('保存しました')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラーが発生しました: $e')),
        );
      }
    }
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