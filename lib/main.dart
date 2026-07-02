import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'anasayfa.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ewqykmnqsnpyqpyviwpc.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImV3cXlrbW5xc25weXFweXZpd3BjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODIwNDU3NTMsImV4cCI6MjA5NzYyMTc1M30.e9GM5QtAhsWoEbS6tR1kbEnilopCwH2H8jw55VpzDXA',
  );

  runApp(const FitApp());
}

class FitApp extends StatelessWidget {
  const FitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Athletic Performance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF030303), // Çok derin siyah
        primaryColor: const Color(0xFFD4AF37), // Premium Metalik Altın / Bronz
        fontFamily: 'Roboto',
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37),
          surface: Color(0xFF111111),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// ----------------------------------------------------
// 1. SPLASH (YÜKLENİYOR) EKRANI - AĞIR, DURAKSAYAN, PREMIUM
// ----------------------------------------------------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late Animation<double> _stutteringProgress;

  late AnimationController _textController;
  late Animation<double> _textRotateAnim;

  final List<String> _loadingTexts = [
    "SİNİR SİSTEMİ BAĞLANIYOR...",
    "KAS FİBERLERİ ANALİZ EDİLİYOR...",
    "BİYOMEKANİK VERİLER SENKRONİZE EDİLİYOR...",
    "ATLETİK PROFİL OLUŞTURULUYOR...",
    "SİSTEME GİRİŞ YAPILIYOR...",
  ];
  int _currentTextIndex = 0;

  @override
  void initState() {
    super.initState();

    // 1. İlerleme Çubuğu Animasyonu (Duraksayarak Dolma Efekti)
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6500),
    );
    _stutteringProgress = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 0.15,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 15,
      ),
      TweenSequenceItem(tween: ConstantTween(0.15), weight: 10), // Duraklama
      TweenSequenceItem(
        tween: Tween(
          begin: 0.15,
          end: 0.42,
        ).chain(CurveTween(curve: Curves.easeInOutExpo)),
        weight: 20,
      ),
      TweenSequenceItem(tween: ConstantTween(0.42), weight: 15), // Duraklama
      TweenSequenceItem(
        tween: Tween(
          begin: 0.42,
          end: 0.88,
        ).chain(CurveTween(curve: Curves.easeOutCirc)),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: ConstantTween(0.88),
        weight: 5,
      ), // Kısa Duraklama
      TweenSequenceItem(
        tween: Tween(
          begin: 0.88,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInExpo)),
        weight: 10,
      ),
    ]).animate(_progressController);

    // 2. 3D Dönen Yazı Animasyonu
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _textRotateAnim = Tween<double>(begin: math.pi / 2, end: 0.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutBack),
    );

    _progressController.forward();
    _startTextRotation();

    // Geçiş
    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 400), () {
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 1500),
              pageBuilder: (_, __, ___) => const SetupFlowScreen(),
              transitionsBuilder: (_, animation, __, child) {
                return FadeTransition(
                  opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeInOutCubic,
                    ),
                  ),
                  child: child,
                );
              },
            ),
          );
        });
      }
    });
  }

  void _startTextRotation() async {
    for (int i = 0; i < _loadingTexts.length; i++) {
      if (!mounted) return;
      setState(() => _currentTextIndex = i);
      _textController.forward(from: 0.0);
      await Future.delayed(const Duration(milliseconds: 1300));
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF030303),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Arka Plan Koşan Adam (Motion Blur / Hayalet Efekti)
          Positioned.fill(
            child: Opacity(
              opacity: 0.15,
              child: Image.network(
                'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=1000&auto=format&fit=crop',
                fit: BoxFit.cover,
                colorBlendMode: BlendMode.luminosity,
                color: Colors.black,
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 40.0,
                vertical: 60.0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dönen Yazı Animasyonu (3D Flip Effect)
                  AnimatedBuilder(
                    animation: _textController,
                    builder: (context, child) {
                      return Transform(
                        alignment: Alignment.bottomCenter,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.002) // Derinlik
                          ..rotateX(_textRotateAnim.value),
                        child: Opacity(
                          opacity:
                              (1.0 - (_textRotateAnim.value / (math.pi / 2)))
                                  .clamp(0.0, 1.0),
                          child: Text(
                            _loadingTexts[_currentTextIndex],
                            style: const TextStyle(
                              color: Color(0xFF666666),
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4.0,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Duraksayan Progress Bar
                  AnimatedBuilder(
                    animation: _progressController,
                    builder: (context, child) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "ATHLETIC OS",
                                style: TextStyle(
                                  color: Color(0xFFD4AF37),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2.0,
                                ),
                              ),
                              Text(
                                "%${(_stutteringProgress.value * 100).toInt().toString().padLeft(2, '0')}",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Container(
                            height: 2,
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              color: Color(0xFF111111),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: _stutteringProgress.value,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD4AF37),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFFD4AF37,
                                      ).withOpacity(0.4),
                                      blurRadius: 12,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// 2. ANA KURULUM AKIŞI (SETUP FLOW)
// ----------------------------------------------------
class SetupFlowScreen extends StatefulWidget {
  const SetupFlowScreen({super.key});

  @override
  State<SetupFlowScreen> createState() => _SetupFlowScreenState();
}

class _SetupFlowScreenState extends State<SetupFlowScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 9;

  String _gender = "";
  int _birthYear = 2000;
  int _weight = 75;
  int _height = 175;
  String _location = "";
  List<String> _mainGoals = [];
  String _sport = "";

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  final supabase = Supabase.instance.client;

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutExpo,
      );
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutExpo,
      );
    }
  }

  void _showDialog(String title, String message, bool isError) {
    final themeColor = isError
        ? const Color(0xFF8B0000)
        : const Color(0xFFD4AF37);
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.9),
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (context, animation, secondaryAnimation) => const SizedBox(),
      transitionBuilder: (context, a1, a2, widget) {
        final curve = Curves.easeOutBack.transform(a1.value);
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Transform.scale(
            scale: 0.90 + (0.10 * curve),
            child: Opacity(
              opacity: a1.value.clamp(0.0, 1.0),
              child: Dialog(
                backgroundColor: Colors.transparent,
                elevation: 0,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 340),
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0A0A),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: const Color(0xFF1A1A1A),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.8),
                        blurRadius: 60,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: themeColor.withOpacity(0.05),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: themeColor.withOpacity(0.2),
                          ),
                        ),
                        child: Icon(
                          isError
                              ? Icons.priority_high_rounded
                              : Icons.check_rounded,
                          color: themeColor,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        title.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF888888),
                          fontSize: 15,
                          height: 1.6,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 40),
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            "ONAYLA",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.0,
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
        );
      },
    );
  }

  Future<void> _completeRegistration() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showDialog(
        "EKSİK VERİ",
        "Sisteme giriş için protokolleri tamamla.",
        true,
      );
      return;
    }
    if (_passwordController.text.length < 8) {
      _showDialog(
        "GÜVENLİK İHLALİ",
        "Şifreleme çok zayıf. Minimum 8 karakter kullan.",
        true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final AuthResponse res = await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (res.user != null) {
        int calculatedAge = DateTime.now().year - _birthYear;

        await supabase.from('profiles').insert({
          'id': res.user!.id,
          'email': res.user!.email,
          'gender': _gender,
          'birth_year': _birthYear,
          'age': calculatedAge,
          'weight': _weight,
          'height': _height,
          'training_location': _location,
          'total_points': 0,
        });

        if (mounted) {
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 2000),
              pageBuilder: (_, __, ___) => const AnalysisScreen(),
              transitionsBuilder: (_, animation, __, child) {
                return FadeTransition(
                  opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeInOutExpo,
                    ),
                  ),
                  child: child,
                );
              },
            ),
          );
        }
      }
    } catch (e) {
      _showDialog(
        "SİSTEM HATASI",
        "Bağlantı kurulamadı: ${e.toString()}",
        true,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildAnimatedPageContent(int pageIndex, Widget child) {
    bool isActive = _currentStep == pageIndex;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 800),
      opacity: isActive ? 1.0 : 0.0,
      curve: Curves.easeOutCirc,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutExpo,
        transform: Matrix4.translationValues(0, isActive ? 0 : 60, 0),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double progress = _currentStep == 0
        ? 0
        : (_currentStep / (_totalSteps - 1));

    return Scaffold(
      backgroundColor: const Color(0xFF030303),
      body: SafeArea(
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutExpo,
              height: _currentStep == 0 ? 0 : 80,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              child: Opacity(
                opacity: _currentStep == 0 ? 0 : 1,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: _prevStep,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A0A0A),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF1A1A1A)),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "AŞAMA ${_currentStep.toString().padLeft(2, '0')}",
                            style: const TextStyle(
                              color: Color(0xFF666666),
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4.0,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 2,
                              backgroundColor: const Color(0xFF111111),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFFD4AF37),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) => setState(() => _currentStep = index),
                children: [
                  _buildCoachStep(),
                  _buildAnimatedPageContent(1, _buildGenderStep()),
                  _buildAnimatedPageContent(2, _buildYearStep()),
                  _buildAnimatedPageContent(3, _buildWeightStep()),
                  _buildAnimatedPageContent(4, _buildHeightStep()),
                  _buildAnimatedPageContent(5, _buildLocationStep()),
                  _buildAnimatedPageContent(6, _buildGoalStep()),
                  _buildAnimatedPageContent(7, _buildSportStep()),
                  _buildAnimatedPageContent(8, _buildFinalAuthStep()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoachStep() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          'https://images.unsplash.com/photo-1526506114642-99052046bc8a?q=80&w=1000&auto=format&fit=crop',
          fit: BoxFit.cover,
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.1),
                const Color(0xFF030303).withOpacity(0.8),
                const Color(0xFF030303),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 60.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 30.0, end: 0.0),
                duration: const Duration(milliseconds: 1400),
                curve: Curves.easeOutExpo,
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(0, value),
                    child: Opacity(
                      opacity: (1 - (value / 30)).clamp(0.0, 1.0),
                      child: const Text(
                        "SINIRLARI",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4.0,
                        ),
                      ),
                    ),
                  );
                },
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 30.0, end: 0.0),
                duration: const Duration(milliseconds: 1600),
                curve: Curves.easeOutExpo,
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(0, value),
                    child: Opacity(
                      opacity: (1 - (value / 30)).clamp(0.0, 1.0),
                      child: const Text(
                        "YIKMA ZAMANI.",
                        style: TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 2000),
                curve: Curves.easeInOut,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: const Text(
                      "Fiziksel kapasiteni analiz edip, seni en üst seviyeye taşıyacak biyomekanik programı hazırlayalım.",
                      style: TextStyle(
                        color: Color(0xFF888888),
                        fontSize: 16,
                        height: 1.8,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 60),
              _buildNextButton("SİSTEMİ BAŞLAT", _nextStep),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGenderStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader("CİNSİYET\nSeçiniz"),
          const SizedBox(height: 60),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _buildImageCard(
                    "Erkek",
                    'https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?q=80&w=600&auto=format&fit=crop',
                    _gender == "Erkek",
                    (val) => setState(() => _gender = val),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _buildImageCard(
                    "Kadın",
                    'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?q=80&w=600&auto=format&fit=crop',
                    _gender == "Kadın",
                    (val) => setState(() => _gender = val),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 60),
          _buildNextButton("ONAYLA", () {
            if (_gender.isEmpty) {
              _showDialog(
                "BİLGİ EKSİK",
                "Analiz için veri girişi zorunludur.",
                true,
              );
            } else {
              _nextStep();
            }
          }),
        ],
      ),
    );
  }

  Widget _buildYearStep() {
    List<int> years = List.generate(70, (index) => 2015 - index);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader("DOĞUM YILI\nVERİSİ"),
          const SizedBox(height: 60),
          Expanded(
            child: _buildScrollWheel(
              years,
              _birthYear,
              (val) => setState(() => _birthYear = val),
              "",
            ),
          ),
          const SizedBox(height: 60),
          _buildNextButton("ONAYLA", _nextStep),
        ],
      ),
    );
  }

  Widget _buildWeightStep() {
    List<int> weights = List.generate(110, (index) => 40 + index);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader("VÜCUT KÜTLESİ\n(KG)"),
          const SizedBox(height: 60),
          Expanded(
            child: _buildScrollWheel(
              weights,
              _weight,
              (val) => setState(() => _weight = val),
              "KG",
            ),
          ),
          const SizedBox(height: 60),
          _buildNextButton("ONAYLA", _nextStep),
        ],
      ),
    );
  }

  Widget _buildHeightStep() {
    List<int> heights = List.generate(80, (index) => 140 + index);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader("BOY UZUNLUĞU\n(CM)"),
          const SizedBox(height: 60),
          Expanded(
            child: _buildScrollWheel(
              heights,
              _height,
              (val) => setState(() => _height = val),
              "CM",
            ),
          ),
          const SizedBox(height: 60),
          _buildNextButton("ONAYLA", _nextStep),
        ],
      ),
    );
  }

  Widget _buildLocationStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader("ANTRENMAN\nLOKASYONU"),
          const SizedBox(height: 60),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: _buildImageCard(
                    "Ev Tesisatı",
                    'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=800&auto=format&fit=crop',
                    _location == "Ev Tesisatı",
                    (val) => setState(() => _location = val),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: _buildImageCard(
                    "Spor Kompleksi",
                    'https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop',
                    _location == "Spor Kompleksi",
                    (val) => setState(() => _location = val),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 60),
          _buildNextButton("ONAYLA", () {
            if (_location.isEmpty) {
              _showDialog(
                "BİLGİ EKSİK",
                "Lokasyon verisi optimize edilemedi.",
                true,
              );
            } else {
              _nextStep();
            }
          }),
        ],
      ),
    );
  }

  Widget _buildGoalStep() {
    final goals = [
      {
        "title": "Maksimum Hız",
        "img":
            "https://images.unsplash.com/photo-1552674605-db6ffd4facb5?q=80&w=600&auto=format&fit=crop",
      },
      {
        "title": "Saf Kuvvet",
        "img":
            "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=600&auto=format&fit=crop",
      },
      {
        "title": "Dinamik Çeviklik",
        "img":
            "https://images.unsplash.com/photo-1574680096145-d05b474e2155?q=80&w=600&auto=format&fit=crop",
      },
      {
        "title": "Patlayıcı Güç",
        "img":
            "https://images.unsplash.com/photo-1517836357463-d25dfeac3438?q=80&w=600&auto=format&fit=crop",
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader("BİRİNCİL\nHEDEFLER"),
          const SizedBox(height: 12),
          const Text(
            "Çoklu seçim protokolü aktiftir.",
            style: TextStyle(
              color: Color(0xFF666666),
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 40),
          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: goals.length,
              itemBuilder: (context, index) {
                String currentTitle = goals[index]["title"]!;
                bool isSelected = _mainGoals.contains(currentTitle);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: SizedBox(
                    height: 110,
                    child: _buildImageCard(
                      currentTitle,
                      goals[index]["img"]!,
                      isSelected,
                      (val) {
                        setState(() {
                          if (_mainGoals.contains(val)) {
                            _mainGoals.remove(val);
                          } else {
                            _mainGoals.add(val);
                          }
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          _buildNextButton("ONAYLA", () {
            if (_mainGoals.isEmpty) {
              _showDialog(
                "VERİ GİRİŞİ",
                "Hedef vektörleri belirlenmedi.",
                true,
              );
            } else {
              _nextStep();
            }
          }),
        ],
      ),
    );
  }

  Widget _buildSportStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader("BRANŞ\nSEÇİMİ"),
          const SizedBox(height: 60),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildImageCard(
                          "Futbol",
                          'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?q=80&w=600&auto=format&fit=crop',
                          _sport == "Futbol",
                          (val) => setState(() => _sport = val),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: _buildImageCard(
                          "Basketbol",
                          'https://images.unsplash.com/photo-1546519638-68e109498ffc?q=80&w=600&auto=format&fit=crop',
                          _sport == "Basketbol",
                          (val) => setState(() => _sport = val),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildImageCard(
                          "Voleybol",
                          'https://images.unsplash.com/photo-1612872087720-bb876e2e67d1?q=80&w=600&auto=format&fit=crop',
                          _sport == "Voleybol",
                          (val) => setState(() => _sport = val),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: _buildImageCard(
                          "Serbest",
                          'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?q=80&w=600&auto=format&fit=crop',
                          _sport == "Serbest",
                          (val) => setState(() => _sport = val),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 60),
          _buildNextButton("ONAYLA", () {
            if (_sport.isEmpty) {
              _showDialog("BİLGİ EKSİK", "Branş parametresi girilmedi.", true);
            } else {
              _nextStep();
            }
          }),
        ],
      ),
    );
  }

  Widget _buildFinalAuthStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildStepHeader("GÜVENLİK\nPROTOKOLÜ"),
          const SizedBox(height: 20),
          const Text(
            "Sisteme veri akışını sağlamak için güvenli bağlantı kur.",
            style: TextStyle(
              color: Color(0xFF666666),
              fontSize: 16,
              height: 1.5,
              fontWeight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: 60),
          _buildTextField(
            Icons.mail_outline_rounded,
            "E-POSTA ADRESİ",
            false,
            _emailController,
          ),
          const SizedBox(height: 24),
          _buildTextField(
            Icons.lock_outline_rounded,
            "ŞİFRELEME (MIN 8)",
            true,
            _passwordController,
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _completeRegistration,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: const Color(0xFF030303),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Color(0xFF030303),
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      "BAĞLANTIYI KUR",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.0,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageCard(
    String title,
    String imageUrl,
    bool isSelected,
    Function(String) onSelect,
  ) {
    return GestureDetector(
      onTap: () => onSelect(title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutExpo,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFD4AF37)
                : const Color(0xFF1A1A1A),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFD4AF37).withOpacity(0.15),
                    blurRadius: 40,
                    spreadRadius: 0,
                    offset: const Offset(0, 10),
                  ),
                ]
              : [],
          image: DecorationImage(
            image: NetworkImage(imageUrl),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(isSelected ? 0.2 : 0.8),
              BlendMode.darken,
            ),
          ),
        ),
        child: Align(
          alignment: Alignment.center,
          child: AnimatedScale(
            scale: isSelected ? 1.05 : 1.0,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutExpo,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isSelected) ...[
                    const Icon(
                      Icons.change_history_rounded,
                      color: Color(0xFFD4AF37),
                      size: 24,
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    title.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFFD4AF37)
                          : const Color(0xFF888888),
                      fontSize: isSelected ? 18 : 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScrollWheel(
    List<int> items,
    int currentValue,
    Function(int) onChanged,
    String suffix,
  ) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 90,
          decoration: BoxDecoration(
            border: Border.symmetric(
              horizontal: BorderSide(
                color: const Color(0xFFD4AF37).withOpacity(0.3),
                width: 1.0,
              ),
            ),
            color: const Color(0xFFD4AF37).withOpacity(0.02),
          ),
        ),
        ListWheelScrollView.useDelegate(
          itemExtent: 90,
          physics: const FixedExtentScrollPhysics(),
          diameterRatio: 2.0,
          magnification: 1.1,
          useMagnifier: true,
          controller: FixedExtentScrollController(
            initialItem: items.indexOf(currentValue),
          ),
          onSelectedItemChanged: (index) => onChanged(items[index]),
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: items.length,
            builder: (context, index) {
              bool isSelected = currentValue == items[index];
              return Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutExpo,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF333333),
                        fontSize: isSelected ? 64 : 32,
                        fontWeight: isSelected
                            ? FontWeight.w900
                            : FontWeight.w300,
                        letterSpacing: isSelected ? -2.0 : 0.0,
                      ),
                      child: Text(items[index].toString()),
                    ),
                    if (suffix.isNotEmpty && isSelected) ...[
                      const SizedBox(width: 8),
                      Text(
                        suffix,
                        style: const TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStepHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 36,
        fontWeight: FontWeight.w900,
        height: 1.1,
        letterSpacing: 2.0,
      ),
    );
  }

  Widget _buildNextButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    IconData icon,
    String hint,
    bool isPassword,
    TextEditingController controller,
  ) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1A1A1A)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 24),
          Icon(icon, color: const Color(0xFF555555), size: 20),
          const SizedBox(width: 20),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: isPassword,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.0,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hint,
                hintStyle: const TextStyle(
                  color: Color(0xFF444444),
                  fontSize: 12,
                  letterSpacing: 2.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// 3. EFSANEVİ ANALİZ VE OPTİMİZASYON EKRANI
// ----------------------------------------------------
class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;

  // Sıralı Görünürlük
  late Animation<double> _row1Opacity;
  late Animation<double> _row2Opacity;
  late Animation<double> _row3Opacity;
  late Animation<double> _row4Opacity; // Ekstra veri satırı

  // Sıralı Dolum
  late Animation<double> _row1Progress;
  late Animation<double> _row2Progress;
  late Animation<double> _row3Progress;
  late Animation<double> _row4Progress;

  bool _isReady = false;

  @override
  void initState() {
    super.initState();

    // Toplam analiz süresi (Daha uzun ve tansiyonlu - 14 saniye)
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );

    // Staggered (Sıralı) Timeline Tanımlamaları
    _row1Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.05, curve: Curves.easeOut),
      ),
    );
    _row1Progress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.25, curve: Curves.easeInOutSine),
      ),
    );

    _row2Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.28, 0.33, curve: Curves.easeOut),
      ),
    );
    _row2Progress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.26, 0.50, curve: Curves.easeInOutSine),
      ),
    );

    _row3Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.56, 0.61, curve: Curves.easeOut),
      ),
    );
    _row3Progress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.51, 0.75, curve: Curves.easeInOutSine),
      ),
    );

    _row4Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.80, 0.85, curve: Curves.easeOut),
      ),
    );
    _row4Progress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.76, 0.99, curve: Curves.easeInOutSine),
      ),
    );

    _mainController.addListener(() {
      setState(() {});
      if (_mainController.isCompleted && !_isReady) {
        setState(() => _isReady = true);
      }
    });

    _mainController.forward();
  }

  @override
  void dispose() {
    _mainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF030303),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sol Üstte Küçük Teknik Detay
              const Text(
                "SİSTEM DURUMU: ANALİZ",
                style: TextStyle(
                  color: Color(0xFF444444),
                  fontSize: 10,
                  letterSpacing: 4.0,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 60),

              _buildProgressRow(
                "FİZİKSEL PROFİL DEŞİFRE EDİLİYOR",
                _row1Opacity.value,
                _row1Progress.value,
              ),
              const SizedBox(height: 48),
              _buildProgressRow(
                "KAS-SİNİR ADAPTASYONU HESAPLANIYOR",
                _row2Opacity.value,
                _row2Progress.value,
              ),
              const SizedBox(height: 48),
              _buildProgressRow(
                "ANTRENMAN VEKTÖRLERİ ÇİZİLİYOR",
                _row3Opacity.value,
                _row3Progress.value,
              ),
              const SizedBox(height: 48),
              _buildProgressRow(
                "MİKRO DÖNGÜLER OLUŞTURULUYOR",
                _row4Opacity.value,
                _row4Progress.value,
              ),

              const SizedBox(height: 80),

              // HAZIR BUTONU (TweenAnimationBuilder ile güvenli yaylanma)
              AnimatedOpacity(
                opacity: _isReady ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 2000),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 60.0, end: 0.0),
                  duration: const Duration(milliseconds: 1600),
                  curve:
                      Curves.easeOutQuart, // Güvenli ve seksi yaylanma efekti
                  builder: (context, translateY, child) {
                    return Transform.translate(
                      offset: Offset(0, _isReady ? translateY : 60.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "PROTOKOL\nTAMAMLANDI.",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                              letterSpacing: 2.0,
                            ),
                          ),
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            height: 64,
                            child: ElevatedButton(
                              // main.dart içindeki Sisteme Giriş Yap butonu kısmı
                              onPressed: () {
                                Navigator.pushReplacement(
                                  context,
                                  PageRouteBuilder(
                                    transitionDuration: const Duration(
                                      milliseconds: 1500,
                                    ),
                                    pageBuilder: (_, __, ___) =>
                                        const AnaSayfa(),
                                    transitionsBuilder:
                                        (_, animation, __, child) {
                                          return FadeTransition(
                                            opacity:
                                                Tween<double>(
                                                  begin: 0.0,
                                                  end: 1.0,
                                                ).animate(
                                                  CurvedAnimation(
                                                    parent: animation,
                                                    curve:
                                                        Curves.easeInOutCubic,
                                                  ),
                                                ),
                                            child: child,
                                          );
                                        },
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD4AF37),
                                foregroundColor: const Color(0xFF030303),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                "SİSTEME GİRİŞ YAP",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2.0,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressRow(String text, double opacity, double progress) {
    int percentage = (progress * 100).toInt();
    bool isComplete = progress == 1.0;

    double offsetY = (1.0 - opacity) * 15.0; // Yavaşça aşağıdan gelme

    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(0, offsetY),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: isComplete
                          ? Colors.white
                          : const Color(0xFF666666),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                      height: 1.4,
                    ),
                  ),
                ),
                Text(
                  "%${percentage.toString().padLeft(2, '0')}",
                  style: TextStyle(
                    color: isComplete ? const Color(0xFFD4AF37) : Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Stack(
              children: [
                Container(
                  height: 2,
                  width: double.infinity,
                  decoration: const BoxDecoration(color: Color(0xFF111111)),
                ),
                FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(
                            0xFFD4AF37,
                          ).withOpacity(isComplete ? 0.6 : 0.2),
                          blurRadius: isComplete ? 12 : 6,
                          spreadRadius: isComplete ? 1 : 0,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
