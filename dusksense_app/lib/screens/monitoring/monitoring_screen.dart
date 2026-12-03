import 'package:flutter/material.dart';
import '../camera/live_video_screen.dart';

class MonitoringScreen extends StatelessWidget {
  const MonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LiveVideoScreen(embeddedInNav: true);
  }
}
