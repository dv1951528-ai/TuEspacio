import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:tuespacio/core/database/app_provider.dart';
import 'package:tuespacio/core/theme/app_theme.dart';
import 'package:tuespacio/core/database/local_storage.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> with SingleTickerProviderStateMixin {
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

        if (provider.supportInitialTab == 1) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _tabController.animateTo(1);
            provider.clearSupportInitialTab();
          });
        }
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
                      color: const Color(0xFFF5F6FC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFEAECEF), width: 1.2),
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
                      unselectedLabelColor: const Color(0xFF5A637A),
                      labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'Comfortaa'),
                      tabs: const [
                        Tab(text: 'Psicólogos'),
                        Tab(text: 'SOS Inmediato'),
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
                      _buildPsychologistsTab(context, provider),
                      _buildSOSTab(context, provider),
                    ],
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
              _tabController.animateTo(1); // Redirige directamente al panel SOS de esta pantalla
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

  // --- TAB 1: PSYCHOLOGISTS DIRECTORY & BOOKING ---
  Widget _buildPsychologistsTab(BuildContext context, AppProvider provider) {
    final specialists = LocalStorage.getPsychologists();
    final appointments = provider.appointments;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      children: [
        // Scheduled appointments list (if any exists)
        if (appointments.isNotEmpty) ...[
          const Text(
            'Tus Citas Programadas',
            style: TextStyle(
              fontFamily: 'Comfortaa',
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppTheme.secondary,
            ),
          ),
          const SizedBox(height: 10),
          ...appointments.map((app) {
            final id = app['id'] ?? '';
            final name = app['psychologistName'] ?? '';
            final dateStr = app['dateTime'] ?? '';

            String formattedDate = dateStr;
            try {
              final dt = DateTime.parse(dateStr);
              formattedDate = DateFormat("EEEE dd 'de' MMMM, hh:mm a", 'es').format(dt);
            } catch (_) {}

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2), width: 1.0),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_available_rounded, color: AppTheme.primary, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontFamily: 'Comfortaa',
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF0F1A3C),
                          ),
                        ),
                        Text(
                          formattedDate,
                          style: const TextStyle(color: Color(0xFF5A637A), fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      provider.cancelAppointment(id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Cita cancelada con éxito')),
                      );
                    },
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(color: AppTheme.error, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 20),
        ],

        const Text(
          'Directorio de Terapeutas',
          style: TextStyle(
            fontFamily: 'Comfortaa',
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Color(0xFF0F1A3C),
          ),
        ),
        const SizedBox(height: 12),

        // List specialists
        ...specialists.map((psy) {
          final id = psy['id'] ?? '';
          final name = psy['name'] ?? '';
          final specialty = psy['specialty'] ?? '';
          final rating = psy['rating'] ?? 4.8;
          final img = psy['image'] ?? '';
          final desc = psy['description'] ?? '';
          final avail = psy['availability'] ?? '';
          final phone = psy['phone'] ?? '';

          return Container(
            margin: const EdgeInsets.only(bottom: 18),
            decoration: AppTheme.glassBoxDecoration(
              borderColor: const Color(0xFFEAECEF),
              fillColor: Colors.white,
            ),
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          height: 64,
                          width: 64,
                          color: const Color(0xFFF5F6FC),
                          child: Image.network(
                            img,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.0,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(child: Icon(Icons.person_rounded, size: 32, color: Color(0xFF8C95A8)));
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontFamily: 'Comfortaa',
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Color(0xFF0F1A3C),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              specialty,
                              style: const TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  rating.toString(),
                                  style: const TextStyle(
                                    color: Color(0xFF0F1A3C),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '•  $avail',
                                    style: const TextStyle(color: Color(0xFF8C95A8), fontSize: 11),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    desc,
                    style: const TextStyle(color: Color(0xFF5A637A), fontSize: 12.5, height: 1.4),
                  ),
                  const Divider(color: Color(0xFFEAECEF), height: 24),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final useVertical = constraints.maxWidth < 280;
                      final contactButton = OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.primary),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline_rounded, color: AppTheme.primary, size: 16),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Contactar',
                            style: TextStyle(color: AppTheme.primary, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                        onPressed: () => _launchPhone(phone),
                      );

                      final bookButton = ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 16),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Agendar Cita',
                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                        onPressed: () => _showBookingSheet(context, provider, id, name),
                      );

                      if (useVertical) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            contactButton,
                            const SizedBox(height: 8),
                            bookButton,
                          ],
                        );
                      } else {
                        return Row(
                          children: [
                            Expanded(child: contactButton),
                            const SizedBox(width: 12),
                            Expanded(child: bookButton),
                          ],
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // --- TAB 2: SOS EMERGENCY CRISIS PANEL & INTERACTIVE BREATHING ---
  Widget _buildSOSTab(BuildContext context, AppProvider provider) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      children: [
        // EMERGENCY CRISIS BANNER (Estilo Calmind: Rosa pastel suave y elegante)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF5F5), // Rosa pastel sumamente suave
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFFEB2B2), width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.crisis_alert_rounded, color: Color(0xFFEF4444), size: 24),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    '¿Estás en Crisis?',
                    style: TextStyle(
                      fontFamily: 'Comfortaa',
                      color: Color(0xFF9B1C1C), // Rojo vino elegante
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Si estás experimentando un ataque de pánico, ansiedad extrema, o tienes pensamientos autodestructivos, por favor pulsa el botón de abajo. Recuerda que no estás solo y siempre hay ayuda disponible.',
                style: TextStyle(color: Color(0xFF7F1D1D), fontSize: 13, height: 1.45),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF4444),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 2,
                        shadowColor: const Color(0x33EF4444),
                      ),
                      icon: const Icon(Icons.phone_in_talk_rounded, color: Colors.white),
                      label: const Text(
                        'Llamar Línea de Vida (911)',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      onPressed: () => _launchPhone('911'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // INTERACTIVE 4-7-8 CARDIAC COHERENCE BREATHING EXERCISE
        const Text(
          'Respiración Antiansiedad (4-7-8)',
          style: TextStyle(
            fontFamily: 'Comfortaa',
            fontWeight: FontWeight.bold,
            fontSize: 17,
            color: Color(0xFF0F1A3C),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Un ejercicio rápido clínicamente probado para reducir la adrenalina y estabilizar tu ritmo cardíaco en momentos de estrés o pánico.',
          style: TextStyle(color: Color(0xFF8C95A8), fontSize: 12),
        ),
        const SizedBox(height: 14),
        const BreathingExerciseWidget(),
      ],
    );
  }

  // Launch real system dialer
  Future<void> _launchPhone(String phone) async {
    final Uri telUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(telUri)) {
      await launchUrl(telUri);
    } else {
      debugPrint('No se pudo abrir el marcador para $phone');
    }
  }

  // --- BOOKING SHEET FOR APPOINTMENTS ---
  void _showBookingSheet(BuildContext context, AppProvider provider, String psyId, String psyName) {
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = const TimeOfDay(hour: 15, minute: 0);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.55,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x11000000),
                    blurRadius: 20,
                    offset: Offset(0, -5),
                  )
                ],
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Agendar Sesión',
                        style: TextStyle(
                          fontFamily: 'Comfortaa',
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Color(0xFF0F1A3C),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Color(0xFF8C95A8)),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFFEAECEF)),
                  const SizedBox(height: 12),
                  Text(
                    'Con: $psyName',
                    style: const TextStyle(
                      fontFamily: 'Comfortaa',
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Date selector widget button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Seleccionar Fecha:',
                        style: TextStyle(fontSize: 14, color: Color(0xFF0F1A3C)),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.calendar_today_rounded, size: 16, color: AppTheme.primary),
                        label: Text(
                          DateFormat('dd MMMM, yyyy', 'es').format(selectedDate),
                          style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 30)),
                            locale: const Locale('es', 'ES'),
                          );
                          if (picked != null) {
                            setSheetState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Time selector widget button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Seleccionar Hora:',
                        style: TextStyle(fontSize: 14, color: Color(0xFF0F1A3C)),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.access_time_rounded, size: 16, color: AppTheme.primary),
                        label: Text(
                          selectedTime.format(context),
                          style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                        ),
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: selectedTime,
                          );
                          if (picked != null) {
                            setSheetState(() {
                              selectedTime = picked;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const Spacer(),

                  // Confirm Book Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        // Merge date and time
                        final mergedDateTime = DateTime(
                          selectedDate.year,
                          selectedDate.month,
                          selectedDate.day,
                          selectedTime.hour,
                          selectedTime.minute,
                        );

                        provider.scheduleAppointment(
                          psychologistId: psyId,
                          psychologistName: psyName,
                          dateTime: mergedDateTime,
                        );

                        Navigator.pop(context);

                        // Success confirmation popup
                        _showBookingSuccessDialog(context, psyName, mergedDateTime);
                      },
                      child: const Text('Confirmar Agendamiento', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showBookingSuccessDialog(BuildContext context, String psyName, DateTime dt) {
    final format = DateFormat("EEEE dd 'de' MMMM 'a las' hh:mm a", 'es').format(dt);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFFEAECEF), width: 1.2),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_outline_rounded, color: AppTheme.secondary, size: 64),
              const SizedBox(height: 18),
              const Text(
                '¡Cita Agendada Exitosamente!',
                style: TextStyle(
                  fontFamily: 'Comfortaa',
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF0F1A3C),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Tu sesión con $psyName ha sido registrada para el $format.',
                style: const TextStyle(color: Color(0xFF5A637A), fontSize: 13, height: 1.45),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}

// --- THERAPEUTIC BREATHING WIDGET (HEART COHERENCE 4-7-8 ENGINE) ---
class BreathingExerciseWidget extends StatefulWidget {
  const BreathingExerciseWidget({super.key});

  @override
  State<BreathingExerciseWidget> createState() => _BreathingExerciseWidgetState();
}

class _BreathingExerciseWidgetState extends State<BreathingExerciseWidget> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  
  bool _isRunning = false;
  String _currentStepText = 'Pulsa Iniciar para calmarte';
  String _stepLabel = 'Listo';
  Color _circleColor = AppTheme.primary;
  
  Timer? _exerciseTimer;
  int _secondsLeft = 0;
  int _cycleCount = 0;
  int _statePhase = 0; // 0 = Idle, 1 = Inhale(4s), 2 = Hold(7s), 3 = Exhale(8s)

  @override
  void initState() {
    super.initState();
    // Handles circles scaling
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.6).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _exerciseTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  void _startExercise() {
    setState(() {
      _isRunning = true;
      _cycleCount = 1;
      _statePhase = 1; // Start inhale
    });
    _runPhaseLoop();
  }

  void _stopExercise() {
    _exerciseTimer?.cancel();
    _animController.reset();
    setState(() {
      _isRunning = false;
      _statePhase = 0;
      _currentStepText = 'Pulsa Iniciar para calmarte';
      _stepLabel = 'Listo';
      _circleColor = AppTheme.primary;
    });
  }

  void _runPhaseLoop() {
    _exerciseTimer?.cancel();

    if (_statePhase == 1) {
      // INHALE: 4 seconds
      setState(() {
        _currentStepText = 'Inhala lento por la nariz...';
        _stepLabel = 'Inhala';
        _circleColor = AppTheme.accent;
        _secondsLeft = 4;
      });
      // Expand circle over 4s
      _animController.duration = const Duration(seconds: 4);
      _animController.forward();
    } else if (_statePhase == 2) {
      // HOLD: 7 seconds
      setState(() {
        _currentStepText = 'Mantén el aire en tus pulmones...';
        _stepLabel = 'Sostén';
        _circleColor = AppTheme.secondary;
        _secondsLeft = 7;
      });
      // Circle remains static (fully expanded)
    } else if (_statePhase == 3) {
      // EXHALE: 8 seconds
      setState(() {
        _currentStepText = 'Exhala suavemente por la boca...';
        _stepLabel = 'Exhala';
        _circleColor = const Color(0xFFEF4444);
        _secondsLeft = 8;
      });
      // Shrink circle over 8s
      _animController.duration = const Duration(seconds: 8);
      _animController.reverse();
    }

    _exerciseTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 1) {
        setState(() {
          _secondsLeft--;
        });
      } else {
        timer.cancel();
        // Transition to next phase
        setState(() {
          if (_statePhase == 1) {
            _statePhase = 2; // Inhale -> Hold
          } else if (_statePhase == 2) {
            _statePhase = 3; // Hold -> Exhale
          } else if (_statePhase == 3) {
            _statePhase = 1; // Exhale -> Inhale (New cycle)
            _cycleCount++;
          }
        });
        _runPhaseLoop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: AppTheme.glassBoxDecoration(
        borderColor: const Color(0xFFEAECEF),
        fillColor: Colors.white,
      ),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          // Animated breathing circles deck
          SizedBox(
            height: 240, // Increased height to comfortably house the 220px expanded circle
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer glowing rings pulsating
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      height: 140,
                      width: 140,
                      decoration: BoxDecoration(
                        color: _circleColor.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                        border: Border.all(color: _circleColor.withValues(alpha: 0.2), width: 1.5),
                      ),
                    ),
                  ),
                  // Middle ring
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    height: 120,
                    width: 120,
                    decoration: BoxDecoration(
                      color: _circleColor.withValues(alpha: 0.04),
                      shape: BoxShape.circle,
                      border: Border.all(color: _circleColor.withValues(alpha: 0.08), width: 1.2),
                    ),
                  ),
                  // Inner Core Circle
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    height: 100,
                    width: 100,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [_circleColor, _circleColor.withValues(alpha: 0.75)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _circleColor.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _stepLabel,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          if (_isRunning) ...[
                            const SizedBox(height: 2),
                            Text(
                              '${_secondsLeft}s',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
                            ),
                          ]
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Instruction textual prompts
          Text(
            _currentStepText,
            style: const TextStyle(
              fontFamily: 'Comfortaa',
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF0F1A3C),
            ),
            textAlign: TextAlign.center,
          ),
          if (_isRunning) ...[
            const SizedBox(height: 6),
            Text(
              'Ciclo número: $_cycleCount',
              style: const TextStyle(color: Color(0xFF8C95A8), fontSize: 12),
            ),
          ],
          const SizedBox(height: 22),

          // Controls Play/Stop Button
          SizedBox(
            width: 140,
            height: 44,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _isRunning ? const Color(0xFFF5F6FC) : AppTheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: _isRunning ? const Color(0xFFEAECEF) : Colors.transparent, width: 1.2),
                ),
                elevation: _isRunning ? 0 : 2,
              ),
              onPressed: _isRunning ? _stopExercise : _startExercise,
              child: Text(
                _isRunning ? 'Pausar' : 'Iniciar',
                style: TextStyle(
                  color: _isRunning ? const Color(0xFF5A637A) : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
