import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/approval_certificate_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/pilot_location_repository.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/data/public_catalog_repository.dart';
import 'package:digital_heritage_app/features/admin/admin_widgets.dart';
import 'package:digital_heritage_app/features/discovery/public_catalog_screen.dart';
import 'package:digital_heritage_app/features/shared/app_chrome.dart';
import 'package:digital_heritage_app/features/shared/reference_icon.dart';
import 'package:digital_heritage_app/features/workspace/approval_certificate_panel.dart';
import 'package:digital_heritage_app/features/workspace/home_area_picker.dart';
import 'package:digital_heritage_app/l10n/generated/app_localizations.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'connected_review_test_support.dart';
import 'contribution_test_support.dart';
import 'golden_test_support.dart';
import 'localized_test_support.dart';

const recordId = '40000000-0000-4000-8000-000000000001';
const certificateId = '50000000-0000-4000-8000-000000000001';
Map<String, dynamic> publicRecord({
  String category = 'PLACE',
  String id = recordId,
  String title = 'Published citizen heritage',
}) => {
  'id': id,
  'category': category,
  'placeType': category == 'PLACE' ? 'HERITAGE' : null,
  'title': title,
  'titleBangla': 'প্রকাশিত নাগরিক ঐতিহ্য',
  'description': 'Approved public description',
  'history': 'Approved public history',
  'visitingHours': '',
  'conditions': '',
  'etiquette': '',
  'publishedAt': '2026-12-01T00:00:00Z',
  'publication': 'PUBLISHED',
  'verification': 'ADMIN_APPROVED_NOT_OFFICIALLY_VERIFIED',
  'location': {
    'upazilaId': upazilaId,
    'upazilaEn': 'Jaintiapur',
    'upazilaBn': 'জৈন্তাপুর',
    'districtEn': 'Sylhet',
    'districtBn': 'সিলেট',
    'divisionEn': 'Sylhet',
    'divisionBn': 'সিলেট',
  },
};
final pdfBytes = Uint8List.fromList(
  utf8.encode('%PDF-1.7\nClient download fixture\n%%EOF'),
);
Map<String, dynamic> certificate(String state) => {
  'id': certificateId,
  'recordId': recordId,
  'state': state,
  'approvedAt': '2026-12-01T00:00:00Z',
  'bucket': 'approval-certificates',
  'path': state == 'READY' ? '$submissionId/$certificateId.pdf' : null,
  'bytes': state == 'READY' ? pdfBytes.length : null,
  'sha256': state == 'READY' ? sha256.convert(pdfBytes).toString() : null,
};

class _PublicRpc {
  List<Map<String, dynamic>> rows = [publicRecord()];
  final calls = <Map<String, dynamic>>[];
  bool fail = false, failLaterPages = false;
  Future<void>? laterPageGate;
  Future<Object?> call(String name, Map<String, dynamic> params) async {
    calls.add({'name': name, ...params});
    if (fail) throw StateError('Transport unavailable');
    if (name == 'read_public_catalog_record') {
      return rows.singleWhere((r) => r['id'] == params['p_id']);
    }
    final filtered = rows
        .where(
          (r) =>
              (params['p_category'] == null ||
                  r['category'] == params['p_category']) &&
              (params['p_upazila_id'] == null ||
                  (r['location'] as Map)['upazilaId'] ==
                      params['p_upazila_id']) &&
              '${r['title']} ${r['titleBangla']}'.toLowerCase().contains(
                (params['p_search'] as String).toLowerCase(),
              ),
        )
        .toList();
    final offset = params['p_before_id'] == null
        ? 0
        : filtered.indexWhere((r) => r['id'] == params['p_before_id']) + 1;
    final page = {
      'items': filtered.skip(offset).take(20).toList(),
      'total': filtered.length,
    };
    if (params['p_before_id'] != null) {
      if (failLaterPages) throw StateError('Unable to load the next page');
      await laterPageGate;
    }
    return page;
  }
}

class _PublishingReview extends ReviewTestGateway {
  _PublishingReview(this.catalog);
  final _PublicRpc catalog;
  @override
  Future<Object?> rpc(String name, Map<String, dynamic> params) async {
    final result = await super.rpc(name, params);
    if (name == 'transition_submission' && params['p_next'] == 'APPROVED') {
      if (catalog.rows.isEmpty) catalog.rows.add(publicRecord());
      return {
        ...result as Map<String, dynamic>,
        'recordId': recordId,
        'certificateId': certificateId,
      };
    }
    return result;
  }
}

void main() {
  late HeritageCatalog fixtures;
  late _PublicRpc public;
  late _PublishingReview gateway;
  late ReviewTestAccounts accounts;
  var certificateState = 'PENDING', downloads = 0, saves = 0;
  String? savedName;
  final certificateCalls = <String>[];
  setUpAll(() async {
    await loadGoldenFonts();
    fixtures = await FixtureHeritageRepository().loadCatalog();
  });
  setUp(() {
    public = _PublicRpc();
    gateway = _PublishingReview(public);
    accounts = ReviewTestAccounts(gateway);
    certificateState = 'PENDING';
    downloads = 0;
    saves = 0;
    savedName = null;
    certificateCalls.clear();
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  tearDown(() async {
    appRouter.go('/');
    await accounts.events.close();
  });
  ApprovalCertificateRepository certificates() => ApprovalCertificateRepository(
    currentUserId: () => gateway.userId,
    rpc: (name, params) async {
      certificateCalls.add(name);
      if (name == 'list_staff_approval_certificates') {
        expect(params['p_limit'], 11);
        return [
          {
            'id': certificateId,
            'submissionId': submissionId,
            'title': 'Approved staff certificate',
            'approvedAt': '2026-12-01T00:00:00Z',
          },
        ];
      }
      expect(
        name,
        anyOf(
          'read_own_approval_certificate',
          'read_staff_approval_certificate',
        ),
      );
      return certificate(certificateState);
    },
    download: (path) async {
      downloads++;
      return pdfBytes;
    },
  );
  Future<ProviderContainer> open(
    WidgetTester tester,
    String route, {
    String language = 'en',
    double width = 390,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    appRouter.go(route);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          englishLocaleOverride,
          catalogProvider.overrideWith((ref) => fixtures),
          accountRepositoryProvider.overrideWithValue(accounts),
          contributionGatewayProvider.overrideWithValue(gateway),
          enabledPilotLocationsProvider.overrideWith(
            (ref) async => const [
              PilotLocation(
                id: upazilaId,
                code: 'jaintiapur',
                nameEn: 'Jaintiapur',
                nameBn: 'জৈন্তাপুর',
                geography: geography,
                division: PilotLocationName(
                  divisionId,
                  'Sylhet division',
                  'সিলেট বিভাগ',
                ),
                district: PilotLocationName(
                  districtId,
                  'Sylhet district',
                  'সিলেট জেলা',
                ),
              ),
            ],
          ),
          publicCatalogRepositoryProvider.overrideWithValue(
            PublicCatalogRepository(public.call),
          ),
          approvalCertificateRepositoryProvider.overrideWithValue(
            certificates(),
          ),
          saveCertificateProvider.overrideWithValue((bytes, name) async {
            expect(bytes, pdfBytes);
            saves++;
            savedName = name;
            return true;
          }),
        ],
        child: const RepaintBoundary(
          key: Key('publication-capture'),
          child: DigitalHeritageApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DigitalHeritageApp)),
    );
    container.read(localeProvider.notifier).choose(language);
    await tester.pumpAndSettle();
    return container;
  }

  String label(String text, String language) =>
      translated(text, lookupAppLocalizations(Locale(language)));
  const catalogScrollKey = Key('public-catalog-scroll');
  Finder catalogScrollable() => find
      .descendant(
        of: find.byKey(catalogScrollKey),
        matching: find.byType(Scrollable),
      )
      .first;
  Future<void> scrollTo(WidgetTester tester, Finder target) =>
      tester.scrollUntilVisible(target, 480, scrollable: catalogScrollable());

  Future<void> click(WidgetTester tester, String text) async {
    final f = find.text(text).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  for (final (role, route, language) in [
    ('ADMIN', '/admin', 'en'),
    ('SUPER_ADMIN', '/super-admin', 'bn'),
  ]) {
    testWidgets(
      '$role opens and downloads an authorized certificate in $language',
      (tester) async {
        gateway.role = role;
        await open(tester, route, language: language, width: 320, scale: 2);
        expect(certificateCalls, isEmpty);
        final certificates = find.widgetWithText(
          AdminButton,
          label('Approved certificates', language),
        );
        expect(
          tester.widget<AdminButton>(certificates).primary,
          role == 'SUPER_ADMIN',
        );
        await click(tester, label('Approved certificates', language));
        expect(find.text('Approved staff certificate'), findsOneWidget);
        await click(tester, label('Open certificate', language));
        expect(
          find.text(label('The certificate is being prepared.', language)),
          findsOneWidget,
        );
        expect(
          find.text(label('Download Approval Certificate', language)),
          findsNothing,
        );
        certificateState = 'READY';
        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();
        await click(tester, label('Download Approval Certificate', language));
        expect(downloads, 1);
        expect(saves, 1);
        expect(savedName, 'approval-certificate-$certificateId.pdf');
        expect(certificateCalls, contains('read_staff_approval_certificate'));
        expect(
          certificateCalls,
          isNot(contains('read_own_approval_certificate')),
        );
        await accounts.signOut();
        await tester.pumpAndSettle();
        expect(
          find.text(label('Download Approval Certificate', language)),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('a Citizen sees neither staff certificate entry point', (
    tester,
  ) async {
    gateway.userId = citizenId;
    gateway.role = 'USER';
    await open(tester, '/admin');
    expect(find.text('Approved certificates'), findsNothing);
    appRouter.go('/super-admin');
    await tester.pumpAndSettle();
    expect(find.text('Approved certificates'), findsNothing);
    expect(certificateCalls, isEmpty);
  });

  test(
    'public repository queries the server, validates page IDs, and never uses fixtures on error',
    () async {
      final repo = PublicCatalogRepository(public.call);
      expect(
        (await repo.page(
          category: 'PLACE',
          search: ' নাগরিক ',
          upazilaId: upazilaId,
        )).total,
        1,
      );
      expect(public.calls.last['p_search'], 'নাগরিক');
      expect(public.calls.last['p_upazila_id'], upazilaId);
      expect((await repo.read(recordId)).route, '/places/$recordId');
      await expectLater(repo.read('candidate-fixture'), throwsFormatException);
      public.fail = true;
      await expectLater(repo.page(), throwsStateError);
    },
  );
  test(
    'certificate download validates owner, exact private path, PDF header and checksum',
    () async {
      gateway.userId = citizenId;
      certificateState = 'READY';
      final repo = certificates();
      expect((await repo.fetch(citizenId, submissionId)).$2, pdfBytes);
      expect(downloads, 1);
      gateway.userId = reviewerId;
      await expectLater(
        repo.fetch(citizenId, submissionId),
        throwsA(isA<ContributionFailure>()),
      );
      expect(downloads, 1);
      final bad = ApprovalCertificateRepository(
        currentUserId: () => citizenId,
        rpc: (_, _) async => certificate('READY'),
        download: (_) async => Uint8List.fromList([1, 2, 3]),
      );
      await expectLater(
        bad.fetch(citizenId, submissionId),
        throwsA(isA<ContributionFailure>()),
      );
      expect(
        () => ApprovalCertificate.fromJson({
          ...certificate('READY'),
          'path': 'foreign/certificate.pdf',
        }, submissionId),
        throwsFormatException,
      );
    },
  );
  test(
    'logout during certificate fetch suppresses the private bytes',
    () async {
      var owner = citizenId;
      final pending = Completer<Uint8List>();
      final repo = ApprovalCertificateRepository(
        currentUserId: () => owner,
        rpc: (_, _) async => certificate('READY'),
        download: (_) => pending.future,
      );
      final fetch = repo.fetch(citizenId, submissionId);
      await Future<void>.delayed(Duration.zero);
      owner = reviewerId;
      pending.complete(pdfBytes);
      await expectLater(fetch, throwsA(isA<ContributionFailure>()));
    },
  );
  for (final language in ['en', 'bn']) {
    testWidgets(
      'connected catalog example has its vault icon and photo in $language',
      (tester) async {
        public.rows = [
          {
            ...publicRecord(category: 'FOOD', title: 'Gopal Mishty Ghor'),
            'titleBangla': 'গোপাল মিষ্টি ঘর',
            'verification': 'PILOT_EXAMPLE_NOT_VERIFIED',
            'examplePhoto': 'gopalMishtyGhor',
            'exampleAreaEn': '',
            'exampleAreaBn': '',
          },
        ];
        await open(tester, '/', language: language, width: 390);
        for (final (id, name, icon) in [
          ('places', 'Places', 'building'),
          ('food', 'Food', 'bowl'),
          ('culture', 'Culture', 'community'),
        ]) {
          final card = find.byKey(ValueKey('explore-vault-$id'));
          expect(
            find.descendant(
              of: card,
              matching: find.text(label(name, language)),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: card,
              matching: find.byWidgetPredicate(
                (widget) => widget is ReferenceIcon && widget.name == icon,
              ),
            ),
            findsOneWidget,
          );
        }
        final food = find.byKey(const ValueKey('explore-vault-food'));
        await tester.ensureVisible(food);
        await tester.pumpAndSettle();
        await tester.tap(food);
        await tester.pumpAndSettle();
        expect(appRouter.routeInformationProvider.value.uri.path, '/food');
        expect(public.calls.last['p_include_examples'], true);
        expect(
          find.text(lookupAppLocalizations(Locale(language)).catalogRegistered),
          findsOneWidget,
        );
        final photograph = tester.widget<HeritageAssetImage>(
          find.byType(HeritageAssetImage),
        );
        expect(photograph.image.id, 'gopalMishtyGhor');
        expect(photograph.fit, BoxFit.contain);
        expect(
          find.byTooltip(
            language == 'bn' ? 'ছবির কৃতজ্ঞতা' : 'Photo attribution',
          ),
          findsNothing,
        );
        await click(tester, label('Explore Record', language));
        expect(public.calls.last['p_include_examples'], true);
        expect(find.byType(HeritageAssetImage), findsOneWidget);
        expect(
          find.text(lookupAppLocalizations(Locale(language)).catalogRegistered),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    for (final (category, route, title, banglaTitle, description, banglaDescription, photo) in [
      (
        "PLACE",
        "/places",
        "Jainteshwari Bari",
        "জৈন্তেশ্বরী বাড়ি",
        "The remains of the Jainteshwari temple complex stand in Jaintiapur. Its enclosure wall has plaster reliefs depicting animals and winged figures.",
        "জৈন্তাপুরে জৈন্তেশ্বরী মন্দির চত্বরের ধ্বংসাবশেষ রয়েছে। চত্বরের সীমানাপ্রাচীরের পলেস্তারায় পশু ও ডানাযুক্ত অবয়বের উঁচু নকশা দেখা যায়।",
        "jainteshwariBari",
      ),
      (
        "FOOD",
        "/food",
        "Seven-Colour Tea (7 Rong Cha)",
        "সাত রঙের চা",
        "Tea shops in Sreemangal are known for serving tea in visible layers. A clear glass shows the different shades that give seven-colour tea its name.",
        "শ্রীমঙ্গলের চায়ের দোকানগুলো স্তরে স্তরে সাজানো চা পরিবেশনের জন্য পরিচিত। স্বচ্ছ গ্লাসে স্তরগুলোর আলাদা রং দেখা যায়, সেখান থেকেই সাত রঙের চা নামটি এসেছে।",
        "sevenColourTea",
      ),
      (
        "FOOD",
        "/food",
        "Birun Bhat",
        "বিরইন ভাত",
        "Birun bhat is cooked sticky rice. One Sylheti family account describes serving it with thick milk and jaggery.",
        "বিরইন ভাত হলো আঠালো বিরইন চালের রান্না করা ভাত। সিলেটের এক পারিবারিক স্মৃতিচারণে ঘন দুধ ও গুড় দিয়ে এই ভাত পরিবেশনের কথা আছে।",
        "pilotExampleBirunBhat",
      ),
      (
        "FOOD",
        "/food",
        "Handesh",
        "হান্দেশ",
        "Handesh is a sweet fried pitha made in Sylheti households for occasions such as Eid. Jaggery or sugar gives it its sweetness.",
        "হান্দেশ সিলেট অঞ্চলের একটি মিষ্টি ভাজা পিঠা। ঈদের মতো উপলক্ষে অনেক বাড়িতে এটি তৈরি হয়। গুড় বা চিনি দিয়ে পিঠাটি মিষ্টি করা হয়।",
        "pilotExampleHandesh",
      ),
      (
        "CULTURE",
        "/culture",
        "Karam Utsab",
        "করম উৎসব",
        "Karam Utsab brings together several tea-garden communities in Sreemangal. At a documented gathering in Kakiyachhara, participants carried branches and baskets of grain, then joined in ritual, song, and dance.",
        "করম উৎসবে শ্রীমঙ্গলের বিভিন্ন চা-বাগানের জনগোষ্ঠী একত্র হয়। কাকিয়াছড়ার একটি আয়োজনে অংশগ্রহণকারীরা ডাল ও শস্যভর্তি ঝুড়ি নিয়ে এসে আচার, গান ও নৃত্যে যোগ দিয়েছিলেন।",
        "pilotExampleKaramUtsab",
      ),
    ]) {
      testWidgets('expanded $category catalog example $title in $language', (
        tester,
      ) async {
        public.rows = [
          {
            ...publicRecord(category: category, title: title),
            'titleBangla': banglaTitle,
            'description': description,
            'verification': 'PILOT_EXAMPLE_NOT_VERIFIED',
            'examplePhoto': photo,
            'exampleAreaEn': '',
            'exampleAreaBn': '',
          },
        ];
        await open(tester, '/', language: language, width: 390);
        final titleInLanguage = language == 'en' ? title : banglaTitle;
        final localizedDescription = language == 'en'
            ? description
            : banglaDescription;
        expect(find.text(titleInLanguage), findsOneWidget);
        appRouter.go(route);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('public-catalog-search')),
          language == 'en' ? title : banglaTitle,
        );
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(public.calls.last['p_category'], category);
        expect(find.text(localizedDescription), findsOneWidget);
        if (photo == 'pilotExampleBirunBhat') {
          expect(
            tester
                .widget<HeritageAssetImage>(find.byType(HeritageAssetImage))
                .image
                .assetPath,
            'assets/images/birun-bhat.png',
          );
        }
        await click(tester, label('Explore Record', language));
        expect(find.byType(PublicRecordScreen), findsOneWidget);
        expect(find.text(localizedDescription), findsOneWidget);
        expect(
          find.text(lookupAppLocalizations(Locale(language)).catalogRegistered),
          findsOneWidget,
        );
        final photograph = tester.widget<HeritageAssetImage>(
          find.byType(HeritageAssetImage),
        );
        expect(photograph.image.id, photo);
        expect(photograph.fit, BoxFit.contain);
        if (photo == 'pilotExampleKaramUtsab') {
          expect(photograph.image.rightsStatus, RightsStatus.prototypeOnly);
          expect(
            find.bySemanticsLabel(
              label(
                'Participants carry baskets at the Karam festival in Kakiyachhara, Sreemangal',
                language,
              ),
            ),
            findsOneWidget,
          );
        } else if (photo == 'pilotExampleHandesh') {
          expect(photograph.image.licenseName, 'CC BY-SA 4.0');
          expect(
            find.bySemanticsLabel(
              label('Sylheti Handesh rice cakes on a plate', language),
            ),
            findsOneWidget,
          );
        } else if (photo == 'pilotExampleBirunBhat') {
          expect(photograph.image.assetPath, 'assets/images/birun-bhat.png');
          expect(photograph.image.rightsStatus, RightsStatus.prototypeOnly);
          expect(
            find.bySemanticsLabel(
              label(
                'Birun Bhat with fried sides and a lime wedge on a plate',
                language,
              ),
            ),
            findsOneWidget,
          );
        }
        await settleGoldenScreen(tester, fixtures);
        expect(find.byType(RawImage), findsWidgets);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets(
      'new approval appears in Explore/vault/detail and the applicant downloads one certificate in $language',
      (tester) async {
        public.rows = [];
        gateway.state = 'UNDER_REVIEW';
        final container = await open(
          tester,
          '/admin/review-queue/$submissionId',
          language: language,
        );
        await click(tester, label('Approve Contribution', language));
        expect(
          find.text(
            label(
              'Approval publishes the title, category, description, historical context and pilot location, and queues a private certificate. Private evidence, personal details and Admin notes stay private. Approval is not official heritage verification.',
              language,
            ),
          ),
          findsOneWidget,
        );
        await click(tester, label('Confirm Review Decision', language));
        expect(gateway.state, 'APPROVED');
        appRouter.go('/');
        await tester.pumpAndSettle();
        expect(find.byType(PublicCatalogScreen), findsOneWidget);
        expect(
          find.text(
            language == 'bn'
                ? 'প্রকাশিত নাগরিক ঐতিহ্য'
                : 'Published citizen heritage',
          ),
          findsOneWidget,
        );
        appRouter.go('/places');
        await tester.pumpAndSettle();
        await click(tester, label('Explore Record', language));
        expect(find.byType(PublicRecordScreen), findsOneWidget);
        expect(find.text('Approved public description'), findsOneWidget);
        expect(find.text('Internal Admin note'), findsNothing);
        gateway.userId = citizenId;
        gateway.role = 'USER';
        accounts.events.add(null);
        appRouter.go('/submission-status?id=$submissionId');
        await tester.pumpAndSettle();
        expect(
          find.text(label('Download Approval Certificate', language)),
          findsNothing,
        );
        certificateState = 'READY';
        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();
        await click(tester, label('Download Approval Certificate', language));
        expect(downloads, 1);
        expect(saves, 1);
        expect(savedName, 'approval-certificate-$certificateId.pdf');
        expect(
          gateway.calls
              .where(
                (c) =>
                    c.$1 == 'transition_submission' &&
                    c.$2['p_next'] == 'APPROVED',
              )
              .length,
          1,
        );
        container
            .read(localeProvider.notifier)
            .choose(language == 'en' ? 'bn' : 'en');
        await tester.pumpAndSettle();
        expect(saves, 1);
        await tester.pumpWidget(const SizedBox());
      },
    );
    testWidgets(
      'bilingual search, zero and errors never display bundled demo records in $language',
      (tester) async {
        await open(tester, '/', language: language);
        await tester.enterText(
          find.byKey(const Key('public-catalog-search')),
          'নাগরিক',
        );
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(find.byType(PublicRecordCard), findsOneWidget);
        await tester.enterText(
          find.byKey(const Key('public-catalog-search')),
          'not-matching',
        );
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(find.byType(PublicRecordCard), findsNothing);
        expect(
          find.text(
            label(
              'No published heritage matches this search or area.',
              language,
            ),
          ),
          findsOneWidget,
        );
        public.fail = true;
        final refresh = label('Refresh catalog', language);
        expect(find.text(refresh), findsNothing);
        final refreshButton = find.byTooltip(refresh);
        await tester.ensureVisible(refreshButton);
        await tester.tap(refreshButton);
        await tester.pumpAndSettle();
        expect(
          find.text(
            label(
              'The public catalog could not be loaded. No sample records are shown.',
              language,
            ),
          ),
          findsOneWidget,
        );
        expect(find.text('Gopal Mishty Ghor'), findsNothing);
      },
    );
    for (final width in [320.0, 540.0, 820.0, 1280.0]) {
      testWidgets(
        'published catalog/detail $language ${width}px at 200% has no overflow',
        (tester) async {
          await open(
            tester,
            '/places',
            language: language,
            width: width,
            scale: 2,
          );
          await scrollTo(tester, find.text(label('Explore Record', language)));
          await click(tester, label('Explore Record', language));
          expect(find.byType(PublicRecordScreen), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  testWidgets(
    'Explore and all vaults share the selected Upazila and its localized name',
    (tester) async {
      public.rows.add(
        publicRecord(
          id: '40000000-0000-4000-8000-000000000002',
          title: 'Heritage outside the selected area',
          category: 'CULTURE',
        )..['location']['upazilaId'] = '10000000-0000-4000-8000-000000000099',
      );
      final container = await open(tester, '/');
      expect(find.text('All published pilot record'), findsOneWidget);
      await click(tester, 'All Areas');
      for (final (level, name) in [
        ('division', 'Sylhet division'),
        ('district', 'Sylhet district'),
        ('upazila', 'Jaintiapur'),
      ]) {
        final field = find.byWidgetPredicate(
          (widget) =>
              widget is DropdownButtonFormField<String> &&
              widget.key.toString().contains('home-$level-'),
        );
        await tester.tap(field);
        await tester.pumpAndSettle();
        await tester.tap(find.text(name).last);
        await tester.pumpAndSettle();
      }
      await click(tester, 'Apply area');
      expect(find.text('Jaintiapur'), findsNWidgets(2));
      expect(public.calls.last['p_upazila_id'], upazilaId);
      for (final (vault, category, language, areaName) in [
        ('places', 'PLACE', 'en', 'Jaintiapur'),
        ('food', 'FOOD', 'en', 'Jaintiapur'),
        ('culture', 'CULTURE', 'bn', 'জৈন্তাপুর'),
      ]) {
        container.read(localeProvider.notifier).choose(language);
        await tester.pumpAndSettle();
        final card = find.byKey(ValueKey('explore-vault-$vault'));
        await tester.ensureVisible(card);
        await tester.pumpAndSettle();
        await tester.tap(card);
        await tester.pumpAndSettle();
        expect(appRouter.routeInformationProvider.value.uri.path, '/$vault');
        expect(find.text(areaName), findsNWidgets(2));
        expect(public.calls.last['p_category'], category);
        expect(public.calls.last['p_upazila_id'], upazilaId);

        if (category == 'CULTURE') {
          expect(
            find.text(
              label('No published heritage matches this search or area.', 'bn'),
            ),
            findsOneWidget,
          );
          await click(tester, areaName);
          await click(tester, label('All Areas', 'bn'));
          expect(
            public.calls.lastWhere(
              (call) => call['p_category'] == 'CULTURE',
            )['p_upazila_id'],
            isNull,
          );
          expect(
            find.text(label('All published pilot record', 'bn')),
            findsOneWidget,
          );
        }

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(appRouter.routeInformationProvider.value.uri.path, '/');
        expect(
          find.text(areaName),
          category == 'CULTURE' ? findsNothing : findsNWidgets(2),
        );
      }
      expect(
        public.calls.lastWhere(
          (call) => call['p_category'] == null,
        )['p_upazila_id'],
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Registry back follows Profile and the footer stays at the bottom',
    (tester) async {
      await open(tester, '/profile');
      final link = find.byKey(const Key('profile-link-/registry'));
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();

      final footer = tester.getRect(find.byType(MediaRightsFooter));
      final navigation = tester.getRect(find.byType(HeritageBottomNavigation));
      final quote = tester.getRect(find.text('Start your heritage collection'));
      expect(footer.bottom, navigation.top);
      expect(quote.center.dy, greaterThan(150));

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(appRouter.routeInformationProvider.value.uri.path, '/profile');

      appRouter.go('/registry');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(appRouter.routeInformationProvider.value.uri.path, '/');
    },
  );

  testWidgets(
    'empty connected Registry translates the quote and links to Explore',
    (tester) async {
      final container = await open(tester, '/registry', width: 320, scale: 2);
      final english = lookupAppLocalizations(const Locale('en'));
      final bangla = lookupAppLocalizations(const Locale('bn'));
      expect(find.text(english.registryEmptyQuote), findsOneWidget);
      expect(find.text(bangla.registryEmptyQuote), findsNothing);
      container.read(localeProvider.notifier).choose('bn');
      await tester.pumpAndSettle();
      expect(find.text(bangla.registryEmptyQuote), findsOneWidget);
      expect(find.text(english.registryEmptyQuote), findsNothing);
      expect(tester.takeException(), isNull);
      await click(tester, label('Explore Heritage', 'bn'));
      expect(appRouter.routeInformationProvider.value.uri.path, '/');
      expect(tester.takeException(), isNull);
    },
  );
  String catalogId(int index) =>
      '40000000-0000-4000-8000-'
      '${(index + 1).toString().padLeft(12, '0')}';
  void seedLongCatalog({String category = 'PLACE'}) {
    public.rows = List.generate(
      21,
      (index) => publicRecord(
        category: category,
        id: catalogId(index),
        title: 'Published record $index',
      ),
    );
  }

  Iterable<Map<String, dynamic>> laterCalls() =>
      public.calls.where((call) => call['p_before_id'] != null);

  testWidgets(
    'Explore scrolls to the next records and bookmarks survive reopening',
    (tester) async {
      seedLongCatalog();
      final container = await open(tester, '/');
      expect(laterCalls(), isEmpty);
      expect(find.text('Next'), findsNothing);
      expect(find.text('Previous'), findsNothing);
      final lastCard = find.byKey(ValueKey(catalogId(20)));
      await scrollTo(tester, lastCard);
      expect(laterCalls().single['p_before_id'], catalogId(19));
      expect(find.text('Published record 20'), findsOneWidget);
      final save = find.byKey(ValueKey('save-${catalogId(20)}'));
      final explore = find.descendant(
        of: lastCard,
        matching: find.text('Explore Record'),
      );
      await scrollTo(tester, save);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(save).left,
        greaterThan(tester.getRect(explore).right),
      );
      expect(tester.widget<IconButton>(save).isSelected, isFalse);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(save).isSelected, isTrue);
      await container.read(bookmarksProvider.notifier).ready;
      final scroll = tester.widget<CustomScrollView>(
        find.byKey(catalogScrollKey),
      );
      scroll.controller!.jumpTo(0);
      await tester.pumpAndSettle();
      expect(find.text('Published record 0'), findsOneWidget);
      expect(laterCalls(), hasLength(1));
      appRouter.go('/registry');
      await tester.pumpAndSettle();
      expect(find.byType(PublicSavedScreen), findsOneWidget);
      expect(find.text('Published record 20'), findsOneWidget);
      expect(
        find.text(
          lookupAppLocalizations(const Locale('en')).registryEmptyQuote,
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'Food Vault retries a failed append without losing earlier records',
    (tester) async {
      seedLongCatalog(category: 'FOOD');
      public.failLaterPages = true;
      await open(tester, '/food', language: 'bn', width: 820);
      await scrollTo(
        tester,
        find.text(label('More records could not be loaded.', 'bn')),
      );
      expect(laterCalls().single['p_before_id'], catalogId(19));
      expect(find.text('Published record 20'), findsNothing);
      public.failLaterPages = false;
      await click(tester, label('Retry', 'bn'));
      await scrollTo(tester, find.byKey(ValueKey(catalogId(20))));
      expect(laterCalls().map((call) => call['p_before_id']), [
        catalogId(19),
        catalogId(19),
      ]);
      expect(
        find.text(label('More records could not be loaded.', 'bn')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a delayed page cannot append to a new catalog search', (
    tester,
  ) async {
    seedLongCatalog();
    final pending = Completer<void>();
    public.laterPageGate = pending.future;
    await open(tester, '/');
    await scrollTo(tester, find.text('Loading more records…'));
    expect(laterCalls(), hasLength(1));
    final scroll = tester.widget<CustomScrollView>(
      find.byKey(catalogScrollKey),
    );
    scroll.controller!.jumpTo(0);
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('public-catalog-search')),
      'Published record 0',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('1 published records'), findsOneWidget);
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.text('Published record 20'), findsNothing);
    expect(find.byType(PublicRecordCard), findsOneWidget);
    expect(laterCalls(), hasLength(1));
  });
  testWidgets(
    'legacy certificate state has no download or approval-again action',
    (tester) async {
      gateway.userId = citizenId;
      gateway.role = 'USER';
      gateway.state = 'APPROVED';
      certificateState = 'LEGACY_NOT_ISSUED';
      await open(tester, '/submission-status?id=$submissionId');
      expect(find.textContaining('older approval needs'), findsOneWidget);
      expect(find.text('Download Approval Certificate'), findsNothing);
      expect(downloads, 0);
    },
  );
  for (final language in ['en', 'bn']) {
    for (final category in ['FOOD', 'CULTURE']) {
      testWidgets('published $category vault and detail in $language', (
        tester,
      ) async {
        public.rows = [publicRecord(category: category)];
        await open(
          tester,
          category == 'FOOD' ? '/food' : '/culture',
          language: language,
        );
        expect(find.byType(PublicRecordCard), findsOneWidget);
        expect(public.calls.last['p_category'], category);
        await click(tester, label('Explore Record', language));
        expect(find.byType(PublicRecordScreen), findsOneWidget);
        expect(find.text('Approved public description'), findsOneWidget);
      });
    }
    testWidgets(
      'public area picker requires all three levels before applying in $language',
      (tester) async {
        await open(tester, '/', language: language);
        await click(tester, label('All Areas', language));
        final picker = find.byType(HomeAreaPicker);
        expect(picker, findsOneWidget);
        final levels = find.descendant(
          of: picker,
          matching: find.byType(DropdownButtonFormField<String>),
        );
        final division = tester.widget<DropdownButtonFormField<String>>(
          levels.at(0),
        );
        division.onChanged!(divisionId);
        await tester.pumpAndSettle();
        expect(
          picker,
          findsOneWidget,
          reason: 'Selecting a division must not close the sheet.',
        );
        tester.widget<DropdownButtonFormField<String>>(levels.at(1)).onChanged!(
          districtId,
        );
        await tester.pumpAndSettle();
        expect(picker, findsOneWidget);
        tester.widget<DropdownButtonFormField<String>>(levels.at(2)).onChanged!(
          upazilaId,
        );
        await tester.pumpAndSettle();
        await click(tester, label('Apply area', language));
        expect(picker, findsNothing);
        expect(public.calls.last['p_upazila_id'], upazilaId);
      },
    );
    for (final width in [390.0, 1280.0]) {
      for (final screen in [
        'explore',
        'vault',
        'record',
        'registry',
        'certificate',
      ]) {
        testWidgets('publication capture $screen $language ${width}px', (
          tester,
        ) async {
          if (screen == 'certificate') {
            gateway.userId = citizenId;
            gateway.role = 'USER';
            gateway.state = 'APPROVED';
            certificateState = 'READY';
          }
          final route = switch (screen) {
            'vault' => '/places',
            'record' => '/places/$recordId',
            'registry' => '/registry',
            'certificate' => '/submission-status?id=$submissionId',
            _ => '/',
          };
          await open(tester, route, language: language, width: width);
          await settleGoldenScreen(tester, fixtures);
          if (screen == 'certificate') {
            await tester.ensureVisible(find.byType(ApprovalCertificatePanel));
            await tester.pumpAndSettle();
          }
          expectGoldenScreenReady();
          await tester.runAsync(() => vg.waitForPendingDecodes());
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byKey(const Key('publication-capture')),
            matchesGoldenFile(
              'goldens/publication_${screen}_${language}_${width.toInt()}.png',
            ),
          );
        });
      }
    }
  }
}
