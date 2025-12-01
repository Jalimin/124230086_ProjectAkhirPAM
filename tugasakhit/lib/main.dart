// Lokasi file: lib/main.dart
// KODE MASTER FULL - Versi Final (Semua Fitur Terintegrasi)

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

// --- SERVICES ---
import 'services/notification_service.dart'; 

// --- CONTROLLERS ---

import 'controllers/disease_controller.dart';
import 'controllers/profile_controller.dart';
import 'controllers/journal_controller.dart';

// --- SCREENS ---
import 'screens/login_page.dart';
import 'screens/profile_page.dart';       // Form Edit Profil
import 'screens/profile_tab_page.dart';   // Tab Menu Profil
import 'screens/cuaca_page.dart';         // Detail Cuaca
import 'screens/journal_page.dart';       // Tab Jurnal Tani
import 'screens/diagnosis_flow_page.dart';// Diagnosis Visual
import 'screens/diagnosis_page.dart';     // Kamus Penyakit (Opsional)
import 'screens/kalkulator_pupuk_page.dart';
import 'screens/tips_budidaya_page.dart';
import 'screens/hama_penyakit_page.dart';
import 'screens/estimasi_panen_page.dart'; // Menu Estimasi

// --- WIDGETS ---
import 'widgets/weather_summary_card.dart'; 

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Init Format Tanggal
  await initializeDateFormatting('id_ID', null); 
  
  // 2. Init Notifikasi & Timezone (WAJIB AGAR TIDAK ERROR)
  await NotificationService().init();

  // 3. Init Supabase
  await Supabase.initialize(
    url: 'https://gmowqupnnzwqkgckxkvm.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imdtb3dxdXBubnp3cWtnY2t4a3ZtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjI1MzQwMzYsImV4cCI6MjA3ODExMDAzNn0.qgAbKz_gGLkCvFnzsKWN3jWbTW2zduZcXt6Bmg4gmp4',
  );
  
  runApp(
    MultiProvider(
      providers: [

        ChangeNotifierProvider(create: (_) => DiseaseController()),
        ChangeNotifierProvider(create: (_) => ProfileController()),
        ChangeNotifierProvider(create: (_) => JournalController()),
      ],
      child: const MyApp(),
    ),
  );
}

final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ASISTANI',
      debugShowCheckedModeBanner: false, // Hilangkan pita debug
      theme: ThemeData(
        primarySwatch: Colors.green,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        scaffoldBackgroundColor: Colors.grey[50], 
        // Jika sudah pasang Google Fonts, bisa tambahkan di sini
        // textTheme: GoogleFonts.poppinsTextTheme(), 
      ),
      home: const SplashPage(),
      routes: {
        '/profile': (context) => const ProfilePage(),
        '/cuaca': (context) => const CuacaPage(),
        '/diagnosis': (context) => const DiagnosisPage(),
      },
    );
  }
}

// --- SPLASH SCREEN ---
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}
class _SplashPageState extends State<SplashPage> {
  @override
  void initState() { super.initState(); _checkAuth(); }
  
  Future<void> _checkAuth() async {
    // Beri sedikit delay agar logo splash terlihat (estetika)
    await Future.delayed(const Duration(seconds: 2)); 
    
    if (!mounted) return;
    final session = supabase.auth.currentSession;
    if (session != null) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const MainPage()));
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const LoginPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tampilan Splash Screen Hijau
    return Scaffold(
      backgroundColor: Colors.green,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/logo.png', width: 100, height: 100),
            const SizedBox(height: 20),
            const Text("Asistani", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.5)),
            const SizedBox(height: 10),
            const Text("Asisten Cerdas Petani", style: TextStyle(fontSize: 14, color: Colors.white70)),
            const SizedBox(height: 60),
            const CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
          ],
        ),
      ),
    );
  }
}

// --- MAIN PAGE (NAVIGASI BAWAH) ---
class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override
  State<MainPage> createState() => _MainPageState();
}
class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0; 
  
  // History untuk tombol Back agar natural (Profil -> Back -> Beranda)
  final List<int> _tabHistory = [0]; 

  final List<Widget> _pages = <Widget>[ 
    const HomePage(), 
    const JournalPage(), // Tab Jurnal
    const ProfileTabPage() 
  ];
  
  void _onItemTapped(int index) { 
    setState(() { 
      _selectedIndex = index;
      if (_tabHistory.isEmpty || _tabHistory.last != index) {
        _tabHistory.add(index);
      }
    }); 
  }
  
  String _getAppBarTitle() {
    switch (_selectedIndex) {
      case 0: return 'Dashboard';
      case 1: return 'Jurnal Tani';
      case 2: return 'Profil Saya';
      default: return 'Aplikasi Petani';
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        setState(() {
          if (_tabHistory.length > 1) {
            _tabHistory.removeLast();
            _selectedIndex = _tabHistory.last;
          }
        });
      },
      child: Scaffold(
        appBar: AppBar( 
          title: Text(_getAppBarTitle()),
          automaticallyImplyLeading: false,
          // Jam Digital hanya di Dashboard
          actions: [
            if (_selectedIndex == 0)
               const Padding(
                 padding: EdgeInsets.only(right: 16.0),
                 child: DigitalClock(), 
               ),
          ],
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
        bottomNavigationBar: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Beranda'),
            BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Jurnal'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          ],
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed, 
          selectedItemColor: Colors.green[700],
          unselectedItemColor: Colors.grey[600],
        ),
      ),
    );
  }
}

// --- HOME PAGE (DASHBOARD) ---
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  
  // 1. Kunci Global untuk mengakses state Kartu Cuaca
  // CATATAN: Ini hanya berfungsi jika file 'weather_summary_card.dart' juga sudah diupdate (fetchWeather jadi public)
  final GlobalKey<WeatherSummaryCardState> _weatherKey = GlobalKey();

  // 2. Fungsi Refresh (Dipanggil saat layar ditarik ke bawah)
  Future<void> _refreshDashboard() async {
    // Memanggil fungsi fetchWeather di dalam Kartu Cuaca
    await _weatherKey.currentState?.fetchWeather(); 
    // Menambahkan delay simulasi agar ikon refresh terlihat berputar
    await Future.delayed(const Duration(milliseconds: 500)); 
  }
  
  @override
  Widget build(BuildContext context) {
    // 3. WRAP DENGAN RefreshIndicator
    return RefreshIndicator(
      onRefresh: _refreshDashboard,
      child: CustomScrollView(
        // Agar bisa ditarik walau konten tidak penuh
        physics: const AlwaysScrollableScrollPhysics(), 
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 4. Kartu Cuaca (Diberi Key untuk akses dari parent)
                WeatherSummaryCard(key: _weatherKey),
                
                const Padding(
                  padding: EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 16.0),
                  child: Text('Diagnosis Tanaman Anda', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ),
                
                // 5. Kartu Diagnosis
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0),
                  elevation: 2,
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildStepIcon(Icons.check_box_outline_blank, 'Pilih Gejala'),
                            const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                            _buildStepIcon(Icons.list_alt, 'Lihat Hasil'),
                            const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                            _buildStepIcon(Icons.healing, 'Dapatkan Solusi'),
                          ],
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (context) => const DiagnosisFlowPage()),
                            );
                          },
                          child: const Text('Mulai Diagnosis (Cek Gejala)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 8.0),
                  child: Text('Fitur Lainnya', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          
          // List Menu Vertikal
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildVerticalMenuCard(
                  context, title: 'Kalkulator Pupuk', subtitle: 'Hitung kebutuhan nutrisi tanaman', icon: Icons.calculate, color: Colors.blue, 
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const KalkulatorPupukPage()))
                ),
                const SizedBox(height: 12),
                
                _buildVerticalMenuCard(
                  context, title: 'Hama & Penyakit', subtitle: 'Katalog lengkap hama dan solusinya', icon: Icons.bug_report, color: Colors.red, 
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const HamaPenyakitPage()))
                ),
                const SizedBox(height: 12),
                
                _buildVerticalMenuCard(
                  context, title: 'Tips Budidaya', subtitle: 'Panduan bercocok tanam yang baik', icon: Icons.spa, color: Colors.green, 
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const TipsBudidayaPage()))
                ),
                const SizedBox(height: 12),

                _buildVerticalMenuCard(
                  context, title: 'Estimasi Panen', subtitle: 'Hitung omzet & konversi mata uang', icon: Icons.monetization_on, color: Colors.teal, 
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const EstimasiPanenPage()))
                ),
              ]),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }
  
  // Helper methods harus ada di dalam State class
  Widget _buildStepIcon(IconData icon, String label) {
    return Column(children: [Icon(icon, size: 40, color: Colors.green[700]), const SizedBox(height: 8), Text(label, style: const TextStyle(fontSize: 12))]);
  }
  
  Widget _buildVerticalMenuCard(BuildContext context, {required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, size: 32, color: color)),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.grey[600]))])),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}

// --- WIDGET JAM DIGITAL ---
class DigitalClock extends StatefulWidget {
  const DigitalClock({super.key});
  @override
  State<DigitalClock> createState() => _DigitalClockState();
}
class _DigitalClockState extends State<DigitalClock> {
  late Timer _timer;
  late String _timeString;
  String _selectedZone = 'WIB'; 
  final Map<String, int> _timeZones = {'WIB': 7, 'WITA': 8, 'WIT': 9, 'London': 0}; // UTC
  
  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) => _updateTime());
  }
  void _updateTime() {
    final DateTime nowUtc = DateTime.now().toUtc();
    final int offset = _timeZones[_selectedZone]!;
    final DateTime zoneTime = nowUtc.add(Duration(hours: offset));
    if (mounted) setState(() => _timeString = DateFormat('HH:mm').format(zoneTime));
  }
  void _changeZone(String zone) { setState(() { _selectedZone = zone; _updateTime(); }); }
  @override
  void dispose() { _timer.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Ganti Zona Waktu',
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      offset: const Offset(0, 45),
      onSelected: _changeZone,
      itemBuilder: (context) => _timeZones.keys.map((key) => PopupMenuItem(value: key, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(key, style: const TextStyle(fontWeight: FontWeight.bold)), if (_selectedZone == key) const Icon(Icons.check, color: Colors.green, size: 18)]))).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.green.shade200)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.access_time, size: 16, color: Colors.green.shade800), const SizedBox(width: 8), Text(_timeString, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green.shade800)), const SizedBox(width: 4), Text(_selectedZone, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.green.shade600)), const Icon(Icons.arrow_drop_down, size: 18, color: Colors.grey)]),
      ),
    );
  }
}