import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:tuespacio/core/database/app_provider.dart';
import 'package:tuespacio/core/theme/app_theme.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final profile = provider.userProfile;
        final name = profile['name'] ?? 'Estudiante';

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cabecera Global Estilo Calmind
                _buildGlobalHeader(context, provider, name),

                // --- TAB BAR CONFIG ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFEAECEF), width: 1.0),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      indicator: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: AppTheme.textSecondary,
                      labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      tabs: const [
                        Tab(text: 'Historial'),
                        Tab(text: 'Estadísticas (IA)'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // --- TAB VIEW CONTENT ---
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildHistoryTab(context, provider),
                      _buildStatsTab(context, provider),
                    ],
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: Padding(
            padding: const EdgeInsets.only(bottom: 74), // Floating over bottom nav shell
            child: FloatingActionButton.extended(
              onPressed: () => _showNewEntrySheet(context, provider),
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              label: const Text(
                'Escribir Diario',
                style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        );
      },
    );
  }

  // --- CABECERA GLOBAL ESTILO CALMIND ---
  Widget _buildGlobalHeader(BuildContext context, AppProvider provider, String name) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => _showEditNameDialog(context, provider, name),
            child: Row(
              children: [
                // Avatar circular con el logo oficial de la aplicación
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFEAECEF), width: 1.2),
                    image: const DecorationImage(
                      image: AssetImage('assets/images/app_logo.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TuEspacio', // Nombre original preservado
                      style: const TextStyle(
                        fontFamily: 'Comfortaa',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F1A3C),
                      ),
                    ),
                    const SizedBox(height: 1),
                    const Text(
                      'Tu espacio seguro',
                      style: TextStyle(
                        fontFamily: 'Comfortaa',
                        fontSize: 11,
                        color: Color(0xFF8C95A8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Botón SOS circular rojo brillante con escudo
          GestureDetector(
            onTap: () {
              provider.setSupportInitialTab(1); // Redirige a SOS Inmediato en Ayuda
              provider.setNavigationTab(4); // Navega a la pestaña de Ayuda
            },
            child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFEF4444),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: const Color(0x22FFFFFF), width: 1.5),
              ),
              child: const Center(
                child: Icon(
                  Icons.shield_rounded, // Escudo protector
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Edit User Name Dialog Popup
  void _showEditNameDialog(BuildContext context, AppProvider provider, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFEAECEF), width: 1.2),
          ),
          title: const Text(
            'Editar Nombre',
            style: TextStyle(fontFamily: 'Comfortaa', color: Color(0xFF0F1A3C), fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: Color(0xFF0F1A3C)),
            decoration: InputDecoration(
              hintText: 'Tu nombre',
              hintStyle: const TextStyle(color: Color(0xFF8C95A8)),
              filled: true,
              fillColor: const Color(0xFFF5F6FC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: Color(0xFF5A637A))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B75F3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  provider.updateProfileName(controller.text.trim());
                }
                Navigator.pop(context);
              },
              child: const Text('Guardar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // --- DIARY HISTORY VIEW ---
  Widget _buildHistoryTab(BuildContext context, AppProvider provider) {
    final list = provider.diaries;

    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 90,
                width: 90,
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0x10FFFFFF), width: 2.0),
                ),
                child: const Center(
                  child: Text('📖', style: TextStyle(fontSize: 44)),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Tu diario está en blanco',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Registrar tus sentimientos diariamente te ayudará a liberar tensión y detectar tus desencadenantes de estrés. ¡Pulsa el botón de abajo para empezar!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 160),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final entry = list[index];
        final id = entry['id'] ?? '';
        final note = entry['note'] ?? '';
        final mood = entry['mood'] ?? 'Feliz';
        final intensity = entry['intensity'] ?? 3.0;
        final timestampStr = entry['timestamp'] ?? '';
        final stressLevel = entry['stressLevel'] ?? 'Bajo';
        final stressAdvice = entry['stressAdvice'] ?? '';
        final List<dynamic> tags = entry['tags'] ?? [];
        final List<dynamic> keywords = entry['detectedKeywords'] ?? [];

        // Format timestamp
        String timeFormatted = 'Reciente';
        if (timestampStr.isNotEmpty) {
          try {
            final dt = DateTime.parse(timestampStr);
            timeFormatted = DateFormat('dd MMM, hh:mm a', 'es').format(dt);
          } catch (_) {
            timeFormatted = timestampStr;
          }
        }

        // Mood emojis
        String emoji = '😊';
        if (mood == 'Calmo') emoji = '🧘';
        if (mood == 'Ansioso') emoji = '😰';
        if (mood == 'Triste') emoji = '😢';
        if (mood == 'Estresado') emoji = '🤯';

        Color stressColor = AppTheme.secondary;
        if (stressLevel == 'Medio') stressColor = AppTheme.accent;
        if (stressLevel == 'Alto') stressColor = AppTheme.error;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: AppTheme.glassBoxDecoration(),
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 38,
                          width: 38,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceLight,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(emoji, style: const TextStyle(fontSize: 20)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mood,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textPrimary),
                            ),
                            Text(
                              timeFormatted,
                              style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_sweep_rounded, color: AppTheme.textMuted, size: 20),
                      onPressed: () {
                        provider.removeDiaryEntry(id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Entrada de diario eliminada'),
                            backgroundColor: AppTheme.primary,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Note
                Text(
                  note,
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14, height: 1.45),
                ),
                const SizedBox(height: 12),

                // Intensity and tags
                Row(
                  children: [
                    Text(
                      'Intensidad: ${intensity.toInt()}/5',
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: tags.map((t) {
                            return Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                t.toString(),
                                style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(color: Color(0x10FFFFFF), height: 24),

                // AI Stress analysis review panel
                GestureDetector(
                  onTap: () {
                    _showAIExplanationDialog(context, stressLevel, stressAdvice, keywords);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: stressColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: stressColor.withValues(alpha: 0.2), width: 1.0),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.psychology_outlined, color: stressColor, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Estrés de la IA: $stressLevel',
                                style: TextStyle(color: stressColor, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Toca para ver el análisis y consejos sugeridos.',
                                style: TextStyle(color: AppTheme.textSecondary.withValues(alpha: 0.9), fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios_rounded, color: stressColor, size: 12),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- STATS VIEW (AI MOOD CHARTS) ---
  Widget _buildStatsTab(BuildContext context, AppProvider provider) {
    final list = provider.diaries;

    if (list.isEmpty) {
      return const Center(
        child: Text('Registra al menos un diario para ver estadísticas de humor.'),
      );
    }

    // Compute mood distribution
    int feliz = 0, calmo = 0, ansioso = 0, triste = 0, estresado = 0;
    for (final e in list) {
      final mood = e['mood'] ?? 'Feliz';
      if (mood == 'Feliz') feliz++;
      if (mood == 'Calmo') calmo++;
      if (mood == 'Ansioso') ansioso++;
      if (mood == 'Triste') triste++;
      if (mood == 'Estresado') estresado++;
    }

    final total = feliz + calmo + ansioso + triste + estresado;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        children: [
          // Circular custom painted mood ring chart
          Container(
            padding: const EdgeInsets.all(22),
            decoration: AppTheme.glassBoxDecoration(),
            child: Column(
              children: [
                const Text(
                  'Distribución de tu Bienestar',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 200,
                  width: 200,
                  child: CustomPaint(
                    painter: MoodChartPainter(
                      feliz: feliz,
                      calmo: calmo,
                      ansioso: ansioso,
                      triste: triste,
                      estresado: estresado,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Detailed Legend Grid
                _buildLegendGrid(feliz, calmo, ansioso, triste, estresado, total),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Core Stress triggers panel
          _buildTriggersCard(context, list),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildLegendGrid(int f, int c, int a, int t, int e, int total) {
    Widget item(String label, int val, Color color, String emoji) {
      final pct = total > 0 ? (val / total * 100).toInt() : 0;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(height: 8, width: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(
              '$emoji $label ',
              style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
            Text(
              '$pct%',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        item('Feliz', f, AppTheme.primary, '😊'),
        item('Calmo', c, AppTheme.secondary, '🧘'),
        item('Ansioso', a, AppTheme.accent, '😰'),
        item('Triste', t, AppTheme.primary, '😢'), // Cambiado a AppTheme.primary lila en vez de primaryLight que es demasiado claro para legibilidad
        item('Estresado', e, AppTheme.error, '🤯'),
      ],
    );
  }

  Widget _buildTriggersCard(BuildContext context, List<Map<String, dynamic>> diaries) {
    // Collect all detected stress keywords
    final Map<String, int> keywordCount = {};
    for (final d in diaries) {
      final List<dynamic> kw = d['detectedKeywords'] ?? [];
      for (final k in kw) {
        final str = k.toString().toLowerCase();
        keywordCount[str] = (keywordCount[str] ?? 0) + 1;
      }
    }

    // Sort triggers
    final sortedTriggers = keywordCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassBoxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Principales Triggers de Estrés Detectados',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 6),
          const Text(
            'Palabras clave que el analizador de estrés local identificó en tus desahogos:',
            style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 16),
          if (sortedTriggers.isEmpty)
            const Text(
              'Aún no hay suficientes datos de estrés. ¡Sigue escribiendo para que la IA trace tus desencadenantes!',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, fontStyle: FontStyle.italic),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: sortedTriggers.take(8).map((entry) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.error.withValues(alpha: 0.2), width: 1.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('⚡ ', style: TextStyle(fontSize: 10)),
                      Text(
                        entry.key,
                        style: const TextStyle(color: AppTheme.error, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(${entry.value})',
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 10),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  // --- DIALOG FOR AI STRESS ADVICE ---
  void _showAIExplanationDialog(BuildContext context, String level, String advice, List<dynamic> keywords) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0x22FFFFFF), width: 1.0),
          ),
          title: Row(
            children: [
              const Icon(Icons.psychology_outlined, color: AppTheme.primaryLight, size: 28),
              const SizedBox(width: 10),
              Text(
                'Análisis de Estrés IA',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text('Nivel Identificado: ', style: TextStyle(color: AppTheme.textSecondary)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        level,
                        style: const TextStyle(color: AppTheme.primaryLight, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                if (keywords.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Text('Palabras Clave Identificadas:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: keywords.map((k) {
                      return Chip(
                        label: Text(k.toString(), style: const TextStyle(fontSize: 10, color: Colors.white)),
                        backgroundColor: AppTheme.surfaceLight,
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        side: BorderSide.none,
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 18),
                const Text('Consejo de Apoyo Mental:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primaryLight)),
                const SizedBox(height: 6),
                Text(
                  advice,
                  style: const TextStyle(fontSize: 13.5, height: 1.45, color: AppTheme.textPrimary),
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // --- NEW DIARY ENTRY SHEET (GORGEOUS FORM) ---
  void _showNewEntrySheet(BuildContext context, AppProvider provider) {
    String selectedMood = 'Feliz';
    double intensity = 3.0;
    final noteController = TextEditingController();
    
    // Default list of student tags
    final Map<String, bool> tagStates = {
      'Estudios 📚': false,
      'Social 👥': false,
      'Familia 🏠': false,
      'Salud 🍎': false,
      'Sueño 😴': false,
      'Relaciones ❤️': false,
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                border: Border.all(color: const Color(0xFFEAECEF), width: 1.5),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).viewInsets.bottom + 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handlebar design top
                    Center(
                      child: Container(
                        height: 5,
                        width: 50,
                        decoration: BoxDecoration(
                          color: AppTheme.textMuted.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Nuevo Registro Diario',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: AppTheme.textMuted),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Selector of mood
                            const Text('¿Cuál es tu humor predominante?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary)),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildMoodItemSheet(
                                  name: 'Feliz',
                                  emoji: '😊',
                                  selected: selectedMood,
                                  onTap: () => setSheetState(() => selectedMood = 'Feliz'),
                                ),
                                _buildMoodItemSheet(
                                  name: 'Calmo',
                                  emoji: '🧘',
                                  selected: selectedMood,
                                  onTap: () => setSheetState(() => selectedMood = 'Calmo'),
                                ),
                                _buildMoodItemSheet(
                                  name: 'Ansioso',
                                  emoji: '😰',
                                  selected: selectedMood,
                                  onTap: () => setSheetState(() => selectedMood = 'Ansioso'),
                                ),
                                _buildMoodItemSheet(
                                  name: 'Triste',
                                  emoji: '😢',
                                  selected: selectedMood,
                                  onTap: () => setSheetState(() => selectedMood = 'Triste'),
                                ),
                                _buildMoodItemSheet(
                                  name: 'Estresado',
                                  emoji: '🤯',
                                  selected: selectedMood,
                                  onTap: () => setSheetState(() => selectedMood = 'Estresado'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // 2. Intensity slider
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Intensidad del humor', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary)),
                                Text('${intensity.toInt()}/5', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                              ],
                            ),
                            Slider(
                              value: intensity,
                              min: 1.0,
                              max: 5.0,
                              divisions: 4,
                              activeColor: AppTheme.primary,
                              inactiveColor: AppTheme.surfaceLight,
                              onChanged: (val) {
                                setSheetState(() {
                                  intensity = val;
                                });
                              },
                            ),
                            const SizedBox(height: 18),

                            // 3. Multi tags choice
                            const Text('¿Qué influye en tu estado hoy?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: tagStates.keys.map((tag) {
                                final isSelected = tagStates[tag]!;
                                return FilterChip(
                                  label: Text(tag, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : AppTheme.textSecondary)),
                                  selected: isSelected,
                                  onSelected: (val) {
                                    setSheetState(() {
                                      tagStates[tag] = val;
                                    });
                                  },
                                  selectedColor: AppTheme.primary,
                                  checkmarkColor: Colors.white,
                                  backgroundColor: AppTheme.surfaceLight,
                                  side: BorderSide.none,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 24),

                            // 4. Writing notes box
                            const Text('Espacio de Desahogo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary)),
                            const SizedBox(height: 10),
                            TextField(
                              controller: noteController,
                              maxLines: 6,
                              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                              decoration: InputDecoration(
                                hintText: 'Escribe libremente... e.g. "Tengo mucha presión por el examen final de física mañana. No he dormido bien y me da miedo desaprobar."',
                                hintStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                                fillColor: AppTheme.surfaceLight,
                                filled: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(color: Color(0xFFEAECEF), width: 1.0),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(color: Color(0xFFEAECEF), width: 1.0),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(color: AppTheme.primary, width: 1.2),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),

                            // 5. Submit Button
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 2,
                                ),
                                onPressed: () {
                                  if (noteController.text.trim().isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Por favor, escribe algo en tu desahogo antes de guardar.')),
                                    );
                                    return;
                                  }

                                  // Extract tags
                                  final List<String> activeTags = [];
                                  tagStates.forEach((key, value) {
                                    if (value) activeTags.add(key);
                                  });

                                  provider.addDiaryEntry(
                                    mood: selectedMood,
                                    intensity: intensity,
                                    note: noteController.text.trim(),
                                    tags: activeTags,
                                  );

                                  Navigator.pop(context);

                                  // Trigger notification logic if stress level is high
                                  final result = provider.diaries.first;
                                  if (result['stressLevel'] == 'Alto') {
                                    _showSevereStressWarning(context);
                                  }
                                },
                                child: const Text(
                                  'Guardar y Analizar con IA',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSevereStressWarning(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🚨 Alerta: Detectamos un nivel de estrés ALTO. Te recomendamos usar el panel SOS o Respiración.'),
        backgroundColor: AppTheme.error,
        duration: Duration(seconds: 4),
      ),
    );
  }

  Widget _buildMoodItemSheet({
    required String name,
    required String emoji,
    required String selected,
    required VoidCallback onTap,
  }) {
    final isSelected = selected == name;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primary.withValues(alpha: 0.15) : AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? AppTheme.primary : const Color(0xFFEAECEF),
                width: isSelected ? 1.8 : 1.0,
              ),
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppTheme.primaryDark : AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// --- CUSTOM PAINTER FOR STUNNING CIRCULAR PIE CHART ---
class MoodChartPainter extends CustomPainter {
  final int feliz;
  final int calmo;
  final int ansioso;
  final int triste;
  final int estresado;

  MoodChartPainter({
    required this.feliz,
    required this.calmo,
    required this.ansioso,
    required this.triste,
    required this.estresado,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double total = (feliz + calmo + ansioso + triste + estresado).toDouble();
    if (total == 0) return;

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.round;

    final Rect rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - paint.strokeWidth) / 2,
    );

    // Starting angle at top
    double startAngle = -3.14159265 / 2;

    // Angles proportions
    final double felizAngle = (feliz / total) * 2 * 3.14159265;
    final double calmoAngle = (calmo / total) * 2 * 3.14159265;
    final double ansiosoAngle = (ansioso / total) * 2 * 3.14159265;
    final double tristeAngle = (triste / total) * 2 * 3.14159265;
    final double estresadoAngle = (estresado / total) * 2 * 3.14159265;

    // Draw slices
    if (feliz > 0) {
      paint.color = AppTheme.primary;
      canvas.drawArc(rect, startAngle, felizAngle, false, paint);
      startAngle += felizAngle;
    }
    if (calmo > 0) {
      paint.color = AppTheme.secondary;
      canvas.drawArc(rect, startAngle, calmoAngle, false, paint);
      startAngle += calmoAngle;
    }
    if (ansioso > 0) {
      paint.color = AppTheme.accent;
      canvas.drawArc(rect, startAngle, ansiosoAngle, false, paint);
      startAngle += ansiosoAngle;
    }
    if (triste > 0) {
      paint.color = AppTheme.primaryLight;
      canvas.drawArc(rect, startAngle, tristeAngle, false, paint);
      startAngle += tristeAngle;
    }
    if (estresado > 0) {
      paint.color = AppTheme.error;
      canvas.drawArc(rect, startAngle, estresadoAngle, false, paint);
      startAngle += estresadoAngle;
    }

    // Draw central glowing dot indicator/text
    final Paint centerPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), size.width / 2.7, centerPaint);

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'Tu Racha\nEstable',
        style: TextStyle(
          color: AppTheme.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          height: 1.3,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();

    textPainter.paint(
      canvas,
      Offset((size.width - textPainter.width) / 2, (size.height - textPainter.height) / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
