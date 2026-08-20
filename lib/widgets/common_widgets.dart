import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Equivalent of <Badge value={...}/> in UI.jsx
class StatusBadge extends StatelessWidget {
  final String value;
  const StatusBadge({super.key, required this.value});

  String get _label {
    final normalized = value.replaceAll('_', ' ').trim();
    if (normalized.isEmpty) return '';
    return normalized
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final color = statusColor(value) != Colors.grey ? statusColor(value) : riskColor(value);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}

/// Equivalent of <Loader/>
class LoaderWidget extends StatelessWidget {
  const LoaderWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Loading secure hiring data…'),
          ],
        ),
      ),
    );
  }
}

/// Equivalent of <Empty text=.../>
class EmptyWidget extends StatelessWidget {
  final String text;
  const EmptyWidget({super.key, this.text = 'No records found'});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(child: Text(text, style: const TextStyle(color: Colors.grey))),
    );
  }
}

/// Equivalent of <PageTitle title subtitle action/>
class PageTitleBar extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? action;
  const PageTitleBar({super.key, required this.title, required this.subtitle, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// Simple error-state panel with a retry button, used across list/detail
/// screens whenever an API call fails.
class ErrorRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorRetry({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 40),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onRetry, child: const Text('Try Again')),
          ],
        ),
      ),
    );
  }
}
