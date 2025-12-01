// Lokasi file: lib/screens/add_journal_page.dart
// (VERSI BERSIH: Tanpa Switch Reminder)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controllers/journal_controller.dart';

class AddJournalPage extends StatefulWidget {
  const AddJournalPage({super.key});

  @override
  State<AddJournalPage> createState() => _AddJournalPageState();
}

class _AddJournalPageState extends State<AddJournalPage> {
  String _selectedActivity = 'Tanam'; 
  final List<String> _activityList = ['Tanam', 'Pupuk', 'Siram', 'Semprot Hama', 'Panen', 'Lainnya'];

  final _plantTypeController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _saveJournal() async {
    if (_plantTypeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Jenis Tanaman wajib diisi')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Panggil Controller (Tidak perlu kirim 'enableReminder' lagi)
      await context.read<JournalController>().addJournal(
        title: _selectedActivity,
        plantType: _plantTypeController.text,
        plantingDate: _selectedDate,
        notes: _notesController.text,
      );
      
      if (mounted) {
        Navigator.pop(context);
        // Kita tidak perlu SnackBar "Berhasil" lagi karena sudah ada Notifikasi di atas layar
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Catat Jurnal Baru")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: _selectedActivity,
              decoration: const InputDecoration(labelText: "Jenis Kegiatan", border: OutlineInputBorder(), prefixIcon: Icon(Icons.work_outline)),
              items: _activityList.map((String value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
              onChanged: (val) => setState(() => _selectedActivity = val!),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _plantTypeController,
              decoration: const InputDecoration(labelText: "Tanaman (Misal: Jagung)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.eco)),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(labelText: "Tanggal", border: OutlineInputBorder(), prefixIcon: Icon(Icons.calendar_today)),
                child: Text(DateFormat('dd MMMM yyyy', 'id_ID').format(_selectedDate)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: "Catatan Detail (Opsional)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.note)),
            ),
            const SizedBox(height: 24),
            
            // Switch "Ingatkan Saya" SUDAH DIHAPUS
            
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveJournal,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Simpan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}