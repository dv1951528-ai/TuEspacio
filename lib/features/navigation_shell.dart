import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tuespacio/core/database/app_provider.dart';
import 'package:tuespacio/core/theme/app_theme.dart';
import 'package:tuespacio/features/home/home_screen.dart';
import 'package:tuespacio/features/diary/diary_screen.dart';
import 'package:tuespacio/features/community/community_screen.dart';
import 'package:tuespacio/features/music/music_screen.dart';
import 'package:tuespacio/features/support/support_screen.dart';

class NavigationShell extends StatefulWidget {
  const NavigationShell({super.key});

  @override
  State<NavigationShell> createState() => _NavigationShellState();
}

class _NavigationShellState extends State<NavigationShell> {
  int _currentIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
    }
    // Sincronizar el estado del provider si es diferente
    final provider = Provider.of<AppProvider>(context, listen: false);
    if (provider.navigationTab != index) {
      provider.setNavigationTab(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to provider redirection state to trigger Support Tab transition safely
    final provider = Provider.of<AppProvider>(context);
    
    // Si el provider indica otra pestaña, sincronizar el PageView
    if (provider.navigationTab != _currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onTabSelected(provider.navigationTab);
      });
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.background,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            // Page body with PageView for smooth horizontal swiping/animations
            PageView(
              controller: _pageController,
              onPageChanged: (index) {
                if (_currentIndex != index) {
                  setState(() {
                    _currentIndex = index;
                  });
                  provider.setNavigationTab(index);
                }
              },
              children: const [
                HomeScreen(),
                DiaryScreen(),
                MusicScreen(),
                CommunityScreen(),
                SupportScreen(),
              ],
            ),
          ],
        ),

        // Beautiful Custom Light Minimalist Navigation Bar (Calmind style)
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(
                color: Color(0xFFEAECEF),
                width: 1.2,
              ),
            ),
          ),
          child: SafeArea(
            child: Container(
              height: 78,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  Expanded(child: _buildNavItem(0, Icons.home_rounded, 'Inicio')),
                  Expanded(child: _buildNavItem(1, Icons.book_rounded, 'Diario')),
                  Expanded(child: _buildNavItem(2, Icons.music_note_rounded, 'Sonidos')),
                  Expanded(child: _buildNavItem(3, Icons.people_rounded, 'Comunidad')),
                  Expanded(child: _buildNavItem(4, Icons.phone_rounded, 'Ayuda')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => _onTabSelected(index),
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFF2F0FF) : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected ? const Color(0xFF0F1A3C) : Colors.transparent,
              width: 2.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: isSelected ? const Color(0xFF8B75F3) : AppTheme.textMuted,
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? const Color(0xFF0F1A3C) : AppTheme.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
