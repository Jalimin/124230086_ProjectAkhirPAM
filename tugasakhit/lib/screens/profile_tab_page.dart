// Lokasi file: lib/screens/profile_tab_page.dart
// VERSI UPDATE: Hanya Foto Profil yang Bisa Diklik

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'login_page.dart';
import 'kesan_pesan_page.dart';

import '../controllers/profile_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class ProfileTabPage extends StatefulWidget {
  const ProfileTabPage({super.key});

  @override
  State<ProfileTabPage> createState() => _ProfileTabPageState();
}

class _ProfileTabPageState extends State<ProfileTabPage> {
  
  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadData());
  }

  Future<void> _loadData() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId != null) {
      await context.read<ProfileController>().fetchProfile(userId);
    }
  }

  Future<void> _goToInformasiDiri() async {
    final userId = supabase.auth.currentUser!.id;
    await Navigator.of(context).pushNamed('/profile');
    if (mounted) {
      context.read<ProfileController>().fetchProfile(userId);
    }
  }

  void _goToKesanPesan() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const KesanPesanPage()));
  }

  void _showAboutApp() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [Icon(Icons.eco, color: Colors.green), SizedBox(width: 10), Text("Tentang Aplikasi")]),
        content: const Text(
          "Asistani adalah asisten digital cerdas yang dirancang khusus untuk membantu petani Indonesia.\n\nVersi: 1.0.0", 
          style: TextStyle(height: 1.5)
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Tutup"))],
      ),
    );
  }

  void _goToLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Anda yakin ingin keluar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Keluar', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await context.read<ProfileController>().logout();
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const LoginPage()), (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileController>(
      builder: (context, controller, child) {
        
        final String userName = controller.userProfile?.namaLengkap ?? supabase.auth.currentUser?.email ?? 'Pengguna';
        final String? avatarUrl = controller.userProfile?.avatarUrl;
        final int ts = controller.imageTimestamp; 

        return RefreshIndicator(
          onRefresh: _loadData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              // --- HEADER PROFIL ---
              Container(
                padding: const EdgeInsets.all(24.0),
                color: Colors.green[50],
                child: Row(
                  children: [
                    // 1. FOTO PROFIL (BISA DIKLIK)
                    InkWell(
                      onTap: _goToInformasiDiri, // <-- Hanya foto yang punya aksi ini
                      borderRadius: BorderRadius.circular(40),
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                            ),
                            child: CircleAvatar(
                              radius: 35,
                              backgroundColor: Colors.grey.shade300,
                              backgroundImage: (avatarUrl != null) 
                                  ? NetworkImage('$avatarUrl?t=$ts') 
                                  : null,
                              child: (avatarUrl == null)
                                  ? const Icon(Icons.person, size: 35, color: Colors.grey)
                                  : null,
                            ),
                          ),
                          // Ikon edit kecil di pojok foto
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.edit, size: 12, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(width: 20),
                    
                    // 2. NAMA PENGGUNA (TEKS BIASA - TIDAK BISA DIKLIK)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          // (Teks "Klik untuk edit" sudah dihapus)
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // ---------------------
              
              _buildMenuTile(title: 'Informasi Diri', icon: Icons.person_outline, onTap: _goToInformasiDiri),
              _buildMenuTile(title: 'Kesan dan Pesan', icon: Icons.rate_review_outlined, onTap: _goToKesanPesan),
              _buildMenuTile(title: 'Tentang Aplikasi', icon: Icons.info_outline, onTap: _showAboutApp),
              const Divider(),
              _buildMenuTile(title: 'Keluar', icon: Icons.logout, onTap: _goToLogout, color: Colors.red),
            ],
          ),
        );
      }
    );
  }

  Widget _buildMenuTile({ required String title, required IconData icon, required VoidCallback onTap, Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.grey[700]),
      title: Text(title, style: TextStyle(fontSize: 16, color: color)),
      trailing: Icon(Icons.chevron_right, color: color ?? Colors.grey[400]),
      onTap: onTap,
    );
  }
}