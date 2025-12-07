import 'dart:math';
import 'package:flutter/material.dart';

class Snowflake {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double swingAmount;

  Snowflake({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.swingAmount,
  });
}

/// Yılbaşı dekorasyon widget'ı - kar taneleri ve ışıklar
class ChristmasDecoration extends StatefulWidget {
  final Widget child;
  
  const ChristmasDecoration({
    super.key,
    required this.child,
  });

  @override
  State<ChristmasDecoration> createState() => _ChristmasDecorationState();
}

class _ChristmasDecorationState extends State<ChristmasDecoration>
    with TickerProviderStateMixin {
  late AnimationController _snowController;
  late AnimationController _lightsController;
  final List<Snowflake> _snowflakes = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    
    // Kar taneleri animasyonu (daha uzun süre ile akıcı döngü)
    _snowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();

    // Işıklar animasyonu (daha yumuşak geçiş)
    _lightsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    // Kar tanelerini oluştur (farklı başlangıç pozisyonları ile senkronize düşüşü önle)
    for (int i = 0; i < 50; i++) {
      _snowflakes.add(Snowflake(
        x: _random.nextDouble(),
        y: _random.nextDouble(), // Rastgele y pozisyonu - başa sarma daha doğal
        size: _random.nextDouble() * 3 + 2,
        speed: _random.nextDouble() * 0.5 + 0.3, // Farklı hızlar
        swingAmount: _random.nextDouble() * 20 + 10,
      ));
    }
  }

  @override
  void dispose() {
    _snowController.dispose();
    _lightsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Zemin karı (en altta)
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.45,
              child: CustomPaint(
                size: Size(
                  MediaQuery.of(context).size.width,
                  MediaQuery.of(context).size.height * 0.15,
                ),
                painter: GroundSnowPainter(),
              ),
            ),
          ),
        ),
        
        // Yılbaşı ağacı (arka planda, sağ altta)
        Positioned(
          right: -20,
          bottom: 60,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.55,
              child: AnimatedBuilder(
                animation: _lightsController,
                builder: (context, child) {
                  return CustomPaint(
                    size: Size(
                      MediaQuery.of(context).size.width * 0.65,
                      MediaQuery.of(context).size.height * 0.6,
                    ),
                    painter: ChristmasTreePainter(
                      animation: _lightsController.value,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        
        // Kardan adam (sol altta - noel babanın yerinde)
        Positioned(
          left: 10,
          bottom: 45,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.62,
              child: AnimatedBuilder(
                animation: _snowController,
                builder: (context, child) {
                  return CustomPaint(
                    size: const Size(130, 190),
                    painter: SnowmanPainter(
                      animation: _snowController.value,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        
        // Hediye kutuları (ağacın altında)
        Positioned(
          right: 40,
          bottom: 65,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.58,
              child: AnimatedBuilder(
                animation: _lightsController,
                builder: (context, child) {
                  return CustomPaint(
                    size: const Size(120, 80),
                    painter: GiftsPainter(
                      animation: _lightsController.value,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        
        // Ana içerik (dekorasyonların üstünde, tıklanabilir)
        widget.child,
        
        // Üst kısımda ışık şeridi (en üstte, içeriğin üstünde)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _lightsController,
              builder: (context, child) {
                return CustomPaint(
                  size: const Size(double.infinity, 60),
                  painter: ChristmasLightsPainter(
                    animation: _lightsController.value,
                  ),
                );
              },
            ),
          ),
        ),
        
        // Kar taneleri overlay (en üstte, her şeyin üstünde)
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _snowController,
              builder: (context, child) {
                return CustomPaint(
                  painter: SnowfallPainter(
                    snowflakes: _snowflakes,
                    animation: _snowController.value,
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

class SnowfallPainter extends CustomPainter {
  final List<Snowflake> snowflakes;
  final double animation;

  SnowfallPainter({
    required this.snowflakes,
    required this.animation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    for (var snowflake in snowflakes) {
      // Kar tanesinin y pozisyonu (aşağı doğru hareket)
      double normalizedY = (snowflake.y + animation * snowflake.speed) % 1.0;
      double yPos = normalizedY * size.height;
      
      // Üstte ve altta fade out efekti - başa sarma gizlenir
      double fadeTop = normalizedY < 0.05 ? normalizedY / 0.05 : 1.0;
      double fadeBottom = normalizedY > 0.95 ? (1.0 - normalizedY) / 0.05 : 1.0;
      double fade = fadeTop * fadeBottom;
      
      // Kar tanesinin x pozisyonu (salınım efekti)
      double swing = sin(animation * 2 * pi * snowflake.speed) * snowflake.swingAmount;
      double xPos = (snowflake.x * size.width) + swing;

      // Kar tanesini çiz (altıgen yıldız şekli)
      final path = Path();
      for (int i = 0; i < 6; i++) {
        double angle = (i * 60) * pi / 180;
        double x = xPos + cos(angle) * snowflake.size;
        double y = yPos + sin(angle) * snowflake.size;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();

      paint.color = Colors.white.withOpacity(0.6 * fade);
      canvas.drawPath(path, paint);
      
      // İç nokta (daha parlak)
      canvas.drawCircle(
        Offset(xPos, yPos),
        snowflake.size * 0.3,
        paint..color = Colors.white.withOpacity(0.9 * fade),
      );
      
      paint.color = Colors.white.withOpacity(0.6);
    }
  }

  @override
  bool shouldRepaint(SnowfallPainter oldDelegate) => true;
}

class ChristmasLightsPainter extends CustomPainter {
  final double animation;

  ChristmasLightsPainter({required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    const lightRadius = 8.0;
    const spacing = 40.0;
    final lightCount = (size.width / spacing).ceil();

    for (int i = 0; i < lightCount; i++) {
      final x = (i * spacing) + (spacing / 2);
      final y = 30.0 + sin(animation * 2 * pi + i * 0.5) * 5;

      // Işık rengi (kırmızı ve yeşil arası geçiş)
      final isRed = i % 2 == 0;
      final baseColor = isRed 
          ? const Color(0xFFE8A5A5)  // Pastel kırmızı
          : const Color(0xFFA8D5BA); // Pastel yeşil

      // Glow efekti
      final glowPaint = Paint()
        ..color = baseColor.withOpacity(0.3 * (0.5 + animation * 0.5))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

      canvas.drawCircle(
        Offset(x, y),
        lightRadius * 1.5,
        glowPaint,
      );

      // Ana ışık
      final lightPaint = Paint()
        ..color = baseColor.withOpacity(0.6 + animation * 0.4)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(x, y),
        lightRadius,
        lightPaint,
      );

      // Parlama noktası
      final highlightPaint = Paint()
        ..color = Colors.white.withOpacity(0.6)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(x - 2, y - 2),
        lightRadius * 0.3,
        highlightPaint,
      );

      // Bağlantı kablosu (altın rengi)
      if (i > 0) {
        final wirePaint = Paint()
          ..color = const Color(0xFFD4AF37).withOpacity(0.4)
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;

        final prevX = ((i - 1) * spacing) + (spacing / 2);
        final prevY = 30.0 + sin(animation * 2 * pi + (i - 1) * 0.5) * 5;

        final path = Path();
        path.moveTo(prevX, prevY);
        path.quadraticBezierTo(
          (prevX + x) / 2,
          (prevY + y) / 2 + 10,
          x,
          y,
        );

        canvas.drawPath(path, wirePaint);
      }
    }
  }

  @override
  bool shouldRepaint(ChristmasLightsPainter oldDelegate) => true;
}

/// Yılbaşı ağacı çizen painter
class ChristmasTreePainter extends CustomPainter {
  final double animation;

  ChristmasTreePainter({required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final bottomY = size.height;

    // Ağaç gövdesi
    final trunkPaint = Paint()
      ..color = const Color(0xFF8B4513)
      ..style = PaintingStyle.fill;

    final trunkWidth = size.width * 0.12;
    final trunkHeight = size.height * 0.15;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(centerX, bottomY - trunkHeight / 2),
        width: trunkWidth,
        height: trunkHeight,
      ),
      trunkPaint,
    );

    // Ağaç katmanları (3 üçgen)
    final treePaint = Paint()
      ..color = const Color(0xFF2D5016)
      ..style = PaintingStyle.fill;

    // Alt katman
    _drawTreeLayer(
      canvas,
      treePaint,
      centerX,
      bottomY - trunkHeight,
      size.width * 0.75,
      size.height * 0.35,
    );

    // Orta katman
    _drawTreeLayer(
      canvas,
      treePaint,
      centerX,
      bottomY - trunkHeight - size.height * 0.25,
      size.width * 0.6,
      size.height * 0.3,
    );

    // Üst katman
    _drawTreeLayer(
      canvas,
      treePaint,
      centerX,
      bottomY - trunkHeight - size.height * 0.45,
      size.width * 0.45,
      size.height * 0.35,
    );

    // Tepe yıldızı
    _drawStar(
      canvas,
      centerX,
      bottomY - trunkHeight - size.height * 0.75,
      size.width * 0.08,
      animation,
    );

    // Süsler
    _drawOrnaments(canvas, size, centerX, bottomY, trunkHeight, animation);
  }

  void _drawTreeLayer(Canvas canvas, Paint paint, double centerX, double bottomY, double width, double height) {
    final path = Path();
    path.moveTo(centerX, bottomY - height);
    path.lineTo(centerX - width / 2, bottomY);
    path.lineTo(centerX + width / 2, bottomY);
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawStar(Canvas canvas, double x, double y, double size, double animation) {
    final paint = Paint()
      ..color = Color.lerp(
        const Color(0xFFFFD700),
        const Color(0xFFFFF8DC),
        (sin(animation * 2 * pi) + 1) / 2,
      )!
      ..style = PaintingStyle.fill;

    final path = Path();
    for (int i = 0; i < 5; i++) {
      final angle = (i * 4 * pi / 5) - pi / 2;
      final outerRadius = size;
      final innerRadius = size * 0.4;

      if (i == 0) {
        path.moveTo(
          x + outerRadius * cos(angle),
          y + outerRadius * sin(angle),
        );
      } else {
        path.lineTo(
          x + outerRadius * cos(angle),
          y + outerRadius * sin(angle),
        );
      }

      final innerAngle = angle + (2 * pi / 10);
      path.lineTo(
        x + innerRadius * cos(innerAngle),
        y + innerRadius * sin(innerAngle),
      );
    }
    path.close();
    canvas.drawPath(path, paint);

    // Yıldız parıltısı
    final glowPaint = Paint()
      ..color = const Color(0xFFFFD700).withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawPath(path, glowPaint);
  }

  void _drawOrnaments(Canvas canvas, Size size, double centerX, double bottomY, double trunkHeight, double animation) {
    final ornaments = [
      // Alt katman süsleri
      {'x': 0.3, 'y': 0.7, 'color': const Color(0xFFDC143C), 'size': 12.0},
      {'x': 0.7, 'y': 0.65, 'color': const Color(0xFF4169E1), 'size': 10.0},
      {'x': 0.5, 'y': 0.75, 'color': const Color(0xFFFFD700), 'size': 14.0},
      {'x': 0.2, 'y': 0.73, 'color': const Color(0xFF9370DB), 'size': 11.0},
      {'x': 0.8, 'y': 0.72, 'color': const Color(0xFF32CD32), 'size': 13.0},
      
      // Orta katman süsleri
      {'x': 0.35, 'y': 0.5, 'color': const Color(0xFFFFD700), 'size': 11.0},
      {'x': 0.65, 'y': 0.48, 'color': const Color(0xFFDC143C), 'size': 12.0},
      {'x': 0.5, 'y': 0.55, 'color': const Color(0xFF4169E1), 'size': 10.0},
      {'x': 0.4, 'y': 0.45, 'color': const Color(0xFF9370DB), 'size': 9.0},
      {'x': 0.6, 'y': 0.52, 'color': const Color(0xFF32CD32), 'size': 11.0},
      
      // Üst katman süsleri
      {'x': 0.45, 'y': 0.3, 'color': const Color(0xFFDC143C), 'size': 9.0},
      {'x': 0.55, 'y': 0.32, 'color': const Color(0xFFFFD700), 'size': 10.0},
      {'x': 0.5, 'y': 0.35, 'color': const Color(0xFF4169E1), 'size': 8.0},
    ];

    for (var ornament in ornaments) {
      final x = size.width * (ornament['x'] as double);
      final y = size.height * (ornament['y'] as double);
      final color = ornament['color'] as Color;
      final ornamentSize = ornament['size'] as double;

      // Yumuşak parıltı efekti
      final twinkle = (sin(animation * 2 * pi + x + y) + 1) / 2;
      final opacity = 0.7 + (twinkle * 0.3);

      final paint = Paint()
        ..color = color.withOpacity(opacity)
        ..style = PaintingStyle.fill;

      // Ana süs
      canvas.drawCircle(Offset(x, y), ornamentSize, paint);

      // Parlama noktası
      final highlightPaint = Paint()
        ..color = Colors.white.withOpacity(opacity * 0.6)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(x - ornamentSize * 0.3, y - ornamentSize * 0.3),
        ornamentSize * 0.3,
        highlightPaint,
      );

      // Hafif ışıltı
      final glowPaint = Paint()
        ..color = color.withOpacity(opacity * 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(Offset(x, y), ornamentSize * 1.5, glowPaint);
    }
  }

  @override
  bool shouldRepaint(ChristmasTreePainter oldDelegate) => true;
}

/// Zemin karı çizen painter
class GroundSnowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Ana kar zemini
    final snowPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withOpacity(0.85),
          Colors.white.withOpacity(0.95),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    // Yumuşak dalgalı kar zemini
    final path = Path();
    path.moveTo(0, size.height * 0.4);
    
    // Smooth dalgalı üst çizgi (bezier curves ile)
    double currentX = 0;
    while (currentX <= size.width) {
      final nextX = currentX + 60;
      final y1 = size.height * 0.4 + sin(currentX * 0.05) * 8;
      final y2 = size.height * 0.4 + sin(nextX * 0.05) * 8;
      final controlX = currentX + 30;
      final controlY = (y1 + y2) / 2 + cos(currentX * 0.08) * 5;
      
      path.quadraticBezierTo(controlX, controlY, nextX, y2);
      currentX = nextX;
    }
    
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    
    canvas.drawPath(path, snowPaint);

    // Gölge efekti (kar derinliği hissi)
    final shadowPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.blue.withOpacity(0.03),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, size.height * 0.4, size.width, size.height * 0.15))
      ..style = PaintingStyle.fill;

    final shadowPath = Path();
    shadowPath.moveTo(0, size.height * 0.4);
    currentX = 0;
    while (currentX <= size.width) {
      final nextX = currentX + 60;
      final y1 = size.height * 0.4 + sin(currentX * 0.05) * 8;
      final y2 = size.height * 0.4 + sin(nextX * 0.05) * 8;
      final controlX = currentX + 30;
      final controlY = (y1 + y2) / 2 + cos(currentX * 0.08) * 5;
      
      shadowPath.quadraticBezierTo(controlX, controlY, nextX, y2);
      currentX = nextX;
    }
    shadowPath.lineTo(size.width, size.height * 0.55);
    shadowPath.lineTo(0, size.height * 0.55);
    shadowPath.close();
    canvas.drawPath(shadowPath, shadowPaint);

    // Kar parıltıları (kristal efekti)
    final sparkle = Paint()
      ..style = PaintingStyle.fill;

    final random = Random(42);
    for (int i = 0; i < 30; i++) {
      final x = random.nextDouble() * size.width;
      final y = size.height * 0.4 + random.nextDouble() * size.height * 0.6;
      final sparkleSize = random.nextDouble() * 1.5 + 0.5;
      
      // Beyaz parıltı
      sparkle.color = Colors.white.withOpacity(random.nextDouble() * 0.6 + 0.3);
      canvas.drawCircle(Offset(x, y), sparkleSize, sparkle);
      
      // Hafif mavi ton
      if (random.nextBool()) {
        sparkle.color = const Color(0xFFE8F4F8).withOpacity(random.nextDouble() * 0.4 + 0.2);
        canvas.drawCircle(Offset(x + 1, y + 1), sparkleSize * 0.7, sparkle);
      }
    }
  }

  @override
  bool shouldRepaint(GroundSnowPainter oldDelegate) => false;
}

/// Hediye kutuları çizen painter
class GiftsPainter extends CustomPainter {
  final double animation;

  GiftsPainter({required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final gifts = [
      {'x': 0.2, 'y': 0.5, 'w': 0.35, 'h': 0.4, 'color': const Color(0xFFDC143C)},
      {'x': 0.6, 'y': 0.6, 'w': 0.3, 'h': 0.35, 'color': const Color(0xFF4169E1)},
      {'x': 0.4, 'y': 0.7, 'w': 0.25, 'h': 0.28, 'color': const Color(0xFFFFD700)},
    ];

    for (var gift in gifts) {
      final x = size.width * (gift['x'] as double);
      final y = size.height * (gift['y'] as double);
      final w = size.width * (gift['w'] as double);
      final h = size.height * (gift['h'] as double);
      final color = gift['color'] as Color;

      // Parlama efekti
      final twinkle = (sin(animation * 2 * pi + x) + 1) / 2;
      final opacity = 0.85 + (twinkle * 0.15);

      // Hediye kutusu
      final giftPaint = Paint()
        ..color = color.withOpacity(opacity)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          const Radius.circular(4),
        ),
        giftPaint,
      );

      // Kurdele (yatay)
      final ribbonPaint = Paint()
        ..color = Colors.white.withOpacity(0.9)
        ..style = PaintingStyle.fill;
      canvas.drawRect(
        Rect.fromLTWH(x, y + h * 0.4, w, h * 0.15),
        ribbonPaint,
      );

      // Kurdele (dikey)
      canvas.drawRect(
        Rect.fromLTWH(x + w * 0.4, y, w * 0.15, h),
        ribbonPaint,
      );

      // Fiyonk
      final bowPaint = Paint()
        ..color = Colors.white.withOpacity(0.95)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(x + w * 0.35, y + h * 0.15),
        w * 0.12,
        bowPaint,
      );
      canvas.drawCircle(
        Offset(x + w * 0.6, y + h * 0.15),
        w * 0.12,
        bowPaint,
      );
    }
  }

  @override
  bool shouldRepaint(GiftsPainter oldDelegate) => true;
}

/// Kardan adam çizen painter
class SnowmanPainter extends CustomPainter {
  final double animation;

  SnowmanPainter({required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    
    // Gölge
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX, size.height * 0.95),
        width: size.width * 0.6,
        height: size.height * 0.08,
      ),
      shadowPaint,
    );
    
    // Alt top (büyük) - gradient ile daha smooth
    final bottomGradient = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.98),
          const Color(0xFFF8F8FF).withOpacity(0.95),
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(centerX, size.height * 0.83),
        radius: size.width * 0.38,
      ))
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(
      Offset(centerX, size.height * 0.83),
      size.width * 0.38,
      bottomGradient,
    );

    // Orta top
    final middleGradient = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.98),
          const Color(0xFFF8F8FF).withOpacity(0.95),
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(centerX, size.height * 0.55),
        radius: size.width * 0.3,
      ))
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(
      Offset(centerX, size.height * 0.55),
      size.width * 0.3,
      middleGradient,
    );

    // Baş topu
    final headGradient = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.98),
          const Color(0xFFF8F8FF).withOpacity(0.95),
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(centerX, size.height * 0.28),
        radius: size.width * 0.24,
      ))
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(
      Offset(centerX, size.height * 0.28),
      size.width * 0.24,
      headGradient,
    );

    // Şapka (siyah)
    final hatPaint = Paint()
      ..color = const Color(0xFF2C2C2C)
      ..style = PaintingStyle.fill;
    
    // Şapka kenarı
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(centerX, size.height * 0.18),
        width: size.width * 0.6,
        height: size.height * 0.05,
      ),
      hatPaint,
    );
    
    // Şapka üstü
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(centerX, size.height * 0.1),
        width: size.width * 0.4,
        height: size.height * 0.12,
      ),
      hatPaint,
    );

    // Gözler (kömür)
    final coalPaint = Paint()
      ..color = const Color(0xFF2C2C2C)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(centerX - size.width * 0.1, size.height * 0.28),
      size.width * 0.04,
      coalPaint,
    );
    canvas.drawCircle(
      Offset(centerX + size.width * 0.1, size.height * 0.28),
      size.width * 0.04,
      coalPaint,
    );

    // Burun (havuç - turuncu)
    final carrotPaint = Paint()
      ..color = const Color(0xFFFF8C00)
      ..style = PaintingStyle.fill;
    final nosePath = Path();
    nosePath.moveTo(centerX, size.height * 0.32);
    nosePath.lineTo(centerX + size.width * 0.2, size.height * 0.32);
    nosePath.lineTo(centerX, size.height * 0.35);
    nosePath.close();
    canvas.drawPath(nosePath, carrotPaint);

    // Ağız (gülümseyen - yay şeklinde)
    final mouthPath = Path();
    mouthPath.moveTo(centerX - size.width * 0.12, size.height * 0.36);
    
    // Bezier curve ile gülümseme
    mouthPath.quadraticBezierTo(
      centerX - size.width * 0.06,
      size.height * 0.40,
      centerX,
      size.height * 0.405,
    );
    mouthPath.quadraticBezierTo(
      centerX + size.width * 0.06,
      size.height * 0.40,
      centerX + size.width * 0.12,
      size.height * 0.36,
    );

    // Gülümsemeyi kömür noktalarıyla çiz
    for (double i = 0; i <= 1; i += 0.15) {
      final metric = mouthPath.computeMetrics().first;
      final pos = metric.getTangentForOffset(metric.length * i)?.position;
      if (pos != null) {
        canvas.drawCircle(pos, size.width * 0.018, coalPaint);
      }
    }

    // Düğmeler (gövdede)
    canvas.drawCircle(
      Offset(centerX, size.height * 0.55),
      size.width * 0.05,
      coalPaint,
    );
    canvas.drawCircle(
      Offset(centerX, size.height * 0.65),
      size.width * 0.05,
      coalPaint,
    );
    canvas.drawCircle(
      Offset(centerX, size.height * 0.75),
      size.width * 0.05,
      coalPaint,
    );

    // Kollar (dal)
    final branchPaint = Paint()
      ..color = const Color(0xFF8B4513)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    // Sol kol
    final leftArm = Path();
    leftArm.moveTo(centerX - size.width * 0.2, size.height * 0.5);
    leftArm.lineTo(centerX - size.width * 0.5, size.height * 0.4);
    canvas.drawPath(leftArm, branchPaint);

    // Sağ kol (sallamak için animasyon)
    final armAngle = sin(animation * 2 * pi) * 0.2;
    final rightArm = Path();
    rightArm.moveTo(centerX + size.width * 0.2, size.height * 0.5);
    rightArm.lineTo(
      centerX + size.width * 0.5 + (armAngle * 10),
      size.height * 0.4 + (armAngle * 10),
    );
    canvas.drawPath(rightArm, branchPaint);
  }

  @override
  bool shouldRepaint(SnowmanPainter oldDelegate) => true;
}
