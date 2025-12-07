import 'package:flutter/material.dart';
import '../utils/theme.dart';

/// Card widget'larına gerçek yılbaşı dekorasyonu ekleyen wrapper
class ChristmasCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  
  const ChristmasCard({
    super.key,
    required this.child,
    this.margin,
  });

  @override
  State<ChristmasCard> createState() => _ChristmasCardState();
}

class _ChristmasCardState extends State<ChristmasCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: widget.margin,
      child: Stack(
        children: [
          // Ana card
          widget.child,
          
          // Yılbaşı süslemeleri
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: ChristmasDecorationPainter(_controller),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ChristmasDecorationPainter extends CustomPainter {
  final Animation<double> animation;
  
  ChristmasDecorationPainter(this.animation) : super(repaint: animation);
  
  @override
  void paint(Canvas canvas, Size size) {
    final animValue = animation.value;
    
    // Sadece köşelerde küçük süsler - içeriği kapatmayacak şekilde
    _drawCornerDecorations(canvas, size, animValue);
    
    // Kenarlarda ince ışık şeridi
    _drawBorderLights(canvas, size, animValue);
  }
  
  // Sadece köşelerde minimal süsler
  void _drawCornerDecorations(Canvas canvas, Size size, double animValue) {
    final ornamentRadius = 8.0;
    
    // Sol üst - küçük kırmızı top
    _drawSmallOrnament(canvas, Offset(ornamentRadius + 4, ornamentRadius + 4), ornamentRadius, Colors.red.withOpacity(0.7));
    
    // Sağ üst - küçük yeşil top
    _drawSmallOrnament(canvas, Offset(size.width - ornamentRadius - 4, ornamentRadius + 4), ornamentRadius, Colors.green.withOpacity(0.7));
    
    // Sol alt - küçük altın top
    _drawSmallOrnament(canvas, Offset(ornamentRadius + 4, size.height - ornamentRadius - 4), ornamentRadius, AppTheme.christmasGold.withOpacity(0.7));
    
    // Sağ alt - küçük kırmızı top
    _drawSmallOrnament(canvas, Offset(size.width - ornamentRadius - 4, size.height - ornamentRadius - 4), ornamentRadius, Colors.red.withOpacity(0.7));
  }
  
  void _drawSmallOrnament(Canvas canvas, Offset center, double radius, Color color) {
    // Top gövdesi
    final ornamentPaint = Paint()..color = color;
    canvas.drawCircle(center, radius, ornamentPaint);
    
    // Parlama
    final shinePaint = Paint()..color = Colors.white.withOpacity(0.5);
    canvas.drawCircle(center - Offset(radius * 0.3, radius * 0.3), radius * 0.3, shinePaint);
  }
  
  // Kenarlarda ince ışık çizgisi
  void _drawBorderLights(Canvas canvas, Size size, double animValue) {
    final lightPaint = Paint()
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    // Üst kenar - gradient ışık
    final topGradient = LinearGradient(
      colors: [
        Colors.red.withOpacity(0.3),
        Colors.green.withOpacity(0.3),
        AppTheme.christmasGold.withOpacity(0.3),
      ],
    );
    lightPaint.shader = topGradient.createShader(Rect.fromLTWH(0, 0, size.width, 0));
    canvas.drawLine(Offset(20, 2), Offset(size.width - 20, 2), lightPaint);
    
    // Alt kenar
    lightPaint.shader = topGradient.createShader(Rect.fromLTWH(0, size.height, size.width, 0));
    canvas.drawLine(Offset(20, size.height - 2), Offset(size.width - 20, size.height - 2), lightPaint);
  }
  


  @override
  bool shouldRepaint(ChristmasDecorationPainter oldDelegate) => true;
}
