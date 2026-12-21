import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

enum UrlLauncherType { phone, url, email, whatsapp }

Future<void> launchAppUrl({required UrlLauncherType type, required String value, LaunchMode mode = LaunchMode.platformDefault}) async {
  try {
    if (type == UrlLauncherType.whatsapp ||
        value.contains('wa.me') ||
        value.contains('whatsapp://') ||
        value.contains('api.whatsapp.com')) {
      // Extract clean phone number
      String phone = value.replaceAll(RegExp(r'[^0-9]'), '');
      if (phone.startsWith('0') && phone.length == 11) {
        phone = '88$phone';
      }

      final nativeWhatsAppUri = Uri.parse("whatsapp://send?phone=$phone");
      final webWhatsAppUri = Uri.parse("https://wa.me/$phone");

      // 1. First try native WhatsApp app URI
      if (await canLaunchUrl(nativeWhatsAppUri)) {
        final launched = await launchUrl(nativeWhatsAppUri, mode: LaunchMode.externalApplication);
        if (launched) return;
      }

      // 2. Try web link with externalApplication mode (Android forwards to WhatsApp if installed, or browser)
      if (await canLaunchUrl(webWhatsAppUri)) {
        final launched = await launchUrl(webWhatsAppUri, mode: LaunchMode.externalApplication);
        if (launched) return;
      }

      // 3. Fallback: direct launch in external application
      await launchUrl(webWhatsAppUri, mode: LaunchMode.externalApplication);
      return;
    }

    Uri uri;
    LaunchMode launchMode = mode;

    switch (type) {
      case UrlLauncherType.url:
        uri = Uri.parse(value.startsWith('http') ? value : 'https://$value');
        launchMode = LaunchMode.externalApplication;
        break;
      case UrlLauncherType.phone:
        uri = Uri(scheme: 'tel', path: value);
        break;
      case UrlLauncherType.email:
        uri = Uri(scheme: 'mailto', path: value);
        break;
      case UrlLauncherType.whatsapp:
        return;
    }

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: launchMode);
    } else {
      // Fallback: direct launch
      await launchUrl(uri, mode: launchMode);
    }
  } catch (e) {
    debugPrint('Could not launch url ($value): $e');
  }
}
