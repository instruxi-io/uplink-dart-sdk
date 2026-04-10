import 'package:flutter/material.dart';

import '../services/storj_service.dart';
import '../widgets/bucket_sidebar.dart';
import '../widgets/detail_panel.dart';
import '../widgets/file_area.dart';
import '../widgets/log_bar.dart';
import '../widgets/top_bar.dart';

class BrowserScreen extends StatelessWidget {
  const BrowserScreen({
    super.key,
    required this.service,
    required this.logController,
  });

  final StorjService service;
  final ScrollController logController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TopBar(service: service),
        Expanded(
          child: Row(
            children: [
              BucketSidebar(service: service),
              const VerticalDivider(width: 1),
              Expanded(child: FileArea(service: service)),
              if (service.selectedObject != null) ...[
                const VerticalDivider(width: 1),
                DetailPanel(
                  service: service,
                  object: service.selectedObject!,
                ),
              ],
            ],
          ),
        ),
        LogBar(logs: service.logs, controller: logController),
      ],
    );
  }
}
