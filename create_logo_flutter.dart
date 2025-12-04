import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';

// Bu Flutter scripti ile logo oluşturun:
// flutter run -d windows create_logo_flutter.dart

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final size = const Size(1024, 1024);
  
  // Background
  final paint = Paint()..color = const Color(0xFF6366F1);
  canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  
  // Text
  final textPainter = TextPainter(
    text: const TextSpan(
      text: 'M',
      style: TextStyle(
        color: Colors.white,
        fontSize: 600,
        fontWeight: FontWeight.bold,
        fontFamily: 'Arial',
      ),
    ),
    textDirection: TextDirection.ltr,
  );
  
  textPainter.layout();
  textPainter.paint(
    canvas,
    Offset(
      (size.width - textPainter.width) / 2,
      (size.height - textPainter.height) / 2,
    ),
  );
  
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.toInt(), size.height.toInt());
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  
  final file = File('assets/images/momenta_logo.png');
  await file.writeAsBytes(byteData!.buffer.asUint8List());
  
  print('Logo created at: ${file.path}');
  exit(0);
}
