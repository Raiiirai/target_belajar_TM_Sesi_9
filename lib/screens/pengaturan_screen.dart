import 'package:flutter/material.dart';

class PengaturanScreen extends StatefulWidget {
  final String textSize;
  final bool isDarkMode;
  final int sessionDurationMinutes;

  final Future<void> Function(String) onTextSizeChanged;
  final Future<void> Function(bool) onThemeChanged;
  final Future<void> Function(int) onSessionDurationChanged;

  const PengaturanScreen({
    super.key,
    required this.textSize,
    required this.isDarkMode,
    required this.onTextSizeChanged,
    required this.onThemeChanged,
    required this.sessionDurationMinutes,
    required this.onSessionDurationChanged,
  });

  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  late String _textSize;
  late bool _isDarkMode;
  late int _sessionDurationMinutes;

  bool _isSaving = false;

  @override
  void initState() {
    _sessionDurationMinutes = widget.sessionDurationMinutes;
    super.initState();

    _textSize = widget.textSize;
    _isDarkMode = widget.isDarkMode;
  }

  Future<void> _changeSessionDuration(int? value) async {
    if (value == null || value == _sessionDurationMinutes) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await widget.onSessionDurationChanged(value);

      if (!mounted) return;

      setState(() {
        _sessionDurationMinutes = value;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan durasi session: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _changeTextSize(String? value) async {
    if (value == null || value == _textSize) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await widget.onTextSizeChanged(value);

      if (!mounted) return;

      setState(() {
        _textSize = value;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _changeTheme(bool value) async {
    setState(() {
      _isSaving = true;
    });

    try {
      await widget.onThemeChanged(value);

      if (!mounted) return;

      setState(() {
        _isDarkMode = value;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Tampilan', style: Theme.of(context).textTheme.titleLarge),

          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.text_fields),
                    title: Text('Ukuran Teks'),
                    subtitle: Text('Atur ukuran tulisan aplikasi.'),
                  ),

                  DropdownButtonFormField<String>(
                    initialValue: _textSize,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Pilih ukuran teks',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'kecil', child: Text('Kecil')),
                      DropdownMenuItem(value: 'sedang', child: Text('Sedang')),
                      DropdownMenuItem(value: 'besar', child: Text('Besar')),
                    ],
                    onChanged: _isSaving ? null : _changeTextSize,
                  ),
                ],
              ),
            ),
          ),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.timer_outlined),
                    title: Text('Batas Waktu Session'),
                    subtitle: Text('Tentukan berapa lama session berlaku.'),
                  ),

                  DropdownButtonFormField<int>(
                    initialValue: _sessionDurationMinutes,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Durasi Session',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('1 Menit')),
                      DropdownMenuItem(value: 5, child: Text('5 Menit')),
                      DropdownMenuItem(value: 10, child: Text('10 Menit')),
                      DropdownMenuItem(value: 15, child: Text('15 Menit')),
                      DropdownMenuItem(value: 30, child: Text('30 Menit')),
                      DropdownMenuItem(value: 60, child: Text('60 Menit')),
                    ],
                    onChanged: _isSaving ? null : _changeSessionDuration,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode),
              title: const Text('Mode Gelap'),
              subtitle: Text(
                _isDarkMode
                    ? 'Tema gelap sedang aktif'
                    : 'Tema terang sedang aktif',
              ),
              value: _isDarkMode,
              onChanged: _isSaving ? null : _changeTheme,
            ),
          ),

          const SizedBox(height: 24),

          const Divider(),

          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Tentang Aplikasi'),
            subtitle: Text(
              'TargetBelajar - Aplikasi pengelola '
              'target belajar berbasis penyimpanan lokal.',
            ),
          ),
        ],
      ),
    );
  }
}
