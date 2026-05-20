import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static SharedPreferences? _prefs;

  static const String _keyDiaries = 'tuespacio_diaries';
  static const String _keyAppointments = 'tuespacio_appointments';
  static const String _keyCommunity = 'tuespacio_community';
  static const String _keyUserProfile = 'tuespacio_user_profile';

  // Initialize SharedPreferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _seedInitialData();
  }

  // Check if SharedPreferences is ready
  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception("LocalStorage no inicializado. Llama a init() primero.");
    }
    return _prefs!;
  }

  // Pre-seed static data if not present
  static void _seedInitialData() {
    if (!prefs.containsKey(_keyCommunity)) {
      final initialPosts = [
        {
          'id': 'seed_post_1',
          'authorAvatar': '🦊',
          'text': '¿Alguien más siente que la semana de exámenes finales es asfixiante? No he podido dormir bien pensando en cálculo y física. ¡Fuerza a todos!',
          'category': 'Ansiedad de Exámenes',
          'timestamp': DateTime.now().subtract(const Duration(hours: 3)).toIso8601String(),
          'supportCount': 14,
          'hugCount': 8,
          'representedCount': 19,
          'comments': [
            {
              'id': 'seed_comment_1_1',
              'author': '🐨',
              'text': 'Totalmente de acuerdo. Yo encontré que estudiar en intervalos de 25 mins (Pomodoro) y caminar un poco me ayuda a bajar las revoluciones.',
              'timestamp': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
            },
            {
              'id': 'seed_comment_1_2',
              'author': '🦥',
              'text': '¡Ánimo! Recuerda que un examen no define todo tu valor. ¡Sí se puede!',
              'timestamp': DateTime.now().subtract(const Duration(minutes: 45)).toIso8601String(),
            }
          ]
        },
        {
          'id': 'seed_post_2',
          'authorAvatar': '🐼',
          'text': 'Hoy logré levantarme temprano, meditar 10 minutos y comer un desayuno decente antes de la primera clase. Pequeñas victorias que se sienten gigantes.',
          'category': 'Desahogo general',
          'timestamp': DateTime.now().subtract(const Duration(hours: 8)).toIso8601String(),
          'supportCount': 28,
          'hugCount': 15,
          'representedCount': 5,
          'comments': []
        },
        {
          'id': 'seed_post_3',
          'authorAvatar': '🦄',
          'text': 'A veces me siento increíblemente solo en el campus, rodeado de miles de personas. Es difícil hacer amigos verdaderos al principio de la universidad.',
          'category': 'Soledad',
          'timestamp': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
          'supportCount': 22,
          'hugCount': 31,
          'representedCount': 14,
          'comments': [
            {
              'id': 'seed_comment_3_1',
              'author': '🦁',
              'text': 'Me pasó exactamente igual el primer semestre. Te prometo que mejora si te unes a un club o taller de algo que te guste.',
              'timestamp': DateTime.now().subtract(const Duration(hours: 20)).toIso8601String(),
            }
          ]
        }
      ];
      prefs.setString(_keyCommunity, jsonEncode(initialPosts));
    }
  }

  // --- USER PROFILE ---
  static Map<String, dynamic> getUserProfile() {
    final data = prefs.getString(_keyUserProfile);
    if (data == null) {
      return {
        'name': 'Estudiante',
        'emergencyContact': 'Mamá',
        'emergencyPhone': '911',
        'isFirstTime': true,
      };
    }
    return jsonDecode(data);
  }

  static Future<void> saveUserProfile(Map<String, dynamic> profile) async {
    await prefs.setString(_keyUserProfile, jsonEncode(profile));
  }

  // --- DIARY ENTRIES ---
  static List<Map<String, dynamic>> getDiaries() {
    final String? data = prefs.getString(_keyDiaries);
    if (data == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(data);
      return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveDiary(Map<String, dynamic> diary) async {
    final list = getDiaries();
    // Check if updating
    final index = list.indexWhere((element) => element['id'] == diary['id']);
    if (index != -1) {
      list[index] = diary;
    } else {
      list.insert(0, diary); // Newer first
    }
    await prefs.setString(_keyDiaries, jsonEncode(list));
  }

  static Future<void> deleteDiary(String id) async {
    final list = getDiaries();
    list.removeWhere((element) => element['id'] == id);
    await prefs.setString(_keyDiaries, jsonEncode(list));
  }

  // --- PSYCHOLOGIST DATA AND CLINIC APPOINTMENTS ---
  // Seed static list of psychologists
  static List<Map<String, dynamic>> getPsychologists() {
    return [
      {
        'id': 'psy_1',
        'name': 'Lic. Ma. Guadalupe Muñoz Guerrero',
        'specialty': 'Psicología Clínica y Depresión',
        'rating': 4.9,
        'reviewsCount': 48,
        'image': 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?auto=format&fit=crop&q=80&w=200',
        'description': 'Psicóloga clínica con más de 15 años de trayectoria profesional en la Sierra Gorda. Especialista en psicoterapia clínica, tratamiento de la ansiedad, depresión, TOC y duelo en Jalpan de Serra. Ubicación: Alcantarillas, Callejón Nicolás Bravo, Jalpan de Serra, Qro.',
        'email': 'g.munoz@doctoralia.com.mx',
        'phone': '+52 441 296 0243',
        'availability': 'Lunes a Viernes (Previa Cita)'
      },
      {
        'id': 'psy_2',
        'name': 'Centro Psicoterapéutico PSICO-MEDIC',
        'specialty': 'Psicoterapia Integral y Ansiedad',
        'rating': 4.8,
        'reviewsCount': 35,
        'image': 'https://images.unsplash.com/photo-1594824813573-246434de83fb?auto=format&fit=crop&q=80&w=200',
        'description': 'Centro de psicoterapia profesional e inclusivo en Jalpan de Serra. Cuenta con la colaboración de especialistas en desarrollo de autoestima, manejo de estrés extremo, contención emocional y terapia familiar. Ubicación: Josefa Ortiz de Domínguez, El Puente, Jalpan de Serra, Qro.',
        'email': 'contacto@psicomedic.mx',
        'phone': '+52 487 146 8434',
        'availability': 'Lunes a Sábado (Previa Cita)'
      },
      {
        'id': 'psy_3',
        'name': 'Instituto Municipal de la Mujer (Apoyo Psicológico)',
        'specialty': 'Contención y Apoyo Social Gratuito',
        'rating': 4.9,
        'reviewsCount': 52,
        'image': 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?auto=format&fit=crop&q=80&w=200',
        'description': 'Unidad municipal de orientación psicológica y canalización gratuita. Brinda apoyo inmediato, terapia breve para el manejo del estrés y herramientas emocionales para jóvenes y mujeres de la Sierra Gorda. Ubicación: Calle Independencia 12, Col. Centro, Jalpan de Serra, Qro.',
        'email': 'im.mujer@jalpan.gob.mx',
        'phone': '+52 441 296 0243',
        'availability': 'Lunes a Viernes (8:00 AM - 3:30 PM)'
      }
    ];
  }

  static List<Map<String, dynamic>> getAppointments() {
    final String? data = prefs.getString(_keyAppointments);
    if (data == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(data);
      return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveAppointment(Map<String, dynamic> appointment) async {
    final list = getAppointments();
    list.insert(0, appointment);
    await prefs.setString(_keyAppointments, jsonEncode(list));
  }

  static Future<void> cancelAppointment(String id) async {
    final list = getAppointments();
    list.removeWhere((element) => element['id'] == id);
    await prefs.setString(_keyAppointments, jsonEncode(list));
  }

  // --- ANONYMOUS COMMUNITY POSTS ---
  static List<Map<String, dynamic>> getCommunityPosts() {
    final String? data = prefs.getString(_keyCommunity);
    if (data == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(data);
      return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveCommunityPost(Map<String, dynamic> post) async {
    final list = getCommunityPosts();
    list.insert(0, post);
    await prefs.setString(_keyCommunity, jsonEncode(list));
  }

  static Future<void> reactToPost(String postId, String reactType) async {
    final list = getCommunityPosts();
    final index = list.indexWhere((element) => element['id'] == postId);
    if (index != -1) {
      final post = list[index];
      if (reactType == 'support') {
        post['supportCount'] = (post['supportCount'] ?? 0) + 1;
      } else if (reactType == 'hug') {
        post['hugCount'] = (post['hugCount'] ?? 0) + 1;
      } else if (reactType == 'represented') {
        post['representedCount'] = (post['representedCount'] ?? 0) + 1;
      }
      list[index] = post;
      await prefs.setString(_keyCommunity, jsonEncode(list));
    }
  }

  static Future<void> addCommentToPost(String postId, Map<String, dynamic> comment) async {
    final list = getCommunityPosts();
    final index = list.indexWhere((element) => element['id'] == postId);
    if (index != -1) {
      final post = list[index];
      final List<dynamic> comments = post['comments'] ?? [];
      comments.add(comment);
      post['comments'] = comments;
      list[index] = post;
      await prefs.setString(_keyCommunity, jsonEncode(list));
    }
  }
}
