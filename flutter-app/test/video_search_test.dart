import 'package:flutter/material.dart';
import 'package:medcin_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/core/search/video_search.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/domain/models/video.dart';
import 'package:medcin_app/presentation/widgets/video_search.dart';

Video _video({
  required int id,
  required String title,
  String? description,
  String? category,
  String? ageRange,
}) {
  return Video(
    id: id,
    title: title,
    description: description,
    category: category,
    ageRange: ageRange,
    visibility: 'public',
  );
}

void main() {
  final videos = [
    _video(
      id: 1,
      title: 'Fièvre chez le nourrisson',
      description: 'Reconnaître les signes et quand consulter.',
      category: 'Santé',
      ageRange: '0-1 an',
    ),
    _video(
      id: 2,
      title: 'Sommeil de l’enfant',
      description: 'Rituels du soir et besoins de sommeil.',
      category: 'Bien-être',
      ageRange: '1-5 ans',
    ),
    _video(
      id: 3,
      title: 'Alimentation et fièvre',
      description: 'Que proposer à boire pendant un épisode fébrile.',
      category: 'Nutrition',
      ageRange: '2-8 ans',
    ),
  ];

  test('normalizes accents and punctuation', () {
    expect(normalizeVideoSearch('Fièvre, 0-3 ans !'), 'fievre 0 3 ans');
  });

  test('empty query keeps every video in server order', () {
    final result = searchVideos(videos, '   ');
    expect(result.map((v) => v.id), [1, 2, 3]);
  });

  test('matches accents and ranks a title that starts with the query first',
      () {
    final result = searchVideos(videos, 'fievre');
    expect(result.map((v) => v.id), [1, 3]);
  });

  test('requires every word of the query (AND semantics)', () {
    final result = searchVideos(videos, 'fievre nutrition');
    expect(result.map((v) => v.id), [3]);
  });

  test('searches age range and description too', () {
    expect(searchVideos(videos, '5 ans').map((v) => v.id), [2]);
    expect(searchVideos(videos, 'consulter').map((v) => v.id), [1]);
  });

  testWidgets('video search field lets the user type and clear the query',
      (tester) async {
    final controller = TextEditingController();
    var query = '';
    await tester.pumpWidget(MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                VideoSearchField(
                  controller: controller,
                  onChanged: (value) => setState(() => query = value),
                  onClear: () {
                    controller.clear();
                    setState(() => query = '');
                  },
                ),
                Text('query:$query'),
              ],
            ),
          ),
        ),
      ),
    ));

    expect(find.textContaining('Rechercher une vidéo'), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsNothing);

    await tester.enterText(find.byType(TextField), 'sommeil');
    await tester.pump();
    expect(find.text('query:sommeil'), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(find.text('query:'), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsNothing);
  });

  testWidgets('empty state shows the query message and reset action',
      (tester) async {
    var cleared = false;
    await tester.pumpWidget(MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: Scaffold(
        body: VideoSearchEmptyState(
          title: 'Aucune vidéo trouvée',
          message: 'Aucune vidéo ne correspond à « test ».',
          actionLabel: 'Effacer la recherche',
          onAction: () => cleared = true,
        ),
      ),
    ));

    expect(find.text('Aucune vidéo trouvée'), findsOneWidget);
    expect(find.textContaining('« test »'), findsOneWidget);
    await tester.tap(find.text('Effacer la recherche'));
    expect(cleared, isTrue);
  });
}
