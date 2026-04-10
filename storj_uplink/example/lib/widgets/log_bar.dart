import 'package:flutter/material.dart';

class LogBar extends StatelessWidget {
  const LogBar({super.key, required this.logs, required this.controller});

  final List<String> logs;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      color: Colors.black,
      padding: const EdgeInsets.all(6),
      child: ListView.builder(
        controller: controller,
        itemCount: logs.length,
        itemBuilder: (_, i) {
          final log = logs[i];
          return Text(
            log,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color:
                  log.contains('ERROR') ? Colors.red[300] : Colors.green[300],
            ),
          );
        },
      ),
    );
  }
}
