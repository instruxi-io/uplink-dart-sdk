import 'package:flutter/material.dart';

import '../services/storj_service.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.service});

  final StorjService service;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Icon(Icons.cloud, size: 20),
          const SizedBox(width: 8),
          const Text('Storj', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 16),
          if (service.currentBucket != null) ...[
            _breadcrumbChip(Icons.storage, service.currentBucket!, () {
              service.currentPrefix = '';
              service.selectedObject = null;
              service.refreshObjects();
            }),
            for (var i = 0; i < service.pathSegments.length; i++) ...[
              const Icon(Icons.chevron_right, size: 16),
              _breadcrumbChip(Icons.folder, service.pathSegments[i], () {
                service.navigateToBreadcrumb(i);
              }),
            ],
          ],
          const Spacer(),
          if (service.isLoading)
            const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.refresh, size: 18),
            tooltip: 'Refresh',
            onPressed: () {
              if (service.currentBucket != null) service.refreshObjects();
              service.refreshBuckets();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, size: 18),
            tooltip: 'Disconnect',
            onPressed: service.disconnect,
          ),
        ],
      ),
    );
  }

  Widget _breadcrumbChip(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
