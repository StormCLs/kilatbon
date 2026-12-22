import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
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

Future<bool> exportToImage(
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
      return false;
    }

    final String fileName = 'struk_${DateTime.now().millisecondsSinceEpoch}';

    if (Platform.isAndroid || Platform.isIOS) {
      // Langsung masuk ke Galeri HP dalam album "PinStruk"
      await Gal.putImageBytes(
        pngBytes,
        name: fileName,
        album: 'KilatBon',
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nota tersimpan ke Galeri (Album PinStruk)')),
        );
      }
    } else {
      // Fallback aman saat dijalankan di Linux desktop
      final Directory baseDir = await getApplicationDocumentsDirectory();
      final String dirPath = p.join(baseDir.path, 'kilatbon');
      final Directory directory = Directory(dirPath);

      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      final String filePath = p.join(dirPath, '$fileName.png');
      await File(filePath).writeAsBytes(pngBytes);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gambar disimpan di: $filePath')),
        );
      }
    }

    return true;
  } on GalException catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan ke Galeri: ${e.type.message}')),
      );
    }
    return false;
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan gambar: $e')),
      );
    }
    return false;
  }
}

Future<bool> shareImage(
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
      return false;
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

      final result = await SharePlus.instance.share(params);
      return result.status == ShareResultStatus.success;
      
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal menyiapkan file gambar")),
        );
      }
      return false;
    }
  } catch (e) {
    debugPrint("Error saat share gambar: $e");
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    }
    return false;
  }
}