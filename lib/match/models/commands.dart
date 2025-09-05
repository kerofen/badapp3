enum CommandType {
  pointA,
  pointB,
  undo,
  redo,
  rotation,
  serveChange,
  interval,
  resumePlay,
  correction,
  timeout,
  fault,
  let,
}

class VoiceCommand {
  final CommandType type;
  final String rawText;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  VoiceCommand({
    required this.type,
    required this.rawText,
    DateTime? timestamp,
    this.metadata,
  }) : timestamp = timestamp ?? DateTime.now();
}

class CommandParser {
  static final Map<String, CommandType> _jaCommandMap = {
    'aポイント': CommandType.pointA,
    'a加点': CommandType.pointA,
    'a1点': CommandType.pointA,
    'エーポイント': CommandType.pointA,
    'エー加点': CommandType.pointA,
    
    'bポイント': CommandType.pointB,
    'b加点': CommandType.pointB,
    'b1点': CommandType.pointB,
    'ビーポイント': CommandType.pointB,
    'ビー加点': CommandType.pointB,
    
    '取り消し': CommandType.undo,
    'とりけし': CommandType.undo,
    'アンドゥ': CommandType.undo,
    'もどす': CommandType.undo,
    '戻す': CommandType.undo,
    
    'やり直し': CommandType.redo,
    'やりなおし': CommandType.redo,
    'リドゥ': CommandType.redo,
    'すすむ': CommandType.redo,
    '進む': CommandType.redo,
    
    'ローテーション': CommandType.rotation,
    '入れ替え': CommandType.rotation,
    'いれかえ': CommandType.rotation,
    'コート交代': CommandType.rotation,
    'コートこうたい': CommandType.rotation,
    
    'サーブ交代': CommandType.serveChange,
    'サーブこうたい': CommandType.serveChange,
    'サーバー交代': CommandType.serveChange,
    'サーバーこうたい': CommandType.serveChange,
    
    'インターバル': CommandType.interval,
    '休憩': CommandType.interval,
    'きゅうけい': CommandType.interval,
    
    '再開': CommandType.resumePlay,
    'さいかい': CommandType.resumePlay,
    'プレイ': CommandType.resumePlay,
    'play': CommandType.resumePlay,
    
    '訂正': CommandType.correction,
    'ていせい': CommandType.correction,
    '修正': CommandType.correction,
    'しゅうせい': CommandType.correction,
    
    'タイムアウト': CommandType.timeout,
    'タイム': CommandType.timeout,
    
    'フォルト': CommandType.fault,
    'ふぉると': CommandType.fault,
    'フォールト': CommandType.fault,
    
    'レット': CommandType.let,
    'れっと': CommandType.let,
  };

  static final Map<String, CommandType> _enCommandMap = {
    'a point': CommandType.pointA,
    'point a': CommandType.pointA,
    'side a': CommandType.pointA,
    'a score': CommandType.pointA,
    'score a': CommandType.pointA,
    
    'b point': CommandType.pointB,
    'point b': CommandType.pointB,
    'side b': CommandType.pointB,
    'b score': CommandType.pointB,
    'score b': CommandType.pointB,
    
    'undo': CommandType.undo,
    'cancel': CommandType.undo,
    'back': CommandType.undo,
    'revert': CommandType.undo,
    
    'redo': CommandType.redo,
    'forward': CommandType.redo,
    'replay': CommandType.redo,
    
    'rotation': CommandType.rotation,
    'rotate': CommandType.rotation,
    'switch court': CommandType.rotation,
    'court change': CommandType.rotation,
    
    'serve change': CommandType.serveChange,
    'change serve': CommandType.serveChange,
    'server change': CommandType.serveChange,
    'change server': CommandType.serveChange,
    
    'interval': CommandType.interval,
    'break': CommandType.interval,
    'rest': CommandType.interval,
    
    'play': CommandType.resumePlay,
    'resume': CommandType.resumePlay,
    'continue': CommandType.resumePlay,
    'start': CommandType.resumePlay,
    
    'correction': CommandType.correction,
    'correct': CommandType.correction,
    'fix': CommandType.correction,
    
    'timeout': CommandType.timeout,
    'time out': CommandType.timeout,
    'time': CommandType.timeout,
    
    'fault': CommandType.fault,
    'service fault': CommandType.fault,
    
    'let': CommandType.let,
    'service let': CommandType.let,
  };

  static VoiceCommand? parseCommand(String text, String language) {
    final normalizedText = text.toLowerCase().trim();
    
    final commandMap = language == 'ja' ? _jaCommandMap : _enCommandMap;
    
    for (final entry in commandMap.entries) {
      if (normalizedText.contains(entry.key)) {
        return VoiceCommand(
          type: entry.value,
          rawText: text,
        );
      }
    }
    
    if (language == 'ja') {
      final aPatterns = [
        RegExp(r'[aAエーえー]\s*[点てん]'),
        RegExp(r'[aAエーえー]\s*ポイント'),
        RegExp(r'[aAエーえー]\s*[加かくわ]点'),
      ];
      
      final bPatterns = [
        RegExp(r'[bBビーびー]\s*[点てん]'),
        RegExp(r'[bBビーびー]\s*ポイント'),
        RegExp(r'[bBビーびー]\s*[加かくわ]点'),
      ];
      
      for (final pattern in aPatterns) {
        if (pattern.hasMatch(normalizedText)) {
          return VoiceCommand(type: CommandType.pointA, rawText: text);
        }
      }
      
      for (final pattern in bPatterns) {
        if (pattern.hasMatch(normalizedText)) {
          return VoiceCommand(type: CommandType.pointB, rawText: text);
        }
      }
    } else {
      final aPattern = RegExp(r'\b[aA]\b.*\b(point|score)\b');
      final bPattern = RegExp(r'\b[bB]\b.*\b(point|score)\b');
      
      if (aPattern.hasMatch(normalizedText)) {
        return VoiceCommand(type: CommandType.pointA, rawText: text);
      }
      if (bPattern.hasMatch(normalizedText)) {
        return VoiceCommand(type: CommandType.pointB, rawText: text);
      }
    }
    
    return null;
  }

  static String getCommandDescription(CommandType type, String language) {
    if (language == 'ja') {
      switch (type) {
        case CommandType.pointA:
          return 'A側に得点';
        case CommandType.pointB:
          return 'B側に得点';
        case CommandType.undo:
          return '取り消し';
        case CommandType.redo:
          return 'やり直し';
        case CommandType.rotation:
          return 'コート入れ替え';
        case CommandType.serveChange:
          return 'サーブ交代';
        case CommandType.interval:
          return 'インターバル';
        case CommandType.resumePlay:
          return '試合再開';
        case CommandType.correction:
          return 'スコア訂正';
        case CommandType.timeout:
          return 'タイムアウト';
        case CommandType.fault:
          return 'フォルト';
        case CommandType.let:
          return 'レット';
      }
    } else {
      switch (type) {
        case CommandType.pointA:
          return 'Point to side A';
        case CommandType.pointB:
          return 'Point to side B';
        case CommandType.undo:
          return 'Undo last action';
        case CommandType.redo:
          return 'Redo action';
        case CommandType.rotation:
          return 'Court rotation';
        case CommandType.serveChange:
          return 'Serve change';
        case CommandType.interval:
          return 'Interval';
        case CommandType.resumePlay:
          return 'Resume play';
        case CommandType.correction:
          return 'Score correction';
        case CommandType.timeout:
          return 'Timeout';
        case CommandType.fault:
          return 'Service fault';
        case CommandType.let:
          return 'Service let';
      }
    }
  }
}