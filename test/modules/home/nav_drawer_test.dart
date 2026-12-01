import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskwarrior/app/modules/home/controllers/home_controller.dart';
import 'package:taskwarrior/app/modules/home/views/nav_drawer.dart';
import 'package:taskwarrior/app/routes/app_pages.dart';
import 'package:taskwarrior/app/utils/language/supported_language.dart';
import 'package:taskwarrior/app/utils/themes/light_theme.dart';

class FakeHomeController extends Fake implements HomeController {
  @override
  final Rx<SupportedLanguage> selectedLanguage = SupportedLanguage.english.obs;
  @override
  final RxBool taskchampion = false.obs;
  @override
  final RxBool taskReplica = false.obs;
  @override
  final RxBool syncOnStart = false.obs;
  @override
  final RxBool syncOnTaskCreate = false.obs;
  @override
  final RxBool delaytask = false.obs;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(Get.reset);

  const destinations = {
    'Profile': Routes.PROFILE,
    'Statistics': Routes.REPORTS,
    'About': Routes.ABOUT,
    'Settings': Routes.SETTINGS,
  };

  destinations.forEach((label, route) {
    testWidgets('drawer is closed after opening $label and going back',
        (tester) async {
      // The test font is wider than the app's and overflows the drawer rows.
      tester.platformDispatcher.textScaleFactorTestValue = 0.8;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final scaffoldKey = GlobalKey<ScaffoldState>();
      await tester.pumpWidget(GetMaterialApp(
        theme: lightTheme,
        initialRoute: '/',
        getPages: [
          GetPage(
            name: '/',
            page: () => Scaffold(
              key: scaffoldKey,
              drawer: NavDrawer(homeController: FakeHomeController()),
            ),
          ),
          for (final name in destinations.values)
            GetPage(name: name, page: () => Scaffold(body: Text(name))),
        ],
      ));

      scaffoldKey.currentState!.openDrawer();
      await tester.pumpAndSettle();
      expect(scaffoldKey.currentState!.isDrawerOpen, isTrue);

      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text(route), findsOneWidget);

      Get.back();
      await tester.pumpAndSettle();
      expect(find.text(route), findsNothing);
      expect(scaffoldKey.currentState!.isDrawerOpen, isFalse);
    });
  });
}
