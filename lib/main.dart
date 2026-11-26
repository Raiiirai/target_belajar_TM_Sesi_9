import 'dart:async';

import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/daftar_target_screen.dart';
import 'services/storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TargetBelajarApp());
}

class TargetBelajarApp extends StatefulWidget {
  const TargetBelajarApp({super.key});

  @override
  State<TargetBelajarApp> createState() => _TargetBelajarAppState();
}

class _TargetBelajarAppState extends State<TargetBelajarApp>
    with WidgetsBindingObserver {
  final StorageService _storage = StorageService();

  GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  Timer? _sessionTimer;

  bool _isLoading = true;
  bool _isExpiring = false;

  String? _userName;
  String? _loginMessage;
  String? _startupError;

  String _textSize = 'sedang';
  bool _isDarkMode = false;

  int _sessionDurationMinutes = 15;
  DateTime? _sessionLoginAt;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _loadInitialData();
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();

    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  // PENGHITUNGAN SESI KADALUARSA

  bool _isSessionExpired(DateTime loginAt, int durationMinutes) {
    final elapsed = DateTime.now().difference(loginAt);

    // Also reject a future login timestamp.
    return elapsed.isNegative || elapsed >= Duration(minutes: durationMinutes);
  }

  // STARTUP CHECK

  Future<void> _loadInitialData() async {
    try {
      final savedName = await _storage.getSessionName();

      final savedLoginAt = await _storage.getSessionLoginAt();

      final savedTextSize = await _storage.getTextSize();

      final savedDarkMode = await _storage.getDarkMode();

      final savedDuration = await _storage.getSessionDurationMinutes();

      String? activeName = savedName;
      DateTime? activeLoginAt;
      String? message;

      if (savedName != null) {
        if (savedLoginAt == null ||
            _isSessionExpired(savedLoginAt, savedDuration)) {
          // Session is expired or incomplete.
          await _storage.clearSession();

          activeName = null;
          message = 'Sesi berakhir';
        } else {
          activeLoginAt = savedLoginAt;
        }
      } else {
        // No remembered user. Remove any orphaned timestamp.
        await _storage.clearSession();
      }

      if (!mounted) return;

      setState(() {
        _userName = activeName;
        _sessionLoginAt = activeLoginAt;
        _sessionDurationMinutes = savedDuration;

        _textSize = savedTextSize;
        _isDarkMode = savedDarkMode;

        _loginMessage = message;

        _startupError = null;
        _isLoading = false;
      });

      if (activeName != null) {
        _startSessionMonitor();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _startupError = e.toString();
        _isLoading = false;
      });
    }
  }

  // RETRY STARTUP

  Future<void> _retryLoading() async {
    setState(() {
      _isLoading = true;
      _startupError = null;
    });

    await _loadInitialData();
  }


  void _startSessionMonitor() {
    _sessionTimer?.cancel();

    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(_checkSessionExpiry());
    });
  }

  Future<void> _checkSessionExpiry() async {
    if (_isExpiring || _userName == null || _sessionLoginAt == null) {
      return;
    }

    final expired = _isSessionExpired(
      _sessionLoginAt!,
      _sessionDurationMinutes,
    );

    if (!expired) return;

    _isExpiring = true;

    _sessionTimer?.cancel();

    try {
      await _storage.clearSession();
    } catch (e) {
      debugPrint('Gagal menghapus session: $e');
    }

    if (!mounted) return;

    setState(() {
      _navigatorKey = GlobalKey<NavigatorState>();
      _userName = null;
      _sessionLoginAt = null;

      _loginMessage = 'Sesi berakhir';
    });

    _isExpiring = false;
  }


  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_checkSessionExpiry());
    }
  }

  // LOGIN

  Future<void> _handleLogin(String name, bool rememberMe) async {
    final loginTime = DateTime.now();

    if (rememberMe) {
      await _storage.saveSessionName(name);
    } else {
      await _storage.clearSessionName();
    }

    await _storage.saveSessionLoginAt(loginTime);

    if (!mounted) return;

    setState(() {
      _navigatorKey = GlobalKey<NavigatorState>();
      _userName = name;
      _sessionLoginAt = loginTime;
      _loginMessage = null;
    });

    _startSessionMonitor();
  }

  // LOGOUT

  Future<void> _handleLogout() async {
    _sessionTimer?.cancel();

    await _storage.clearSession();

    if (!mounted) return;

    setState(() {
      _navigatorKey = GlobalKey<NavigatorState>();
      _userName = null;
      _sessionLoginAt = null;
      _loginMessage = null;
    });
  }

  // TEXT SIZE

  Future<void> _handleTextSizeChanged(String value) async {
    await _storage.saveTextSize(value);

    if (!mounted) return;

    setState(() {
      _textSize = value;
    });
  }

  double _getTextScaleFactor() {
    switch (_textSize) {
      case 'kecil':
        return 0.85;

      case 'besar':
        return 1.20;

      case 'sedang':
      default:
        return 1.0;
    }
  }

  // THEME

  Future<void> _handleThemeChanged(bool value) async {
    await _storage.saveDarkMode(value);

    if (!mounted) return;

    setState(() {
      _isDarkMode = value;
    });
  }

  ThemeData _buildTheme() {
    final brightness = _isDarkMode ? Brightness.dark : Brightness.light;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.indigo,
        brightness: brightness,
      ),
    );
  }


  Future<void> _handleSessionDurationChanged(int minutes) async {
    await _storage.saveSessionDurationMinutes(minutes);

    if (!mounted) return;

    setState(() {
      _sessionDurationMinutes = minutes;
    });

    // Changing N to a smaller value can make the
    // current session expire immediately.
    await _checkSessionExpiry();
  }


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'TargetBelajar',

      theme: _buildTheme(),

      // Global text scaling.
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(_getTextScaleFactor())),
          child: child ?? const SizedBox.shrink(),
        );
      },

      home: _isLoading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _startupError != null
          ? Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 48),

                      const SizedBox(height: 12),

                      const Text('Gagal memuat data aplikasi.'),

                      const SizedBox(height: 8),

                      Text(_startupError!, textAlign: TextAlign.center),

                      const SizedBox(height: 16),

                      FilledButton(
                        onPressed: _retryLoading,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : _userName == null
          ? LoginScreen(onLogin: _handleLogin, message: _loginMessage)
          : DaftarTargetScreen(
              userName: _userName!,
              storage: _storage,
              onLogout: _handleLogout,

              textSize: _textSize,
              isDarkMode: _isDarkMode,

              onTextSizeChanged: _handleTextSizeChanged,

              onThemeChanged: _handleThemeChanged,

              sessionLoginAt: _sessionLoginAt!,
              sessionDurationMinutes: _sessionDurationMinutes,

              onSessionDurationChanged: _handleSessionDurationChanged,
            ),
    );
  }
}
