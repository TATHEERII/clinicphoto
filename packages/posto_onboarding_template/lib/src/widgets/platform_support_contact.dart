import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/localization/app_localization.dart';
import '../core/platform_detector.dart';
import '../utils/haptic_helper.dart';

class PlatformSupportContact extends StatelessWidget {
  final String? onMobile;
  final String? onDesktop;
  final String? onWeb;

  const PlatformSupportContact({
    super.key,
    this.onMobile,
    this.onDesktop,
    this.onWeb,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    String? contactUrl;
    if (PlatformDetector.isMobile && onMobile != null) {
      contactUrl = onMobile;
    } else if ((PlatformDetector.isDesktop || PlatformDetector.isWeb) &&
        onDesktop != null) {
      contactUrl = onDesktop;
    } else if (onMobile != null) {
      contactUrl = onMobile;
    } else if (onDesktop != null) {
      contactUrl = onDesktop;
    } else {
      contactUrl = onWeb;
    }

    return Semantics(
      button: true,
      label: l10n.get('need_help'),
      child: InkWell(
        onTap: () {
          if (contactUrl == null) return;
          HapticHelper.selectionClick();
          if (!context.mounted) return;
          launchUrl(Uri.parse(contactUrl));
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text(
            l10n.get('need_help'),
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
          ),
        ),
      ),
    );
  }
}
