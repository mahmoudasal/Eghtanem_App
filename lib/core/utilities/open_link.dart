import 'package:eghtanem_app/core/utilities/logger.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [url] in the external app that handles it (YouTube or the browser).
/// Tells the user in Arabic when nothing can open it.
Future<void> openExternalLink(BuildContext context, String url) async {
  var opened = false;
  try {
    opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } catch (e, st) {
    AppLogger.e('Failed to open $url', e, st);
  }
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تعذّر فتح الدرس. تأكّد من وجود متصفح أو تطبيق يوتيوب.'),
      ),
    );
  }
}
