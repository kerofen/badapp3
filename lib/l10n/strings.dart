import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/preferences.dart';

class AppStrings {
  static Map<String, Map<String, String>> _strings = {
    'ja': {
      'app_title': 'バドミントンスコアラー',
      'home': 'ホーム',
      'history': '以前の試合',
      'players': '保存した選手',
      'settings': '設定',
      
      'new_match': '新規試合',
      'singles': 'シングルス',
      'doubles': 'ダブルス',
      'match_type': '試合タイプ',
      'rules_settings': 'ルール設定',
      'max_games': '最大ゲーム数',
      'points_per_game': '1ゲームのポイント',
      'deuce': 'デュース',
      'seed': 'シード権',
      'use_country': '国を使用',
      'tournament_name': 'トーナメント名',
      'referee_name': '審判員名',
      'service_judge': 'サービスジャッジ',
      'next': '次へ',
      'back': '戻る',
      'start_match': '試合開始',
      'cancel': 'キャンセル',
      
      'player_name': '選手名',
      'team_name': 'チーム名',
      'country': '国',
      'side_a': 'サイドA',
      'side_b': 'サイドB',
      'player_1': '選手1',
      'player_2': '選手2',
      'select_player': '選手を選択',
      'add_player': '選手を追加',
      'edit_player': '選手を編集',
      'delete_player': '選手を削除',
      'save': '保存',
      
      'score': 'スコア',
      'set_score': 'セットスコア',
      'match_time': '試合時間',
      'interval': 'インターバル',
      'resume_play': 'プレー再開',
      'undo': '取り消し',
      'redo': 'やり直し',
      'correction': '訂正',
      'announcement_log': 'アナウンスログ',
      
      'match_details': '試合詳細',
      'date': '日付',
      'duration': '所要時間',
      'winner': '勝者',
      'statistics': '統計',
      'match_points': 'マッチポイント',
      'longest_streak': '最大連続得点',
      'serve_points': 'サーブ得点',
      'total_points': '合計得点',
      'share': '共有',
      'share_image': '画像で共有',
      'share_text': 'テキストで共有',
      'delete_match': '試合を削除',
      
      'language': '言語',
      'japanese': '日本語',
      'english': '英語',
      'default_country': '既定の国',
      'referee_text': '審判テキスト表示',
      'tts_speech': '審判スピーチ (TTS)',
      'voice_recognition': '音声認識',
      'interval_enabled': '試合中盤インターバル',
      'keep_screen_on': '画面をオンのまま',
      'voice_unavailable': '音声モデルが見つかりません',
      'voice_unavailable_desc': '音声認識を使用するには、Voskモデルをダウンロードしてください',
      
      'on': 'オン',
      'off': 'オフ',
      'enabled': '有効',
      'disabled': '無効',
      'yes': 'はい',
      'no': 'いいえ',
      'ok': 'OK',
      'confirm': '確認',
      'error': 'エラー',
      'loading': '読み込み中...',
      'no_data': 'データなし',
      'empty_history': '試合履歴がありません',
      'empty_players': '保存された選手がいません',
      
      'delete_confirm': '本当に削除しますか？',
      'delete_match_confirm': 'この試合を削除しますか？',
      'delete_player_confirm': 'この選手を削除しますか？',
      'unsaved_changes': '保存されていない変更があります',
      'discard_changes': '変更を破棄しますか？',
      
      'permission_required': '権限が必要です',
      'microphone_permission': 'マイク権限が音声認識に必要です',
      'grant_permission': '権限を付与',
    },
    'en': {
      'app_title': 'Badminton Scorer',
      'home': 'Home',
      'history': 'Previous Matches',
      'players': 'Saved Players',
      'settings': 'Settings',
      
      'new_match': 'New Match',
      'singles': 'Singles',
      'doubles': 'Doubles',
      'match_type': 'Match Type',
      'rules_settings': 'Rules Settings',
      'max_games': 'Max Games',
      'points_per_game': 'Points per Game',
      'deuce': 'Deuce',
      'seed': 'Seeding',
      'use_country': 'Use Country',
      'tournament_name': 'Tournament Name',
      'referee_name': 'Referee Name',
      'service_judge': 'Service Judge',
      'next': 'Next',
      'back': 'Back',
      'start_match': 'Start Match',
      'cancel': 'Cancel',
      
      'player_name': 'Player Name',
      'team_name': 'Team Name',
      'country': 'Country',
      'side_a': 'Side A',
      'side_b': 'Side B',
      'player_1': 'Player 1',
      'player_2': 'Player 2',
      'select_player': 'Select Player',
      'add_player': 'Add Player',
      'edit_player': 'Edit Player',
      'delete_player': 'Delete Player',
      'save': 'Save',
      
      'score': 'Score',
      'set_score': 'Set Score',
      'match_time': 'Match Time',
      'interval': 'Interval',
      'resume_play': 'Resume Play',
      'undo': 'Undo',
      'redo': 'Redo',
      'correction': 'Correction',
      'announcement_log': 'Announcement Log',
      
      'match_details': 'Match Details',
      'date': 'Date',
      'duration': 'Duration',
      'winner': 'Winner',
      'statistics': 'Statistics',
      'match_points': 'Match Points',
      'longest_streak': 'Longest Streak',
      'serve_points': 'Serve Points',
      'total_points': 'Total Points',
      'share': 'Share',
      'share_image': 'Share as Image',
      'share_text': 'Share as Text',
      'delete_match': 'Delete Match',
      
      'language': 'Language',
      'japanese': 'Japanese',
      'english': 'English',
      'default_country': 'Default Country',
      'referee_text': 'Referee Text Display',
      'tts_speech': 'Referee Speech (TTS)',
      'voice_recognition': 'Voice Recognition',
      'interval_enabled': 'Mid-game Interval',
      'keep_screen_on': 'Keep Screen On',
      'voice_unavailable': 'Voice model not found',
      'voice_unavailable_desc': 'Download Vosk model to use voice recognition',
      
      'on': 'On',
      'off': 'Off',
      'enabled': 'Enabled',
      'disabled': 'Disabled',
      'yes': 'Yes',
      'no': 'No',
      'ok': 'OK',
      'confirm': 'Confirm',
      'error': 'Error',
      'loading': 'Loading...',
      'no_data': 'No Data',
      'empty_history': 'No match history',
      'empty_players': 'No saved players',
      
      'delete_confirm': 'Are you sure you want to delete?',
      'delete_match_confirm': 'Delete this match?',
      'delete_player_confirm': 'Delete this player?',
      'unsaved_changes': 'You have unsaved changes',
      'discard_changes': 'Discard changes?',
      
      'permission_required': 'Permission Required',
      'microphone_permission': 'Microphone permission is required for voice recognition',
      'grant_permission': 'Grant Permission',
    },
  };
  
  static String get(String key, String language) {
    return _strings[language]?[key] ?? _strings['en']?[key] ?? key;
  }
}

class S {
  final String language;
  
  S(this.language);
  
  String get(String key) => AppStrings.get(key, language);
  
  String get appTitle => get('app_title');
  String get home => get('home');
  String get history => get('history');
  String get players => get('players');
  String get settings => get('settings');
  
  String get newMatch => get('new_match');
  String get singles => get('singles');
  String get doubles => get('doubles');
  String get matchType => get('match_type');
  String get rulesSettings => get('rules_settings');
  String get maxGames => get('max_games');
  String get pointsPerGame => get('points_per_game');
  String get deuce => get('deuce');
  String get seed => get('seed');
  String get useCountry => get('use_country');
  String get tournamentName => get('tournament_name');
  String get refereeName => get('referee_name');
  String get serviceJudge => get('service_judge');
  String get next => get('next');
  String get back => get('back');
  String get startMatch => get('start_match');
  String get cancel => get('cancel');
  
  String get playerName => get('player_name');
  String get teamName => get('team_name');
  String get country => get('country');
  String get sideA => get('side_a');
  String get sideB => get('side_b');
  String get player1 => get('player_1');
  String get player2 => get('player_2');
  String get selectPlayer => get('select_player');
  String get addPlayer => get('add_player');
  String get editPlayer => get('edit_player');
  String get deletePlayer => get('delete_player');
  String get save => get('save');
  
  String get score => get('score');
  String get setScore => get('set_score');
  String get matchTime => get('match_time');
  String get interval => get('interval');
  String get resumePlay => get('resume_play');
  String get undo => get('undo');
  String get redo => get('redo');
  String get correction => get('correction');
  String get announcementLog => get('announcement_log');
  
  String get matchDetails => get('match_details');
  String get date => get('date');
  String get duration => get('duration');
  String get winner => get('winner');
  String get statistics => get('statistics');
  String get matchPoints => get('match_points');
  String get longestStreak => get('longest_streak');
  String get servePoints => get('serve_points');
  String get totalPoints => get('total_points');
  String get share => get('share');
  String get shareImage => get('share_image');
  String get shareText => get('share_text');
  String get deleteMatch => get('delete_match');
  
  String get language => get('language');
  String get japanese => get('japanese');
  String get english => get('english');
  String get defaultCountry => get('default_country');
  String get refereeText => get('referee_text');
  String get ttsSpeech => get('tts_speech');
  String get voiceRecognition => get('voice_recognition');
  String get intervalEnabled => get('interval_enabled');
  String get keepScreenOn => get('keep_screen_on');
  String get voiceUnavailable => get('voice_unavailable');
  String get voiceUnavailableDesc => get('voice_unavailable_desc');
  
  String get on => get('on');
  String get off => get('off');
  String get enabled => get('enabled');
  String get disabled => get('disabled');
  String get yes => get('yes');
  String get no => get('no');
  String get ok => get('ok');
  String get confirm => get('confirm');
  String get error => get('error');
  String get loading => get('loading');
  String get noData => get('no_data');
  String get emptyHistory => get('empty_history');
  String get emptyPlayers => get('empty_players');
  
  String get deleteConfirm => get('delete_confirm');
  String get deleteMatchConfirm => get('delete_match_confirm');
  String get deletePlayerConfirm => get('delete_player_confirm');
  String get unsavedChanges => get('unsaved_changes');
  String get discardChanges => get('discard_changes');
  
  String get permissionRequired => get('permission_required');
  String get microphonePermission => get('microphone_permission');
  String get grantPermission => get('grant_permission');
}

final stringsProvider = Provider<S>((ref) {
  final language = ref.watch(languageProvider);
  return S(language);
});