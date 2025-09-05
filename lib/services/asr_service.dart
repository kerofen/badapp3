import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../match/models/commands.dart';
import 'preferences.dart';
import 'package:path/path.dart' as p;

class VoskStub {
  static const platform = MethodChannel('vosk_flutter');
  
  Future<bool> initModel(String modelPath) async {
    try {
      return true;
    } catch (e) {
      return false;
    }
  }
  
  Stream<String> startListening() {
    return Stream.periodic(
      const Duration(seconds: 5),
      (i) => '',
    );
  }
  
  Future<void> stopListening() async {
  }
  
  void dispose() {
  }
}

class ASRService {
  final VoskStub _vosk = VoskStub();
  bool _isInitialized = false;
  bool _isListening = false;
  bool _isAvailable = false;
  bool _isEnabled = false;
  String _currentLanguage = 'ja';
  
  StreamSubscription? _voskSubscription;
  final StreamController<VoiceCommand> _commandController = StreamController.broadcast();
  
  Stream<VoiceCommand> get commandStream => _commandController.stream;
  bool get isAvailable => _isAvailable;
  bool get isListening => _isListening;
  bool get isEnabled => _isEnabled && _isAvailable;
  
  Future<void> initialize() async {
    await checkModelAvailability();
    if (_isAvailable) {
      await _initializeVosk();
    }
  }
  
  Future<void> checkModelAvailability() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final modelPath = p.join(appDir.path, 'models', _currentLanguage);
      final modelDir = Directory(modelPath);
      
      if (!await modelDir.exists()) {
        final assetsPath = 'assets/models/$_currentLanguage';
        try {
          final manifestContent = await rootBundle.loadString('AssetManifest.json');
          if (manifestContent.contains(assetsPath)) {
            final files = await rootBundle.loadString('$assetsPath/model.conf').catchError((_) => '');
            _isAvailable = files.isNotEmpty;
          } else {
            _isAvailable = false;
          }
        } catch (e) {
          _isAvailable = false;
        }
      } else {
        final modelFile = File(p.join(modelPath, 'model.conf'));
        _isAvailable = await modelFile.exists();
      }
    } catch (e) {
      print('Error checking model availability: $e');
      _isAvailable = false;
    }
  }
  
  Future<void> _initializeVosk() async {
    if (_isInitialized) return;
    
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final modelPath = p.join(appDir.path, 'models', _currentLanguage);
      
      final success = await _vosk.initModel(modelPath);
      _isInitialized = success;
      
      if (!success) {
        _isAvailable = false;
      }
    } catch (e) {
      print('Failed to initialize Vosk: $e');
      _isInitialized = false;
      _isAvailable = false;
    }
  }
  
  void setEnabled(bool enabled) {
    _isEnabled = enabled;
    if (!enabled && _isListening) {
      stopListening();
    }
  }
  
  Future<void> setLanguage(String language) async {
    if (_currentLanguage == language) return;
    
    final wasListening = _isListening;
    if (wasListening) {
      await stopListening();
    }
    
    _currentLanguage = language;
    _isInitialized = false;
    
    await checkModelAvailability();
    if (_isAvailable) {
      await _initializeVosk();
      if (wasListening && _isEnabled) {
        await startListening();
      }
    }
  }
  
  Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status == PermissionStatus.granted;
  }
  
  Future<bool> startListening() async {
    if (!_isAvailable || !_isEnabled || _isListening) {
      return false;
    }
    
    final hasPermission = await requestMicrophonePermission();
    if (!hasPermission) {
      return false;
    }
    
    if (!_isInitialized) {
      await _initializeVosk();
      if (!_isInitialized) {
        return false;
      }
    }
    
    try {
      _voskSubscription?.cancel();
      
      _voskSubscription = _vosk.startListening().listen((text) {
        if (text.isNotEmpty) {
          final command = CommandParser.parseCommand(text, _currentLanguage);
          if (command != null) {
            _commandController.add(command);
          }
        }
      });
      
      _isListening = true;
      return true;
    } catch (e) {
      print('Failed to start listening: $e');
      return false;
    }
  }
  
  Future<void> stopListening() async {
    if (!_isListening) return;
    
    try {
      await _voskSubscription?.cancel();
      _voskSubscription = null;
      await _vosk.stopListening();
      _isListening = false;
    } catch (e) {
      print('Failed to stop listening: $e');
    }
  }
  
  void dispose() {
    _voskSubscription?.cancel();
    _commandController.close();
    _vosk.dispose();
  }
}

final asrServiceProvider = Provider<ASRService>((ref) {
  final service = ASRService();
  service.initialize();
  
  ref.listen(languageProvider, (prev, next) {
    service.setLanguage(next);
  });
  
  ref.listen(asrEnabledProvider, (prev, next) {
    service.setEnabled(next);
  });
  
  ref.onDispose(() => service.dispose());
  
  return service;
});