import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tuespacio/core/database/app_provider.dart';
import 'package:tuespacio/core/theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final profile = provider.userProfile;
        final name = profile['name'] ?? 'Estudiante';
        
        // Find last diary stress level
        String lastStressLevel = 'Bajo';
        String lastStressAdvice = 'Registra tu primer estado emocional en el diario para activar el análisis.';
        if (provider.diaries.isNotEmpty) {
          lastStressLevel = provider.diaries.first['stressLevel'] ?? 'Bajo';
          lastStressAdvice = provider.diaries.first['stressAdvice'] ?? '';
        }

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: SafeArea(
            child: Column(
              children: [
                // --- CABECERA GLOBAL ESTILO CALMIND ---
                _buildGlobalHeader(context, provider, name),
                
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20.0, 0.0, 20.0, 80.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- FRASE DEL DÍA DEGRADADO CON ILUSTRACIÓN ---
                        _buildDreamyQuoteCard(context, provider),
                        const SizedBox(height: 24),

                        // --- DETECTOR IA DE ESTRÉS (TARJETA BLANCA) ---
                        _buildStressStatusCard(context, lastStressLevel, lastStressAdvice, provider.diaries.isNotEmpty),
                        const SizedBox(height: 24),

                        // --- accesos rápidos 2x2 ---
                        _buildQuickActionsGrid(context, provider),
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

  // --- FRASE DEL DÍA DEGRADADO CON ILUSTRACIÓN ---
  Widget _buildDreamyQuoteCard(BuildContext context, AppProvider provider) {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF7B91F9), Color(0xFF9EA7FC), Color(0xFFC0A2FB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [AppTheme.softShadow],
      ),
      child: Stack(
        children: [
          // Ilustración sutil abstracta en el fondo derecho (simulando la chica leyendo)
          Positioned(
            right: 0,
            bottom: 0,
            top: 0,
            width: 140,
            child: Opacity(
              opacity: 0.18,
              child: CustomPaint(
                painter: GirlReadingSilhouettePainter(),
              ),
            ),
          ),
          // Contenido principal de la tarjeta
          Padding(
            padding: const EdgeInsets.all(22.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.15), width: 1),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.spa_rounded, color: Colors.white, size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Frase del día',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded, color: Colors.white70, size: 20),
                      onPressed: () => provider.rotateQuote(),
                      tooltip: 'Cambiar frase',
                    ),
                  ],
                ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Text(
                        '"${provider.quoteOfTheDay}"',
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontFamily: 'Comfortaa',
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    '- ${provider.quoteAuthor}',
                    style: const TextStyle(
                      fontFamily: 'Comfortaa',
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- DETECTOR IA DE ESTRÉS (TARJETA BLANCA) ---
  Widget _buildStressStatusCard(BuildContext context, String level, String advice, bool hasDiaries) {
    Color stressColor = const Color(0xFF8B75F3); // Lila suave base
    IconData iconData = Icons.psychology_rounded;

    if (hasDiaries) {
      if (level == 'Medio') {
        stressColor = AppTheme.secondary; // Azul celeste
      } else if (level == 'Alto') {
        stressColor = AppTheme.accent; // Rojo/coral
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassBoxDecoration(
        borderColor: const Color(0xFFEAECEF),
        fillColor: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: stressColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(iconData, color: stressColor, size: 20),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasDiaries ? 'Estado de estrés: $level' : 'Detector IA de estrés',
                    style: const TextStyle(
                      fontFamily: 'Comfortaa',
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F1A3C),
                    ),
                  ),
                  const SizedBox(height: 1),
                  const Text(
                    'Basado en tus últimas entradas',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF8C95A8),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            advice,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF5A637A),
            ),
          ),
        ],
      ),
    );
  }

  // --- accesos rápidos 2x2 ---
  Widget _buildQuickActionsGrid(BuildContext context, AppProvider provider) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                context,
                title: 'Diario',
                subtitle: 'Registra cómo te sientes',
                icon: Icons.book_rounded,
                onTap: () => provider.setNavigationTab(1),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildActionCard(
                context,
                title: 'Música',
                subtitle: 'Relájate ahora',
                icon: Icons.music_note_rounded,
                onTap: () => provider.setNavigationTab(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                context,
                title: 'Comunidad',
                subtitle: 'No estás solo',
                icon: Icons.people_rounded,
                onTap: () => provider.setNavigationTab(3),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildActionCard(
                context,
                title: 'Psicólogo',
                subtitle: 'Habla con un pro',
                icon: Icons.phone_rounded,
                onTap: () => provider.setNavigationTab(4),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: AppTheme.glassBoxDecoration(
          borderColor: const Color(0xFFEAECEF),
          fillColor: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 38,
              width: 38,
              decoration: const BoxDecoration(
                color: Color(0xFFF2F0FF),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  icon,
                  color: const Color(0xFF8B75F3),
                  size: 18,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Comfortaa',
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F1A3C),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF8C95A8),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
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
}

// Custom Painter to draw a sutil abstract silhouette representing a girl reading
class GirlReadingSilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    // Draw wavy abstract circles representing hair and silhouette reading a book
    canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.4), 45, paint);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.35), 35, paint);
    canvas.drawCircle(Offset(size.width * 0.6, size.height * 0.6), 55, paint);
    
    // Draw abstract book shapes
    final path = Path()
      ..moveTo(size.width * 0.2, size.height * 0.9)
      ..lineTo(size.width * 0.5, size.height * 0.7)
      ..lineTo(size.width * 0.8, size.height * 0.9)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Extensión para simplificar colores con opacidad constante
extension TextStyleExtensions on TextStyle {
  static const Color whiteEfficacy = Color(0xD8FFFFFF);
}
