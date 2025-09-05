import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'preferences.dart';

class TTSService {
  final FlutterTts _tts = FlutterTts();
  bool _isInitialized = false;
  bool _isEnabled = false;
  String _currentLanguage = 'ja-JP';
  
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      await _tts.setLanguage(_currentLanguage);
      await _tts.setSpeechRate(0.5);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      
      final engines = await _tts.getEngines;
      if (engines != null && engines.isNotEmpty) {
        await _tts.setEngine(engines.first as String);
      }
      
      _isInitialized = true;
    } catch (e) {
      print('Failed to initialize TTS: $e');
    }
  }
  
  void setEnabled(bool enabled) {
    _isEnabled = enabled;
  }
  
  Future<void> setLanguage(String language) async {
    _currentLanguage = language == 'ja' ? 'ja-JP' : 'en-US';
    if (_isInitialized) {
      await _tts.setLanguage(_currentLanguage);
    }
  }
  
  Future<void> speak(String text) async {
    if (!_isEnabled || !_isInitialized) return;
    
    try {
      await _tts.speak(text);
    } catch (e) {
      print('Failed to speak: $e');
    }
  }
  
  Future<void> stop() async {
    if (!_isInitialized) return;
    await _tts.stop();
  }
  
  Future<void> announceScore(int scoreA, int scoreB, String language) async {
    if (!_isEnabled) return;
    
    String announcement;
    
    if (language == 'ja') {
      final scoreTextA = _getJapaneseScoreText(scoreA);
      final scoreTextB = _getJapaneseScoreText(scoreB);
      
      if (scoreA == 0 && scoreB == 0) {
        announcement = 'ラブオール、プレー';
      } else if (scoreA == scoreB) {
        announcement = '$scoreTextA オール';
      } else {
        announcement = '$scoreTextA、$scoreTextB';
      }
      
      if ((scoreA == 11 || scoreB == 11) && scoreA + scoreB <= 12) {
        announcement += '、インターバル';
      }
    } else {
      final scoreTextA = scoreA == 0 ? 'Love' : scoreA.toString();
      final scoreTextB = scoreB == 0 ? 'Love' : scoreB.toString();
      
      if (scoreA == 0 && scoreB == 0) {
        announcement = 'Love all. Play.';
      } else if (scoreA == scoreB) {
        announcement = '$scoreTextA all';
      } else {
        announcement = '$scoreTextA. $scoreTextB';
      }
      
      if ((scoreA == 11 || scoreB == 11) && scoreA + scoreB <= 12) {
        announcement += '. Interval.';
      }
    }
    
    await speak(announcement);
  }
  
  String _getJapaneseScoreText(int score) {
    if (score == 0) return 'ラブ';
    return score.toString();
  }
  
  Future<void> announceGameEnd(int setA, int setB, String language) async {
    if (!_isEnabled) return;
    
    String announcement;
    if (language == 'ja') {
      announcement = 'ゲーム。セットスコア $setA 対 $setB';
    } else {
      announcement = 'Game. Set score $setA to $setB';
    }
    
    await speak(announcement);
  }
  
  Future<void> announceMatchEnd(String winner, String language) async {
    if (!_isEnabled) return;
    
    String announcement;
    if (language == 'ja') {
      announcement = 'マッチ終了。$winner の勝利';
    } else {
      announcement = 'Match won by $winner';
    }
    
    await speak(announcement);
  }
  
  Future<void> announceServiceChange(String server, String language) async {
    if (!_isEnabled) return;
    
    String announcement;
    if (language == 'ja') {
      announcement = 'サービスオーバー。$server サーブ';
    } else {
      announcement = 'Service over. $server to serve';
    }
    
    await speak(announcement);
  }
  
  Future<void> announceInterval(String language) async {
    if (!_isEnabled) return;
    
    String announcement;
    if (language == 'ja') {
      announcement = 'インターバル。1分間の休憩';
    } else {
      announcement = 'Interval. One minute break';
    }
    
    await speak(announcement);
  }
  
  Future<void> announceResumePlay(String language) async {
    if (!_isEnabled) return;
    
    String announcement;
    if (language == 'ja') {
      announcement = '時間です。プレー';
    } else {
      announcement = 'Time. Play';
    }
    
    await speak(announcement);
  }
  
  Future<void> announceFault(String language) async {
    if (!_isEnabled) return;
    
    String announcement = language == 'ja' ? 'フォルト' : 'Fault';
    await speak(announcement);
  }
  
  Future<void> announceLet(String language) async {
    if (!_isEnabled) return;
    
    String announcement = language == 'ja' ? 'レット' : 'Let';
    await speak(announcement);
  }
  
  void dispose() {
    _tts.stop();
  }
}

final ttsServiceProvider = Provider<TTSService>((ref) {
  final service = TTSService();
  service.initialize();
  
  ref.listen(languageProvider, (prev, next) {
    service.setLanguage(next);
  });
  
  ref.listen(ttsEnabledProvider, (prev, next) {
    service.setEnabled(next);
  });
  
  ref.onDispose(() => service.dispose());
  
  return service;
});