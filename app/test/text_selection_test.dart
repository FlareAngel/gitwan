// Regression: the actual app root must bridge legacy Material widgets and
// their selection overlays. Tests use local-only routes; no API key/network.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gitwan/app_router.dart';
import 'package:gitwan/core/providers/app_providers.dart';
import 'package:gitwan/main.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final markdown in [true, false]) {
    testWidgets(
      markdown
          ? 'README long press opens Copy toolbar and writes clipboard'
          : 'Detail SelectableText long press opens Copy toolbar and writes clipboard',
      (tester) async {
        SharedPreferences.setMockInitialValues({'onboarding_seen': true});
        final prefs = await SharedPreferences.getInstance();
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        String? clipboard;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            final args = call.arguments as Map;
            clipboard = args['text'] as String?;
          } else if (call.method == 'Clipboard.getData') {
            return {'text': clipboard};
          } else if (call.method == 'Clipboard.hasStrings') {
            return {'value': clipboard?.isNotEmpty ?? false};
          }
          return null;
        });
        addTearDown(() =>
            messenger.setMockMethodCallHandler(SystemChannels.platform, null));

        const word = 'Copyprobe';
        final router = GoRouter(
          initialLocation: '/',
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 180,
                    child: markdown
                        ? const MarkdownBody(data: word, selectable: true)
                        : const SelectableText(word),
                  ),
                ),
              ),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appRouterProvider.overrideWithValue(router),
          ],
          child: const GitWanApp(),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final editable = find.byWidgetPredicate(
          (widget) => widget is EditableText && widget.controller.text == word,
        );
        expect(editable, findsOneWidget);
        // Tap inside the word, not at the centre of the full-width paragraph.
        final origin = tester.getTopLeft(editable);
        final height = tester.getSize(editable).height;
        await tester.longPressAt(origin + Offset(12, height / 2));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);
        final copy = find.text('Copy');
        expect(copy, findsOneWidget);
        await tester.tap(copy);
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(clipboard, word);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  }
}
