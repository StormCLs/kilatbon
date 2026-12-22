import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:kilatbon/data/order_repository.dart';
import 'package:kilatbon/models/customer_order.dart';
import 'package:kilatbon/utils/rupiah_formatter.dart';
import 'package:path/path.dart' as p;

class ReceiptScreen extends StatefulWidget{
  const ReceiptScreen ({
    super.key,
    required this.id
  });

  final int id;

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final OrderRepository _orderRepo = OrderRepository();
  final GlobalKey _globalKey = GlobalKey();

  CustomerOrder? _order;
  bool _isLoading = true;
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final data = await _orderRepo.getOrderById(widget.id);

    if (!mounted) return;

    if (data != null) {
      setState(() {
        _order = data;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data tidak ditemukan")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_order == null) {
      return const Scaffold(body: Center(child: Text("Data Kosong")));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('data'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              RepaintBoundary(
                key: _globalKey,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  color: Theme.of(context).colorScheme.surface,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Nama: ${_order!.customerName}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text("Alamat: ${_order!.customerAddress ?? 'No address provided'}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const Divider(),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: _order!.items.length,
                          itemBuilder: (context, index) {
                            final item = _order!.items[index];
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 4.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 4,
                                    child: Text(item.itemName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      item.isCustom
                                        ? (item.customQty ?? '-')
                                        : "${item.quantity}",
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      RupiahFormatter.format(item.totalPrice),
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Total Harga:",
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            Text(
                              RupiahFormatter.format(_order!.totalAmount),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              )
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
                      child: FloatingActionButton(
                        onPressed: () async {
                          await exportToImage(context, _globalKey);
                        },
                        child: Text("Share"),
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        )
      ),
    );
  }
}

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

    // const String dirPath = '/storage/emulated/0/Pictures/pinstruk'; // Release HP
    const String dirPath = '/home/rudy/Documents'; // Test Linux
    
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