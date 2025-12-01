// Lokasi file: lib/screens/journal_page.dart
// VERSI FULL (Dengan Search Bar)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controllers/journal_controller.dart';
import 'add_journal_page.dart';
import 'journal_detail_page.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<JournalController>().fetchJournals());
  }

  Future<void> _refreshData() async {
    // Saat refresh, kita juga bersihkan pencarian
    _searchController.clear();
    context.read<JournalController>().search(''); 
    await context.read<JournalController>().fetchJournals();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Helper Ikon
  IconData _getIconForActivity(String title) {
    switch (title) {
      case 'Tanam': return Icons.grass;
      case 'Pupuk': return Icons.science; 
      case 'Siram': return Icons.water_drop;
      case 'Semprot Hama': return Icons.pest_control;
      case 'Panen': return Icons.agriculture;
      default: return Icons.edit_note;
    }
  }

  Color _getColorForActivity(String title) {
    switch (title) {
      case 'Tanam': return Colors.green;
      case 'Pupuk': return Colors.orange;
      case 'Siram': return Colors.blue;
      case 'Semprot Hama': return Colors.red;
      case 'Panen': return Colors.amber;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddJournalPage()),
          );
        },
        label: const Text("Catat"),
        icon: const Icon(Icons.edit_note),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          // --- 1. SEARCH BAR ---
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Cari kegiatan atau tanaman...",
                prefixIcon: const Icon(Icons.search),
                // Tombol 'X' untuk hapus pencarian
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context.read<JournalController>().search('');
                          // Force rebuild untuk sembunyikan tombol X
                          setState(() {}); 
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
              ),
              onChanged: (value) {
                // Panggil fungsi search di Controller
                context.read<JournalController>().search(value);
                // Rebuild untuk tombol X
                setState(() {}); 
              },
            ),
          ),
          
          // --- 2. DAFTAR JURNAL ---
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshData,
              child: Consumer<JournalController>(
                builder: (context, controller, child) {
                  // A. Loading
                  if (controller.isLoading && controller.journals.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  
                  // B. Kosong (Bisa karena belum ada data, atau hasil search nihil)
                  if (controller.journals.isEmpty) {
                    return ListView( 
                      children: [
                        SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off, size: 80, color: Colors.grey[300]),
                              const SizedBox(height: 16),
                              Text(
                                _searchController.text.isEmpty 
                                  ? "Belum ada catatan jurnal." 
                                  : "Tidak ditemukan hasil untuk '${_searchController.text}'",
                                style: const TextStyle(color: Colors.grey, fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  // C. Ada Data
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80), // Padding bawah biar ga ketutup FAB
                    itemCount: controller.journals.length,
                    itemBuilder: (context, index) {
                      final journal = controller.journals[index];
                      final dateStr = DateFormat('d MMM yyyy', 'id_ID').format(journal.plantingDate);
                      
                      final iconData = _getIconForActivity(journal.title);
                      final iconColor = _getColorForActivity(journal.title);

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => JournalDetailPage(journal: journal),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: iconColor.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(iconData, color: iconColor),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(journal.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                      const SizedBox(height: 4),
                                      Text("${journal.plantType} • $dateStr", style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () {
                                    _showDeleteDialog(context, journal.id);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Catatan?"),
        content: const Text("Data ini tidak bisa dikembalikan."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<JournalController>().deleteJournal(id);
            }, 
            child: const Text("Hapus", style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    );
  }
}