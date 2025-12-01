// Lokasi file: lib/screens/journal_detail_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/journal_model.dart';
import '../controllers/journal_controller.dart';

class JournalDetailPage extends StatefulWidget {
  final Journal journal;

  const JournalDetailPage({super.key, required this.journal});

  @override
  State<JournalDetailPage> createState() => _JournalDetailPageState();
}

class _JournalDetailPageState extends State<JournalDetailPage> {
  bool _isEditing = false;
  bool _isLoading = false;

  // Form controllers
  late String _selectedActivity;
  final List<String> _activityList = ['Tanam', 'Pupuk', 'Siram', 'Semprot Hama', 'Panen', 'Lainnya'];
  final _plantTypeController = TextEditingController();
  final _notesController = TextEditingController();
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedActivity = widget.journal.title;
    _plantTypeController.text = widget.journal.plantType;
    _notesController.text = widget.journal.notes ?? '';
    _selectedDate = widget.journal.plantingDate;
  }

  @override
  void dispose() {
    _plantTypeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveChanges() async {
    if (_plantTypeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jenis Tanaman wajib diisi')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await context.read<JournalController>().updateJournal(
        id: widget.journal.id,
        title: _selectedActivity,
        plantType: _plantTypeController.text,
        plantingDate: _selectedDate,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      if (mounted) {
        setState(() => _isEditing = false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui: $e')),
        );
      }
    }

    setState(() => _isLoading = false);
  }

  void _cancelEdit() {
    // Reset to original values
    setState(() {
      _selectedActivity = widget.journal.title;
      _plantTypeController.text = widget.journal.plantType;
      _notesController.text = widget.journal.notes ?? '';
      _selectedDate = widget.journal.plantingDate;
      _isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? "Edit Jurnal" : "Detail Jurnal"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _isEditing = true),
            ),
        ],
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isEditing) ...[
              // Edit Mode
              DropdownButtonFormField<String>(
                value: _selectedActivity,
                decoration: const InputDecoration(
                  labelText: "Jenis Kegiatan",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.work_outline),
                ),
                items: _activityList.map((String value) =>
                  DropdownMenuItem(value: value, child: Text(value))
                ).toList(),
                onChanged: (val) => setState(() => _selectedActivity = val!),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _plantTypeController,
                decoration: const InputDecoration(
                  labelText: "Tanaman (Misal: Jagung)",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.eco),
                ),
              ),
              const SizedBox(height: 16),

              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: "Tanggal",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(DateFormat('dd MMMM yyyy', 'id_ID').format(_selectedDate)),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Catatan Detail (Opsional)",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _cancelEdit,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.grey),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Simpan'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              // View Mode
              // Header Judul
              Text(
                _selectedActivity,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              // Tanggal & Tanaman
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                  const SizedBox(width: 6),
                  Text(dateStr, style: const TextStyle(color: Colors.grey)),
                  const SizedBox(width: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Text(_plantTypeController.text, style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),

              const Divider(height: 40),

              // Bagian Catatan
              const Text("Catatan:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Text(
                  _notesController.text.isNotEmpty
                    ? _notesController.text
                    : "Tidak ada catatan tambahan.",
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
