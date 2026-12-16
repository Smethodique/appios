import 'dart:async';

import 'package:flutter/material.dart';
// Nassreddin — payment confirmation screen.
import 'package:medcin_app/presentation/screens/payment_success_screen.dart';
// Nassreddin — doctor presence on the cards.
import 'package:medcin_app/presentation/widgets/doctor_card.dart';
import 'package:medcin_app/presentation/widgets/dome_header.dart';
// Nassreddin — payment mark under the sign-up (paid) button.
import 'package:medcin_app/presentation/widgets/pay_mark.dart';
import 'package:medcin_app/presentation/widgets/primary_button.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/config/api_config.dart';
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/data/services/document_viewer.dart';
import 'package:medcin_app/data/services/payment_service.dart';
import 'package:medcin_app/data/services/workshop_service.dart';
import 'package:medcin_app/domain/models/live_credits.dart';
import 'package:medcin_app/presentation/widgets/live_credit_pill.dart';
import 'package:medcin_app/presentation/screens/doctor/room_webview.dart';
import 'package:medcin_app/presentation/screens/subscription_screen.dart';
import 'package:url_launcher/url_launcher.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

const Color kWsGreen = AppColors.sage;
const Color kWsWhite = AppColors.surface;

class ParentWorkshopsScreen extends StatefulWidget {
  const ParentWorkshopsScreen({super.key});

  @override
  State<ParentWorkshopsScreen> createState() => _ParentWorkshopsScreenState();
}

class _ParentWorkshopsScreenState extends State<ParentWorkshopsScreen> {
  List<WorkshopItem> _workshops = [];
  LiveCredits? _credits;
  bool _loading = true;
  String? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(ApiService.pollInterval(), (_) {
      if (ApiService.isAppActive) _load(silent: true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent && mounted) setState(() => _loading = true);
    try {
      final catalog = await WorkshopService.fetchCatalog();
      if (mounted) {
        setState(() {
          _workshops = catalog.workshops;
          _credits = catalog.credits ?? _credits;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _purchase(WorkshopItem workshop) async {
    try {
      final url = await WorkshopService.purchase(workshop.id);
      if (!mounted) return;
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!mounted) return;
      if (!launched) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Impossible d’ouvrir la page de paiement.')),
        );
        return;
      }
      final reference = PaymentService.referenceFromUrl(url);
      if (reference != null) {
        unawaited(
            PaymentService.waitUntilFinished(reference).then((status) async {
          if (!mounted) return;
          if (status == 'paid') {
            // Nassreddin — full-screen confirmation instead of a snackbar.
            await PaymentSuccessScreen.show(context,
                title: 'Inscription confirmée',
                message:
                    'Bienvenue à l’atelier ! Vous serez prévenu dès que le médecin lancera la session.');
          }
          await _load();
        }));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Paiement impossible : $e')),
        );
      }
    }
  }

  Future<void> _join(WorkshopItem workshop) async {
    try {
      final url = await WorkshopService.join(workshop.id);
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => RoomWebviewScreen(
          url: url,
          title: workshop.title,
          isOwner: false,
          viewOnly: false,
        ),
      ));
      await _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'live_credits_exhausted') {
        _showCreditsExhausted(e.message);
        await _load(silent: true);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Impossible de rejoindre (${e.statusCode} : ${e.message})')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impossible de rejoindre ($e)')),
        );
      }
    }
  }

  void _showCreditsExhausted(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Plus de lives ce mois-ci'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const SubscriptionScreen()));
            },
            child: const Text('Voir les offres'),
          ),
        ],
      ),
    );
  }

  Future<void> _openMaterial(WorkshopMaterial material) async {
    try {
      final filename = _materialFilename(material);
      await DocumentViewer.openFromEndpoint(
        '${ApiConfig.workshopsEndpoint}/materials/${material.id}',
        filename,
        material.mime ?? '',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ouverture impossible : $e')),
        );
      }
    }
  }

  String _materialFilename(WorkshopMaterial material) {
    var name = material.title
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .trim()
        .replaceAll(RegExp(r'\s+'), '_');
    if (name.isEmpty) name = 'document';

    final extension =
        _extensionFromName(name) ?? _extensionFromMime(material.mime);
    if (extension != null && !name.toLowerCase().endsWith(extension)) {
      name += extension;
    }
    return name;
  }

  String? _extensionFromName(String name) {
    final index = name.lastIndexOf('.');
    if (index <= 0 || index == name.length - 1) return null;
    final ext = name.substring(index).toLowerCase();
    return ext.length <= 6 ? ext : null;
  }

  String? _extensionFromMime(String? mime) {
    final value = (mime ?? '').toLowerCase().split(';').first.trim();
    switch (value) {
      case 'application/pdf':
        return '.pdf';
      case 'image/jpeg':
        return '.jpg';
      case 'image/png':
        return '.png';
      case 'image/webp':
        return '.webp';
      case 'text/plain':
        return '.txt';
      case 'application/msword':
        return '.doc';
      case 'application/vnd.openxmlformats-officedocument.wordprocessingml.document':
        return '.docx';
      case 'application/vnd.ms-excel':
        return '.xls';
      case 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet':
        return '.xlsx';
      case 'application/vnd.ms-powerpoint':
        return '.ppt';
      case 'application/vnd.openxmlformats-officedocument.presentationml.presentation':
        return '.pptx';
      default:
        return null;
    }
  }

  void _showWaiting(WorkshopItem workshop) {
    final when = _formatTime(workshop.scheduledAt);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(when.isEmpty
            ? 'En attente du médecin. Vous serez notifié dès qu’il lancera l’atelier.'
            : 'En attente du médecin. Début prévu $when — notification à son arrivée.'),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date à annoncer';
    final local = date.toLocal();
    return '${local.day}/${local.month}/${local.year} · ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  String _formatTime(DateTime? date) {
    if (date == null) return '';
    final local = date.toLocal();
    return 'à ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: CustomScrollView(
        slivers: [
          // Nassreddin — shared dome header instead of the sage block (owner:
          // old-style screens aligned, 2026-11-28).
          const SliverToBoxAdapter(
            child: DomeHeader(
              title: 'Ateliers thématiques',
              subtitle: 'Sessions en direct animées par votre médecin',
              showBack: true,
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: kWsGreen))
                  : _error != null
                      ? Text(_error!, style: const TextStyle(color: kWsGreen))
                      : _workshops.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 40),
                              child: Center(
                                child: Text(
                                    'Aucun atelier annoncé pour le moment.',
                                    style: TextStyle(color: kWsGreen)),
                              ),
                            )
                          : Column(
                              children: [
                                if (_credits != null && _credits!.isPaid)
                                  LiveCreditPill(
                                    credits: _credits!,
                                    margin: const EdgeInsets.only(bottom: 16),
                                  ),
                                ..._workshops.map((w) => _workshopCard(w)),
                              ],
                            ),
            ),
          ),
        ],
      ),
    );
  }

  // Nassreddin — the backend sends the bare name; prefix "Dr" when missing.
  String _doctorLabel(String? name) {
    final n = (name ?? '').trim();
    if (n.isEmpty) return 'Animé par Dr Imane El Makhloufi';
    return n.toLowerCase().startsWith('dr')
        ? 'Animé par $n'
        : 'Animé par Dr $n';
  }

  Widget _workshopCard(WorkshopItem workshop) {
    const endedColor = AppColors.amber;
    const ink = AppColors.textPrimary;
    const muted = AppColors.textSecondary;
    const cream = AppColors.canvas;

    final ended = workshop.status == 'ended';
    final accessible = workshop.accessible || workshop.enrolled;
    final waitingDoctor =
        accessible && workshop.doctorStartedAt == null && !ended;
    final live = workshop.doctorStartedAt != null || workshop.status == 'live';

    final statusColor = ended
        ? endedColor
        : waitingDoctor
            ? AppColors.forest
            : kWsGreen;
    final statusLabel = ended
        ? 'TERMINÉ'
        : workshop.creditUsed
            ? '1 LIVE UTILISÉ'
            : accessible && !workshop.purchased
                ? 'INCLUS · 1 LIVE'
                : waitingDoctor
                    ? 'EN ATTENTE DU MÉDECIN'
                    : live
                        ? 'EN DIRECT'
                        : workshop.status.toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ended ? AppColors.canvas : kWsWhite,
        borderRadius: BorderRadius.circular(22),
        border:
            ended ? Border.all(color: endedColor.withValues(alpha: 0.3)) : null,
        boxShadow: [
          BoxShadow(
            color: (ended ? endedColor : kWsGreen).withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nassreddin — who runs it: the doctor's photo and name.
          Row(
            children: [
              const DoctorAvatar(size: 30),
              const SizedBox(width: 8),
              Expanded(
                child: Text(_doctorLabel(workshop.doctorName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.forest)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workshop.title,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      workshop.purchased
                          ? '${workshop.price.toStringAsFixed(0)} DH'
                          : (workshop.creditUsed || workshop.canUseCredit)
                              ? '${workshop.price.toStringAsFixed(0)} DH · inclus dans ton abonnement'
                              : '${workshop.price.toStringAsFixed(0)} DH',
                      style: const TextStyle(
                          color: kWsGreen,
                          fontSize: 13,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _chip(statusLabel, statusColor),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cream,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded,
                        color: kWsGreen, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('DATE',
                              style: TextStyle(
                                  color: muted,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(_formatDate(workshop.scheduledAt),
                              style: const TextStyle(
                                  color: ink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    _chip('${workshop.durationMinutes} min', kWsGreen),
                  ],
                ),
              ],
            ),
          ),
          if (workshop.description != null &&
              workshop.description!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(workshop.description!,
                style: const TextStyle(color: muted, fontSize: 13)),
          ],
          if (waitingDoctor) ...[
            const SizedBox(height: 12),
            Text(
              'Le médecin lancera l’atelier ${_formatTime(workshop.scheduledAt)}. '
              'Vous recevrez une notification sur votre téléphone dès qu’il sera en direct.',
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ],
          if (workshop.enrolled && workshop.materials.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text('Supports de l’atelier',
                style: TextStyle(
                    color: ink, fontWeight: FontWeight.w800, fontSize: 13)),
            const SizedBox(height: 6),
            ...workshop.materials.map(
              (m) => Material(
                color: kWsWhite,
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading:
                      const Icon(Icons.attach_file_rounded, color: kWsGreen),
                  title: Text(m.title,
                      style: const TextStyle(color: ink, fontSize: 13)),
                  trailing: const Icon(Icons.open_in_new_rounded,
                      color: kWsGreen, size: 18),
                  onTap: () => _openMaterial(m),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: ended
                  ? null
                  : !accessible
                      ? () => _purchase(workshop)
                      : waitingDoctor
                          ? () => _showWaiting(workshop)
                          : () => _join(workshop),
              icon: Icon(ended
                  ? Icons.check_circle_rounded
                  : !accessible
                      ? Icons.lock_open_rounded
                      : waitingDoctor
                          ? Icons.schedule_rounded
                          : Icons.live_tv_rounded),
              label: Text(ended
                  ? 'Atelier terminé'
                  : !accessible
                      ? 'S’inscrire · ${workshop.price.toStringAsFixed(0)} DH'
                      : waitingDoctor
                          ? 'En attente du médecin'
                          : 'Rejoindre l’atelier'),
              style: primaryButtonStyle(
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          // Nassreddin — payment mark only when the button actually pays.
          if (!ended && !accessible) ...[
            const SizedBox(height: 8),
            const PayMark(),
          ],
        ],
      ),
    );
  }

  Widget _chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w800)),
    );
  }
}
