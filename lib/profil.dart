import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> with TickerProviderStateMixin {
  final supabase = Supabase.instance.client;
  Map<String, dynamic>? userData;
  bool isLoading = true;

  // Animasyonlar
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOutExpo);
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final data = await supabase.from('profiles').select().eq('id', user.id).single();
      setState(() {
        userData = data;
        isLoading = false;
      });
      _fadeController.forward();
    } catch (e) {
      debugPrint("Veri çekme hatası: $e");
    }
  }

  Future<void> _uploadProfilePicture() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    
    if (image == null) return;

    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final file = File(image.path);
      final fileExt = image.path.split('.').last;
      final fileName = '${user.id}_avatar.$fileExt';

      // Eski fotoyu üstüne yazar
      await supabase.storage.from('avatars').upload(fileName, file, fileOptions: const FileOptions(upsert: true));
      
      final imageUrl = supabase.storage.from('avatars').getPublicUrl(fileName);

      await supabase.from('profiles').update({'avatar_url': imageUrl}).eq('id', user.id);
      
      _fetchUserData(); // Sayfayı yenile
    } catch (e) {
      debugPrint("Foto yükleme hatası: $e");
    }
  }

  void _showEditSheet() {
    TextEditingController bioController = TextEditingController(text: userData?['bio'] ?? '');
    TextEditingController countryController = TextEditingController(text: userData?['country'] ?? '');
    TextEditingController cityController = TextEditingController(text: userData?['city'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      // _showEditSheet içindeki builder kısmını şöyle değiştir:
builder: (context) {
  return BackdropFilter(
    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
    child: Container(
      // Ekranın yüksekliğinin bir kısmını al, daha güvenli olsun
      height: MediaQuery.of(context).size.height * 0.6, 
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24, right: 24, top: 32
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: const Color(0xFF1A1A1A), width: 1),
      ),
      child: SingleChildScrollView( // <-- BURAYI EKLEDİK, TAŞMAYI KESER
        child: Column(
          children: [
            const Text("PROFİLİ GÜNCELLE", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 2.0)),
            const SizedBox(height: 32),
            _buildTextField("BİYOGRAFİ", bioController, maxLines: 3),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildTextField("ÜLKE", countryController)),
                const SizedBox(width: 16),
                Expanded(child: _buildTextField("ŞEHİR", cityController)),
              ],
            ),
            const SizedBox(height: 32),
            // Buton buraya gelecek...
          ],
        ),
      ),
    ),
  );
}
    );
  }

  Widget _buildTextField(String hint, TextEditingController controller, {int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFF111111), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF1A1A1A))),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF444444), fontSize: 12, letterSpacing: 2.0),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF030303),
        body: Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37))),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF030303),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ÜST KISIM (KAPAK FOTOSU TARZI VE AVATAR)
                Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Container(
                      height: 180,
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 50),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                          colors: [const Color(0xFF111111), const Color(0xFF0A0A0A)],
                        ),
                        border: Border.all(color: const Color(0xFF1A1A1A)),
                      ),
                      child: const Center(
                        child: Text("ATLETİK PROFİL", style: TextStyle(color: Color(0xFF222222), fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 6.0)),
                      ),
                    ),
                    // AVATAR
                    GestureDetector(
                      onTap: _uploadProfilePicture,
                      child: Container(
                        height: 110, width: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF0A0A0A),
                          border: Border.all(color: const Color(0xFFD4AF37), width: 3),
                          boxShadow: [BoxShadow(color: const Color(0xFFD4AF37).withOpacity(0.3), blurRadius: 20, spreadRadius: 0)],
                          image: userData?['avatar_url'] != null
                              ? DecorationImage(image: NetworkImage(userData!['avatar_url']), fit: BoxFit.cover)
                              : null,
                        ),
                        child: userData?['avatar_url'] == null
                            ? const Icon(Icons.person, color: Color(0xFF444444), size: 40)
                            : null,
                      ),
                    ),
                    Positioned(
                      bottom: 0, right: MediaQuery.of(context).size.width / 2 - 55,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(color: Color(0xFFD4AF37), shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt, color: Colors.black, size: 16),
                      ),
                    )
                  ],
                ),
                
                const SizedBox(height: 16),
                Text((userData?['email'] ?? 'BILINMEYEN ATLET').toString().split('@')[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2.0)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_on, color: Color(0xFFD4AF37), size: 14),
                    const SizedBox(width: 4),
                    Text("${userData?['city'] ?? 'ŞEHİR YOK'}, ${userData?['country'] ?? 'ÜLKE YOK'}", style: const TextStyle(color: Color(0xFF888888), fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.0)),
                  ],
                ),

                const SizedBox(height: 32),

                // İSTATİSTİKLER KARTI
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0A0A),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF1A1A1A)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatColumn("YAŞ", userData?['age']?.toString() ?? '-'),
                      _buildDivider(),
                      _buildStatColumn("BOY", "${userData?['height'] ?? '-'}"),
                      _buildDivider(),
                      _buildStatColumn("KİLO", "${userData?['weight'] ?? '-'}"),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // BİYOGRAFİ KISMI
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("BİYOGRAFİ", style: TextStyle(color: Color(0xFF666666), fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2.0)),
                      const SizedBox(height: 12),
                      Text(
                        userData?['bio'] ?? 'Sınırları yıkmak için buradasın. Biyografini düzenleyip hedeflerini belirt.',
                        style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.6, fontWeight: FontWeight.w300),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // DÜZENLE BUTONU
                SizedBox(
                  width: double.infinity, height: 60,
                  child: ElevatedButton(
                    onPressed: _showEditSheet,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: const Color(0xFFD4AF37),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFD4AF37))),
                      elevation: 0,
                    ),
                    child: const Text("PROFİLİ DÜZENLE", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2.0)),
                  ),
                ),
                const SizedBox(height: 100), // Alt menü boşluğu
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatColumn(String title, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(color: Color(0xFF666666), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2.0)),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(height: 40, width: 1, color: const Color(0xFF1A1A1A));
  }
}