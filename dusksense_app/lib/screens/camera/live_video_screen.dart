import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/coop_provider.dart';
import '../../theme/app_theme.dart';

class LiveVideoScreen extends StatefulWidget {
  final String initialCoopName;
  final String initialStreamUrl;
  final bool embeddedInNav;

  const LiveVideoScreen({
    super.key,
    this.initialCoopName = 'Coop Alpha - Main Nesting Area',
    this.initialStreamUrl = 'ws://192.168.4.1:81/stream',
    this.embeddedInNav = false,
  });

  @override
  State<LiveVideoScreen> createState() => _LiveVideoScreenState();
}

class _LiveVideoScreenState extends State<LiveVideoScreen> {
  bool _isStreaming = true;
  bool _isNightVision = false;
  bool _showAiBoundingBoxes = true;
  bool _isAudioListening = false;
  bool _isTrueFullscreen = false;
  double _fps = 25.4;
  int _duckCountEstimate = 43;
  int _selectedCamIndex = 0;
  String? _lastSnapshotTime;
  Timer? _animTimer;
  final Random _rnd = Random();

  final List<Map<String, String>> _cameras = [
    {
      'id': 'CAM-01',
      'name': 'Main Nesting Area',
      'node': 'Node 2: ESP32-CAM (OV2640)',
      'url': 'ws://192.168.4.1:81/stream',
      'ip': '192.168.4.1',
    },
    {
      'id': 'CAM-02',
      'name': 'Water Pond & Run',
      'node': 'Node 3: ESP32-CAM (Wide Angle)',
      'url': 'ws://192.168.4.2:81/stream',
      'ip': '192.168.4.2',
    },
    {
      'id': 'CAM-03',
      'name': 'Brooder & Feeders',
      'node': 'Node 4: ESP32-CAM (Night IR)',
      'url': 'ws://192.168.4.3:81/stream',
      'ip': '192.168.4.3',
    },
  ];

  @override
  void initState() {
    super.initState();
    _animTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted && _isStreaming) {
        setState(() {
          _fps = 23.5 + _rnd.nextDouble() * 3.5;
          _duckCountEstimate = 40 + _rnd.nextInt(8);
        });
      }
    });
  }

  @override
  void dispose() {
    _animTimer?.cancel();
    if (_isTrueFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    super.dispose();
  }

  void _toggleTrueFullscreen() {
    setState(() {
      _isTrueFullscreen = !_isTrueFullscreen;
      if (_isTrueFullscreen) {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      } else {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    });
  }

  void _takeSnapshot() {
    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
    setState(() {
      _lastSnapshotTime = timeStr;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1E293B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppTheme.duckYellow, width: 1),
        ),
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppTheme.duckYellow, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Snapshot saved: ${_cameras[_selectedCamIndex]['id']}_$timeStr.jpg',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showAddCameraDialog() {
    final nameCtrl = TextEditingController(text: 'Outdoor Duck Pond');
    final ipCtrl = TextEditingController(text: '192.168.1.150');
    final portCtrl = TextEditingController(text: '81');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161E2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.add_a_photo_outlined, color: AppTheme.duckYellow, size: 20),
            SizedBox(width: 8),
            Text('Add New ESP32-CAM', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter the local router IP address assigned to the new ESP32-CAM module.',
              style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: nameCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                labelText: 'Camera Location / Name',
                labelStyle: const TextStyle(color: AppTheme.darkTextMuted),
                filled: true,
                fillColor: const Color(0xFF0F172A),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: ipCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      labelText: 'Router IP Address',
                      labelStyle: const TextStyle(color: AppTheme.darkTextMuted),
                      filled: true,
                      fillColor: const Color(0xFF0F172A),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: TextField(
                    controller: portCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      labelText: 'Port',
                      labelStyle: const TextStyle(color: AppTheme.darkTextMuted),
                      filled: true,
                      fillColor: const Color(0xFF0F172A),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.darkTextMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.duckYellow, foregroundColor: Colors.black),
            onPressed: () {
              final newId = 'CAM-0${_cameras.length + 1}';
              final ip = ipCtrl.text.trim();
              final port = portCtrl.text.trim();
              setState(() {
                _cameras.add({
                  'id': newId,
                  'name': nameCtrl.text.trim(),
                  'node': 'Node ${_cameras.length + 2}: ESP32-CAM (OV2640)',
                  'url': 'ws://$ip:$port/stream',
                  'ip': ip,
                });
                _selectedCamIndex = _cameras.length - 1;
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppTheme.primaryEmerald,
                  content: Text('Connected new camera $newId ($ip:$port)'),
                ),
              );
            },
            child: const Text('Connect Camera', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _showEditCameraDialog(int index) {
    final cam = _cameras[index];
    final ipCtrl = TextEditingController(text: cam['ip']);
    final nameCtrl = TextEditingController(text: cam['name']);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161E2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.settings_ethernet_rounded, color: AppTheme.duckYellow, size: 20),
            const SizedBox(width: 8),
            Text('Configure ${cam['id']}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Update the camera IP address if your Wi-Fi router assigned a new address via DHCP.',
              style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: nameCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                labelText: 'Camera Name',
                labelStyle: const TextStyle(color: AppTheme.darkTextMuted),
                filled: true,
                fillColor: const Color(0xFF0F172A),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ipCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                labelText: 'New Router IP Address',
                labelStyle: const TextStyle(color: AppTheme.darkTextMuted),
                filled: true,
                fillColor: const Color(0xFF0F172A),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.darkTextMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.duckYellow, foregroundColor: Colors.black),
            onPressed: () {
              final newIp = ipCtrl.text.trim();
              setState(() {
                _cameras[index]['name'] = nameCtrl.text.trim();
                _cameras[index]['ip'] = newIp;
                _cameras[index]['url'] = 'ws://$newIp:81/stream';
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppTheme.primaryEmerald,
                  content: Text('Updated ${cam['id']} router IP to $newIp'),
                ),
              );
            },
            child: const Text('Save Router IP', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coop = context.watch<CoopProvider>();
    final telemetry = coop.currentTelemetry;
    final currentCam = _cameras[_selectedCamIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _isTrueFullscreen
          ? null
          : AppBar(
              backgroundColor: const Color(0xFF141A27),
              elevation: 0,
              automaticallyImplyLeading: !widget.embeddedInNav,
              leading: widget.embeddedInNav
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.duckYellow),
                      tooltip: 'Back to Dashboard',
                      onPressed: () => Navigator.pop(context),
                    ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Live Video Surveillance',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.duckYellow,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _isStreaming
                              ? AppTheme.dangerRose.withValues(alpha: 0.2)
                              : AppTheme.darkCardBorder,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _isStreaming ? AppTheme.dangerRose : Colors.grey,
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: _isStreaming ? AppTheme.dangerRose : Colors.grey,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _isStreaming ? 'LIVE' : 'PAUSED',
                              style: TextStyle(
                                color: _isStreaming ? AppTheme.dangerRose : Colors.grey,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${currentCam['id']} • ${currentCam['name']} (${currentCam['node']})',
                    style: const TextStyle(fontSize: 11, color: AppTheme.darkTextMuted),
                  ),
                ],
              ),
              actions: [
                if (_lastSnapshotTime != null)
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.duckYellow.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppTheme.duckYellow.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.photo_camera_rounded, size: 12, color: AppTheme.duckYellow),
                          const SizedBox(width: 4),
                          Text(
                            _lastSnapshotTime!,
                            style: const TextStyle(color: AppTheme.duckYellow, fontSize: 10, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                IconButton(
                  icon: Icon(
                    _isTrueFullscreen ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded,
                    color: AppTheme.duckYellow,
                    size: 24,
                  ),
                  tooltip: _isTrueFullscreen ? 'Exit Immersive Mode' : 'Immersive Fullscreen',
                  onPressed: _toggleTrueFullscreen,
                ),
                const SizedBox(width: 4),
              ],
            ),
      body: SafeArea(
        top: !_isTrueFullscreen,
        bottom: !_isTrueFullscreen,
        child: Column(
          children: [
            // Camera Feed Section
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Video Viewport Canvas
                  GestureDetector(
                    onDoubleTap: _toggleTrueFullscreen,
                    child: Container(
                      color: const Color(0xFF070B14),
                      child: CustomPaint(
                        painter: _DedicatedCameraPainter(
                          isStreaming: _isStreaming,
                          isNightVision: _isNightVision,
                          showBoundingBoxes: _showAiBoundingBoxes,
                          camIndex: _selectedCamIndex,
                          rnd: _rnd,
                        ),
                      ),
                    ),
                  ),

                  // TOP-LEFT OSD: Camera ID, Timestamp & IP
                  Positioned(
                    top: 14,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _isStreaming ? AppTheme.dangerRose : Colors.grey,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${currentCam['id']} [${currentCam['name']?.toUpperCase()}] • ${DateTime.now().toIso8601String().substring(11, 19)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // TOP-RIGHT OSD: FPS, Resolution & Night Vision Badge
                  Positioned(
                    top: 14,
                    right: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_isNightVision) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981).withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'IR NIGHT',
                                style: TextStyle(
                                  color: Color(0xFF10B981),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            '${_fps.toStringAsFixed(1)} FPS • 800x600 SVGA',
                            style: const TextStyle(
                              color: AppTheme.duckYellow,
                              fontSize: 11,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // BOTTOM-LEFT OSD: AI Edge Vision Flock Counter
                  if (_showAiBoundingBoxes)
                    Positioned(
                      bottom: 14,
                      left: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.primaryEmerald.withValues(alpha: 0.6)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.remove_red_eye_rounded, color: AppTheme.primaryEmerald, size: 16),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'TinyML Detection: $_duckCountEstimate Ducks Active',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Text(
                                  'Flock Density: Healthy Normal • No Predator',
                                  style: TextStyle(
                                    color: AppTheme.primaryEmerald,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                  // BOTTOM-RIGHT OSD: Telemetry Mini HUD
                  Positioned(
                    bottom: 14,
                    right: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildHudChip('NH₃', '${telemetry.ammoniaPpm.toStringAsFixed(1)} ppm',
                              telemetry.isAmmoniaHazard ? AppTheme.dangerRose : AppTheme.duckYellow),
                          const SizedBox(width: 8),
                          _buildHudChip('Temp', '${telemetry.temperatureC.toStringAsFixed(1)}°C',
                              telemetry.isTempHazard ? AppTheme.dangerRose : Colors.white),
                          const SizedBox(width: 8),
                          _buildHudChip('Hum', '${telemetry.humidityRh.toStringAsFixed(0)}%', Colors.cyanAccent),
                        ],
                      ),
                    ),
                  ),

                  // Floating exit button if true fullscreen
                  if (_isTrueFullscreen)
                    Positioned(
                      top: 14,
                      right: 14,
                      child: IconButton(
                        icon: const Icon(Icons.fullscreen_exit_rounded, color: Colors.white, size: 28),
                        tooltip: 'Exit Fullscreen',
                        onPressed: _toggleTrueFullscreen,
                      ),
                    ),

                  // Stream Paused State Overlay
                  if (!_isStreaming)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.pause_circle_filled_rounded, color: AppTheme.duckYellow, size: 24),
                            SizedBox(width: 10),
                            Text(
                              'Live Stream Paused',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Controls & Camera Switcher Bar (Hidden in True Fullscreen)
            if (!_isTrueFullscreen) ...[
              // Camera Selector Pill Tabs
              Container(
                color: const Color(0xFF141A27),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: List.generate(_cameras.length, (index) {
                          final cam = _cameras[index];
                          final isSelected = _selectedCamIndex == index;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedCamIndex = index;
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppTheme.duckYellow : const Color(0xFF1E283D),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected ? AppTheme.duckYellow : const Color(0xFF2A3A59),
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.videocam_rounded,
                                          size: 14,
                                          color: isSelected ? Colors.black : AppTheme.darkTextMuted,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          cam['id']!,
                                          style: TextStyle(
                                            color: isSelected ? Colors.black : Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      cam['name']!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isSelected ? Colors.black87 : AppTheme.darkTextMuted,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(width: 4),
                    // Configure Stream IP Button
                    IconButton(
                      icon: const Icon(Icons.settings_ethernet_rounded, color: AppTheme.duckYellow, size: 20),
                      tooltip: 'Configure Camera Router IP',
                      onPressed: () => _showEditCameraDialog(_selectedCamIndex),
                    ),
                    // Add New Camera Button
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline_rounded, color: AppTheme.primaryEmerald, size: 20),
                      tooltip: 'Add New ESP32-CAM Node',
                      onPressed: _showAddCameraDialog,
                    ),
                  ],
                ),
              ),

              // Action Buttons Toolbar
              Container(
                color: const Color(0xFF0F1420),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Play / Pause
                    _buildActionButton(
                      icon: _isStreaming ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                      label: _isStreaming ? 'Pause' : 'Resume',
                      color: _isStreaming ? AppTheme.duckYellow : AppTheme.primaryEmerald,
                      onTap: () => setState(() => _isStreaming = !_isStreaming),
                    ),

                    // Night Vision IR Toggle
                    _buildActionButton(
                      icon: Icons.nightlight_round,
                      label: _isNightVision ? 'IR: ON' : 'IR: OFF',
                      color: _isNightVision ? const Color(0xFF10B981) : AppTheme.darkTextMuted,
                      onTap: () => setState(() => _isNightVision = !_isNightVision),
                    ),

                    // AI Bounding Boxes Toggle
                    _buildActionButton(
                      icon: Icons.filter_center_focus_rounded,
                      label: _showAiBoundingBoxes ? 'AI Boxes' : 'AI: OFF',
                      color: _showAiBoundingBoxes ? AppTheme.primaryEmerald : AppTheme.darkTextMuted,
                      onTap: () => setState(() => _showAiBoundingBoxes = !_showAiBoundingBoxes),
                    ),

                    // Audio Listen-in
                    _buildActionButton(
                      icon: _isAudioListening ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                      label: _isAudioListening ? 'Audio: ON' : 'Audio: OFF',
                      color: _isAudioListening ? Colors.cyanAccent : AppTheme.darkTextMuted,
                      onTap: () => setState(() => _isAudioListening = !_isAudioListening),
                    ),

                    // Snapshot
                    _buildActionButton(
                      icon: Icons.camera_alt_rounded,
                      label: 'Snapshot',
                      color: Colors.white,
                      onTap: _takeSnapshot,
                    ),

                    // True Fullscreen Mode
                    _buildActionButton(
                      icon: Icons.fullscreen_rounded,
                      label: 'Expand',
                      color: AppTheme.duckYellow,
                      onTap: _toggleTrueFullscreen,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHudChip(String label, String value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.w600),
        ),
        Text(
          value,
          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800, fontFamily: 'monospace'),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _DedicatedCameraPainter extends CustomPainter {
  final bool isStreaming;
  final bool isNightVision;
  final bool showBoundingBoxes;
  final int camIndex;
  final Random rnd;

  _DedicatedCameraPainter({
    required this.isStreaming,
    required this.isNightVision,
    required this.showBoundingBoxes,
    required this.camIndex,
    required this.rnd,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Background based on Day vs Night Vision
    final bgPaint = Paint();
    if (isNightVision) {
      bgPaint.shader = LinearGradient(
        colors: [
          const Color(0xFF03140C),
          const Color(0xFF062316),
          const Color(0xFF021008),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    } else {
      bgPaint.shader = LinearGradient(
        colors: [
          const Color(0xFF0A111E),
          const Color(0xFF142033),
          const Color(0xFF0D1424),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    }

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Floor and Perch Lines
    final linePaint = Paint()
      ..color = (isNightVision ? const Color(0xFF10B981) : Colors.white).withValues(alpha: 0.05)
      ..strokeWidth = 1.5;

    for (double x = 0; x < size.width; x += 50) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    // Perspective Ground Plane
    final groundPaint = Paint()
      ..color = (isNightVision ? const Color(0xFF064E3B) : const Color(0xFF1B2838)).withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, size.height * 0.4)
      ..lineTo(size.width, size.height * 0.4)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, groundPaint);

    // Draw Simulated Duck Flock
    final duckPaint = Paint()
      ..color = (isNightVision ? const Color(0xFFA7F3D0) : const Color(0xFFE2E8F0)).withValues(alpha: 0.6);
    final beakPaint = Paint()
      ..color = (isNightVision ? const Color(0xFF34D399) : const Color(0xFFF59E0B)).withValues(alpha: 0.9);

    final duckCount = 18;
    for (int i = 0; i < duckCount; i++) {
      double seed = (i * 73.0 + camIndex * 30.0);
      double dx = (size.width * 0.1) + (seed % (size.width * 0.8));
      double dy = (size.height * 0.45) + ((seed * 1.6) % (size.height * 0.45));

      // Duck Body
      canvas.drawOval(Rect.fromCenter(center: Offset(dx, dy), width: 32, height: 22), duckPaint);
      // Head
      canvas.drawCircle(Offset(dx + 12, dy - 7), 8, duckPaint);
      // Beak
      canvas.drawCircle(Offset(dx + 19, dy - 6), 3.5, beakPaint);

      // AI Bounding Box for individual duck (random selection)
      if (showBoundingBoxes && i % 3 == 0) {
        final individualBoxPaint = Paint()
          ..color = (isNightVision ? const Color(0xFF10B981) : AppTheme.duckYellow).withValues(alpha: 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;

        final rrect = RRect.fromRectAndRadius(
          Rect.fromLTWH(dx - 20, dy - 18, 44, 34),
          const Radius.circular(4),
        );
        canvas.drawRRect(rrect, individualBoxPaint);
      }
    }

    // Large Cluster Edge AI Detection Box
    if (showBoundingBoxes) {
      final clusterPaint = Paint()
        ..color = (isNightVision ? const Color(0xFF34D399) : AppTheme.primaryEmerald).withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      final clusterRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.15, size.height * 0.4, size.width * 0.7, size.height * 0.52),
        const Radius.circular(10),
      );
      canvas.drawRRect(clusterRect, clusterPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DedicatedCameraPainter oldDelegate) => true;
}
