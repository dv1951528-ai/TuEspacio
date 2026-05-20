class StressAnalysisResult {
  final String level; // "Bajo", "Medio", "Alto"
  final int score;
  final List<String> detectedKeywords;
  final String advice;

  StressAnalysisResult({
    required this.level,
    required this.score,
    required this.detectedKeywords,
    required this.advice,
  });

  Map<String, dynamic> toJson() => {
        'level': level,
        'score': score,
        'detectedKeywords': detectedKeywords,
        'advice': advice,
      };

  factory StressAnalysisResult.fromJson(Map<String, dynamic> json) {
    return StressAnalysisResult(
      level: json['level'] ?? 'Bajo',
      score: json['score'] ?? 0,
      detectedKeywords: List<String>.from(json['detectedKeywords'] ?? []),
      advice: json['advice'] ?? '',
    );
  }
}

class StressAnalyzer {
  static const List<String> _severeStressWords = [
    'colapso', 'colapsar', 'pánico', 'crisis', 'desesperado', 'desesperada',
    'explotar', 'deprimido', 'deprimida', 'suicidio', 'morirme', 'morir',
    'auxilio', 'no puedo más', 'insoportable', 'sobrepasado', 'sobrepasada'
  ];

  static const List<String> _moderateStressWords = [
    'estrés', 'estresado', 'estresada', 'estresando', 'ansiedad', 'ansioso', 'ansiosa',
    'examen', 'exámenes', 'parcial', 'parciales', 'final', 'finales', 'estudio', 'estudiar',
    'presión', 'presionado', 'presionada', 'miedo', 'frustrado', 'frustrada', 'frustración',
    'cansado', 'cansada', 'agotado', 'agotada', 'sueño', 'desvelo', 'dormir', 'insomnio',
    'reprobar', 'tarea', 'tareas', 'proyecto', 'proyectos', 'tiempo', 'tarde', 'entregar',
    'clase', 'clases', 'profesor', 'profesora', 'universidad', 'escuela', 'nota', 'notas'
  ];

  static const List<String> _positiveWords = [
    'feliz', 'alegre', 'contento', 'contenta', 'calma', 'calmo', 'tranquilo',
    'tranquila', 'paz', 'relajado', 'relajada', 'bien', 'excelente', 'motivado',
    'motivada', 'logré', 'logro', 'victoria', 'superé', 'disfruté', 'disfrutar',
    'amor', 'amigos', 'familia', 'descansé', 'descansar', 'agradecido', 'agradecida'
  ];

  static StressAnalysisResult analyze(String text) {
    if (text.trim().isEmpty) {
      return StressAnalysisResult(
        level: 'Bajo',
        score: 0,
        detectedKeywords: [],
        advice: 'No has escrito suficiente texto para analizar. Sin embargo, recuerda que tomarte un momento para ti siempre es una buena idea.',
      );
    }

    final lowerText = text.toLowerCase();
    int score = 0;
    final List<String> detected = [];

    // Analyze severe keywords
    for (final word in _severeStressWords) {
      if (lowerText.contains(word)) {
        score += 3;
        if (!detected.contains(word)) detected.add(word);
      }
    }

    // Analyze moderate keywords
    for (final word in _moderateStressWords) {
      // Use boundary detection or simple contain
      if (lowerText.contains(word)) {
        score += 1;
        if (!detected.contains(word)) detected.add(word);
      }
    }

    // Analyze positive keywords to mitigate stress
    int positiveCount = 0;
    for (final word in _positiveWords) {
      if (lowerText.contains(word)) {
        positiveCount += 1;
        if (!detected.contains(word)) detected.add(word);
      }
    }

    // Adjust score with positive words mitigation
    score = score - (positiveCount ~/ 2);
    if (score < 0) score = 0;

    // Determine level and specific advice
    String level;
    String advice;

    if (score >= 6) {
      level = 'Alto';
      advice = 'Hemos detectado un nivel de estrés y sobrecarga alto. Tus palabras indican que podrías estar pasando por un colapso o un momento de crisis académica/personal. \n\nRecomendaciones inmediatas:\n1. Detén lo que estás haciendo por 5 minutos.\n2. Ve a nuestra sección SOS e inicia el ejercicio de respiración guiada de coherencia cardíaca.\n3. Si la presión es abrumadora, pulsa el botón de ayuda inmediata para contactar a un profesional o línea de crisis en un solo toque.';
    } else if (score >= 2) {
      level = 'Medio';
      advice = 'Tu nivel de estrés es moderado. Se nota cierta preocupación o fatiga, probablemente relacionada con exámenes, proyectos o falta de descanso. Es totalmente normal sentirse así en la vida estudiantil.\n\nRecomendaciones:\n1. Tómate una pausa activa de 10 minutos.\n2. Escucha nuestra pista de Lluvia Relajante o Ruido Blanco en la sección de música.\n3. Intenta organizar tus pendientes dividiéndolos en pequeñas tareas más fáciles de abordar.';
    } else {
      level = 'Bajo';
      advice = '¡Excelente! Tu nivel de estrés se encuentra bajo y en equilibrio. Parece que estás manejando las cosas con calma o experimentando emociones positivas. \n\nSugerencia: Aprovecha este estado mental de tranquilidad para avanzar en tus metas con fluidez y escribe en tu diario qué te hizo sentir bien hoy para recordarlo en los días retadores.';
    }

    return StressAnalysisResult(
      level: level,
      score: score,
      detectedKeywords: detected,
      advice: advice,
    );
  }
}
