import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/storj_service.dart';

void showInputDialog(
  BuildContext context,
  String title,
  String label,
  void Function(String) onOk, {
  String initialValue = '',
}) {
  final controller = TextEditingController(text: initialValue);
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        decoration:
            InputDecoration(labelText: label, border: const OutlineInputBorder()),
        autofocus: true,
        onSubmitted: (v) {
          Navigator.of(ctx).pop();
          onOk(v.trim());
        },
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            Navigator.of(ctx).pop();
            onOk(controller.text.trim());
          },
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

void showConfirmDialog(
  BuildContext context,
  String title,
  String message,
  VoidCallback onOk,
) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            Navigator.of(ctx).pop();
            onOk();
          },
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}

void showContentDialog(BuildContext context, String title, String content) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title, style: const TextStyle(fontSize: 14)),
      content: SizedBox(
        width: 500,
        height: 350,
        child: SingleChildScrollView(
          child: SelectableText(
            content,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: content));
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Copied to clipboard')));
          },
          child: const Text('Copy'),
        ),
        FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close')),
      ],
    ),
  );
}

void showUploadDialog(BuildContext context, StorjService service) {
  final nameController = TextEditingController();
  final contentController = TextEditingController();
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Upload File'),
      content: SizedBox(
        width: 450,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                  labelText: 'File name (e.g. notes.txt)',
                  border: OutlineInputBorder()),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contentController,
              decoration: const InputDecoration(
                  labelText: 'File content',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true),
              maxLines: 8,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            Navigator.of(ctx).pop();
            service.uploadFile(
              nameController.text.trim(),
              contentController.text,
            );
          },
          child: const Text('Upload'),
        ),
      ],
    ),
  );
}
