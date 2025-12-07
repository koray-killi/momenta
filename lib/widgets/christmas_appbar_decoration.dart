import 'package:flutter/material.dart';

/// AppBar için minimal yılbaşı süslemesi
class ChristmasAppBarDecoration extends StatefulWidget {
  final PreferredSizeWidget appBar;
  
  const ChristmasAppBarDecoration({
    super.key,
    required this.appBar,
  });

  @override
  State<ChristmasAppBarDecoration> createState() => _ChristmasAppBarDecorationState();
}

class _ChristmasAppBarDecorationState extends State<ChristmasAppBarDecoration>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.appBar,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: kToolbarHeight + MediaQuery.of(context).padding.top,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: AppBarDecorationPainter(
                    animation: _controller.value,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class AppBarDecorationPainter extends CustomPainter {
  final double animation;

  AppBarDecorationPainter({required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    // Alt kenarda ince süsleme çizgisi
    _drawBottomBorder(canvas, size);
    
    // Köşelerde küçük süsler
    _drawCornerOrnaments(canvas, size);
  }

  void _drawBottomBorder(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final gradient = LinearGradient(
      colors: [
        const Color(0xFFE8A5A5).withOpacity(0.2 + animation * 0.1),
        const Color(0xFFA8D5BA).withOpacity(0.2 + animation * 0.1),
        const Color(0xFFD4AF37).withOpacity(0.2 + animation * 0.1),
      ],
      stops: const [0.0, 0.5, 1.0],
    );

    paint.shader = gradient.createShader(
      Rect.fromLTWH(0, size.height - 2, size.width, 2),
    );

    canvas.drawLine(
      Offset(0, size.height - 1),
      Offset(size.width, size.height - 1),
      paint,
    );
  }

  void _drawCornerOrnaments(Canvas canvas, Size size) {
    // Sol üst köşe
    _drawOrnament(canvas, const Offset(12, 8), const Color(0xFFE8A5A5), animation);
    
    // Sağ üst köşe
    _drawOrnament(canvas, Offset(size.width - 12, 8), const Color(0xFFA8D5BA), 1 - animation);
  }

  void _drawOrnament(Canvas canvas, Offset position, Color color, double phase) {
    final paint = Paint()
      ..color = color.withOpacity(0.3 + phase * 0.2)
      ..style = PaintingStyle.fill;

    // Küçük daire
    canvas.drawCircle(position, 4, paint);

    // Parlama noktası
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(position.dx - 1, position.dy - 1),
      1.5,
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(AppBarDecorationPainter oldDelegate) => true;
}
