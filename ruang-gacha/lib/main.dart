import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/ruang_gacha_v16_provider.dart';
import 'screens/page1_work_profile_setup.dart';
import 'screens/page2_install_upload.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: RuangGachaApp()));
}

class RuangGachaApp extends StatelessWidget {
  const RuangGachaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF121316);
    const surface = Color(0xFF171A21);
    const lavender = Color(0xFFD6E2FF);

    return MaterialApp(
      title: 'Ruang Gacha',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'Orbitron',
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: lavender,
          secondary: Color(0xFF9FB3D9),
          surface: surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: surface,
          foregroundColor: lavender,
          elevation: 0,
        ),
      ),
      home: const RuangGachaHome(),
    );
  }
}

class RuangGachaHome extends ConsumerStatefulWidget {
  const RuangGachaHome({super.key});

  @override
  ConsumerState<RuangGachaHome> createState() => _RuangGachaHomeState();
}

class _RuangGachaHomeState extends ConsumerState<RuangGachaHome> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(ruangGachaV16Provider.notifier).refreshStatus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['PROFIL KERJA', 'UNDUH & PROFIL KERJA'];
    return Scaffold(
      appBar: AppBar(title: Text(titles[_index], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800))),
      body: IndexedStack(
        index: _index,
        children: [
          const Page1WorkProfileSetup(),
          Page2InstallUpload(onDestroyedGoPage1: () => setState(() => _index = 0)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF171A21),
        indicatorColor: const Color(0xFF23252A),
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.work_outline_rounded), selectedIcon: Icon(Icons.work_rounded, color: Color(0xFFD6E2FF)), label: 'Profil Kerja'),
          NavigationDestination(icon: Icon(Icons.download_outlined), selectedIcon: Icon(Icons.download_rounded, color: Color(0xFFD6E2FF)), label: 'Unduh'),
        ],
      ),
    );
  }
}
