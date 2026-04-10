import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:storj_uplink/storj_uplink.dart';

import '../dialogs/storj_dialogs.dart';
import '../services/storj_service.dart';
import '../utils/format_utils.dart';

class DetailPanel extends StatelessWidget {
  const DetailPanel({super.key, required this.service, required this.object});

  final StorjService service;
  final StorjObject object;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          Icon(iconForObject(object), size: 48, color: Colors.blue[200]),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              displayName(object),
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _detailRow('Key', object.key),
                _detailRow('Type', object.isPrefix ? 'Folder' : 'File'),
                if (!object.isPrefix) ...[
                  _detailRow(
                      'Size', formatSize(object.system.contentLength)),
                  _detailRow('Created', '${object.system.created}'),
                  if (object.system.expires != null)
                    _detailRow('Expires', '${object.system.expires}'),
                ],
                if (object.custom.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Text('Metadata',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 12)),
                  for (final e in object.custom.entries)
                    _detailRow(e.key, e.value),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (!object.isPrefix) ...[
                  _smallButton('Download', Icons.download, () {
                    final data = service.downloadFile(object);
                    if (data == null) return;
                    try {
                      showContentDialog(context, object.key,
                          utf8.decode(data, allowMalformed: false));
                    } catch (_) {
                      showContentDialog(context, object.key,
                          '[Binary: ${data.length} bytes]');
                    }
                  }),
                  _smallButton('Copy', Icons.copy, () {
                    showInputDialog(context, 'Copy To', 'New key',
                        (k) => service.copyFile(object, k),
                        initialValue: displayName(object));
                  }),
                  _smallButton('Move', Icons.drive_file_move, () {
                    showInputDialog(context, 'Move / Rename', 'New key',
                        (k) => service.moveFile(object, k),
                        initialValue: displayName(object));
                  }),
                  _smallButton('Share', Icons.share, () {
                    final token = service.shareObject(object);
                    if (token != null) {
                      showContentDialog(
                          context, 'Shared Access Grant', token);
                    }
                  }),
                ],
                _smallButton(
                  'Delete',
                  Icons.delete,
                  () {
                    final label = object.isPrefix
                        ? 'prefix "${object.key}"'
                        : 'file "${displayName(object)}"';
                    showConfirmDialog(context, 'Delete', 'Delete $label?',
                        () => service.deleteFile(object));
                  },
                  color: Colors.red,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: SelectableText(value,
                style: const TextStyle(fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _smallButton(String label, IconData icon, VoidCallback onTap,
      {Color? color}) {
    return SizedBox(
      height: 30,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 14, color: color),
        label: Text(label, style: TextStyle(fontSize: 11, color: color)),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          side:
              color != null ? BorderSide(color: color.withAlpha(120)) : null,
        ),
      ),
    );
  }
}
