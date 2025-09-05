import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/strings.dart';
import '../../../match/models/match_models.dart';
import '../../../data/db.dart';
import '../../../services/preferences.dart';

class PlayerPicker extends ConsumerStatefulWidget {
  final String label;
  final bool useCountry;
  final bool useSeed;
  final Function(PlayerInfo) onPlayerSelected;
  final PlayerInfo? selectedPlayer;

  const PlayerPicker({
    super.key,
    required this.label,
    required this.useCountry,
    required this.useSeed,
    required this.onPlayerSelected,
    this.selectedPlayer,
  });

  @override
  ConsumerState<PlayerPicker> createState() => _PlayerPickerState();
}

class _PlayerPickerState extends ConsumerState<PlayerPicker> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _seedController = TextEditingController();
  String? _selectedCountry;
  Player? _selectedSavedPlayer;

  @override
  void initState() {
    super.initState();
    if (widget.selectedPlayer != null) {
      _nameController.text = widget.selectedPlayer!.name;
      _selectedCountry = widget.selectedPlayer!.countryCode;
      _seedController.text = widget.selectedPlayer!.seed?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _seedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final db = ref.watch(databaseProvider);
    final defaultCountry = ref.watch(defaultCountryProvider);

    if (_selectedCountry == null && widget.useCountry) {
      _selectedCountry = defaultCountry;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.label,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<Player>>(
              stream: db.playersDao.watchAllPlayers(),
              builder: (context, snapshot) {
                final players = snapshot.data ?? [];
                
                if (players.isNotEmpty) {
                  return Column(
                    children: [
                      DropdownButtonFormField<Player>(
                        value: _selectedSavedPlayer,
                        decoration: InputDecoration(
                          labelText: s.selectPlayer,
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.person_search),
                        ),
                        items: [
                          DropdownMenuItem<Player>(
                            value: null,
                            child: Text(s.addPlayer),
                          ),
                          ...players.map((player) => DropdownMenuItem(
                            value: player,
                            child: Row(
                              children: [
                                if (player.countryCode != null)
                                  _getCountryFlag(player.countryCode!),
                                const SizedBox(width: 8),
                                Text(player.name),
                              ],
                            ),
                          )),
                        ],
                        onChanged: (player) {
                          setState(() {
                            _selectedSavedPlayer = player;
                            if (player != null) {
                              _nameController.text = player.name;
                              _selectedCountry = player.countryCode;
                            } else {
                              _nameController.clear();
                            }
                            _updatePlayer();
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: s.playerName,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.person),
              ),
              onChanged: (_) => _updatePlayer(),
            ),
            if (widget.useCountry) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCountry,
                decoration: InputDecoration(
                  labelText: s.country,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.flag),
                ),
                items: _getCountryList().map((country) {
                  return DropdownMenuItem(
                    value: country['code'],
                    child: Row(
                      children: [
                        _getCountryFlag(country['code']!),
                        const SizedBox(width: 8),
                        Text(country['name']!),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCountry = value;
                    _updatePlayer();
                  });
                },
              ),
            ],
            if (widget.useSeed) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _seedController,
                decoration: InputDecoration(
                  labelText: s.seed,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.looks_one),
                ),
                keyboardType: TextInputType.number,
                onChanged: (_) => _updatePlayer(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _updatePlayer() {
    if (_nameController.text.isNotEmpty) {
      final player = PlayerInfo(
        id: _selectedSavedPlayer?.id,
        name: _nameController.text,
        countryCode: _selectedCountry,
        seed: _seedController.text.isNotEmpty
            ? int.tryParse(_seedController.text)
            : null,
      );
      widget.onPlayerSelected(player);
    }
  }

  Widget _getCountryFlag(String code) {
    return Container(
      width: 24,
      height: 16,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Center(
        child: Text(
          code,
          style: const TextStyle(fontSize: 10),
        ),
      ),
    );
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