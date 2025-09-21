// saved_receipts_page.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_document_scanner/flutter_document_scanner.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'storage_service.dart';
import 'scanned_receipt.dart';
import 'widgets/app_scaffold.dart';

class SavedReceiptsPage extends StatelessWidget {
  final List cameras; // List<CameraDescription>
  const SavedReceiptsPage({super.key, required this.cameras});

  Future<void> _startScan(BuildContext context) async {
    try {
      debugPrint('[scan] (saved_page) Opening DocumentScanner');
      final bytes = await Navigator.push<Uint8List>(
        context,
        MaterialPageRoute(
          builder: (routeCtx) => DocumentScanner(
            onSave: (imgBytes) {
              debugPrint('[scan] (saved_page) onSave received bytes: \\');
              Navigator.pop(routeCtx, imgBytes);
            },
          ),
        ),
      );
      if (bytes == null) {
        debugPrint('[scan] (saved_page) Cancelled or no data returned');
        return;
      }

      final capturedAt = DateTime.now();
      final id = const Uuid().v4();
      String _nameFromCapture(DateTime dt) {
        final iso = dt.toIso8601String();
        final b64 = base64Url.encode(utf8.encode(iso)).replaceAll('=', '');
        final short = b64.length >= 8 ? b64.substring(0, 8) : b64;
        return 'smart-scan-$short';
      }
      final savedImagePath = await StorageService.saveImageBytes(bytes, id);
      debugPrint('[scan] (saved_page) Saved image to: \\');
      final r = ScannedReceipt(
        id: id,
        createdDate: capturedAt.toUtc(),
        receiptDate: capturedAt.toUtc(),
        name: _nameFromCapture(capturedAt),
        imagePath: savedImagePath,
      );
      await StorageService.saveReceipt(r);
      debugPrint('[scan] (saved_page) Saved receipt to Hive with id: \\');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Receipt saved')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Scan failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<String>(StorageService.boxName);

    return AppScaffold(
      title: 'Saved Receipts',
      showAd: true,        // flip to false for Premium
      adHeight: 64,        // tweak to match your design
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (_, __, ___) {
          final items = StorageService.listReceipts();
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No receipts yet.'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _startScan(context),
                    icon: const Icon(Icons.add_a_photo),
                    label: const Text('Scan'),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            // No need for manual bottom padding; AppScaffold already pads for ad
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final r = items[i];
              return ListTile(
                leading: _Thumb(path: r.imagePath),
                title: Text(r.name),
                subtitle: Text(r.createdDate.toLocal().toString()),
                onLongPress: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Delete receipt?'),
                      content: Text(r.name),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                      ],
                    ),
                  );
                  if (ok == true) await StorageService.deleteReceipt(r.id);
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _startScan(context),
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Scan'),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final String path;
  const _Thumb({required this.path});
  @override
  Widget build(BuildContext context) {
    final f = File(path);
    if (!f.existsSync()) {
      return const SizedBox(width: 56, height: 56, child: Icon(Icons.image_not_supported));
    }
    return Image.file(f, width: 56, height: 56, fit: BoxFit.cover);
  }
}

