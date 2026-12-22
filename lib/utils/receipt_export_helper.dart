import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

Future<Uint8List?> captureWidgetToPng(GlobalKey globalKey) async {
  try {
    // 1. Ambil RenderObject dari context
    final RenderRepaintBoundary? boundary = 
        globalKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    
    // Safety check: Pastikan widget sudah dirender dan RepaintBoundary ditemukan
    if (boundary == null) return null;

    // 2. Konversi ke Image (pixelRatio 3.0-4.0 sangat tajam)
    final ui.Image image = await boundary.toImage(pixelRatio: 4.0);
    
    // 3. Konversi Image ke ByteData (PNG format)
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    
    // 4. Kembalikan dalam bentuk Uint8List
    return byteData?.buffer.asUint8List();
  } catch (e) {
    debugPrint("Error saat capture widget ke PNG: $e");
    return null;
  }
}

Future<void> exportToImage(
  BuildContext context,
  GlobalKey globalKey,
) async {
  try {
    final Uint8List? pngBytes = await captureWidgetToPng(globalKey);

    if (pngBytes == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengambil gambar widget.')),
        );
      }
      return;
    }

    const String dirPath = '/storage/emulated/0/Pictures/pinstruk'; // Release HP
    // const String dirPath = '/home/rudy/Documents'; // Test Linux
    
    final Directory directory = Directory(dirPath);

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final String fileName = 'flutter_export_${DateTime.now().millisecondsSinceEpoch}.png';
    final String filePath = p.join(dirPath, fileName);
    
    final File file = File(filePath);
    await file.writeAsBytes(pngBytes);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gambar disimpan di: $filePath')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan gambar: $e')),
      );
    }
  }
}

Future<void> shareImage(
  BuildContext context,
  GlobalKey globalKey,
  String customerName
) async {
  try {
    final Uint8List? pngBytes = await captureWidgetToPng(globalKey);

    if (pngBytes == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengambil gambar widget.')),
        );
      }
      return;
    }

    final directory = await getTemporaryDirectory();
    final String fileName = 'struk_${DateTime.now().millisecondsSinceEpoch}.png';
    final String filePath = p.join(directory.path, fileName);
    
    final File tempFile = File(filePath);
    await tempFile.writeAsBytes(pngBytes);

    if (await tempFile.exists()) {
      final xFile = XFile(tempFile.path, name: fileName);
      
      final params = ShareParams(
        text: customerName,
        subject: 'Struk Belanja',
        files: [xFile],
      );

      await SharePlus.instance.share(params);
      
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal menyiapkan file gambar")),
        );
      }
    }
  } catch (e) {
    debugPrint("Error saat share gambar: $e");
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    }
  }
}