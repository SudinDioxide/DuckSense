import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../screens/camera/live_video_screen.dart';

class LiveCameraWidget extends StatefulWidget {
  final String streamUrl;
  final String coopName;

  const LiveCameraWidget({
    super.key,
    this.streamUrl = 'ws://192.168.4.1:81/stream',
    this.coopName = 'Coop Alpha - Main Nesting Area',
  });

  @override
  State<LiveCameraWidget> createState() => _LiveCameraWidgetState();
}

class _LiveCameraWidgetState extends State<LiveCameraWidget> {
  bool _isStreaming = true;
  double _fps = 24.0;
  int _duckCountEstimate = 42;
  Timer? _animTimer;
  final Random _rnd = Random();

  @override
  void initState() {
    super.initState();
    _animTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted && _isStreaming) {
        setState(() {
          _fps = 22.0 + _rnd.nextDouble() * 4.0;
          _duckCountEstimate = 40 + _rnd.nextInt(6);
        });
      }
    });
  }

  @override
  void dispose() {
    _animTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppTheme.infoSky.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.videocam_rounded, color: AppTheme.infoSky, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Node 2: ESP32-CAM (OV2640)',
                          style: TextStyle(
                            color: AppTheme.darkTextPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          widget.coopName,
                          style: const TextStyle(
                            color: AppTheme.darkTextMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _isStreaming
                            ? AppTheme.dangerRose.withValues(alpha: 0.2)
                            : AppTheme.darkCardBorder,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: _isStreaming ? AppTheme.dangerRose : AppTheme.darkTextMuted,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _isStreaming ? 'LIVE' : 'PAUSED',
                            style: TextStyle(
                              color: _isStreaming ? AppTheme.dangerRose : AppTheme.darkTextMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Maximize / Dedicated Page Button
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LiveVideoScreen(
                              initialCoopName: widget.coopName,
                              initialStreamUrl: widget.streamUrl,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.duckYellow.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.duckYellow.withValues(alpha: 0.4)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.open_in_full_rounded, color: AppTheme.duckYellow, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Maximize',
                              style: TextStyle(
                                color: AppTheme.duckYellow,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Video Feed Simulation Canvas
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              color: const Color(0xFF070B14),
              child: Stack(
                children: [
                  // Realistic Simulated Coop Camera View
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CoopCameraPainter(
                        isStreaming: _isStreaming,
                        rnd: _rnd,
                      ),
                    ),
                  ),

                  // Overlay OSD (On-Screen Display)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'CAM-01 • ${DateTime.now().toIso8601String().substring(11, 19)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${_fps.toStringAsFixed(1)} FPS • MJPEG SVGA',
                        style: const TextStyle(
                          color: AppTheme.primaryEmerald,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ),

                  // Edge Vision Bounding Box for Flock
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.75),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.primaryEmerald.withOpacity(0.5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.visibility_rounded, color: AppTheme.primaryEmerald, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            'Active Ducks In Frame: $_duckCountEstimate',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Quick Maximize Floating Icon (Bottom Right of Video)
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LiveVideoScreen(
                              initialCoopName: widget.coopName,
                              initialStreamUrl: widget.streamUrl,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.duckYellow.withValues(alpha: 0.5)),
                        ),
                        child: const Icon(Icons.fullscreen_rounded, color: AppTheme.duckYellow, size: 20),
                      ),
                    ),
                  ),

                  if (!_isStreaming)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Video Stream Paused',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Action Toolbar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        _isStreaming ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                        color: AppTheme.duckYellow,
                        size: 22,
                      ),
                      tooltip: _isStreaming ? 'Pause Stream' : 'Resume Stream',
                      onPressed: () {
                        setState(() {
                          _isStreaming = !_isStreaming;
                        });
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded, color: AppTheme.darkTextSecondary, size: 20),
                      tooltip: 'Reconnect ESP32 WebSocket',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Reconnected to ESP32-CAM MJPEG WebSocket endpoint'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.open_in_new_rounded, size: 14, color: AppTheme.duckYellow),
                      label: const Text(
                        'Full Live Screen',
                        style: TextStyle(color: AppTheme.duckYellow, fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LiveVideoScreen(
                              initialCoopName: widget.coopName,
                              initialStreamUrl: widget.streamUrl,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                Text(
                  'Stream URL: ${widget.streamUrl}',
                  style: const TextStyle(
                    color: AppTheme.darkTextMuted,
                    fontSize: 10,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CoopCameraPainter extends CustomPainter {
  final bool isStreaming;
  final Random rnd;

  _CoopCameraPainter({required this.isStreaming, required this.rnd});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF0F1A2A),
          const Color(0xFF1E2D42),
          const Color(0xFF111827),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Coop Nesting Grid lines
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..strokeWidth = 1.5;

    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y < size.height; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    // Simulated duck flock silhouettes
    final duckPaint = Paint()..color = const Color(0xFFE2E8F0).withOpacity(0.4);
    final beakPaint = Paint()..color = const Color(0xFFF59E0B).withOpacity(0.7);

    for (int i = 0; i < 14; i++) {
      double dx = (size.width * 0.15) + (i * 38) % (size.width * 0.7);
      double dy = (size.height * 0.35) + ((i * 47) % (size.height * 0.45));

      canvas.drawOval(Rect.fromCenter(center: Offset(dx, dy), width: 22, height: 16), duckPaint);
      canvas.drawCircle(Offset(dx + 9, dy - 5), 6, duckPaint);
      canvas.drawCircle(Offset(dx + 14, dy - 4), 2.5, beakPaint);
    }

    // Edge ML Detection Bounding Boxes
    final boxPaint = Paint()
      ..color = AppTheme.primaryEmerald.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.2, size.height * 0.3, size.width * 0.6, size.height * 0.55),
        const Radius.circular(8),
      ),
      boxPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CoopCameraPainter oldDelegate) => true;
}
