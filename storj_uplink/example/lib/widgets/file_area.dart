import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:storj_uplink/storj_uplink.dart';

import '../dialogs/storj_dialogs.dart';
import '../services/storj_service.dart';
import '../utils/format_utils.dart';

class FileArea extends StatelessWidget {
  const FileArea({super.key, required this.service});

  final StorjService service;

  @override
  Widget build(BuildContext context) {
    if (service.currentBucket == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.arrow_back, size: 32, color: Colors.grey),
            SizedBox(height: 8),
            Text('Select a bucket from the sidebar',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return Column(
      children: [
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_upward, size: 18),
                tooltip: 'Go up',
                onPressed: service.navigateUp,
              ),
              const SizedBox(width: 4),
              Text(
                service.currentPrefix.isEmpty
                    ? '/'
                    : '/${service.currentPrefix}',
                style: const TextStyle(
                    fontFamily: 'monospace', fontSize: 12, color: Colors.grey),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.create_new_folder, size: 18),
                tooltip: 'New folder',
                onPressed: () => showInputDialog(
                  context,
                  'Create Folder',
                  'Folder name',
                  service.createFolder,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.upload_file, size: 18),
                tooltip: 'Upload file',
                onPressed: () => showUploadDialog(context, service),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: service.currentItems.isEmpty
              ? const Center(
                  child: Text('Empty', style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  itemCount: service.currentItems.length,
                  itemBuilder: (_, i) {
                    final obj = service.currentItems[i];
                    final name = displayName(obj);
                    final selected =
                        service.selectedObject?.key == obj.key;
                    return ListTile(
                      dense: true,
                      leading: Icon(iconForObject(obj),
                          size: 20,
                          color: obj.isPrefix
                              ? Colors.amber[300]
                              : Colors.blue[200]),
                      title: Text(
                        obj.isPrefix ? '$name/' : name,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: obj.isPrefix
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                      subtitle: obj.isPrefix
                          ? null
                          : Text(
                              formatSize(obj.system.contentLength),
                              style: const TextStyle(fontSize: 11),
                            ),
                      selected: selected,
                      onTap: () {
                        if (obj.isPrefix) {
                          service.navigateInto(obj.key);
                        } else {
                          service.selectObject(obj);
                        }
                      },
                      trailing: _buildItemMenu(context, obj),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildItemMenu(BuildContext context, StorjObject obj) {
    return PopupMenuButton<String>(
      iconSize: 16,
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'info', child: Text('Info')),
        if (!obj.isPrefix) ...[
          const PopupMenuItem(value: 'download', child: Text('Download')),
          const PopupMenuItem(value: 'copy', child: Text('Copy')),
          const PopupMenuItem(value: 'move', child: Text('Move / Rename')),
          const PopupMenuItem(value: 'share', child: Text('Share')),
        ],
        const PopupMenuDivider(),
        const PopupMenuItem(
            value: 'delete',
            child: Text('Delete', style: TextStyle(color: Colors.red))),
      ],
      onSelected: (v) => _handleAction(context, v, obj),
    );
  }

  void _handleAction(BuildContext context, String action, StorjObject obj) {
    switch (action) {
      case 'info':
        final info = service.statObject(obj);
        if (info == null) return;
        final buf = StringBuffer()
          ..writeln('Key: ${info.key}')
          ..writeln('Type: ${info.isPrefix ? "Folder" : "File"}')
          ..writeln('Size: ${formatSize(info.system.contentLength)}')
          ..writeln('Created: ${info.system.created}')
          ..writeln('Expires: ${info.system.expires ?? "never"}');
        if (info.custom.isNotEmpty) {
          buf.writeln('\nCustom Metadata:');
          for (final e in info.custom.entries) {
            buf.writeln('  ${e.key}: ${e.value}');
          }
        }
        showContentDialog(context, 'Object Info', buf.toString());
      case 'download':
        final data = service.downloadFile(obj);
        if (data == null) return;
        try {
          showContentDialog(
              context, obj.key, utf8.decode(data, allowMalformed: false));
        } catch (_) {
          showContentDialog(context, obj.key,
              '[Binary data: ${data.length} bytes]');
        }
      case 'copy':
        showInputDialog(context, 'Copy To', 'New key',
            (k) => service.copyFile(obj, k),
            initialValue: displayName(obj));
      case 'move':
        showInputDialog(context, 'Move / Rename', 'New key',
            (k) => service.moveFile(obj, k),
            initialValue: displayName(obj));
      case 'share':
        final token = service.shareObject(obj);
        if (token != null) {
          showContentDialog(context, 'Shared Access Grant', token);
        }
      case 'delete':
        final label = obj.isPrefix
            ? 'prefix "${obj.key}"'
            : 'file "${displayName(obj)}"';
        showConfirmDialog(
            context, 'Delete', 'Delete $label?', () => service.deleteFile(obj));
    }
  }
}
