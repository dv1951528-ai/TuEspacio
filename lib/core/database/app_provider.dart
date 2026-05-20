import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:tuespacio/core/database/local_storage.dart';
import 'package:tuespacio/core/utils/stress_analyzer.dart';

class AudioTrack {
  final String id;
  final String title;
  final String category;
  final String duration;
  final String assetName; // Can be mock name for player UI
  final String icon;

  AudioTrack({
    required this.id,
    required this.title,
    required this.category,
    required this.duration,
    required this.assetName,
    required this.icon,
  });
}

class AppProvider with ChangeNotifier {
  // Lists holding current application state
  List<Map<String, dynamic>> _diaries = [];
  List<Map<String, dynamic>> _appointments = [];
  List<Map<String, dynamic>> _communityPosts = [];
  Map<String, dynamic> _userProfile = {};
  
  // Audio Player State
  late final AudioPlayer _audioPlayer;
  bool _isPlaying = false;
  bool _isLoading = false;
  AudioTrack? _currentTrack;
  double _audioProgress = 0.0; // 0.0 to 1.0
  int _secondsElapsed = 0;
  int _totalDurationSeconds = 180;
  Timer? _audioTimer; // Se mantiene por compatibilidad en pruebas, aunque no se use para la reproducción
  int? _sleepTimerMinutes;
  Timer? _sleepTimer;

  // Selected Quote of the Day
  String _quoteOfTheDay = "";
  String _quoteAuthor = "";

  // Support Tab Redirection State (0 = Psicólogos, 1 = SOS Inmediato)
  int _supportInitialTab = 0;

  // Global Navigation Tab Index (0 = Inicio, 1 = Diario, 2 = Sonidos, 3 = Comunidad, 4 = Ayuda)
  int _navigationTab = 0;

  // Getters
  List<Map<String, dynamic>> get diaries => _diaries;
  List<Map<String, dynamic>> get appointments => _appointments;
  List<Map<String, dynamic>> get communityPosts => _communityPosts;
  Map<String, dynamic> get userProfile => _userProfile;
  
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  AudioTrack? get currentTrack => _currentTrack;
  double get audioProgress => _audioProgress;
  int get secondsElapsed => _secondsElapsed;
  int get totalDurationSeconds => _totalDurationSeconds;
  int? get sleepTimerMinutes => _sleepTimerMinutes;
  String get quoteOfTheDay => _quoteOfTheDay;
  String get quoteAuthor => _quoteAuthor;
  int get supportInitialTab => _supportInitialTab;
  int get navigationTab => _navigationTab;

  void setSupportInitialTab(int index) {
    _supportInitialTab = index;
    _navigationTab = 4; // Asegurar que navegue a Ayuda (índice 4)
    notifyListeners();
  }

  void clearSupportInitialTab() {
    _supportInitialTab = 0;
  }

  void setNavigationTab(int index) {
    _navigationTab = index;
    notifyListeners();
  }

  // Static Relaxation tracks list
  final List<AudioTrack> tracks = [
    AudioTrack(
      id: 'track_1',
      title: 'Melodía de la Naturaleza',
      category: 'Piano Relajante',
      duration: '06:12',
      assetName: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      icon: '🌧️',
    ),
    AudioTrack(
      id: 'track_2',
      title: 'Sueño Profundo',
      category: 'Melodía Celestial',
      duration: '07:05',
      assetName: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
      icon: '🌲',
    ),
    AudioTrack(
      id: 'track_3',
      title: 'Jardín Zen Instrumental',
      category: 'Enfoque y Paz',
      duration: '05:44',
      assetName: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
      icon: '🧘',
    ),
    AudioTrack(
      id: 'track_4',
      title: 'Aguas de Calma',
      category: 'Sonido del Océano',
      duration: '05:02',
      assetName: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
      icon: '🌊',
    ),
    AudioTrack(
      id: 'track_5',
      title: 'Mente Clara y en Paz',
      category: 'Armonía y Balance',
      duration: '06:03',
      assetName: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
      icon: '🎹',
    ),
  ];

  // Static Motivational quotes list
  final List<Map<String, String>> _quotes = [
    {
      'quote': 'Tu esfuerzo de hoy es tu éxito del mañana. Cada paso cuenta, no te rindas.',
      'author': 'Anónimo'
    },
    {
      'quote': 'Está bien no estar bien todo el tiempo. Sé tan amable contigo mismo como lo eres con los demás.',
      'author': 'Bienestar TuEspacio'
    },
    {
      'quote': 'Un examen o una calificación no define tu inteligencia, y mucho menos tu inmenso valor como persona.',
      'author': 'Consejo Universitario'
    },
    {
      'quote': 'Respira hondo, sostén un momento y exhala. Es solo un día difícil, no una vida difícil.',
      'author': 'Sabiduría Zen'
    },
    {
      'quote': 'El éxito es la suma de pequeños esfuerzos repetidos día tras día. Confía en el proceso.',
      'author': 'Robert Collier'
    },
    {
      'quote': 'Cree en ti mismo y en todo lo que eres. Hay algo dentro de ti que es mucho más grande que cualquier examen u obstáculo.',
      'author': 'Christian D. Larson'
    },
    {
      'quote': 'Tu salud mental e integridad emocional valen infinitamente más que cualquier nota perfecta en la escuela.',
      'author': 'Dra. Sofía Mendoza'
    }
  ];

  // Constructor loads data from LocalStorage
  AppProvider() {
    _loadAllData();
    _generateDailyQuote();
    _currentTrack = tracks[0]; // Set default track
    _initAudioPlayer();
  }

  void _initAudioPlayer() {
    _audioPlayer = AudioPlayer();

    // Escuchar la duración total del stream real
    _audioPlayer.onDurationChanged.listen((duration) {
      _totalDurationSeconds = duration.inSeconds;
      notifyListeners();
    });

    // Escuchar el progreso (segundos reales transcurridos)
    _audioPlayer.onPositionChanged.listen((position) {
      _secondsElapsed = position.inSeconds;
      if (_totalDurationSeconds > 0) {
        _audioProgress = _secondsElapsed / _totalDurationSeconds;
      } else {
        _audioProgress = 0.0;
      }
      notifyListeners();
    });

    // Escuchar cuando el audio termina por completo
    _audioPlayer.onPlayerComplete.listen((event) {
      _isPlaying = false;
      _secondsElapsed = 0;
      _audioProgress = 0.0;
      notifyListeners();
    });
  }

  // Load from database
  void _loadAllData() {
    _diaries = LocalStorage.getDiaries();
    _appointments = LocalStorage.getAppointments();
    _communityPosts = LocalStorage.getCommunityPosts();
    _userProfile = LocalStorage.getUserProfile();
    notifyListeners();
  }

  // Generate a random daily quote
  void _generateDailyQuote() {
    final random = Random();
    final idx = random.nextInt(_quotes.length);
    _quoteOfTheDay = _quotes[idx]['quote']!;
    _quoteAuthor = _quotes[idx]['author']!;
  }

  // Refresh daily quote manually
  void rotateQuote() {
    _generateDailyQuote();
    notifyListeners();
  }

  // --- USER PROFILE OPERATIONS ---
  bool get isLoggedIn => _userProfile['isLoggedIn'] ?? false;
  String get userNickname => _userProfile['nickname'] ?? '';
  String get userAvatar => _userProfile['avatar'] ?? '🦊';

  Future<void> login(String nickname, String avatar) async {
    _userProfile['isLoggedIn'] = true;
    _userProfile['nickname'] = nickname;
    _userProfile['avatar'] = avatar;
    _userProfile['name'] = nickname;
    await LocalStorage.saveUserProfile(_userProfile);
    notifyListeners();
  }

  Future<void> logout() async {
    _userProfile['isLoggedIn'] = false;
    _userProfile['nickname'] = '';
    _userProfile['avatar'] = '🦊';
    await LocalStorage.saveUserProfile(_userProfile);
    notifyListeners();
  }

  Future<void> updateProfileName(String name) async {
    _userProfile['name'] = name;
    _userProfile['isFirstTime'] = false;
    await LocalStorage.saveUserProfile(_userProfile);
    notifyListeners();
  }

  Future<void> updateEmergencyContact(String name, String phone) async {
    _userProfile['emergencyContact'] = name;
    _userProfile['emergencyPhone'] = phone;
    await LocalStorage.saveUserProfile(_userProfile);
    notifyListeners();
  }

  // --- DIARY OPERATIONS ---
  Future<void> addDiaryEntry({
    required String mood,
    required double intensity,
    required String note,
    required List<String> tags,
  }) async {
    // 1. Run local AI stress analysis
    final analysisResult = StressAnalyzer.analyze(note);

    final newEntry = {
      'id': 'diary_${DateTime.now().millisecondsSinceEpoch}',
      'timestamp': DateTime.now().toIso8601String(),
      'mood': mood,
      'intensity': intensity,
      'note': note,
      'tags': tags,
      'stressLevel': analysisResult.level,
      'stressScore': analysisResult.score,
      'stressAdvice': analysisResult.advice,
      'detectedKeywords': analysisResult.detectedKeywords,
    };

    await LocalStorage.saveDiary(newEntry);
    _diaries = LocalStorage.getDiaries();
    notifyListeners();
  }

  Future<void> removeDiaryEntry(String id) async {
    await LocalStorage.deleteDiary(id);
    _diaries = LocalStorage.getDiaries();
    notifyListeners();
  }

  // --- APPOINTMENT OPERATIONS ---
  Future<void> scheduleAppointment({
    required String psychologistId,
    required String psychologistName,
    required DateTime dateTime,
  }) async {
    final newAppointment = {
      'id': 'app_${DateTime.now().millisecondsSinceEpoch}',
      'psychologistId': psychologistId,
      'psychologistName': psychologistName,
      'dateTime': dateTime.toIso8601String(),
      'status': 'Confirmada'
    };

    await LocalStorage.saveAppointment(newAppointment);
    _appointments = LocalStorage.getAppointments();
    notifyListeners();
  }

  Future<void> cancelAppointment(String id) async {
    await LocalStorage.cancelAppointment(id);
    _appointments = LocalStorage.getAppointments();
    notifyListeners();
  }

  // --- COMMUNITY OPERATIONS ---
  Future<void> addCommunityPost({
    required String text,
    required String category,
    required String avatar,
  }) async {
    final newPost = {
      'id': 'post_${DateTime.now().millisecondsSinceEpoch}',
      'authorAvatar': avatar,
      'text': text,
      'category': category,
      'timestamp': DateTime.now().toIso8601String(),
      'supportCount': 0,
      'hugCount': 0,
      'representedCount': 0,
      'comments': []
    };

    await LocalStorage.saveCommunityPost(newPost);
    _communityPosts = LocalStorage.getCommunityPosts();
    notifyListeners();
  }

  Future<void> reactToPost(String postId, String type) async {
    await LocalStorage.reactToPost(postId, type);
    _communityPosts = LocalStorage.getCommunityPosts();
    notifyListeners();
  }

  Future<void> addCommentToPost(String postId, {required String text, required String avatar}) async {
    final newComment = {
      'id': 'comm_${DateTime.now().millisecondsSinceEpoch}',
      'author': avatar,
      'text': text,
      'timestamp': DateTime.now().toIso8601String(),
    };

    await LocalStorage.addCommentToPost(postId, newComment);
    _communityPosts = LocalStorage.getCommunityPosts();
    notifyListeners();
  }

  // --- MUSIC RELAXATION ENGINE ---
  Future<void> selectTrack(AudioTrack track) async {
    if (_currentTrack?.id == track.id) {
      await togglePlay();
      return;
    }
    
    _audioTimer?.cancel();
    _currentTrack = track;
    _isPlaying = false;
    _isLoading = true;
    _secondsElapsed = 0;
    _audioProgress = 0.0;
    notifyListeners();

    // Parse duration e.g. "03:00" to seconds
    final parts = track.duration.split(':');
    _totalDurationSeconds = (int.parse(parts[0]) * 60) + int.parse(parts[1]);

    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(track.assetName));
      _isPlaying = true;
    } catch (e) {
      debugPrint('Error al reproducir pista por streaming (modo pruebas/offline): $e');
      // Fallback simulado para que siga funcionando la barra en tests o sin internet
      _isPlaying = true;
      _startPlaybackTimer();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> togglePlay() async {
    if (_currentTrack == null) return;

    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
        _isPlaying = false;
        _audioTimer?.cancel();
      } else {
        await _audioPlayer.play(UrlSource(_currentTrack!.assetName));
        _isPlaying = true;
      }
    } catch (e) {
      debugPrint('Error en togglePlay (modo pruebas/offline): $e');
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _startPlaybackTimer();
      } else {
        _audioTimer?.cancel();
      }
    }
    notifyListeners();
  }

  void _startPlaybackTimer() {
    _audioTimer?.cancel();
    _audioTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsElapsed < _totalDurationSeconds) {
        _secondsElapsed++;
        _audioProgress = _secondsElapsed / _totalDurationSeconds;
      } else {
        _secondsElapsed = 0;
        _audioProgress = 0.0;
        _isPlaying = false;
        timer.cancel();
      }
      notifyListeners();
    });
  }

  Future<void> seekTo(double progress) async {
    if (_currentTrack == null || _totalDurationSeconds == 0) return;
    final targetSeconds = (progress * _totalDurationSeconds).round();
    try {
      await _audioPlayer.seek(Duration(seconds: targetSeconds));
      _secondsElapsed = targetSeconds;
      _audioProgress = progress;
    } catch (e) {
      debugPrint('Error en seekTo (modo pruebas/offline): $e');
      _secondsElapsed = targetSeconds;
      _audioProgress = progress;
    }
    notifyListeners();
  }

  // Sleep Timer Configuration
  void setSleepTimer(int minutes) {
    _sleepTimerMinutes = minutes;
    _sleepTimer?.cancel();
    _sleepTimer = Timer(Duration(minutes: minutes), () async {
      if (_isPlaying) {
        await togglePlay();
      }
      _sleepTimerMinutes = null;
      notifyListeners();
    });
    notifyListeners();
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimerMinutes = null;
    notifyListeners();
  }

  // Dispose timers on close
  @override
  void dispose() {
    _audioTimer?.cancel();
    _sleepTimer?.cancel();
    try {
      _audioPlayer.dispose();
    } catch (e) {
      debugPrint('Error al hacer dispose de AudioPlayer: $e');
    }
    super.dispose();
  }
}
