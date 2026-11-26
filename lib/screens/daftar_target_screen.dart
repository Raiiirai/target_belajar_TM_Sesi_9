import 'package:flutter/material.dart';

import 'dart:async';

import '../models/target.dart';
import '../services/storage_service.dart';
import 'pengaturan_screen.dart';

// Format DateTime into DD/MM/YYYY.
String formatTanggal(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');

  return '$day/$month/${date.year}';
}

class DaftarTargetScreen extends StatefulWidget {
  final String userName;
  final StorageService storage;
  final DateTime sessionLoginAt;
  final int sessionDurationMinutes;

  final Future<void> Function() onLogout;

  final String textSize;
  final bool isDarkMode;

  final Future<void> Function(String) onTextSizeChanged;
  final Future<void> Function(bool) onThemeChanged;
  final Future<void> Function(int) onSessionDurationChanged;

  const DaftarTargetScreen({
    super.key,
    required this.userName,
    required this.storage,
    required this.onLogout,
    required this.textSize,
    required this.isDarkMode,
    required this.onTextSizeChanged,
    required this.onThemeChanged,
    required this.sessionLoginAt,
    required this.sessionDurationMinutes,
    required this.onSessionDurationChanged,
  });

  @override
  State<DaftarTargetScreen> createState() => _DaftarTargetScreenState();
}

class _DaftarTargetScreenState extends State<DaftarTargetScreen> {
  String _formatRemainingSession() {
    final expiresAt = widget.sessionLoginAt.add(
      Duration(minutes: widget.sessionDurationMinutes),
    );

    final remaining = expiresAt.difference(DateTime.now());

    final totalSeconds = remaining.inSeconds;

    if (totalSeconds <= 0) {
      return '00:00';
    }

    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  List<Target> _targets = [];
  Timer? _countdownTimer;

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadTargets();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  // LOAD TARGET YANG TERSIMPAN

  Future<void> _loadTargets() async {
    try {
      final savedTargets = await widget.storage.getTargets();

      if (!mounted) return;

      setState(() {
        _targets = savedTargets;
      });
    } catch (e) {
      if (!mounted) return;

      _showMessage('Gagal memuat target: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // MENAMPILKAN PESAN

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // MENYIMPAN TARGET LIST YANG SUDAH TERSIMPAN

  Future<void> _saveUpdatedTargets(
    List<Target> updatedTargets,
    String successMessage,
  ) async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await widget.storage.saveTargets(updatedTargets);

      if (!mounted) return;

      setState(() {
        _targets = updatedTargets;
      });

      _showMessage(successMessage);
    } catch (e) {
      if (!mounted) return;

      _showMessage('Gagal menyimpan target: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // MENAMBAHKAN TARGET

  Future<void> _addTarget() async {
    if (_isSaving) return;

    final Target? newTarget = await showDialog<Target>(
      context: context,
      builder: (context) {
        return const TambahTargetDialog();
      },
    );

    if (!mounted || newTarget == null) return;

    final updatedTargets = [..._targets, newTarget];

    await _saveUpdatedTargets(updatedTargets, 'Target berhasil ditambahkan!');
  }

  // MENAMBAH DAN MENGHAPUS CENTANG LIST

  Future<void> _toggleTarget(Target target, bool isCompleted) async {
    final updatedTargets = _targets.map((item) {
      if (item.id == target.id) {
        return item.copyWith(selesai: isCompleted);
      }

      return item;
    }).toList();

    await _saveUpdatedTargets(
      updatedTargets,
      isCompleted
          ? 'Target ditandai selesai!'
          : 'Target ditandai belum selesai.',
    );
  }

  // HAPUS TARGET

  Future<void> _deleteTarget(Target target) async {
    if (_isSaving) return;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Target?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus '
            '"${target.judul}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirm != true) return;

    final updatedTargets = _targets
        .where((item) => item.id != target.id)
        .toList();

    await _saveUpdatedTargets(updatedTargets, 'Target berhasil dihapus!');
  }

  // MEMBUKA PENGATURAN

  Future<void> _openSettings() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return PengaturanScreen(
            sessionDurationMinutes: widget.sessionDurationMinutes,

            onSessionDurationChanged: widget.onSessionDurationChanged,

            textSize: widget.textSize,
            isDarkMode: widget.isDarkMode,
            onTextSizeChanged: widget.onTextSizeChanged,
            onThemeChanged: widget.onThemeChanged,
          );
        },
      ),
    );
  }

  // LOGOUT

  Future<void> _logout() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar'),
          content: const Text(
            'Apakah kamu yakin ingin keluar '
            'dari aplikasi?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirm != true) return;

    try {
      await widget.onLogout();
    } catch (e) {
      if (!mounted) return;

      _showMessage('Gagal keluar: $e');
    }
  }

  // MEMBUAT TARGET LIST

  @override
  Widget build(BuildContext context) {
    final int completed = _targets.where((target) => target.selesai).length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'TargetBelajar',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            Text(
              'Selesai $completed/${_targets.length} target'
              ' • Sisa sesi: ${_formatRemainingSession()}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
          ),

          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),

          const SizedBox(width: 4),
        ],
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _targets.isEmpty
          ? _buildEmptyState()
          : _buildTargetList(),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isSaving ? null : _addTarget,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Target'),
      ),
    );
  }

  // EMPTY STATE

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.menu_book_outlined, size: 72, color: Colors.grey),

            const SizedBox(height: 16),

            Text(
              'Halo, ${widget.userName}!',
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 8),

            const Text(
              'Belum ada target belajar.\n'
              'Mulai buat target pertamamu!',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // TARGET LIST

  Widget _buildTargetList() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _targets.length,
      separatorBuilder: (context, index) {
        return const SizedBox(height: 8);
      },
      itemBuilder: (context, index) {
        final target = _targets[index];

        return Card(
          child: ListTile(
            leading: Checkbox(
              value: target.selesai,
              onChanged: _isSaving
                  ? null
                  : (value) {
                      if (value != null) {
                        _toggleTarget(target, value);
                      }
                    },
            ),

            title: Text(
              target.judul,
              style: target.selesai
                  ? const TextStyle(decoration: TextDecoration.lineThrough)
                  : null,
            ),

            subtitle: Text(
              'Tenggat: ${formatTanggal(target.tenggat)}\n'
              'Status: ${target.selesai ? "Selesai" : "Belum selesai"}',
            ),

            isThreeLine: true,

            trailing: IconButton(
              tooltip: 'Hapus target',
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: _isSaving ? null : () => _deleteTarget(target),
            ),
          ),
        );
      },
    );
  }
}

// ADD DIALOG TARGET

class TambahTargetDialog extends StatefulWidget {
  const TambahTargetDialog({super.key});

  @override
  State<TambahTargetDialog> createState() => _TambahTargetDialogState();
}

class _TambahTargetDialogState extends State<TambahTargetDialog> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));

  @override
  void dispose() {
    _judulController.dispose();
    super.dispose();
  }

  // Open the date picker.
  Future<void> _pickDate() async {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(today) ? today : _selectedDate,
      firstDate: today,
      lastDate: DateTime(today.year + 10, 12, 31),
    );

    if (!mounted || picked == null) return;

    setState(() {
      _selectedDate = DateTime(picked.year, picked.month, picked.day);
    });
  }

  // Create a Target and return it to the previous screen.
  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final newTarget = Target(
      judul: _judulController.text.trim(),
      selesai: false,
      tenggat: _selectedDate,
    );

    Navigator.of(context).pop(newTarget);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Target Belajar'),

      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _judulController,
                autofocus: true,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: 'Judul Target',
                  hintText: 'Contoh: Belajar Flutter',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul target wajib diisi';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Tenggat Target',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(formatTanggal(_selectedDate)),
              ),
            ],
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Batal'),
        ),

        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.save),
          label: const Text('Simpan'),
        ),
      ],
    );
  }
}
