import 'package:flutter/material.dart';

/// BottomNavigationBar için minimal yılbaşı süslemesi
class ChristmasBottomNavDecoration extends StatefulWidget {
  final Widget child;
  
  const ChristmasBottomNavDecoration({
    super.key,
    required this.child,
  });

  @override
  State<ChristmasBottomNavDecoration> createState() => _ChristmasBottomNavDecorationState();
}

class _ChristmasBottomNavDecorationState extends State<ChristmasBottomNavDecoration>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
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
        widget.child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 80,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: BottomNavDecorationPainter(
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

class BottomNavDecorationPainter extends CustomPainter {
  final double animation;

  BottomNavDecorationPainter({required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    // Üst kenarda ince süsleme çizgisi
    _drawTopBorder(canvas, size);
    
    // Köşelerde küçük süsler
    _drawCornerOrnaments(canvas, size);
  }

  void _drawTopBorder(Canvas canvas, Size size) {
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
      Rect.fromLTWH(0, 0, size.width, 2),
    );

    canvas.drawLine(
      const Offset(0, 1),
      Offset(size.width, 1),
      paint,
    );
  }

  void _drawCornerOrnaments(Canvas canvas, Size size) {
    // Sol alt köşe
    _drawOrnament(canvas, const Offset(12, 60), const Color(0xFFE8A5A5), animation);
    
    // Sağ alt köşe
    _drawOrnament(canvas, Offset(size.width - 12, 60), const Color(0xFFA8D5BA), 1 - animation);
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
  bool shouldRepaint(BottomNavDecorationPainter oldDelegate) => true;
}
