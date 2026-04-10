import 'package:flutter/material.dart';
import 'package:storj_uplink/storj_uplink.dart';

String displayName(StorjObject obj) {
  final key = obj.key;
  if (obj.isPrefix) {
    final trimmed =
        key.endsWith('/') ? key.substring(0, key.length - 1) : key;
    final lastSlash = trimmed.lastIndexOf('/');
    return lastSlash < 0 ? trimmed : trimmed.substring(lastSlash + 1);
  }
  final lastSlash = key.lastIndexOf('/');
  return lastSlash < 0 ? key : key.substring(lastSlash + 1);
}

String formatSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}

IconData iconForObject(StorjObject obj) {
  if (obj.isPrefix) return Icons.folder;
  final name = obj.key.toLowerCase();
  if (name.endsWith('.jpg') ||
      name.endsWith('.jpeg') ||
      name.endsWith('.png') ||
      name.endsWith('.gif') ||
      name.endsWith('.webp')) {
    return Icons.image;
  }
  if (name.endsWith('.mp4') ||
      name.endsWith('.mov') ||
      name.endsWith('.avi')) {
    return Icons.movie;
  }
  if (name.endsWith('.mp3') ||
      name.endsWith('.wav') ||
      name.endsWith('.flac')) {
    return Icons.audio_file;
  }
  if (name.endsWith('.pdf')) return Icons.picture_as_pdf;
  if (name.endsWith('.zip') ||
      name.endsWith('.tar') ||
      name.endsWith('.gz')) {
    return Icons.archive;
  }
  if (name.endsWith('.json') ||
      name.endsWith('.xml') ||
      name.endsWith('.yaml')) {
    return Icons.data_object;
  }
  if (name.endsWith('.txt') ||
      name.endsWith('.md') ||
      name.endsWith('.log')) {
    return Icons.description;
  }
  return Icons.insert_drive_file;
}
