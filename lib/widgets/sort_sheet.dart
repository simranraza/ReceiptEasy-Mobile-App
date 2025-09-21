import 'package:flutter/material.dart';
import '../sort_option.dart';

class SortSheet extends StatelessWidget {
  final SortOption selected;
  const SortSheet({super.key, required this.selected});

  @override
  Widget build(BuildContext context) {
    final options = SortOption.values;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Sort', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            ),
            ...options.map((o) => RadioListTile<SortOption>(
                  value: o,
                  groupValue: selected,
                  onChanged: (v) => Navigator.pop(context, v), // return selection
                  title: Text(o.label),
                )),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}