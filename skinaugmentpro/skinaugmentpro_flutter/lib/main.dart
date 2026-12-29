// Serverpod's Flutter packages build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'constants.dart';
import 'screens/analyze_screen.dart';
import 'screens/augmentation_lab_screen.dart';
import 'screens/auth_gate_screen.dart';
import 'screens/history_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const SkinAugmentProApp());
}

class SkinAugmentProApp extends StatelessWidget {
  const SkinAugmentProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkinAugment AI Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F9FB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          primary: const Color(0xFF0F766E),
          secondary: const Color(0xFF123B50),
        ),
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _isSignedIn = false;
  int _selectedTab = 0;
  int _historyRefreshToken = 0;

  @override
  void initState() {
    super.initState();
    client.auth.authInfoListenable.addListener(_syncAuthState);
    _isSignedIn = client.auth.isAuthenticated;
  }

  @override
  void dispose() {
    client.auth.authInfoListenable.removeListener(_syncAuthState);
    super.dispose();
  }

  void _syncAuthState() {
    if (!mounted) return;
    setState(() {
      _isSignedIn = client.auth.isAuthenticated;
      if (!_isSignedIn) _selectedTab = 0;
    });
  }

  Future<void> _signOut() async {
    await client.auth.signOutDevice();
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 680;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFF123B50),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 17),
            ),
            const SizedBox(width: 9),
            Flexible(
              child: Text(
                isCompact ? 'SkinAugment Pro' : 'SkinAugment AI Pro',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isCompact ? 15 : 17,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF123B50),
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (_isSignedIn) ...[
            if (isCompact) ...[
              IconButton(
                tooltip: 'Analyze',
                onPressed: () => setState(() => _selectedTab = 0),
                icon: Icon(
                  Icons.analytics_outlined,
                  color: _selectedTab == 0
                      ? const Color(0xFF0F766E)
                      : const Color(0xFF475569),
                ),
              ),
              IconButton(
                tooltip: 'Augmentation Lab',
                onPressed: () => setState(() => _selectedTab = 1),
                icon: Icon(
                  Icons.auto_fix_high,
                  color: _selectedTab == 1
                      ? const Color(0xFF0F766E)
                      : const Color(0xFF475569),
                ),
              ),
              IconButton(
                tooltip: 'History',
                onPressed: () => setState(() {
                  _selectedTab = 2;
                  _historyRefreshToken++;
                }),
                icon: Icon(
                  Icons.history,
                  color: _selectedTab == 2
                      ? const Color(0xFF0F766E)
                      : const Color(0xFF475569),
                ),
              ),
              IconButton(
                tooltip: 'Sign Out',
                onPressed: _signOut,
                icon: const Icon(Icons.logout, color: Color(0xFF475569)),
              ),
            ] else ...[
              TextButton.icon(
                onPressed: () => setState(() => _selectedTab = 0),
                icon: const Icon(Icons.analytics_outlined, size: 18),
                label: const Text('Analyze'),
                style: TextButton.styleFrom(
                  foregroundColor: _selectedTab == 0
                      ? const Color(0xFF0F766E)
                      : const Color(0xFF475569),
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _selectedTab = 1),
                icon: const Icon(Icons.auto_fix_high, size: 18),
                label: const Text('Augmentation Lab'),
                style: TextButton.styleFrom(
                  foregroundColor: _selectedTab == 1
                      ? const Color(0xFF0F766E)
                      : const Color(0xFF475569),
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(() {
                  _selectedTab = 2;
                  _historyRefreshToken++;
                }),
                icon: const Icon(Icons.history, size: 18),
                label: const Text('History'),
                style: TextButton.styleFrom(
                  foregroundColor: _selectedTab == 2
                      ? const Color(0xFF0F766E)
                      : const Color(0xFF475569),
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: OutlinedButton.icon(
                  onPressed: _signOut,
                  icon: const Icon(Icons.logout, size: 16),
                  label: const Text('Sign Out'),
                ),
              ),
            ],
          ],
        ],
      ),
      body: Column(
        children: [
          const MedicalDisclaimerBar(),
          Expanded(
            child: _isSignedIn
                ? IndexedStack(
                    index: _selectedTab,
                    children: [
                      AnalyzeScreen(
                        onHistoryUpdated: () {
                          setState(() => _historyRefreshToken++);
                        },
                      ),
                      const AugmentationLabScreen(),
                      HistoryScreen(refreshToken: _historyRefreshToken),
                    ],
                  )
                : const LandingAndSignInView(),
          ),
        ],
      ),
    );
  }
}

/// Single persistent non-medical-diagnosis disclaimer shown across all screens.
class MedicalDisclaimerBar extends StatelessWidget {
  const MedicalDisclaimerBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFBEB),
        border: Border(bottom: BorderSide(color: Color(0xFFFCD34D))),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.info_outline, color: Color(0xFFB45309), size: 16),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              kMedicalDisclaimer,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: Color(0xFF92400E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
