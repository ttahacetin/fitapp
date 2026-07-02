import 'dart:ui';
import 'package:flutter/material.dart';
import 'profil.dart';

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  int _currentIndex = 0;

  // Şimdilik buraya geçici ekranlar koydum.
  // İleride kendi .dart dosyalarını buraya çağıracaksın.
  final List<Widget> _screens = [
    const PlaceholderScreen(
      key: ValueKey(0),
      title: "ANASAYFA",
      subtitle: "SİSTEM MERKEZİ",
    ),
    const PlaceholderScreen(
      key: ValueKey(1),
      title: "EGZERSİZLER",
      subtitle: "ANTRENMAN VEKTÖRLERİ",
    ),
    const PlaceholderScreen(
      key: ValueKey(2),
      title: "LİDERLİK",
      subtitle: "SİYAH KUŞAKLAR",
    ),
    const ProfilScreen(key: ValueKey(3)), // İŞTE BURAYA KOYDUK 🔥
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF030303),
      // Ekranlar arası o efsane geçiş animasyonu
      body: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.0, 0.05),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: _screens[_currentIndex],
          ),

          // Yüzen, seksi Bottom Navigation Bar
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Container(
                margin: const EdgeInsets.only(bottom: 20, left: 24, right: 24),
                height: 75,
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0A0A).withOpacity(0.85),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFF1A1A1A),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.9),
                      blurRadius: 40,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildNavItem(0, Icons.dashboard_rounded, "MERKEZ"),
                        _buildNavItem(
                          1,
                          Icons.fitness_center_rounded,
                          "EGZERSİZ",
                        ),
                        _buildNavItem(
                          2,
                          Icons.emoji_events_rounded,
                          "LİDERLİK",
                        ),
                        _buildNavItem(3, Icons.person_rounded, "PROFİL"),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = _currentIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutExpo,
        width: isSelected ? 100 : 60, // Seçilince genişliyor
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutBack,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                child: Icon(
                  icon,
                  color: isSelected
                      ? const Color(0xFFD4AF37)
                      : const Color(0xFF444444),
                  size: 26,
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutExpo,
              height: isSelected ? 18 : 0,
              child: isSelected
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        label,
                        style: const TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            // Seçili menünün altındaki altın nokta glow efekti
            AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutExpo,
              margin: EdgeInsets.only(top: isSelected ? 6 : 0),
              height: 4,
              width: isSelected ? 16 : 0,
              decoration: BoxDecoration(
                color: const Color(0xFFD4AF37),
                borderRadius: BorderRadius.circular(2),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: const Color(0xFFD4AF37).withOpacity(0.6),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                    : [],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// BU KISMI SİLEBİLİRSİN İLERİDE, SADECE TASARIMI GÖR DİYE GEÇİCİ SAYFA YAPTIM
class PlaceholderScreen extends StatelessWidget {
  final String title;
  final String subtitle;

  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF030303),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline, color: const Color(0xFF111111), size: 100),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: 4.0,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFFD4AF37),
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
            ),
          ),
        ],
      ),
    );
  }
}
