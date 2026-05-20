import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tuespacio/core/database/app_provider.dart';
import 'package:tuespacio/core/theme/app_theme.dart';

class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> with SingleTickerProviderStateMixin {
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    // Animation controller drives the wave visualizer movement
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  // Format seconds to MM:SS
  String _formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final profile = provider.userProfile;
        final name = profile['name'] ?? 'Estudiante';
        final track = provider.currentTrack ?? provider.tracks[0];
        final isPlaying = provider.isPlaying;

        // Drive or stop animation controller based on play status
        if (isPlaying && !_waveController.isAnimating) {
          _waveController.repeat();
        } else if (!isPlaying && _waveController.isAnimating) {
          _waveController.stop();
        }

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: SafeArea(
            child: Column(
              children: [
                // Cabecera Global Estilo Calmind
                _buildGlobalHeader(context, provider, name),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- PREMIUM CURRENT PLAYER CARD ---
                        Container(
                          width: double.infinity,
                          decoration: AppTheme.glassBoxDecoration(
                            borderColor: isPlaying ? AppTheme.primary : const Color(0xFFEAECEF),
                            fillColor: Colors.white,
                          ),
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            children: [
                              // Giant Icon with pulsating neon shadow when playing
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 400),
                                height: 100,
                                width: 100,
                                decoration: BoxDecoration(
                                  color: isPlaying ? AppTheme.primary.withValues(alpha: 0.15) : AppTheme.surfaceLight,
                                  shape: BoxShape.circle,
                                  boxShadow: isPlaying ? AppTheme.neonShadow(color: AppTheme.primary, opacity: 0.2) : [],
                                  border: Border.all(
                                    color: isPlaying ? AppTheme.primary : const Color(0xFFEAECEF),
                                    width: 1.5,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    track.icon,
                                    style: const TextStyle(fontSize: 48),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Title & Subtitle
                              Text(
                                track.title,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                track.category,
                                style: const TextStyle(color: AppTheme.primaryDark, fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                              if (provider.isLoading) ...[
                                const SizedBox(height: 6),
                                const Text(
                                  'Cargando melodía real en alta definición...',
                                  style: TextStyle(
                                    color: AppTheme.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),

                              // Animated Audio Waveform visualizer
                              SizedBox(
                                height: 50,
                                width: double.infinity,
                                child: AnimatedBuilder(
                                  animation: _waveController,
                                  builder: (context, child) {
                                    return CustomPaint(
                                      painter: WaveformPainter(
                                        waveProgress: _waveController.value,
                                        isPlaying: isPlaying && !provider.isLoading,
                                        waveColor: isPlaying && !provider.isLoading ? AppTheme.primary : AppTheme.textMuted.withValues(alpha: 0.4),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Progress slider/bar
                              Slider(
                                value: provider.audioProgress.clamp(0.0, 1.0),
                                activeColor: AppTheme.primary,
                                inactiveColor: AppTheme.surfaceLight,
                                onChanged: (value) {
                                  provider.seekTo(value);
                                },
                              ),

                              // Duration labels
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _formatTime(provider.secondsElapsed),
                                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      track.duration,
                                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),

                              // Playback Control Buttons Deck
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Sleep timer configuration button
                                  IconButton(
                                    icon: Icon(
                                      provider.sleepTimerMinutes != null ? Icons.timer_rounded : Icons.timer_outlined,
                                      color: provider.sleepTimerMinutes != null ? AppTheme.secondary : AppTheme.textSecondary,
                                    ),
                                    onPressed: () => _showSleepTimerDialog(context, provider),
                                    tooltip: 'Temporizador para dormir',
                                  ),
                                  const SizedBox(width: 20),

                                  // Main Play/Pause Button
                                  GestureDetector(
                                    onTap: provider.isLoading
                                        ? null
                                        : () {
                                            provider.togglePlay();
                                          },
                                    child: Container(
                                      height: 60,
                                      width: 60,
                                      decoration: BoxDecoration(
                                        gradient: isPlaying ? AppTheme.secondaryGradient : AppTheme.primaryGradient,
                                        shape: BoxShape.circle,
                                        boxShadow: AppTheme.neonShadow(
                                          color: isPlaying ? AppTheme.secondary : AppTheme.primary,
                                          opacity: 0.2,
                                        ),
                                      ),
                                      child: provider.isLoading
                                          ? const Padding(
                                              padding: EdgeInsets.all(16.0),
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2.5,
                                              ),
                                            )
                                          : Icon(
                                              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                              color: Colors.white,
                                              size: 32,
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 20),

                                  // Next track skip trigger button
                                  IconButton(
                                    icon: const Icon(Icons.skip_next_rounded, color: AppTheme.textSecondary, size: 28),
                                    onPressed: () {
                                      final currentIdx = provider.tracks.indexWhere((t) => t.id == track.id);
                                      final nextIdx = (currentIdx + 1) % provider.tracks.length;
                                      provider.selectTrack(provider.tracks[nextIdx]);
                                    },
                                  ),
                                ],
                              ),

                              if (provider.sleepTimerMinutes != null) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.secondary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.alarm_on_rounded, color: AppTheme.secondary, size: 14),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Apagado en ${provider.sleepTimerMinutes} mins',
                                        style: const TextStyle(color: AppTheme.secondary, fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ]
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // --- ENVIRONMENT SOUNDS PLAYLIST DIRECTORY ---
                        const Text(
                          'Explorar playlist relajante',
                          style: TextStyle(
                            fontFamily: 'Comfortaa',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: provider.tracks.length,
                          itemBuilder: (context, index) {
                            final item = provider.tracks[index];
                            final isSelected = item.id == track.id;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: AppTheme.glassBoxDecoration(
                                borderColor: isSelected ? AppTheme.primary : const Color(0xFFEAECEF),
                                fillColor: isSelected ? AppTheme.primary.withValues(alpha: 0.08) : Colors.white,
                              ),
                              child: ListTile(
                                onTap: () {
                                  provider.selectTrack(item);
                                },
                                leading: Container(
                                  height: 40,
                                  width: 40,
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppTheme.primary.withValues(alpha: 0.18) : AppTheme.surfaceLight,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Text(item.icon, style: const TextStyle(fontSize: 20)),
                                  ),
                                ),
                                title: Text(
                                  item.title,
                                  style: TextStyle(
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  item.category,
                                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      item.duration,
                                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      isSelected && isPlaying ? Icons.volume_up_rounded : Icons.play_circle_outline_rounded,
                                      color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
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

  // --- SLEEP TIMER CHOICE Dialog PANEL ---
  void _showSleepTimerDialog(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFFEAECEF), width: 1.2),
          ),
          title: const Row(
            children: [
              Icon(Icons.hourglass_empty_rounded, color: AppTheme.primary),
              SizedBox(width: 10),
              Text(
                'Apagado Automático',
                style: TextStyle(
                  fontFamily: 'Comfortaa',
                  color: Color(0xFF0F1A3C),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Configura un temporizador para pausar automáticamente los sonidos relajantes cuando concilies el sueño.',
                style: TextStyle(fontSize: 13, color: Color(0xFF5A637A), height: 1.4),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _buildTimerOption(context, provider, 5),
                  _buildTimerOption(context, provider, 15),
                  _buildTimerOption(context, provider, 30),
                  _buildTimerOption(context, provider, 60),
                ],
              ),
              if (provider.sleepTimerMinutes != null) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.error),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      provider.cancelSleepTimer();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Temporizador cancelado'),
                          backgroundColor: Color(0xFF0F1A3C),
                        ),
                      );
                    },
                    child: const Text('Cancelar Temporizador', style: TextStyle(color: AppTheme.error)),
                  ),
                ),
              ]
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimerOption(BuildContext context, AppProvider provider, int minutes) {
    final isSelected = provider.sleepTimerMinutes == minutes;
    return GestureDetector(
      onTap: () {
        provider.setSleepTimer(minutes);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Temporizador configurado para $minutes minutos.'),
            backgroundColor: AppTheme.secondary,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary.withValues(alpha: 0.15) : const Color(0xFFF5F6FC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? AppTheme.primary : Colors.transparent, width: 1.2),
        ),
        child: Text(
          '$minutes min',
          style: TextStyle(
            color: isSelected ? AppTheme.primary : const Color(0xFF5A637A),
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// --- DYNAMIC AUDIO WAVEFORM PAINTER ---
class WaveformPainter extends CustomPainter {
  final double waveProgress;
  final bool isPlaying;
  final Color waveColor;

  WaveformPainter({
    required this.waveProgress,
    required this.isPlaying,
    required this.waveColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = waveColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final path = Path();
    final double midY = size.height / 2;
    final double width = size.width;

    // Draw beautiful shifting sine waves representing active playing frequencies
    path.moveTo(0, midY);
    for (double x = 0; x <= width; x++) {
      // Shifting offsets based on dynamic tick
      final double angle = (x / width * 4 * pi) + (waveProgress * 2 * pi);
      // Height of wave is dampened if not playing
      final double amplitude = isPlaying ? 16.0 * sin(x / width * pi) : 2.0;
      final double y = midY + sin(angle) * amplitude;
      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);

    // Draw secondary lighter phase wave for deep layered aesthetic
    final secondaryPaint = Paint()
      ..color = waveColor.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final secondaryPath = Path();
    secondaryPath.moveTo(0, midY);
    for (double x = 0; x <= width; x++) {
      final double angle = (x / width * 3.5 * pi) - (waveProgress * 2 * pi) + pi;
      final double amplitude = isPlaying ? 10.0 * sin(x / width * pi) : 1.0;
      final double y = midY + sin(angle) * amplitude;
      secondaryPath.lineTo(x, y);
    }

    canvas.drawPath(secondaryPath, secondaryPaint);
  }

  @override
  bool shouldRepaint(covariant WaveformPainter oldDelegate) {
    return oldDelegate.waveProgress != waveProgress || oldDelegate.isPlaying != isPlaying;
  }
}
