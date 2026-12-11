import 'package:flutter/material.dart';
import 'package:medcin_app/data/legal_defaults.dart';
import 'package:medcin_app/presentation/widgets/legal_document_screen.dart';

/// Privacy policy. The text is edited from the doctor's dashboard
/// (Admin → Textes légaux); this screen shows the bundled copy until then.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalDocumentScreen(document: LegalDefaults.privacy);
  }
}
