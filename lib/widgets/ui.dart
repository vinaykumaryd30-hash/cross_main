import 'dart:convert';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Status/risk pill, mirrors <Badge value=.../> from UI.jsx
class StatusBadge extends StatelessWidget {
  final String? value;
  const StatusBadge({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    final text = (value ?? '').isEmpty ? '—' : value!;
    Color color;
    final upper = text.toUpperCase();
    if (upper.contains('LOW') || upper == 'VERIFIED' || upper == 'HIRED' || upper == 'MATCH' || upper == 'ACTIVE') {
      color = AppColors.success;
    } else if (upper.contains('MEDIUM') || upper == 'PENDING') {
      color = AppColors.warning;
    } else if (upper.contains('HIGH') || upper == 'FAILED' || upper == 'MISMATCH' || upper.contains('NOT HIRED')) {
      color = AppColors.danger;
    } else {
      color = AppColors.textMuted;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 11, letterSpacing: 0.3),
      ),
    );
  }
}

class AppLoader extends StatelessWidget {
  final String text;
  const AppLoader({super.key, this.text = 'Loading Secure Hiring Data…'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.primary),
            const SizedBox(height: 16),
            Text(text, style: const TextStyle(color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String text;
  const EmptyState({super.key, this.text = 'No Records Found'});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Text(text, style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
      ),
    );
  }
}

/// Screen header, mirrors <PageTitle/>
class PageTitleHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  const PageTitleHeader({super.key, required this.title, this.subtitle, this.action});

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
                Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navyDark)),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
                ],
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// Renders a base64 data-url image (as produced by candidate photo/document
/// upload, matching the React app's FileReader.readAsDataURL approach) or a
/// fallback initial avatar.
class DataUrlAvatar extends StatelessWidget {
  final String? dataUrl;
  final String fallbackText;
  final double size;
  const DataUrlAvatar({super.key, required this.dataUrl, required this.fallbackText, this.size = 44});

  @override
  Widget build(BuildContext context) {
    if (dataUrl != null && dataUrl!.startsWith('data:image')) {
      try {
        final base64Str = dataUrl!.split(',').last;
        final bytes = base64Decode(base64Str);
        return ClipRRect(
          borderRadius: BorderRadius.circular(size / 2),
          child: Image.memory(bytes, width: size, height: size, fit: BoxFit.cover),
        );
      } catch (_) {}
    }
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.primary.withOpacity(0.12),
      child: Text(
        fallbackText.isNotEmpty ? fallbackText[0].toUpperCase() : '?',
        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const SectionCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(padding: padding, child: child),
    );
  }
}
