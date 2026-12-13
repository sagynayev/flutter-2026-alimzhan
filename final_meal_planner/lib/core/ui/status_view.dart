import 'package:material_ui/material_ui.dart';

import '../api/api_exception.dart';
import 'api_error_text.dart';

class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    this.loading = false,
    this.error,
    required this.emptyText,
    required this.actionText,
    required this.onAction,
  });
  final bool loading;
  final ApiException? error;
  final String emptyText;
  final String actionText;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    final failure = error;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              failure == null ? Icons.inbox_outlined : Icons.cloud_off,
              size: 36,
            ),
            const SizedBox(height: 12),
            Text(
              failure == null ? emptyText : apiErrorText(failure),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: onAction,
              child: Text(failure == null ? actionText : 'Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
