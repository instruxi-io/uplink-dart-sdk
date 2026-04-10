import 'package:flutter/material.dart';

import '../dialogs/bucket_details_dialog.dart';
import '../dialogs/storj_dialogs.dart';
import '../services/storj_service.dart';

class BucketSidebar extends StatelessWidget {
  const BucketSidebar({super.key, required this.service});

  final StorjService service;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Text('Buckets',
                    style: Theme.of(context).textTheme.labelLarge),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add, size: 18),
                  tooltip: 'Create bucket',
                  onPressed: () => showInputDialog(
                    context,
                    'Create Bucket',
                    'Bucket name',
                    service.createBucket,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: service.buckets.isEmpty
                ? const Center(
                    child:
                        Text('No buckets', style: TextStyle(fontSize: 12)))
                : ListView.builder(
                    itemCount: service.buckets.length,
                    itemBuilder: (_, i) {
                      final b = service.buckets[i];
                      final selected = b.name == service.currentBucket;
                      return ListTile(
                        dense: true,
                        leading: Icon(Icons.storage,
                            size: 18,
                            color: selected ? Colors.white : null),
                        title: Text(b.name,
                            style: const TextStyle(fontSize: 13)),
                        selected: selected,
                        onTap: () => service.selectBucket(b.name),
                        trailing: PopupMenuButton<String>(
                          iconSize: 16,
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                                value: 'info', child: Text('Details')),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete',
                                    style: TextStyle(color: Colors.red))),
                          ],
                          onSelected: (v) {
                            if (v == 'info') {
                              showBucketDetailsDialog(
                                  context, service, b.name);
                            } else if (v == 'delete') {
                              showConfirmDialog(
                                context,
                                'Delete Bucket',
                                'Delete bucket "${b.name}"? This will remove all objects.',
                                () => service.deleteBucket(b.name),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
