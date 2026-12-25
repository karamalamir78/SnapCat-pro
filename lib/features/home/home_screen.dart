import 'package:flutter/material.dart';
import '../camera/camera_screen.dart';
import '../discover/discover_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int _tab = 1; // الوسط = الكاميرا (Snapchat)
  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: _tab, children: const [
          Center(child: Text('💬 الدردشة', style: TextStyle(color: Colors.white))),
          CameraScreen(),
          DiscoverScreen(),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          backgroundColor: const Color(0xFF0A0A0C),
          indicatorColor: Colors.transparent,
          height: 64,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.mode_comment_outlined, color: Colors.white), label: 'دردشة'),
            NavigationDestination(icon: Icon(Icons.photo_camera_rounded, color: Colors.white, size: 32), label: 'كاميرا'),
            NavigationDestination(icon: Icon(Icons.compass_calibration, color: Colors.white), label: 'اكتشف'),
          ],
        ),
      );
}
