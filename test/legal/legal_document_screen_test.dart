import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scene_split/core/l10n/l10n_extensions.dart';
import 'package:scene_split/core/theme/app_theme.dart';
import 'package:scene_split/features/legal/legal_document_screen.dart';
import 'package:scene_split/features/legal/legal_document_type.dart';

void main() {
  // Guards the legacy ThemeData bridge for flutter_markdown_plus.
  for (final type in LegalDocumentType.values) {
    {
      testWidgets('legal screen builds: ${type.name}', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('en'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: LegalDocumentScreen(type: type),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(Markdown), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
