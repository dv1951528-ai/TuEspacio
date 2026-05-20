import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tuespacio/core/database/app_provider.dart';
import 'package:tuespacio/core/theme/app_theme.dart';
import 'package:tuespacio/features/community/login_screen.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  String _selectedCategory = 'Todos';

  final List<String> _categories = [
    'Todos',
    'Ansiedad de Exámenes',
    'Soledad',
    'Desahogo general',
    'Éxitos'
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        if (!provider.isLoggedIn) {
          return const LoginScreen();
        }

        final name = provider.userNickname; // Usar apodo para consistencia en la comunidad
        final posts = provider.communityPosts;

        // Filter posts
        final filteredPosts = _selectedCategory == 'Todos'
            ? posts
            : posts.where((p) => p['category'] == _selectedCategory).toList();

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cabecera Global Estilo Calmind
                _buildGlobalHeader(context, provider, name),

                // --- CATEGORIES FILTER SLIDER ---
                SizedBox(
                  height: 38,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final isSelected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: ChoiceChip(
                          label: Text(
                            cat,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected ? AppTheme.primary : const Color(0xFF5A637A),
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (val) {
                            setState(() {
                              _selectedCategory = cat;
                            });
                          },
                          selectedColor: AppTheme.primary.withValues(alpha: 0.15),
                          backgroundColor: Colors.white,
                          checkmarkColor: AppTheme.primary,
                          side: BorderSide(
                            color: isSelected ? AppTheme.primary : const Color(0xFFEAECEF),
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),

                // --- POST FEED ---
                Expanded(
                  child: filteredPosts.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('🕸️', style: TextStyle(fontSize: 44)),
                              const SizedBox(height: 12),
                              Text(
                                'No hay publicaciones en esta categoría.',
                                style: const TextStyle(
                                  fontFamily: 'Comfortaa',
                                  fontSize: 16,
                                  color: Color(0xFF5A637A),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 160),
                          itemCount: filteredPosts.length,
                          itemBuilder: (context, index) {
                            final post = filteredPosts[index];
                            return _buildPostCard(context, provider, post);
                          },
                        ),
                ),
              ],
            ),
          ),
          floatingActionButton: Padding(
            padding: const EdgeInsets.only(bottom: 74), // Floating over navigation bar
            child: FloatingActionButton.extended(
              onPressed: () => _showNewPostSheet(context, provider),
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              label: const Text(
                'Publicar Anónimamente',
                style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5, fontSize: 13),
              ),
              icon: const Icon(Icons.edit_note_rounded),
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
          // Botón del Perfil de la Comunidad y Botón SOS en un Row
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => _showSessionDialog(context, provider),
                child: Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFEAECEF), width: 1.2),
                    boxShadow: const [AppTheme.softShadow],
                  ),
                  child: Center(
                    child: Text(
                      provider.userAvatar,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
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
        ],
      ),
    );
  }

  // Diálogo para gestionar la sesión del usuario del Foro
  void _showSessionDialog(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFFEAECEF), width: 1.2),
          ),
          title: Text(
            'Tu Perfil del Foro',
            style: GoogleFonts.comfortaa(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 72,
                width: 72,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.primaryLight, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    provider.userAvatar,
                    style: const TextStyle(fontSize: 34),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '@${provider.userNickname}',
                style: GoogleFonts.comfortaa(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Estás participando de forma anónima y segura en el foro de bienestar para expresarte con libertad.',
                style: GoogleFonts.comfortaa(
                  color: AppTheme.textSecondary,
                  fontSize: 11.5,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Volver',
                style: GoogleFonts.comfortaa(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.1),
                elevation: 0,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.pop(context);
                provider.logout();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Has cerrado sesión de forma segura.',
                      style: GoogleFonts.comfortaa(fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    backgroundColor: AppTheme.textSecondary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                );
              },
              child: Text(
                'Cerrar Sesión',
                style: GoogleFonts.comfortaa(
                  color: const Color(0xFFEF4444),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        );
      },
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

  // --- POST CARD DESIGN ---
  Widget _buildPostCard(BuildContext context, AppProvider provider, Map<String, dynamic> post) {
    final String id = post['id'] ?? '';
    final String avatar = post['authorAvatar'] ?? '🐱';
    final String text = post['text'] ?? '';
    final String category = post['category'] ?? 'Desahogo general';
    final String timestampStr = post['timestamp'] ?? '';
    final int supports = post['supportCount'] ?? 0;
    final int hugs = post['hugCount'] ?? 0;
    final int represented = post['representedCount'] ?? 0;
    final List<dynamic> comments = post['comments'] ?? [];

    String timeFormatted = 'Hace poco';
    if (timestampStr.isNotEmpty) {
      try {
        final dt = DateTime.parse(timestampStr);
        timeFormatted = DateFormat('hh:mm a', 'es').format(dt);
      } catch (_) {
        timeFormatted = timestampStr;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppTheme.glassBoxDecoration(
        borderColor: const Color(0xFFEAECEF),
        fillColor: Colors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        height: 38,
                        width: 38,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF5F6FC),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(avatar, style: const TextStyle(fontSize: 20)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Estudiante Anónimo',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF0F1A3C),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              timeFormatted,
                              style: const TextStyle(color: Color(0xFF8C95A8), fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      category,
                      style: const TextStyle(color: AppTheme.primary, fontSize: 10, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Content text
            Text(
              text,
              style: const TextStyle(color: Color(0xFF0F1A3C), fontSize: 13.5, height: 1.45),
            ),
            const Divider(color: Color(0xFFEAECEF), height: 24),

            // Reactions and Comments panel
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _buildReactBtn(context, '🤗', hugs, () => provider.reactToPost(id, 'hug')),
                      _buildReactBtn(context, '❤️', supports, () => provider.reactToPost(id, 'support')),
                      _buildReactBtn(context, '🤝', represented, () => provider.reactToPost(id, 'represented')),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => _showCommentsSheet(context, provider, id, comments),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.comment_bank_outlined, color: AppTheme.primary, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '${comments.length}',
                        style: const TextStyle(color: Color(0xFF0F1A3C), fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReactBtn(BuildContext context, String label, int count, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F6FC),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '$label $count',
          style: const TextStyle(color: Color(0xFF5A637A), fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // --- NEW ANONYMOUS POST BOTTOM SHEET ---
  void _showNewPostSheet(BuildContext context, AppProvider provider) {
    final postController = TextEditingController();
    String selectedCat = 'Desahogo general';
    
    final List<String> avatars = ['🦊', '🐨', '🐼', '🦁', '🦄', '🐸', '🐝', '🐙', '🦖', '🦕', '🦉', '🐱', '🐶'];
    if (!avatars.contains(provider.userAvatar)) {
      avatars.insert(0, provider.userAvatar);
    }
    String chosenAvatar = provider.userAvatar;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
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
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).viewInsets.bottom + 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        height: 5,
                        width: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAECEF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Publicar en el Foro',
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
                    const SizedBox(height: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Avatar choice
                            const Text(
                              'Elige tu avatar anónimo',
                              style: TextStyle(
                                fontFamily: 'Comfortaa',
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF0F1A3C),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 50,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: avatars.length,
                                itemBuilder: (context, index) {
                                  final av = avatars[index];
                                  final isSel = chosenAvatar == av;
                                  return GestureDetector(
                                    onTap: () {
                                      setSheetState(() {
                                        chosenAvatar = av;
                                      });
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 150),
                                      margin: const EdgeInsets.symmetric(horizontal: 5),
                                      height: 44,
                                      width: 44,
                                      decoration: BoxDecoration(
                                        color: isSel ? AppTheme.primary.withValues(alpha: 0.15) : const Color(0xFFF5F6FC),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSel ? AppTheme.primary : Colors.transparent,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(av, style: const TextStyle(fontSize: 22)),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Category choice
                            const Text(
                              'Selecciona una Categoría',
                              style: TextStyle(
                                fontFamily: 'Comfortaa',
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF0F1A3C),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _categories.where((c) => c != 'Todos').map((cat) {
                                final isSel = selectedCat == cat;
                                return ChoiceChip(
                                  label: Text(
                                    cat,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isSel ? AppTheme.primary : const Color(0xFF5A637A),
                                      fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                  selected: isSel,
                                  onSelected: (val) {
                                    setSheetState(() {
                                      selectedCat = cat;
                                    });
                                  },
                                  selectedColor: AppTheme.primary.withValues(alpha: 0.15),
                                  backgroundColor: const Color(0xFFF5F6FC),
                                  checkmarkColor: AppTheme.primary,
                                  side: BorderSide(
                                    color: isSel ? AppTheme.primary : const Color(0xFFEAECEF),
                                    width: 1.2,
                                  ),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 18),

                            // Writing text box
                            const Text(
                              '¿Qué quieres compartir hoy?',
                              style: TextStyle(
                                fontFamily: 'Comfortaa',
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF0F1A3C),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: postController,
                              maxLines: 5,
                              maxLength: 250,
                              style: const TextStyle(color: Color(0xFF0F1A3C), fontSize: 14),
                              decoration: InputDecoration(
                                hintText: 'Comparte tus pensamientos, frustraciones o pequeños éxitos. Recuerda ser respetuoso y solidario.',
                                hintStyle: const TextStyle(color: Color(0xFF8C95A8), fontSize: 13),
                                fillColor: const Color(0xFFF5F6FC),
                                filled: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Submit
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                onPressed: () {
                                  if (postController.text.trim().isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Escribe un texto antes de enviar.')),
                                    );
                                    return;
                                  }

                                  provider.addCommunityPost(
                                    text: postController.text.trim(),
                                    category: selectedCat,
                                    avatar: chosenAvatar,
                                  );

                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Publicado anónimamente en el foro'),
                                      backgroundColor: AppTheme.secondary,
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Publicar en el Foro',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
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
      },
    );
  }

  // --- DISCUSSION COMMENTS THREAD SHEET ---
  void _showCommentsSheet(BuildContext context, AppProvider provider, String postId, List<dynamic> comments) {
    final commentController = TextEditingController();
    
    final String chosenAvatar = provider.userAvatar;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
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
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        height: 5,
                        width: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAECEF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Comentarios (${comments.length})',
                      style: const TextStyle(
                        fontFamily: 'Comfortaa',
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color(0xFF0F1A3C),
                      ),
                    ),
                    const Divider(color: Color(0xFFEAECEF), height: 24),

                    // Comments list
                    Expanded(
                      child: comments.isEmpty
                          ? const Center(
                              child: Text(
                                'Aún no hay comentarios. ¡Sé el primero en brindar una palabra de apoyo!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Color(0xFF8C95A8), fontSize: 13),
                              ),
                            )
                          : ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              itemCount: comments.length,
                              itemBuilder: (context, index) {
                                final comm = comments[index];
                                final author = comm['author'] ?? '👤';
                                final text = comm['text'] ?? '';
                                final time = comm['timestamp'] ?? '';

                                String timeFormatted = 'Reciente';
                                if (time.isNotEmpty) {
                                  try {
                                    final dt = DateTime.parse(time);
                                    timeFormatted = DateFormat('hh:mm a', 'es').format(dt);
                                  } catch (_) {}
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        height: 32,
                                        width: 32,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFF5F6FC),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(author, style: const TextStyle(fontSize: 16)),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF5F6FC),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  const Text(
                                                    'Compañero',
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 11,
                                                      color: AppTheme.primary,
                                                    ),
                                                  ),
                                                  Text(
                                                    timeFormatted,
                                                    style: const TextStyle(color: Color(0xFF8C95A8), fontSize: 9),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                text,
                                                style: const TextStyle(fontSize: 12.5, color: Color(0xFF0F1A3C), height: 1.35),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    const Divider(color: Color(0xFFEAECEF), height: 16),

                    // Add comment form
                    Row(
                      children: [
                        Container(
                          height: 36,
                          width: 36,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF5F6FC),
                            shape: BoxShape.circle,
                          ),
                          child: Center(child: Text(chosenAvatar, style: const TextStyle(fontSize: 18))),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: commentController,
                            style: const TextStyle(color: Color(0xFF0F1A3C), fontSize: 13),
                            decoration: InputDecoration(
                              hintText: 'Escribe un comentario reconfortante...',
                              hintStyle: const TextStyle(color: Color(0xFF8C95A8), fontSize: 12),
                              fillColor: const Color(0xFFF5F6FC),
                              filled: true,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            if (commentController.text.trim().isEmpty) return;

                            provider.addCommentToPost(
                              postId,
                              text: commentController.text.trim(),
                              avatar: chosenAvatar,
                            );

                            commentController.clear();
                            setSheetState(() {
                              // Reload the state inside sheet
                              comments = provider.communityPosts.firstWhere((element) => element['id'] == postId)['comments'];
                            });
                            // Keep user informed
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Comentario publicado'), duration: Duration(seconds: 1)),
                            );
                          },
                          child: Container(
                            height: 38,
                            width: 38,
                            decoration: const BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.send_rounded, color: Colors.white, size: 16),
                          ),
                        ),
                      ],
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
}
