import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tuespacio/core/database/app_provider.dart';
import 'package:tuespacio/core/theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  
  final List<String> _avatars = ['🦊', '🐨', '🐼', '🦁', '🦄', '🐸', '🐙', '🐝', '🦖', '🦉', '🐱', '🐶'];
  String _selectedAvatar = '🦊';
  bool _isLoading = false;

  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final messenger = ScaffoldMessenger.of(context);
      final nickname = _nicknameController.text.trim();
      final avatar = _selectedAvatar;

      // Simulate a small delay for premium feels (checking credentials)
      await Future.delayed(const Duration(milliseconds: 1200));

      if (!mounted) return;

      final provider = Provider.of<AppProvider>(context, listen: false);
      await provider.login(nickname, avatar);

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '¡Bienvenido a la comunidad, $avatar $nickname!',
            style: GoogleFonts.comfortaa(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: AppTheme.primaryDark,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          // --- DETALLES DE CORRIENTE Y DEGRADADOS DE ENSUEÑO DE FONDO ---
          Positioned(
            top: -100,
            left: -50,
            child: Container(
              width: screenSize.width * 0.8,
              height: screenSize.width * 0.8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primary.withValues(alpha: 0.25),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -50,
            child: Container(
              width: screenSize.width * 0.7,
              height: screenSize.width * 0.7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.secondary.withValues(alpha: 0.25),
              ),
            ),
          ),
          // Blur de alta calidad sobre los círculos flotantes
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
              child: Container(color: Colors.transparent),
            ),
          ),

          // --- CONTENIDO SCROLLABLE ---
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo de la Aplicación Animado
                      ScaleTransition(
                        scale: _scaleAnimation,
                        child: Container(
                          height: 90,
                          width: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primary.withValues(alpha: 0.35),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                            image: const DecorationImage(
                              image: AssetImage('assets/images/app_logo.png'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Textos de Bienvenida
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          children: [
                            Text(
                              'Únete a la Comunidad',
                              style: GoogleFonts.comfortaa(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'Elige un apodo y tu avatar favorito para expresarte de manera segura y sin juicios en nuestro espacio de apoyo.',
                                style: GoogleFonts.comfortaa(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary,
                                  height: 1.45,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // --- FORM CONTAINER CON EFECTO VIDRIO (GLASSMORPHISM) ---
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: Container(
                          width: double.infinity,
                          decoration: AppTheme.glassBoxDecoration(
                            borderRadius: 28,
                            borderColor: Colors.white.withValues(alpha: 0.6),
                            fillColor: Colors.white.withValues(alpha: 0.8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(22.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Campo Apodo
                                Text(
                                  'Tu apodo o pseudónimo',
                                  style: GoogleFonts.comfortaa(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _nicknameController,
                                  style: GoogleFonts.comfortaa(
                                    fontSize: 14,
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Por favor ingresa un apodo';
                                    }
                                    if (value.trim().length < 3) {
                                      return 'El apodo debe tener al menos 3 letras';
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Ej. AstroFénix, EstudianteFeliz',
                                    hintStyle: GoogleFonts.comfortaa(
                                      color: AppTheme.textMuted,
                                      fontSize: 13,
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.alternate_email_rounded,
                                      color: AppTheme.primaryDark,
                                      size: 18,
                                    ),
                                    fillColor: const Color(0xFFF5F6FC),
                                    filled: true,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
                                    ),
                                    errorStyle: GoogleFonts.comfortaa(fontSize: 11),
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // Selector de Avatar
                                Text(
                                  'Elige tu Avatar de la comunidad',
                                  style: GoogleFonts.comfortaa(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                // Grid selector interactivo
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 6,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                  ),
                                  itemCount: _avatars.length,
                                  itemBuilder: (context, index) {
                                    final avatar = _avatars[index];
                                    final isSelected = _selectedAvatar == avatar;

                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedAvatar = avatar;
                                        });
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        curve: Curves.easeOutCubic,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppTheme.primary.withValues(alpha: 0.18)
                                              : const Color(0xFFF5F6FC),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isSelected ? AppTheme.primaryDark : Colors.transparent,
                                            width: 1.8,
                                          ),
                                          boxShadow: isSelected
                                              ? [
                                                  BoxShadow(
                                                    color: AppTheme.primary.withValues(alpha: 0.25),
                                                    blurRadius: 8,
                                                    spreadRadius: 1,
                                                  )
                                                ]
                                              : [],
                                        ),
                                        child: Center(
                                          child: AnimatedScale(
                                            scale: isSelected ? 1.25 : 1.0,
                                            duration: const Duration(milliseconds: 200),
                                            child: Text(
                                              avatar,
                                              style: const TextStyle(fontSize: 20),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Botón de Enviar con sombra de neón y cargador
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: double.infinity,
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: AppTheme.primaryGradient,
                            boxShadow: _isLoading
                                ? []
                                : AppTheme.neonShadow(color: AppTheme.primaryDark, opacity: 0.35),
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            ),
                            onPressed: _isLoading ? null : _handleLogin,
                            child: _isLoading
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Entrar a la Comunidad',
                                        style: GoogleFonts.comfortaa(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.5,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
