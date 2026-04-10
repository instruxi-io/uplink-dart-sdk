import 'package:flutter/material.dart';

import 'screens/browser_screen.dart';
import 'screens/login_screen.dart';
import 'services/storj_service.dart';

void main() {
  runApp(const StorjExampleApp());
}

class StorjExampleApp extends StatelessWidget {
  const StorjExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Storj File Browser',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: const StorjBrowser(),
    );
  }
}

class StorjBrowser extends StatefulWidget {
  const StorjBrowser({super.key});

  @override
  State<StorjBrowser> createState() => _StorjBrowserState();
}

class _StorjBrowserState extends State<StorjBrowser> {
  final _accessGrantController = TextEditingController();
  final _logController = ScrollController();
  final _service = StorjService();

  @override
  void initState() {
    super.initState();
    _service.addListener(_onServiceChanged);
  }

  void _onServiceChanged() {
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_logController.hasClients) {
        _logController.animateTo(
          _logController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _service
      ..removeListener(_onServiceChanged)
      ..dispose();
    _accessGrantController.dispose();
    _logController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _service.isConnected
          ? BrowserScreen(service: _service, logController: _logController)
          : LoginScreen(
              service: _service,
              accessGrantController: _accessGrantController,
            ),
    );
  }
}
