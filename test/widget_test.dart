import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gk_mobiles/features/app/presentation/shop_app.dart';
import 'package:gk_mobiles/features/ledger/application/shop_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
  });

  testWidgets('shows dashboard and changes interface language', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          shopControllerProvider.overrideWith(_FakeShopController.new),
          preferencesProvider.overrideWithValue(preferences),
        ],
        child: const ShopApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Today's overview"), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('முகப்பு'));
    await tester.pumpAndSettle();

    expect(find.text('இன்றைய கணக்கு'), findsOneWidget);
    expect(preferences.getString('language'), 'ta');
  });
}

class _FakeShopController extends ShopController {
  @override
  Future<ShopState> build() async => const ShopState([]);
}
