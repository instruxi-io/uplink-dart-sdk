import 'package:flutter/material.dart';

import '../services/storj_service.dart';

void showBucketDetailsDialog(
  BuildContext context,
  StorjService service,
  String bucketName,
) {
  showDialog(
    context: context,
    builder: (ctx) => _BucketDetailsDialog(
      service: service,
      bucketName: bucketName,
    ),
  );
}

class _BucketDetailsDialog extends StatefulWidget {
  const _BucketDetailsDialog({
    required this.service,
    required this.bucketName,
  });

  final StorjService service;
  final String bucketName;

  @override
  State<_BucketDetailsDialog> createState() => _BucketDetailsDialogState();
}

class _BucketDetailsDialogState extends State<_BucketDetailsDialog> {
  BucketStats? _stats;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stats = widget.service.getBucketStats(widget.bucketName);
    if (mounted) {
      setState(() {
        _stats = stats;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.storage, size: 20),
          const SizedBox(width: 8),
          Text(widget.bucketName, style: const TextStyle(fontSize: 16)),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: _loading
            ? const SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator()),
              )
            : _stats == null
                ? const Text('Failed to load bucket details.')
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Stats cards row
                      Row(
                        children: [
                          _StatCard(
                            icon: Icons.folder,
                            label: 'Objects',
                            value: '${_stats!.objectCount}',
                          ),
                          const SizedBox(width: 8),
                          _StatCard(
                            icon: Icons.data_usage,
                            label: 'Storage',
                            value: _stats!.formattedSize,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Details table
                      Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            _DetailRow('Name', widget.bucketName),
                            _DetailRow(
                              'Date Created',
                              _formatDate(_stats!.created),
                            ),
                            _DetailRow(
                              'Objects',
                              '${_stats!.objectCount}',
                            ),
                            _DetailRow(
                              'Storage',
                              _stats!.formattedSize,
                            ),
                            const Divider(height: 16),
                            _DetailRow('Location', 'global'),
                            _DetailRow(
                              'Versioning',
                              'Not Supported',
                              dimmed: true,
                            ),
                            _DetailRow(
                              'Object Lock',
                              'Disabled',
                              dimmed: true,
                            ),
                            _DetailRow(
                              'Default Lock Mode',
                              'not set',
                              dimmed: true,
                            ),
                            _DetailRow(
                              'Default Retention',
                              'Not Set',
                              dimmed: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer
                              .withAlpha(40),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline,
                                size: 14,
                                color: theme.colorScheme.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Versioning, Object Lock, and placement settings '
                                'are managed via the Storj satellite console.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }

  String _formatDate(DateTime dt) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${days[dt.weekday - 1]}, '
        '${dt.day.toString().padLeft(2, '0')} '
        '${months[dt.month - 1]} ${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}:'
        '${dt.second.toString().padLeft(2, '0')} GMT';
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24, color: theme.colorScheme.primary),
            const SizedBox(height: 4),
            Text(value,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(label,
                style: TextStyle(fontSize: 11, color: Colors.grey[400])),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value, {this.dimmed = false});

  final String label;
  final String value;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[400],
                    fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value,
                style: TextStyle(
                  fontSize: 12,
                  color: dimmed ? Colors.grey[600] : null,
                )),
          ),
        ],
      ),
    );
  }
}
