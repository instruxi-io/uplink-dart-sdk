import 'package:flutter/material.dart';

import '../services/storj_service.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({
    super.key,
    required this.service,
    required this.accessGrantController,
  });

  final StorjService service;
  final TextEditingController accessGrantController;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 480,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud, size: 48),
                const SizedBox(height: 8),
                Text('Storj File Browser',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 24),
                TextField(
                  controller: accessGrantController,
                  decoration: const InputDecoration(
                    labelText: 'Access Grant',
                    hintText: 'Paste your serialized access grant',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.key),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: service.isLoading
                        ? null
                        : () =>
                            service.connect(accessGrantController.text.trim()),
                    icon: service.isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child:
                                CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.login),
                    label: const Text('Connect'),
                  ),
                ),
                if (service.logs.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(service.logs.last,
                      style: TextStyle(
                          color: service.logs.last.contains('ERROR')
                              ? Colors.red[300]
                              : Colors.green[300],
                          fontSize: 12)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
