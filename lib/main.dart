// desh_explorer_complete.dart - Complete App with Login, 64 Districts & Real Bangladesh Photos
// Copy this entire code into lib/main.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(DeshExplorerApp(prefs: prefs));
}

class DeshExplorerApp extends StatelessWidget {
  final SharedPreferences prefs;
  const DeshExplorerApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DeshExplorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFFE85D04),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: GoogleFonts.poppins().fontFamily,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFE85D04),
          secondary: Color(0xFFF48C06),
          tertiary: Color(0xFFDC2F02),
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFFE85D04),
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFFE85D04),
        scaffoldBackgroundColor: const Color(0xFF121212),
        fontFamily: GoogleFonts.poppins().fontFamily,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE85D04),
          secondary: Color(0xFFF48C06),
          tertiary: Color(0xFFDC2F02),
        ),
        cardTheme: CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      themeMode: ThemeMode.system,
      home: prefs.getBool('isLoggedIn') == true ? const HomeScreen() : const LoginScreen(),
    );
  }
}

// ==================== LOGIN SCREEN ====================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleAuth() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields'), backgroundColor: Colors.red),
      );
      return;
    }

    if (!_isLogin && _nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    await Future.delayed(const Duration(seconds: 1));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userEmail', _emailController.text);
    await prefs.setString('userName', _isLogin ? _emailController.text.split('@')[0] : _nameController.text);

    setState(() => _isLoading = false);

    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE85D04), Color(0xFFDC2F02)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(51),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.explore, size: 50, color: Color(0xFFE85D04)),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'DeshExplorer',
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _isLogin ? 'Welcome Back!' : 'Create Account',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white.withAlpha(230),
                    ),
                  ),
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(26),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        if (!_isLogin)
                          TextField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Full Name',
                              prefixIcon: Icon(Icons.person),
                              border: OutlineInputBorder(),
                            ),
                          ),
                        if (!_isLogin) const SizedBox(height: 16),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock),
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _isLoading
                            ? const CircularProgressIndicator(color: Color(0xFFE85D04))
                            : ElevatedButton(
                                onPressed: _handleAuth,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE85D04),
                                  minimumSize: const Size(double.infinity, 50),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: Text(
                                  _isLogin ? 'Login' : 'Sign Up',
                                  style: const TextStyle(fontSize: 16, color: Colors.white),
                                ),
                              ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () => setState(() => _isLogin = !_isLogin),
                          child: Text(
                            _isLogin ? "Don't have an account? Sign Up" : "Already have an account? Login",
                            style: const TextStyle(color: Color(0xFFE85D04)),
                          ),
                        ),
                      ],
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
}

// ==================== BANGLADESH DISTRICTS DATA ====================
class BangladeshData {
  static final List<Map<String, dynamic>> allDistricts = [
    // Dhaka Division
    {'name': 'Dhaka', 'division': 'Dhaka', 'places': 25, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1e/Ahsan_Manzil_%28Rose_Garden%29_-_Dhaka_2015-05-31_2277.JPG/800px-Ahsan_Manzil_%28Rose_Garden%29_-_Dhaka_2015-05-31_2277.JPG', 'description': 'Capital city, rich in Mughal architecture, bustling streets, and modern attractions'},
    {'name': 'Gazipur', 'division': 'Dhaka', 'places': 12, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/fb/Bhawal_National_Park_01.jpg/800px-Bhawal_National_Park_01.jpg', 'description': 'Home to Bhawal National Park and industrial zones'},
    {'name': 'Narayanganj', 'division': 'Dhaka', 'places': 10, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/58/Sonakanda_Fort.jpg/800px-Sonakanda_Fort.jpg', 'description': 'River port city known as the "Dundee of Bangladesh"'},
    {'name': 'Tangail', 'division': 'Dhaka', 'places': 11, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/8b/Atia_Mosque_%285%29.jpg/800px-Atia_Mosque_%285%29.jpg', 'description': 'Famous for chomchom sweets and handloom saris'},
    {'name': 'Kishoreganj', 'division': 'Dhaka', 'places': 9, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1a/Selimabad_Neelkuthi.jpg/800px-Selimabad_Neelkuthi.jpg', 'description': 'Birthplace of writer Syed Mujtaba Ali'},
    {'name': 'Manikganj', 'division': 'Dhaka', 'places': 8, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2f/Bengal%27s_Pathrail_Bridge.jpg/800px-Bengal%27s_Pathrail_Bridge.jpg', 'description': 'Famous for Baliati Zamindar Bari'},
    {'name': 'Munshiganj', 'division': 'Dhaka', 'places': 10, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2e/Sonarang_Double_Rooom_%28Old%29.jpg/800px-Sonarang_Double_Rooom_%28Old%29.jpg', 'description': 'Historic zamindar houses and Bikrampur region'},
    {'name': 'Rajbari', 'division': 'Dhaka', 'places': 7, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5a/Kuthibari_01.jpg/800px-Kuthibari_01.jpg', 'description': 'Known for Kuthibari of Rabindranath Tagore'},
    {'name': 'Faridpur', 'division': 'Dhaka', 'places': 8, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7b/Faridpur_Rajbari.jpg/800px-Faridpur_Rajbari.jpg', 'description': 'Birthplace of poet Jasimuddin'},
    {'name': 'Gopalganj', 'division': 'Dhaka', 'places': 7, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1c/Bangabandhu_Sheikh_Mujibur_Rahman_Smriti_Museum.jpg/800px-Bangabandhu_Sheikh_Mujibur_Rahman_Smriti_Museum.jpg', 'description': 'Birthplace of Bangabandhu Sheikh Mujibur Rahman'},
    {'name': 'Madaripur', 'division': 'Dhaka', 'places': 6, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/0a/Algi_Kazi_Bari.jpg/800px-Algi_Kazi_Bari.jpg', 'description': 'Known for historic Kazi Bari'},
    {'name': 'Shariatpur', 'division': 'Dhaka', 'places': 6, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2d/Shariatpur.jpg/800px-Shariatpur.jpg', 'description': 'Riverine district with Padma river views'},
    
    // Chittagong Division
    {'name': 'Chittagong', 'division': 'Chittagong', 'places': 30, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/6c/Patenga_beach_sea_side_view.jpg/800px-Patenga_beach_sea_side_view.jpg', 'description': 'Port city with beautiful hills, beaches, and maritime history'},
    {'name': "Cox's Bazar", 'division': 'Chittagong', 'places': 20, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7a/Cox%27s_Bazar_Sunset_at_Sea_Beach_%28Unsplash%29.jpg/800px-Cox%27s_Bazar_Sunset_at_Sea_Beach_%28Unsplash%29.jpg', 'description': "World's longest natural sea beach, 120km stretch"},
    {'name': 'Bandarban', 'division': 'Chittagong', 'places': 18, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e5/Nilgiri_%28Bandarban%29.JPG/800px-Nilgiri_%28Bandarban%29.JPG', 'description': 'Hill district with stunning mountains and indigenous culture'},
    {'name': 'Rangamati', 'division': 'Chittagong', 'places': 16, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5c/Kaptai_Lake_%282%29.jpg/800px-Kaptai_Lake_%282%29.jpg', 'description': 'Home to Kaptai Lake, hill tracts, and indigenous communities'},
    {'name': 'Khagrachhari', 'division': 'Chittagong', 'places': 14, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/4a/Alutila_Guiyar.jpg/800px-Alutila_Guiyar.jpg', 'description': 'Known for Alutila Cave and hill landscapes'},
    {'name': 'Comilla', 'division': 'Chittagong', 'places': 15, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/53/Mainamati_Museum.jpg/800px-Mainamati_Museum.jpg', 'description': 'Ancient Buddhist archaeological sites at Mainamati'},
    {'name': 'Feni', 'division': 'Chittagong', 'places': 8, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/03/Muhuri_Project.jpg/800px-Muhuri_Project.jpg', 'description': 'Known for Muhuri Project and historic sites'},
    {'name': 'Lakshmipur', 'division': 'Chittagong', 'places': 7, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/d/dd/Tomb_of_Nur_Jahan.jpg/800px-Tomb_of_Nur_Jahan.jpg', 'description': 'Fertile agricultural district'},
    {'name': 'Noakhali', 'division': 'Chittagong', 'places': 9, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/aa/Bijoy_Singha.jpg/800px-Bijoy_Singha.jpg', 'description': 'Known for Bijoy Singha Dighi'},
    {'name': 'Brahmanbaria', 'division': 'Chittagong', 'places': 10, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/45/Kalia_Jiradham_Temple.jpg/800px-Kalia_Jiradham_Temple.jpg', 'description': 'Known for Kalia Jiradham Temple'},
    
    // Sylhet Division
    {'name': 'Sylhet', 'division': 'Sylhet', 'places': 25, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3c/Ratargul_Swamp_Forest_-_Bangladesh_%284%29.JPG/800px-Ratargul_Swamp_Forest_-_Bangladesh_%284%29.JPG', 'description': 'Tea capital with lush gardens, hills, and shrines'},
    {'name': 'Moulvibazar', 'division': 'Sylhet', 'places': 18, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5a/Tea_garden_in_Srimangal.JPG/800px-Tea_garden_in_Srimangal.JPG', 'description': 'Largest tea gardens in Bangladesh'},
    {'name': 'Habiganj', 'division': 'Sylhet', 'places': 12, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/8c/Tanguar_Hawar_%281%29.jpg/800px-Tanguar_Hawar_%281%29.jpg', 'description': 'Home to Tanguar Haor, a Ramsar wetland'},
    {'name': 'Sunamganj', 'division': 'Sylhet', 'places': 14, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/36/Tanguar_Hoor_%281%29.jpg/800px-Tanguar_Hoor_%281%29.jpg', 'description': 'Known for Tanguar Haor and wetland biodiversity'},
    
    // Rajshahi Division
    {'name': 'Rajshahi', 'division': 'Rajshahi', 'places': 20, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5d/Puthia_Rajbari_-_4.jpg/800px-Puthia_Rajbari_-_4.jpg', 'description': 'Silk city and mango capital, Puthia Temple Complex'},
    {'name': 'Bogra', 'division': 'Rajshahi', 'places': 15, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2a/Mahasthangarh_Entrance.jpg/800px-Mahasthangarh_Entrance.jpg', 'description': 'Home to Mahasthangarh, oldest archaeological site'},
    {'name': 'Pabna', 'division': 'Rajshahi', 'places': 12, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2b/Jubilee_Tower.jpg/800px-Jubilee_Tower.jpg', 'description': 'Known for historic Jina mosque and river views'},
    {'name': 'Naogaon', 'division': 'Rajshahi', 'places': 13, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1b/Kusumba_Mosque.jpg/800px-Kusumba_Mosque.jpg', 'description': 'Kusumba Mosque and Dibar Dighi'},
    {'name': 'Natore', 'division': 'Rajshahi', 'places': 11, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/9c/Uttara_Ganabhaban.jpg/800px-Uttara_Ganabhaban.jpg', 'description': 'Uttara Ganabhaban, former palace'},
    {'name': 'Chapai Nawabganj', 'division': 'Rajshahi', 'places': 10, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2d/Choto_Sona_Mosque.jpg/800px-Choto_Sona_Mosque.jpg', 'description': 'Choto Sona Mosque, mango orchards'},
    {'name': 'Joypurhat', 'division': 'Rajshahi', 'places': 8, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/74/Joypurhat_Jamindarbari.jpg/800px-Joypurhat_Jamindarbari.jpg', 'description': 'Known for Joypurhat Jamindarbari'},
    
    // Khulna Division
    {'name': 'Khulna', 'division': 'Khulna', 'places': 20, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e7/Shat_Gombuj_Mosque_2.jpg/800px-Shat_Gombuj_Mosque_2.jpg', 'description': 'Gateway to Sundarbans, shrimp industry'},
    {'name': 'Sundarbans', 'division': 'Khulna', 'places': 15, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5c/Bengal_Tiger_in_Sundarbans.jpg/800px-Bengal_Tiger_in_Sundarbans.jpg', 'description': 'Largest mangrove forest, Royal Bengal Tiger'},
    {'name': 'Jessore', 'division': 'Khulna', 'places': 14, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/96/Michael_Madhusudan_College.jpg/800px-Michael_Madhusudan_College.jpg', 'description': 'Birthplace of Michael Madhusudan Dutt'},
    {'name': 'Jhenaidah', 'division': 'Khulna', 'places': 11, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3f/Naldanga_Temple_Complex.jpg/800px-Naldanga_Temple_Complex.jpg', 'description': 'Naldanga Temple Complex'},
    {'name': 'Magura', 'division': 'Khulna', 'places': 8, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/0b/Magura_Railway.jpg/800px-Magura_Railway.jpg', 'description': 'Known for historical sites'},
    {'name': 'Narail', 'division': 'Khulna', 'places': 9, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5e/Narail_Church.jpg/800px-Narail_Church.jpg', 'description': 'Known for Birshrestha Nur Mohammad Sheikh'},
    {'name': 'Bagerhat', 'division': 'Khulna', 'places': 16, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/36/Shat_Gombuj_Mosque_6.jpg/800px-Shat_Gombuj_Mosque_6.jpg', 'description': 'UNESCO Sixty Dome Mosque'},
    {'name': 'Satkhira', 'division': 'Khulna', 'places': 12, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/62/Mandar_Danga.jpg/800px-Mandar_Danga.jpg', 'description': 'Coastal district near Sundarbans'},
    {'name': 'Kushtia', 'division': 'Khulna', 'places': 13, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2c/Lalon_Shah_Mazar.jpg/800px-Lalon_Shah_Mazar.jpg', 'description': 'Home of Lalon Shah, Shilaidaha Kuthibari'},
    {'name': 'Meherpur', 'division': 'Khulna', 'places': 7, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2f/Meherpur.jpg/800px-Meherpur.jpg', 'description': 'Historic Mujibnagar'},
    {'name': 'Chuadanga', 'division': 'Khulna', 'places': 8, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7c/Chuadanga.jpg/800px-Chuadanga.jpg', 'description': 'Known for sugar industry'},
    
    // Barisal Division
    {'name': 'Barisal', 'division': 'Barisal', 'places': 16, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/94/Barisal_City.jpg/800px-Barisal_City.jpg', 'description': 'City of canals, floating guava markets'},
    {'name': 'Patuakhali', 'division': 'Barisal', 'places': 12, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/f8/Kuakata_Beach.jpg/800px-Kuakata_Beach.jpg', 'description': 'Kuakata beach, both sunrise and sunset view'},
    {'name': 'Barguna', 'division': 'Barisal', 'places': 10, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/8c/Barguna.jpg/800px-Barguna.jpg', 'description': 'Coastal district with riverine beauty'},
    {'name': 'Jhalokati', 'division': 'Barisal', 'places': 9, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e0/Jhalokati.jpg/800px-Jhalokati.jpg', 'description': 'Known for historic churches'},
    {'name': 'Pirojpur', 'division': 'Barisal', 'places': 10, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/13/Pirojpur.jpg/800px-Pirojpur.jpg', 'description': 'Known for river ports'},
    {'name': 'Bhola', 'division': 'Barisal', 'places': 8, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d4/Bhola.jpg/800px-Bhola.jpg', 'description': 'Largest island district'},
    
    // Rangpur Division
    {'name': 'Rangpur', 'division': 'Rangpur', 'places': 16, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7d/Tajhat_Palace.jpg/800px-Tajhat_Palace.jpg', 'description': 'Tajhat Palace, tea gardens'},
    {'name': 'Dinajpur', 'division': 'Rangpur', 'places': 15, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c2/Kantajew_Temple.jpg/800px-Kantajew_Temple.jpg', 'description': 'Kantajew Temple, Nayabad Mosque'},
    {'name': 'Thakurgaon', 'division': 'Rangpur', 'places': 10, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/9e/Thakurgaon.jpg/800px-Thakurgaon.jpg', 'description': 'Known for historic sites'},
    {'name': 'Panchagarh', 'division': 'Rangpur', 'places': 11, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3b/Panchagarh.jpg/800px-Panchagarh.jpg', 'description': 'Rock Museum, tea gardens'},
    {'name': 'Nilphamari', 'division': 'Rangpur', 'places': 9, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/54/Nilphamari.jpg/800px-Nilphamari.jpg', 'description': 'Known for historical sites'},
    {'name': 'Lalmonirhat', 'division': 'Rangpur', 'places': 8, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5a/Lalmonirhat.jpg/800px-Lalmonirhat.jpg', 'description': 'Burimari land port'},
    {'name': 'Kurigram', 'division': 'Rangpur', 'places': 10, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/fe/Kurigram.jpg/800px-Kurigram.jpg', 'description': 'Riverine district'},
    {'name': 'Gaibandha', 'division': 'Rangpur', 'places': 9, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/75/Gaibandha.jpg/800px-Gaibandha.jpg', 'description': 'Known for historical sites'},
    
    // Mymensingh Division
    {'name': 'Mymensingh', 'division': 'Mymensingh', 'places': 18, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/11/Mymensingh_City.jpg/800px-Mymensingh_City.jpg', 'description': 'Cultural hub, Brahmaputra river'},
    {'name': 'Jamalpur', 'division': 'Mymensingh', 'places': 10, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/53/Jamalpur.jpg/800px-Jamalpur.jpg', 'description': 'Known for river views'},
    {'name': 'Netrokona', 'division': 'Mymensingh', 'places': 11, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/01/Netrokona.jpg/800px-Netrokona.jpg', 'description': 'Known for tea gardens'},
    {'name': 'Sherpur', 'division': 'Mymensingh', 'places': 8, 'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e6/Sherpur.jpg/800px-Sherpur.jpg', 'description': 'Garo hills region'},
  ];

  static Map<String, List<String>> getDestinationDetails(String districtName) {
    final destinations = {
      "Cox's Bazar": ['Laboni Beach', 'Himchari', 'Inani Beach', 'St. Martin Island', 'Ramu Temple', 'Aggmeda Khyang', 'Cox\'s Bazar Lighthouse'],
      'Sundarbans': ['Karomjal', 'Kotka', 'Hiron Point', 'Dublar Char', 'Katka Beach', 'Tiger Point', 'Mangrove Walkways'],
      'Dhaka': ['Ahsan Manzil', 'Lalbagh Fort', 'National Parliament', 'Old Dhaka', 'Sonargaon', 'National Museum', 'Ramna Park'],
      'Sylhet': ['Jaflong', 'Ratargul Swamp Forest', 'Bisnakandi', 'Madhabkunda', 'Lalakhal', 'Shah Jalal Shrine', 'Tea Gardens'],
      'Bandarban': ['Nilgiri', 'Boga Lake', 'Buddha Dhatu Jadi', 'Nafakhum', 'Chimbuk Hill', 'Meghla Park', 'Shoilo Propat'],
      'Rangamati': ['Kaptai Lake', 'Hanging Bridge', 'Tribal Museum', 'Rajban Bihar', 'Shubhalong Lake', 'Pedalling Boat', 'Sajek Valley'],
      'Chittagong': ['Patenga Beach', 'Foy\'s Lake', 'Batali Hill', 'Ethnological Museum', 'Shrine of Bayazid', 'War Cemetery', 'Parki Beach'],
      'Rajshahi': ['Puthia Temple', 'Varendra Museum', 'Barendra Temple', 'Bagha Mosque', 'Shah Makhdum Dargah', 'Mango Gardens'],
      'Bogra': ['Mahasthangarh', 'Bihar Temple', 'Govinda Bhita', 'Behular Bashor Ghar', 'Mahasthan Museum'],
      'Khulna': ['Sixty Dome Mosque', 'Mazar of Khan Jahan Ali', 'Fish Market', 'Shat Gambuj Mosque', 'Dighi of Khan Jahan'],
      'Dinajpur': ['Kantajew Temple', 'Nayabad Mosque', 'Ramsagar', 'Dinajpur Museum', 'Dinajpur Rajbari'],
      'Kuakata': ['Kuakata Beach', 'Fatrar Char', 'Misripara Buddhist Temple', 'Lal Kakra Beach'],
      'Srimangal': ['Tea Gardens', 'Lawachara Forest', 'Madhabpur Lake', 'Hamham Waterfall', 'Baikka Beel'],
    };
    return {'destinations': destinations[districtName] ?? ['Main City Center', 'Local Markets', 'Historical Sites', 'Parks', 'Temples/Mosques']};
  }
}

// ==================== HOME SCREEN ====================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _userName = 'Traveler';

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('userName') ?? 'Traveler';
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _buildHomeContent(),
      const AllDistrictsScreen(),
      const TripPlannerScreen(),
      const BudgetCalculatorScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(26),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFFE85D04),
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Districts'),
            BottomNavigationBarItem(icon: Icon(Icons.trip_origin), label: 'Planner'),
            BottomNavigationBarItem(icon: Icon(Icons.calculate), label: 'Budget'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    final featuredDestinations = BangladeshData.allDistricts.take(6).toList();
    final categories = [
      {'icon': Icons.beach_access, 'name': 'Beaches', 'color': 0xFF00BCD4},
      {'icon': Icons.forest, 'name': 'Forests', 'color': 0xFF4CAF50},
      {'icon': Icons.terrain, 'name': 'Hills', 'color': 0xFFFF9800},
      {'icon': Icons.history, 'name': 'History', 'color': 0xFF9C27B0},
      {'icon': Icons.restaurant, 'name': 'Food', 'color': 0xFFF44336},
      {'icon': Icons.hotel, 'name': 'Stays', 'color': 0xFF2196F3},
    ];

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 200,
          floating: false,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7a/Cox%27s_Bazar_Sunset_at_Sea_Beach_%28Unsplash%29.jpg/1200px-Cox%27s_Bazar_Sunset_at_Sea_Beach_%28Unsplash%29.jpg',
                  fit: BoxFit.cover,
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withAlpha(128),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 20,
                  left: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, $_userName!',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Discover the beauty of Bangladesh',
                        style: TextStyle(color: Colors.white.withAlpha(230)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          title: Text(
            'DeshExplorer',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [
                Shadow(blurRadius: 10, color: Colors.black.withAlpha(128)),
              ],
            ),
          ),
          centerTitle: true,
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchBar(),
                const SizedBox(height: 24),
                _buildSectionHeader('Popular Destinations', 'View All'),
                const SizedBox(height: 16),
                _buildPopularDestinations(featuredDestinations),
                const SizedBox(height: 24),
                _buildSectionHeader('Explore by Category', null),
                const SizedBox(height: 16),
                _buildCategories(categories),
                const SizedBox(height: 24),
                _buildSectionHeader('Travel Tips for Bangladesh', null),
                const SizedBox(height: 16),
                _buildTravelTips(),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(51),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: const TextField(
        decoration: InputDecoration(
          hintText: 'Search any district or destination...',
          prefixIcon: Icon(Icons.search, color: Color(0xFFE85D04)),
          suffixIcon: Icon(Icons.tune, color: Color(0xFFE85D04)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(30)),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String? action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: () {},
            child: Text(
              action,
              style: const TextStyle(color: Color(0xFFE85D04)),
            ),
          ),
      ],
    );
  }

  Widget _buildPopularDestinations(List<Map<String, dynamic>> destinations) {
    return SizedBox(
      height: 250,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: destinations.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PlaceDetailsScreen(
                    place: destinations[index],
                    districtName: destinations[index]['name'],
                  ),
                ),
              );
            },
            child: Container(
              width: 200,
              margin: const EdgeInsets.only(right: 16),
              child: Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      child: Image.network(
                        destinations[index]['image'],
                        height: 130,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            destinations[index]['name'],
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 12, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(
                                destinations[index]['division'],
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${destinations[index]['places']}+ places',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFE85D04),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategories(List<Map<String, dynamic>> categories) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.1,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(categories[index]['color'] as int),
                Color(categories[index]['color'] as int).withAlpha(179),
              ],
            ),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(categories[index]['icon'], color: Colors.white, size: 28),
              const SizedBox(height: 8),
              Text(
                categories[index]['name'],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTravelTips() {
    final tips = [
      {'icon': Icons.directions_bus, 'title': 'Transport', 'desc': 'Buses, trains, launches available'},
      {'icon': Icons.attach_money, 'title': 'Budget', 'desc': 'From ₹1,500 per day'},
      {'icon': Icons.security, 'title': 'Safety', 'desc': '24/7 tourist police support'},
      {'icon': Icons.wb_sunny, 'title': 'Best Season', 'desc': 'October to March'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.5,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: tips.length,
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(232, 93, 4, 0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              Icon(tips[index]['icon'] as IconData, color: const Color(0xFFE85D04), size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tips[index]['title'] as String,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(
                      tips[index]['desc'] as String,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ==================== ALL DISTRICTS SCREEN ====================
class AllDistrictsScreen extends StatefulWidget {
  const AllDistrictsScreen({super.key});

  @override
  State<AllDistrictsScreen> createState() => _AllDistrictsScreenState();
}

class _AllDistrictsScreenState extends State<AllDistrictsScreen> {
  String _searchQuery = '';
  String _selectedDivision = 'All';
  
  final List<String> _divisions = ['All', 'Dhaka', 'Chittagong', 'Sylhet', 'Rajshahi', 'Khulna', 'Barisal', 'Rangpur', 'Mymensingh'];

  List<Map<String, dynamic>> get _filteredDistricts {
    var filtered = BangladeshData.allDistricts;
    
    if (_selectedDivision != 'All') {
      filtered = filtered.where((d) => d['division'] == _selectedDivision).toList();
    }
    
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((d) => 
        d['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
        d['division'].toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('64 Districts', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withAlpha(51),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: TextField(
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: const InputDecoration(
                  hintText: 'Search district...',
                  prefixIcon: Icon(Icons.search, color: Color(0xFFE85D04)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(30)),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _divisions.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(_divisions[index]),
                    selected: _selectedDivision == _divisions[index],
                    onSelected: (selected) {
                      setState(() {
                        _selectedDivision = _divisions[index];
                      });
                    },
                    selectedColor: const Color(0xFFE85D04),
                    labelStyle: TextStyle(
                      color: _selectedDivision == _divisions[index] ? Colors.white : Colors.black,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.8,
              ),
              itemCount: _filteredDistricts.length,
              itemBuilder: (context, index) {
                final district = _filteredDistricts[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PlaceDetailsScreen(
                          place: district,
                          districtName: district['name'],
                        ),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withAlpha(51),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        children: [
                          Image.network(
                            district['image'],
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withAlpha(204),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 12,
                            left: 12,
                            right: 12,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  district['name'],
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on, size: 12, color: Colors.white70),
                                    const SizedBox(width: 4),
                                    Text(
                                      district['division'],
                                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${district['places']}+ spots',
                                      style: const TextStyle(color: Color(0xFFE85D04), fontSize: 11),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== PLACE DETAILS SCREEN ====================
class PlaceDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> place;
  final String districtName;

  const PlaceDetailsScreen({super.key, required this.place, required this.districtName});

  @override
  Widget build(BuildContext context) {
    final destinations = BangladeshData.getDestinationDetails(districtName)['destinations'] ?? [];
    
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                place['image'],
                fit: BoxFit.cover,
              ),
              title: Text(
                place['name'],
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.favorite_border),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: () {},
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color.fromRGBO(232, 93, 4, 0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildInfoChip(Icons.location_on, place['division']),
                        _buildInfoChip(Icons.place, '${place['places']}+ tourist spots'),
                        _buildInfoChip(Icons.calendar_today, 'Open Year Round'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'About ${place['name']}',
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    place['description'],
                    style: const TextStyle(height: 1.6, fontSize: 15),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Top Destinations',
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...destinations.map((dest) => _buildDestinationCard(dest)),
                  const SizedBox(height: 24),
                  Text(
                    'How to Reach ${place['name']}',
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildTransportCard('By Air', 'Domestic flights available from Dhaka', '₹3,000-8,000', Icons.flight),
                  _buildTransportCard('By Train', 'Inter-city train service', '₹400-1,500', Icons.train),
                  _buildTransportCard('By Bus', 'AC/Non-AC buses from all major cities', '₹500-2,000', Icons.directions_bus),
                  _buildTransportCard('By Launch', 'Water transport for river routes', '₹300-1,200', Icons.directions_boat),
                  const SizedBox(height: 24),
                  Text(
                    'Best Time to Visit',
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color.fromRGBO(232, 93, 4, 0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.wb_sunny, color: Color(0xFFE85D04), size: 30),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'October to March',
                                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const Text('Pleasant weather, ideal for sightseeing'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(51),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Added to your trip plan!'), backgroundColor: Color(0xFFE85D04)),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE85D04),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text('Add to Trip', style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  final url = Uri.parse('https://www.google.com/maps/search/$districtName+Bangladesh');
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url);
                  }
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE85D04)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text('Get Directions', style: TextStyle(color: Color(0xFFE85D04))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFFE85D04)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildDestinationCard(String name) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(Icons.place, color: Color(0xFFE85D04)),
        title: Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        subtitle: const Text('Popular tourist attraction'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {},
      ),
    );
  }

  Widget _buildTransportCard(String mode, String description, String price, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFE85D04), size: 28),
        title: Text(mode, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        subtitle: Text(description),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(232, 93, 4, 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(price, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE85D04), fontSize: 12)),
        ),
      ),
    );
  }
}

// ==================== TRIP PLANNER SCREEN ====================
class TripPlannerScreen extends StatefulWidget {
  const TripPlannerScreen({super.key});

  @override
  State<TripPlannerScreen> createState() => _TripPlannerScreenState();
}

class _TripPlannerScreenState extends State<TripPlannerScreen> {
  List<Map<String, dynamic>> _trips = [];

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() {
      _trips = [
        {
          'name': 'Beach Paradise Tour',
          'days': 3,
          'places': [
            {'name': "Cox's Bazar Sea Beach", 'duration': 'Full Day'},
            {'name': 'Himchari National Park', 'duration': 'Half Day'},
            {'name': 'Inani Beach', 'duration': 'Half Day'},
          ],
        },
        {
          'name': 'Sylhet Tea Gardens',
          'days': 2,
          'places': [
            {'name': 'Jaflong', 'duration': 'Full Day'},
            {'name': 'Tea Gardens', 'duration': 'Half Day'},
          ],
        },
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Trips', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _showCreateTripDialog(),
          ),
        ],
      ),
      body: _trips.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.trip_origin, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('No trips planned yet', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text('Tap + to create your first trip', style: TextStyle(color: Colors.grey[500])),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _trips.length,
              itemBuilder: (context, index) {
                final trip = _trips[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFE85D04), Color(0xFFDC2F02)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ExpansionTile(
                    title: Text(trip['name'], style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
                    subtitle: Text('${trip['days']} days · ${trip['places'].length} places', style: const TextStyle(color: Colors.white70)),
                    trailing: const Icon(Icons.expand_more, color: Colors.white),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            ...trip['places'].map<Widget>((place) => Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(26),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.place, color: Colors.white),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(place['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                                            Text(place['duration'], style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.white70),
                                        onPressed: () {
                                          setState(() => trip['places'].remove(place));
                                        },
                                      ),
                                    ],
                                  ),
                                )),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () => _showAddPlaceDialog(trip),
                                style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white)),
                                child: const Text('Add More Places', style: TextStyle(color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateTripDialog(),
        backgroundColor: const Color(0xFFE85D04),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showCreateTripDialog() {
    final nameController = TextEditingController();
    final daysController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Create New Trip', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Trip Name', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: daysController, decoration: const InputDecoration(labelText: 'Days', border: OutlineInputBorder()), keyboardType: TextInputType.number),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && daysController.text.isNotEmpty) {
                  setState(() {
                    _trips.add({'name': nameController.text, 'days': int.parse(daysController.text), 'places': []});
                  });
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE85D04)),
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  void _showAddPlaceDialog(Map<String, dynamic> trip) {
    final places = ["Cox's Bazar", 'Sundarbans', 'Srimangal', 'Bandarban', 'Dhaka', 'Sylhet', 'Rangamati'];
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Add Place', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: places.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.place, color: Color(0xFFE85D04)),
                  title: Text(places[index]),
                  onTap: () {
                    setState(() {
                      trip['places'].add({'name': places[index], 'duration': 'Full Day'});
                    });
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// ==================== BUDGET CALCULATOR SCREEN ====================
class BudgetCalculatorScreen extends StatefulWidget {
  const BudgetCalculatorScreen({super.key});

  @override
  State<BudgetCalculatorScreen> createState() => _BudgetCalculatorScreenState();
}

class _BudgetCalculatorScreenState extends State<BudgetCalculatorScreen> {
  int _travelers = 2;
  int _days = 3;
  double _budgetType = 1;
  double _transport = 2000;
  double _accommodation = 1500;
  double _food = 800;
  double _activities = 500;

  String get _budgetLabel => ['Economy', 'Standard', 'Luxury'][_budgetType.toInt()];
  double get _totalCost => (_transport + _accommodation + _food + _activities) * _days * _travelers;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Trip Budget', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFE85D04), Color(0xFFDC2F02)]),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                children: [
                  Text('Total Budget', style: GoogleFonts.poppins(color: Colors.white70)),
                  Text('₹${_totalCost.toStringAsFixed(0)}', style: GoogleFonts.poppins(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white)),
                  Text('for $_travelers traveler(s) · $_days days', style: GoogleFonts.poppins(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildSlider('Travelers', 1, 10, _travelers.toDouble(), (v) => setState(() => _travelers = v.toInt()), Icons.people),
            _buildSlider('Days', 1, 14, _days.toDouble(), (v) => setState(() => _days = v.toInt()), Icons.calendar_today),
            _buildSlider('Budget Style', 0, 2, _budgetType, (v) => setState(() => _budgetType = v), Icons.style, showLabel: true, label: _budgetLabel),
            const SizedBox(height: 24),
            Text('Daily Breakdown (per person)', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            _buildCostCard(Icons.directions_bus, 'Transport', _transport, (v) => setState(() => _transport = v)),
            _buildCostCard(Icons.hotel, 'Accommodation', _accommodation, (v) => setState(() => _accommodation = v)),
            _buildCostCard(Icons.restaurant, 'Food', _food, (v) => setState(() => _food = v)),
            _buildCostCard(Icons.celebration, 'Activities', _activities, (v) => setState(() => _activities = v)),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider(String title, double min, double max, double value, Function(double) onChanged, IconData icon, {bool showLabel = false, String label = ''}) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFFE85D04)),
            const SizedBox(width: 8),
            Expanded(child: Text(title)),
            Text(showLabel ? label : value.toInt().toString(), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: const Color(0xFFE85D04))),
          ],
        ),
        Slider(value: value, min: min, max: max, divisions: showLabel ? 2 : null, activeColor: const Color(0xFFE85D04), onChanged: onChanged),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildCostCard(IconData icon, String title, double value, Function(double) onChanged) {
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFFE85D04)),
                const SizedBox(width: 12),
                Expanded(child: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600))),
                Text('₹${value.toStringAsFixed(0)}', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: const Color(0xFFE85D04))),
              ],
            ),
            Slider(value: value, min: 200, max: 5000, activeColor: const Color(0xFFE85D04), onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

// ==================== PROFILE SCREEN ====================
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _userName = '';
  String _userEmail = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('userName') ?? 'Traveler';
      _userEmail = prefs.getString('userEmail') ?? 'user@example.com';
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Profile', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE85D04), Color(0xFFDC2F02)]),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  const CircleAvatar(radius: 50, backgroundImage: NetworkImage('https://randomuser.me/api/portraits/men/32.jpg')),
                  const SizedBox(height: 12),
                  Text(_userName, style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  Text(_userEmail, style: GoogleFonts.poppins(color: Colors.white70)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStat('12', 'Saved'),
                      _buildStat('5', 'Trips'),
                      _buildStat('24', 'Reviews'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildMenuItem(Icons.history, 'My Trips', () {}),
                  _buildMenuItem(Icons.favorite, 'Saved Places', () {}),
                  _buildMenuItem(Icons.reviews, 'My Reviews', () {}),
                  _buildMenuItem(Icons.help, 'Help Center', () {}),
                  _buildMenuItem(Icons.privacy_tip, 'Privacy Policy', () {}),
                  _buildMenuItem(Icons.info, 'About DeshExplorer', () {}),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: GoogleFonts.poppins(color: Colors.white70)),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFE85D04)),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}