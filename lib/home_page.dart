// home_page.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_document_scanner/flutter_document_scanner.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import 'scanned_receipt.dart';
import 'sort_option.dart';
import 'storage_service.dart';
import 'widgets/app_scaffold.dart';
import 'widgets/sort_bar.dart';
import 'widgets/sort_sheet.dart';

class HomePage extends StatefulWidget {
  final List<CameraDescription> cameras;
  const HomePage({super.key, required this.cameras});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  SortOption _selected = SortOption.dateDesc;

  Future<void> _openSortSheet() async {
    final choice = await showModalBottomSheet<SortOption>(
      context: context,
      showDragHandle: true,
      isScrollControlled: false,
      builder: (_) => SortSheet(selected: _selected),
    );
    if (choice != null && choice != _selected) {
      setState(() => _selected = choice);
    }
  }

  List<ScannedReceipt> _applySort(
    List<ScannedReceipt> input,
    SortOption option,
  ) {
    final items = List<ScannedReceipt>.from(input);

    int byNameAsc(a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase());
    int byNameDesc(a, b) => -byNameAsc(a, b);
    int byDateAsc(a, b) => a.createdDate.compareTo(b.createdDate);
    int byDateDesc(a, b) => -byDateAsc(a, b);

    switch (option) {
      case SortOption.nameAsc:
        items.sort(byNameAsc);
        break;
      case SortOption.nameDesc:
        items.sort(byNameDesc);
        break;
      case SortOption.dateAsc:
        items.sort(byDateAsc);
        break;
      case SortOption.dateDesc:
        items.sort(byDateDesc);
        break;
    }
    return items;
  }

  Future<void> _startScan() async {
    try {
      debugPrint('[scan] Opening DocumentScanner');
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DocumentScanner(
            onSave: (Uint8List imgBytes) async {
              try {
                debugPrint('[scan] onSave received bytes: ${imgBytes.length}');
                final capturedAt = DateTime.now();
                final id = const Uuid().v4();
                String _nameFromCapture(DateTime dt) {
                  final iso = dt.toIso8601String();
                  final b64 = base64Url.encode(utf8.encode(iso)).replaceAll('=', '');
                  final short = b64.length >= 8 ? b64.substring(0, 8) : b64;
                  return 'smart-scan-$short';
                }
                final savedImagePath = await StorageService.saveImageBytes(imgBytes, id);
                debugPrint('[scan] Saved image to: $savedImagePath');
                final r = ScannedReceipt(
                  id: id,
                  createdDate: capturedAt.toUtc(),
                  receiptDate: capturedAt.toUtc(),
                  name: _nameFromCapture(capturedAt),
                  imagePath: savedImagePath,
                );
                await StorageService.saveReceipt(r);
                debugPrint('[scan] Saved receipt to Hive with id: ${r.id}');
                if (!mounted) return;
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Receipt saved')),
                );
                // Dismiss the scanner page after saving
                Navigator.of(context).pop();
              } catch (e) {
                debugPrint('[scan] Error during save: $e');
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Scan failed: $e')),
                );
              }
            },
          ),
        ),
      );
    } catch (e) {
      debugPrint('[scan] Error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Scan failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<String>(StorageService.boxName);

    return AppScaffold(
      title: 'Documents',
      showAd: true,
      adHeight: 64,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SortBar(selected: _selected, onTap: _openSortSheet),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (_, __, ___) {
                var items = StorageService.listReceipts();
                items = _applySort(items, _selected);
                if (items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('No receipts yet.'),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _startScan,
                          icon: const Icon(Icons.add_a_photo),
                          label: const Text('Scan'),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final r = items[i];
                    return ListTile(
                      leading: _Thumb(path: r.imagePath),
                      title: Text(r.name),
                      subtitle: Text(r.createdDate.toLocal().toString()),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _startScan,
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
      return const SizedBox(
        width: 56,
        height: 56,
        child: Icon(Icons.image_not_supported),
      );
    }
    return Image.file(f, width: 56, height: 56, fit: BoxFit.cover);
  }
}
