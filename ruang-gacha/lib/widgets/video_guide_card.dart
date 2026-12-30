import 'dart:math' as math;
import 'package:flutter/material.dart';

class VideoGuideCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final Color accent;

  const VideoGuideCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.accent = const Color(0xFFD6E2FF),
  });

  @override
  State<VideoGuideCard> createState() => _VideoGuideCardState();
}

class _VideoGuideCardState extends State<VideoGuideCard> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 156,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF171A21),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: widget.accent.withOpacity(0.32), width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final t = _ctrl.value;
            return Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(painter: _BannerPainter(t: t, accent: widget.accent)),
                Positioned(
                  left: 18,
                  bottom: 16,
                  right: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          color: widget.accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.subtitle,
                        style: const TextStyle(
                          fontFamily: 'ShareTechMono',
                          color: Color(0xFFB8C4DC),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BannerPainter extends CustomPainter {
  final double t;
  final Color accent;
  _BannerPainter({required this.t, required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..shader = LinearGradient(
        colors: [const Color(0xFF121316), const Color(0xFF23252A), accent.withOpacity(0.18)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);

    final ring = Paint()
      ..color = accent.withOpacity(0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final c = Offset(size.width * 0.78, size.height * 0.45);
    canvas.drawArc(Rect.fromCircle(center: c, radius: 38), t * math.pi * 2, math.pi * 1.2, false, ring);
    canvas.drawCircle(c, 16 + 4 * math.sin(t * math.pi * 2), Paint()..color = accent.withOpacity(0.22));
  }

  @override
  bool shouldRepaint(covariant _BannerPainter oldDelegate) => oldDelegate.t != t || oldDelegate.accent != accent;
}
