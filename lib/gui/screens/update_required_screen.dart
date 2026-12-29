import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart' show GoogleFonts;
import 'package:url_launcher/url_launcher.dart';

import 'package:beepgo_driver/utils/app_theme.dart';

/// Shown instead of the app when this version is too old to work with the server.
class UpdateRequiredScreen extends StatefulWidget {
  final String downloadUrl;
  final bool isArabic;

  const UpdateRequiredScreen({super.key, required this.downloadUrl, required this.isArabic});

  @override
  State<UpdateRequiredScreen> createState() => _UpdateRequiredScreenState();
}

class _UpdateRequiredScreenState extends State<UpdateRequiredScreen> {
  bool _failed = false;

  Future<void> _openDownload() async {
    bool opened = false;
    try {
      opened = await launchUrl(Uri.parse(widget.downloadUrl), mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (mounted) setState(() => _failed = !opened);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = widget.isArabic;
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppTheme.darkPrimary,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.system_update_rounded, size: 72, color: AppTheme.gold),
                    const SizedBox(height: 24),
                    Text(
                      isArabic ? 'يوجد إصدار جديد من التطبيق' : 'A new version is available',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isArabic
                          ? 'هذا الإصدار لم يعد يعمل. حمّل الإصدار الجديد للمتابعة، وستبقى بياناتك كما هي.'
                          : 'This version no longer works. Download the new one to continue; your data stays as it is.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(fontSize: 14.5, height: 1.6, color: const Color(0xFFCBD5E1)),
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton(
                      onPressed: _openDownload,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.gold,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        textStyle: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      child: Text(isArabic ? 'تحديث الآن' : 'Update now'),
                    ),
                    if (_failed) ...[
                      const SizedBox(height: 14),
                      Text(
                        isArabic ? 'تعذر فتح رابط التحميل، حاول مرة أخرى' : "Couldn't open the download link, please try again",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFFCBD5E1)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
