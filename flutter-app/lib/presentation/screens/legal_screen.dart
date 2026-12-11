import 'package:flutter/material.dart';
import 'package:medcin_app/data/legal_defaults.dart';
import 'package:medcin_app/presentation/widgets/legal_document_screen.dart';

/// The legal documents reachable from the login screen.
/// Privacy keeps its own screen (`PrivacyPolicyScreen`), which the register
/// form already links to; it is not duplicated here.
enum LegalDoc { terms }

class LegalScreen extends StatelessWidget {
  final LegalDoc doc;

  const LegalScreen({super.key, required this.doc});

  @override
  Widget build(BuildContext context) {
    assert(doc == LegalDoc.terms);
    // The text is edited from the doctor's dashboard (Admin → Textes légaux).
    return const LegalDocumentScreen(document: LegalDefaults.terms);
  }
}
