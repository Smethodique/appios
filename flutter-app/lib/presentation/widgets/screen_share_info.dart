import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medcin_app/config/api_config.dart';

/// Explains how the doctor can share her screen during a live.
///
/// Screen sharing is impossible inside a mobile WebView (the browsers
/// embedded in phones do not expose `getDisplayMedia`), so the room is
/// shared from a computer where Daily shows its own "Share screen" button.
class ScreenShareInfo {
  ScreenShareInfo._();

  /// Doctor panel address, derived from the API host.
  static String get adminUrl {
    try {
      final uri = Uri.parse(ApiConfig.baseUrl);
      final host = uri.host.isEmpty ? 'app.drimaneelmakhloufi.com' : uri.host;
      return '${uri.scheme}://$host/admin/lives';
    } catch (_) {
      return 'https://app.drimaneelmakhloufi.com/admin/lives';
    }
  }

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF131A2E),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => _ScreenShareSheet(adminUrl: adminUrl),
    );
  }
}

class _ScreenShareSheet extends StatelessWidget {
  const _ScreenShareSheet({required this.adminUrl});

  final String adminUrl;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.screen_share_rounded,
                color: Color(0xFFBD7F66), size: 26),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('Partager ton écran',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800)),
            ),
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close_rounded, color: Colors.white54),
            ),
          ]),
          const SizedBox(height: 8),
          const Text(
            'Pendant un live, seul le docteur peut partager son écran.\n\n'
            'Le partage n\'est pas possible depuis l\'application du téléphone : '
            'les navigateurs intégrés aux mobiles ne savent pas capturer l\'écran. '
            'Ouvre le live sur ton ordinateur, le bouton « Share screen » apparaît '
            'dans la salle et les parents voient ton écran dans l\'app.',
            style:
                TextStyle(color: Colors.white70, fontSize: 13.5, height: 1.5),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(children: [
              const Icon(Icons.computer_rounded,
                  color: Color(0xFF60A5FA), size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(adminUrl,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 12.5, height: 1.35)),
              ),
              TextButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: adminUrl));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content:
                          Text('Adresse copiée — ouvre-la sur ton ordinateur.'),
                      behavior: SnackBarBehavior.floating,
                    ));
                  }
                },
                child: const Text('Copier',
                    style: TextStyle(
                        color: Color(0xFFBD7F66), fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          const Text(
            'Les parents ne voient pas ce bouton : ils ne peuvent que regarder.',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFBD7F66),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Compris',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}
