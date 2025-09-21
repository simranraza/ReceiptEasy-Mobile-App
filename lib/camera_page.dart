// camera_page.dart
import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import 'storage_service.dart';
import 'scanned_receipt.dart';

class CameraPage extends StatefulWidget {
  final List<CameraDescription> cameras;
  const CameraPage({super.key, required this.cameras});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? _controller;
  late Future<void> _initFuture;
  bool _taking = false;

  @override
  void initState() {
    super.initState();
    _initFuture = _initCamera();
  }

  Future<void> _initCamera() async {
    final back = widget.cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => widget.cameras.first,
    );
    _controller = CameraController(back, ResolutionPreset.medium, enableAudio: false);
    await _controller!.initialize();
    await _controller!.setFlashMode(FlashMode.off);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  DateTime _mockReceiptDate(DateTime dt) {
    final offset = (dt.millisecondsSinceEpoch % 3) + 1; // 1..3
    return dt.subtract(Duration(days: offset.toInt()));
  }

  String _nameFromCapture(DateTime dt) {
    final iso = dt.toIso8601String();
    final b64 = base64Url.encode(utf8.encode(iso)).replaceAll('=', '');
    final short = b64.length >= 8 ? b64.substring(0, 8) : b64;
    return 'smart-scan-$short';
  }

  Future<void> _captureAndSave() async {
    setState(() => _taking = true);
    try {
      final capturedAt = DateTime.now();
      final file = await _controller!.takePicture();          // ✅ take photo
      final id = const Uuid().v4();
      final savedImagePath = await StorageService.saveImageFile(file.path, id); // ✅ use file.path

      final receipt = ScannedReceipt(
        id: id,
        createdDate: capturedAt.toUtc(),
        receiptDate: _mockReceiptDate(capturedAt).toUtc(),
        name: _nameFromCapture(capturedAt),
        imagePath: savedImagePath,
      );
      await StorageService.saveReceipt(receipt);               // ✅ persist

      if (!mounted) return;
      Navigator.pop(context);                                  // ✅ back to Home; list auto-refreshes
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved receipt')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Capture failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _taking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Capture receipt')),
      body: FutureBuilder(
        future: _initFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return Stack(
            children: [
              Positioned.fill(child: CameraPreview(_controller!)),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: FilledButton.icon(
                    onPressed: _taking ? null : _captureAndSave,
                    icon: _taking
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.camera_alt),
                    label: Text(_taking ? 'Capturing...' : 'Capture'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
