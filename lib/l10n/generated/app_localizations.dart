import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @mdf4d4e165438.
  ///
  /// In en, this message translates to:
  /// **'— Preview'**
  String get mdf4d4e165438;

  /// No description provided for @mec2f42039547.
  ///
  /// In en, this message translates to:
  /// **'; this preview does not reclassify records.'**
  String get mec2f42039547;

  /// No description provided for @m3c3df392349a.
  ///
  /// In en, this message translates to:
  /// **'{arg0} — edit preview'**
  String m3c3df392349a(String arg0);

  /// No description provided for @m24c9ad5e5af0.
  ///
  /// In en, this message translates to:
  /// **'{arg0} — Preview'**
  String m24c9ad5e5af0(String arg0);

  /// No description provided for @md4870e36c1be.
  ///
  /// In en, this message translates to:
  /// **'{arg0} destinations'**
  String md4870e36c1be(String arg0);

  /// No description provided for @mff777558c275.
  ///
  /// In en, this message translates to:
  /// **'{arg0} detail will be available in a later build step. No record was changed.'**
  String mff777558c275(String arg0);

  /// No description provided for @m25dd8bf1596c.
  ///
  /// In en, this message translates to:
  /// **'{arg0} dossier'**
  String m25dd8bf1596c(String arg0);

  /// No description provided for @me6fbf67e76ea.
  ///
  /// In en, this message translates to:
  /// **'{arg0} evidence item{arg1} attached locally.'**
  String me6fbf67e76ea(String arg0, String arg1);

  /// No description provided for @m68fd26303c30.
  ///
  /// In en, this message translates to:
  /// **'{arg0} evidence placeholder'**
  String m68fd26303c30(String arg0);

  /// No description provided for @m135106d048bd.
  ///
  /// In en, this message translates to:
  /// **'{arg0} field{arg1} previewed in memory only. Reloading or leaving this screen discards the preview.'**
  String m135106d048bd(String arg0, String arg1);

  /// No description provided for @m4bbff9e7d9a0.
  ///
  /// In en, this message translates to:
  /// **'{arg0} for {arg1}'**
  String m4bbff9e7d9a0(String arg0, String arg1);

  /// No description provided for @mdd48e0b258b0.
  ///
  /// In en, this message translates to:
  /// **'{arg0} illustrative administrators'**
  String mdd48e0b258b0(String arg0);

  /// No description provided for @m2db82fa82bb3.
  ///
  /// In en, this message translates to:
  /// **'{arg0} illustrative requests'**
  String m2db82fa82bb3(String arg0);

  /// No description provided for @m25abe32208e0.
  ///
  /// In en, this message translates to:
  /// **'{arg0} local draft{arg1} stored on this device'**
  String m25abe32208e0(String arg0, String arg1);

  /// No description provided for @m653a0a2ffd50.
  ///
  /// In en, this message translates to:
  /// **'{arg0} of {arg1} checks selected in this preview'**
  String m653a0a2ffd50(String arg0, String arg1);

  /// No description provided for @mc2a284a76fcb.
  ///
  /// In en, this message translates to:
  /// **'{arg0} of {arg1} illustrative examples'**
  String mc2a284a76fcb(String arg0, String arg1);

  /// No description provided for @mc707a8b11653.
  ///
  /// In en, this message translates to:
  /// **'{arg0} of {arg1} local pilot records'**
  String mc707a8b11653(String arg0, String arg1);

  /// No description provided for @m02d5f95c6218.
  ///
  /// In en, this message translates to:
  /// **'{arg0} of {arg1} local tag examples'**
  String m02d5f95c6218(String arg0, String arg1);

  /// No description provided for @m0a95d313d6c4.
  ///
  /// In en, this message translates to:
  /// **'{arg0} of {arg1} photographs'**
  String m0a95d313d6c4(String arg0, String arg1);

  /// No description provided for @m19c1439fcdb6.
  ///
  /// In en, this message translates to:
  /// **'{arg0} of {arg1} prototype records'**
  String m19c1439fcdb6(String arg0, String arg1);

  /// No description provided for @m650c7ee2f2b9.
  ///
  /// In en, this message translates to:
  /// **'{arg0} of {arg1} selected in this preview'**
  String m650c7ee2f2b9(String arg0, String arg1);

  /// No description provided for @m31f65011f4f7.
  ///
  /// In en, this message translates to:
  /// **'{arg0} placeholder'**
  String m31f65011f4f7(String arg0);

  /// No description provided for @mcec0bbdd9490.
  ///
  /// In en, this message translates to:
  /// **'{arg0} record is coming in a later step.'**
  String mcec0bbdd9490(String arg0);

  /// No description provided for @m8ec994d43a13.
  ///
  /// In en, this message translates to:
  /// **'{arg0} removed from your prototype registry.'**
  String m8ec994d43a13(String arg0);

  /// No description provided for @m4b6c8f568a4e.
  ///
  /// In en, this message translates to:
  /// **'{arg0} saved'**
  String m4b6c8f568a4e(String arg0);

  /// No description provided for @m4443d26065fc.
  ///
  /// In en, this message translates to:
  /// **'{arg0} saved heritage'**
  String m4443d26065fc(String arg0);

  /// No description provided for @mff4e286f6b2f.
  ///
  /// In en, this message translates to:
  /// **'{arg0} saved record{arg1}'**
  String mff4e286f6b2f(String arg0, String arg1);

  /// No description provided for @m3db028470eaf.
  ///
  /// In en, this message translates to:
  /// **'{arg0} saved record{arg1}{arg2}'**
  String m3db028470eaf(String arg0, String arg1, String arg2);

  /// No description provided for @m96a4092da5fa.
  ///
  /// In en, this message translates to:
  /// **'{arg0} saved temporarily. Device storage is unavailable.'**
  String m96a4092da5fa(String arg0);

  /// No description provided for @mf3fac462e583.
  ///
  /// In en, this message translates to:
  /// **'{arg0} saved to your prototype registry.'**
  String mf3fac462e583(String arg0);

  /// No description provided for @mb3d8be818b7b.
  ///
  /// In en, this message translates to:
  /// **'{arg0} will be available in a later build step.'**
  String mb3d8be818b7b(String arg0);

  /// No description provided for @m1828c2993cff.
  ///
  /// In en, this message translates to:
  /// **'{arg0} will be available in a later build step. No administrative changes were made.'**
  String m1828c2993cff(String arg0);

  /// No description provided for @m96cf6784bdf7.
  ///
  /// In en, this message translates to:
  /// **'{arg0} will be available in a later step.'**
  String m96cf6784bdf7(String arg0);

  /// No description provided for @m3625cfe0986b.
  ///
  /// In en, this message translates to:
  /// **'{arg0}. {arg1}'**
  String m3625cfe0986b(String arg0, String arg1);

  /// No description provided for @mc62a137fff8b.
  ///
  /// In en, this message translates to:
  /// **'/ 3 added'**
  String get mc62a137fff8b;

  /// No description provided for @m86223ac721bd.
  ///
  /// In en, this message translates to:
  /// **'← Back to Explore'**
  String get m86223ac721bd;

  /// No description provided for @m5fb46f52f6ac.
  ///
  /// In en, this message translates to:
  /// **'0.8 km'**
  String get m5fb46f52f6ac;

  /// No description provided for @m57f10a20ae37.
  ///
  /// In en, this message translates to:
  /// **'1. Select Heritage Pillar'**
  String get m57f10a20ae37;

  /// No description provided for @m7db8d5397af0.
  ///
  /// In en, this message translates to:
  /// **'2 placeholders'**
  String get m7db8d5397af0;

  /// No description provided for @mb408f0f9c742.
  ///
  /// In en, this message translates to:
  /// **'2. Heritage Details'**
  String get mb408f0f9c742;

  /// No description provided for @m1b2a9f523dbb.
  ///
  /// In en, this message translates to:
  /// **'21 Scenic Spots'**
  String get m1b2a9f523dbb;

  /// No description provided for @m411326072dd7.
  ///
  /// In en, this message translates to:
  /// **'3. Field Evidence'**
  String get m411326072dd7;

  /// No description provided for @med5493e5c915.
  ///
  /// In en, this message translates to:
  /// **'3.2 km'**
  String get med5493e5c915;

  /// No description provided for @m7c2856b1cbdc.
  ///
  /// In en, this message translates to:
  /// **'38 Preserved Sites'**
  String get m7c2856b1cbdc;

  /// No description provided for @maba604eb1be2.
  ///
  /// In en, this message translates to:
  /// **'4. Tradition Bearer'**
  String get maba604eb1be2;

  /// No description provided for @mfb8bec0d592d.
  ///
  /// In en, this message translates to:
  /// **'404: This page could not be found.'**
  String get mfb8bec0d592d;

  /// No description provided for @mad82b846a097.
  ///
  /// In en, this message translates to:
  /// **'5 disciplines'**
  String get mad82b846a097;

  /// No description provided for @m84b4d68fb443.
  ///
  /// In en, this message translates to:
  /// **'A communal song-and-dance tradition associated with Sylheti celebrations, performed through circular movement, rhythmic clapping, and collective singing.'**
  String get m84b4d68fb443;

  /// No description provided for @m6c86cbb5cfdd.
  ///
  /// In en, this message translates to:
  /// **'A contribution enters review when submission services are connected.'**
  String get m6c86cbb5cfdd;

  /// No description provided for @m9c4d7e2fe9cb.
  ///
  /// In en, this message translates to:
  /// **'A contribution is prepared before submission.'**
  String get m9c4d7e2fe9cb;

  /// No description provided for @mcc42ba44bf46.
  ///
  /// In en, this message translates to:
  /// **'A historic roadside structure associated with Princess Irabati, listed by the Department of Archaeology. Its original use and construction date require further research.'**
  String get mcc42ba44bf46;

  /// No description provided for @m13f543815f43.
  ///
  /// In en, this message translates to:
  /// **'A Khasi community observance included for careful cultural documentation while its local context and publication permissions undergo review.'**
  String get m13f543815f43;

  /// No description provided for @m6b14c84c8b05.
  ///
  /// In en, this message translates to:
  /// **'A maximum of three evidence items can be attached.'**
  String get m6b14c84c8b05;

  /// No description provided for @mc217ade9702c.
  ///
  /// In en, this message translates to:
  /// **'A name and pillar are required for the local preview.'**
  String get mc217ade9702c;

  /// No description provided for @m0e429c4f5865.
  ///
  /// In en, this message translates to:
  /// **'A public heritage dossier is not available for this pilot record yet.'**
  String get m0e429c4f5865;

  /// No description provided for @m72644531299a.
  ///
  /// In en, this message translates to:
  /// **'A reason is required when requesting changes or rejecting a contribution.'**
  String get m72644531299a;

  /// No description provided for @m9e3b45edc10f.
  ///
  /// In en, this message translates to:
  /// **'A responsive prototype experience for the Sylhet Digital Heritage Pilot.'**
  String get m9e3b45edc10f;

  /// No description provided for @m661982e8e8f1.
  ///
  /// In en, this message translates to:
  /// **'A Sylhet-city sweet shop included as a food heritage candidate while its history, founder, specialties, and cultural significance await reliable verification.'**
  String get m661982e8e8f1;

  /// No description provided for @mc34c7fe5cd22.
  ///
  /// In en, this message translates to:
  /// **'A valid pilot scope is required.'**
  String get mc34c7fe5cd22;

  /// No description provided for @m5f963b03c910.
  ///
  /// In en, this message translates to:
  /// **'Access & Visiting Hours'**
  String get m5f963b03c910;

  /// No description provided for @m9979a0314842.
  ///
  /// In en, this message translates to:
  /// **'Access management not connected.'**
  String get m9979a0314842;

  /// No description provided for @me4a2e6cf620c.
  ///
  /// In en, this message translates to:
  /// **'Access management notice'**
  String get me4a2e6cf620c;

  /// No description provided for @mc27ac8d2b32b.
  ///
  /// In en, this message translates to:
  /// **'Access Overview'**
  String get mc27ac8d2b32b;

  /// No description provided for @mc42e7c658ae8.
  ///
  /// In en, this message translates to:
  /// **'Access Principles'**
  String get mc42e7c658ae8;

  /// No description provided for @m0d5cdfde68bc.
  ///
  /// In en, this message translates to:
  /// **'Access Requests'**
  String get m0d5cdfde68bc;

  /// No description provided for @m96b74b3503dc.
  ///
  /// In en, this message translates to:
  /// **'Access saved heritage, local drafts, and the pilot submission-status screen. Accounts and sign-in are not connected.'**
  String get m96b74b3503dc;

  /// No description provided for @m42382152f81d.
  ///
  /// In en, this message translates to:
  /// **'Access status'**
  String get m42382152f81d;

  /// No description provided for @m551e0300599a.
  ///
  /// In en, this message translates to:
  /// **'Access your saved heritage and local contribution workspace.'**
  String get m551e0300599a;

  /// No description provided for @m5b1591a00a56.
  ///
  /// In en, this message translates to:
  /// **'Account Access'**
  String get m5b1591a00a56;

  /// No description provided for @mbc6be4023d2d.
  ///
  /// In en, this message translates to:
  /// **'Account access mode'**
  String get mbc6be4023d2d;

  /// No description provided for @m31a53c4c4c75.
  ///
  /// In en, this message translates to:
  /// **'Account not connected'**
  String get m31a53c4c4c75;

  /// No description provided for @m3efdc96ef7ee.
  ///
  /// In en, this message translates to:
  /// **'Accounts and sign-in are not connected in this pilot. You can still browse heritage, save records, and prepare a local draft.'**
  String get m3efdc96ef7ee;

  /// No description provided for @m97c89a4d6630.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get m97c89a4d6630;

  /// No description provided for @mfece43d15e9b.
  ///
  /// In en, this message translates to:
  /// **'Action type'**
  String get mfece43d15e9b;

  /// No description provided for @mc3cd636a585b.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get mc3cd636a585b;

  /// No description provided for @ma733b809d2f1.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get ma733b809d2f1;

  /// No description provided for @m31eaf991bbbe.
  ///
  /// In en, this message translates to:
  /// **'Active Administrators'**
  String get m31eaf991bbbe;

  /// No description provided for @m955dbdb8c853.
  ///
  /// In en, this message translates to:
  /// **'Active religious site; confirm access locally before visiting'**
  String get m955dbdb8c853;

  /// No description provided for @m39d693c0537a.
  ///
  /// In en, this message translates to:
  /// **'Active: Activity & Audit'**
  String get m39d693c0537a;

  /// No description provided for @m481acf57f707.
  ///
  /// In en, this message translates to:
  /// **'Active: Activity &amp; Audit'**
  String get m481acf57f707;

  /// No description provided for @md25312c26c31.
  ///
  /// In en, this message translates to:
  /// **'Active: Media Library'**
  String get md25312c26c31;

  /// No description provided for @m36da9f2cd074.
  ///
  /// In en, this message translates to:
  /// **'Active: Verification Manager'**
  String get m36da9f2cd074;

  /// No description provided for @mcd4be1af53b9.
  ///
  /// In en, this message translates to:
  /// **'Activity & Audit'**
  String get mcd4be1af53b9;

  /// No description provided for @m088ba9b6fb86.
  ///
  /// In en, this message translates to:
  /// **'Activity &amp; Audit'**
  String get m088ba9b6fb86;

  /// No description provided for @mc31e7d4557d3.
  ///
  /// In en, this message translates to:
  /// **'Activity Detail Preview'**
  String get mc31e7d4557d3;

  /// No description provided for @mc4cc7b8f52bb.
  ///
  /// In en, this message translates to:
  /// **'Activity example not found'**
  String get mc4cc7b8f52bb;

  /// No description provided for @mffbf4b8427e9.
  ///
  /// In en, this message translates to:
  /// **'Activity logging is not connected.'**
  String get mffbf4b8427e9;

  /// No description provided for @mdb21f9d2009e.
  ///
  /// In en, this message translates to:
  /// **'Activity logging is not connected. Browse separately labelled, read-only interface examples.'**
  String get mdb21f9d2009e;

  /// No description provided for @m82f55e8efc8c.
  ///
  /// In en, this message translates to:
  /// **'Activity logging is not connected. No live administrative history is available.'**
  String get m82f55e8efc8c;

  /// No description provided for @m64881c34582c.
  ///
  /// In en, this message translates to:
  /// **'Activity logging not connected'**
  String get m64881c34582c;

  /// No description provided for @mcbd19b5c397e.
  ///
  /// In en, this message translates to:
  /// **'Actor'**
  String get mcbd19b5c397e;

  /// No description provided for @m2ced0db7da19.
  ///
  /// In en, this message translates to:
  /// **'Actor / Time'**
  String get m2ced0db7da19;

  /// No description provided for @m61cc55aa0453.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get m61cc55aa0453;

  /// No description provided for @m36e03cb34de7.
  ///
  /// In en, this message translates to:
  /// **'Add a village, mauza, or local landmark before continuing.'**
  String get m36e03cb34de7;

  /// No description provided for @m44867d2672cb.
  ///
  /// In en, this message translates to:
  /// **'Add an asset title before continuing.'**
  String get m44867d2672cb;

  /// No description provided for @mda47f1809c6f.
  ///
  /// In en, this message translates to:
  /// **'Add context, restrictions or pilot remarks…'**
  String get mda47f1809c6f;

  /// No description provided for @mb28302f70ac5.
  ///
  /// In en, this message translates to:
  /// **'Add evidence preview'**
  String get mb28302f70ac5;

  /// No description provided for @m4933efb1d8bb.
  ///
  /// In en, this message translates to:
  /// **'Add Heritage'**
  String get m4933efb1d8bb;

  /// No description provided for @m172415f02e56.
  ///
  /// In en, this message translates to:
  /// **'added'**
  String get m172415f02e56;

  /// No description provided for @mb68734c25910.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get mb68734c25910;

  /// No description provided for @m0ae84aa12611.
  ///
  /// In en, this message translates to:
  /// **'Added:'**
  String get m0ae84aa12611;

  /// No description provided for @ma575655954e9.
  ///
  /// In en, this message translates to:
  /// **'Additional academic or institutional sources'**
  String get ma575655954e9;

  /// No description provided for @m4dc25e46a33c.
  ///
  /// In en, this message translates to:
  /// **'Admin Access Requests'**
  String get m4dc25e46a33c;

  /// No description provided for @m2b2fdc582eb7.
  ///
  /// In en, this message translates to:
  /// **'Admin applications are not connected in this prototype. No request was sent and no permissions changed.'**
  String get m2b2fdc582eb7;

  /// No description provided for @m9f1362cde54e.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get m9f1362cde54e;

  /// No description provided for @m7c2f1b1d3346.
  ///
  /// In en, this message translates to:
  /// **'Admin Request Detail'**
  String get m7c2f1b1d3346;

  /// No description provided for @m9d95f6cfdde3.
  ///
  /// In en, this message translates to:
  /// **'Admin request preview'**
  String get m9d95f6cfdde3;

  /// No description provided for @md090adf0da14.
  ///
  /// In en, this message translates to:
  /// **'Admin request preview fields'**
  String get md090adf0da14;

  /// No description provided for @mf0b36a594e3d.
  ///
  /// In en, this message translates to:
  /// **'Admin request preview result'**
  String get mf0b36a594e3d;

  /// No description provided for @m0eda564bdb03.
  ///
  /// In en, this message translates to:
  /// **'Admin Workspace Preview'**
  String get m0eda564bdb03;

  /// No description provided for @m568daac5d7ee.
  ///
  /// In en, this message translates to:
  /// **'Administration is not connected in this prototype. No live submissions, assigned permissions or publication actions are available.'**
  String get m568daac5d7ee;

  /// No description provided for @m07f7b6249afd.
  ///
  /// In en, this message translates to:
  /// **'Administration not connected'**
  String get m07f7b6249afd;

  /// No description provided for @me3efc29ef33a.
  ///
  /// In en, this message translates to:
  /// **'Administrative and publication actions are not connected. This preview is held in memory only and disappears when you reload or leave this screen.'**
  String get me3efc29ef33a;

  /// No description provided for @m8184c5d4423e.
  ///
  /// In en, this message translates to:
  /// **'Administrative changes will be recorded here when the service is connected.'**
  String get m8184c5d4423e;

  /// No description provided for @m9d246c8267bd.
  ///
  /// In en, this message translates to:
  /// **'Administrative Responsibilities'**
  String get m9d246c8267bd;

  /// No description provided for @m53027a6984f6.
  ///
  /// In en, this message translates to:
  /// **'Administrative workspace'**
  String get m53027a6984f6;

  /// No description provided for @m55268f78599c.
  ///
  /// In en, this message translates to:
  /// **'Administrative Workspace'**
  String get m55268f78599c;

  /// No description provided for @m0421f9e121a5.
  ///
  /// In en, this message translates to:
  /// **'Administrative workspace · Prototype preview'**
  String get m0421f9e121a5;

  /// No description provided for @mec74786448c0.
  ///
  /// In en, this message translates to:
  /// **'Administrator access proposal'**
  String get mec74786448c0;

  /// No description provided for @m6464c786d673.
  ///
  /// In en, this message translates to:
  /// **'Administrator Detail'**
  String get m6464c786d673;

  /// No description provided for @m7b14d2faf741.
  ///
  /// In en, this message translates to:
  /// **'Administrator Detail & Permissions'**
  String get m7b14d2faf741;

  /// No description provided for @m69189a95ef78.
  ///
  /// In en, this message translates to:
  /// **'administrators'**
  String get m69189a95ef78;

  /// No description provided for @m0d4d418ad5a0.
  ///
  /// In en, this message translates to:
  /// **'Administrators'**
  String get m0d4d418ad5a0;

  /// No description provided for @m0c323470f706.
  ///
  /// In en, this message translates to:
  /// **'Administrators operate only within assigned permissions.'**
  String get m0c323470f706;

  /// No description provided for @m3b6c64ffddb1.
  ///
  /// In en, this message translates to:
  /// **'Affected record'**
  String get m3b6c64ffddb1;

  /// No description provided for @m3f725c7723f0.
  ///
  /// In en, this message translates to:
  /// **'Ali Amjad\'s Clock & Keane Bridge'**
  String get m3f725c7723f0;

  /// No description provided for @mc23e24ed2f7e.
  ///
  /// In en, this message translates to:
  /// **'Ali Amjad’s Clock & Keane Bridge'**
  String get mc23e24ed2f7e;

  /// No description provided for @m48f00f040c83.
  ///
  /// In en, this message translates to:
  /// **'Ali Amjad\'s Clock is a nineteenth-century clock tower beside Chandnighat on the north bank of the Surma River. Government and published accounts consistently date it to 1874 and connect it with the Prithimpasha zamindar family. They differ on whether Ali Amjad Khan or his father, Ali Ahmed Khan, initiated the structure, so this prototype records the disagreement rather than assigning a definitive patron.'**
  String get m48f00f040c83;

  /// No description provided for @m6a72085653e4.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get m6a72085653e4;

  /// No description provided for @m049561d2ea54.
  ///
  /// In en, this message translates to:
  /// **'All (38)'**
  String get m049561d2ea54;

  /// No description provided for @mb215f98381d6.
  ///
  /// In en, this message translates to:
  /// **'All Areas'**
  String get mb215f98381d6;

  /// No description provided for @md9d9b8d30aca.
  ///
  /// In en, this message translates to:
  /// **'All candidates'**
  String get md9d9b8d30aca;

  /// No description provided for @m41b40e508324.
  ///
  /// In en, this message translates to:
  /// **'All Culture'**
  String get m41b40e508324;

  /// No description provided for @m656f294ebed6.
  ///
  /// In en, this message translates to:
  /// **'All highlights'**
  String get m656f294ebed6;

  /// No description provided for @m90f425ddc7b6.
  ///
  /// In en, this message translates to:
  /// **'All highlights will be available in a later build step.'**
  String get m90f425ddc7b6;

  /// No description provided for @m90f55b4a6a6b.
  ///
  /// In en, this message translates to:
  /// **'All Pillars'**
  String get m90f55b4a6a6b;

  /// No description provided for @m1f5c41d27cf9.
  ///
  /// In en, this message translates to:
  /// **'All pilot areas'**
  String get m1f5c41d27cf9;

  /// No description provided for @m449ff8beda2a.
  ///
  /// In en, this message translates to:
  /// **'All Pilot Areas'**
  String get m449ff8beda2a;

  /// No description provided for @m6405179d241b.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get m6405179d241b;

  /// No description provided for @m9cb29e734a6c.
  ///
  /// In en, this message translates to:
  /// **'All Statuses'**
  String get m9cb29e734a6c;

  /// No description provided for @med75d8aeac24.
  ///
  /// In en, this message translates to:
  /// **'All Upazilas'**
  String get med75d8aeac24;

  /// No description provided for @m3780bb7365ca.
  ///
  /// In en, this message translates to:
  /// **'Also known as Prithimpasha Nawab Bari, this living zamindari-era estate includes residential buildings, an ornate imambara, a mosque, and a large pond with masonry ghats.'**
  String get m3780bb7365ca;

  /// No description provided for @mecb187e20999.
  ///
  /// In en, this message translates to:
  /// **'Alternative review outcomes'**
  String get mecb187e20999;

  /// No description provided for @m78a57fffb589.
  ///
  /// In en, this message translates to:
  /// **'An access request does not grant administrator access.'**
  String get m78a57fffb589;

  /// No description provided for @mfa2556caf604.
  ///
  /// In en, this message translates to:
  /// **'An active shrine and mosque complex in central Sylhet associated with the fourteenth-century Sufi saint Shah Jalal and visited throughout the year.'**
  String get mfa2556caf604;

  /// No description provided for @m16f669703d82.
  ///
  /// In en, this message translates to:
  /// **'An authorized reviewer considers the contribution.'**
  String get m16f669703d82;

  /// No description provided for @m0341ac65414b.
  ///
  /// In en, this message translates to:
  /// **'An explicit valid proposal is required.'**
  String get m0341ac65414b;

  /// No description provided for @m6e22504bb4dc.
  ///
  /// In en, this message translates to:
  /// **'An illustrative event, not a saved edit or a live audit entry.'**
  String get m6e22504bb4dc;

  /// No description provided for @mecb4cc9bb13b.
  ///
  /// In en, this message translates to:
  /// **'Ancient upright stone slabs attributed to Khasi-Jaintia matriarchal tribal assemblies, locally acknowledged as ancestral boundary markers.'**
  String get mecb4cc9bb13b;

  /// No description provided for @mc68c44358b84.
  ///
  /// In en, this message translates to:
  /// **'Applicant Details'**
  String get mc68c44358b84;

  /// No description provided for @madc608f23929.
  ///
  /// In en, this message translates to:
  /// **'Applicant Information'**
  String get madc608f23929;

  /// No description provided for @m9fde20da0055.
  ///
  /// In en, this message translates to:
  /// **'Applicant Name'**
  String get m9fde20da0055;

  /// No description provided for @m61b7d0f4fad1.
  ///
  /// In en, this message translates to:
  /// **'Applicant Profile'**
  String get m61b7d0f4fad1;

  /// No description provided for @m01062fa6f521.
  ///
  /// In en, this message translates to:
  /// **'Approach carefully from a safe roadside stopping point, follow any site restrictions, avoid climbing or touching fragile masonry, and leave the structure and its surroundings undisturbed.'**
  String get m01062fa6f521;

  /// No description provided for @mefd3a660eff1.
  ///
  /// In en, this message translates to:
  /// **'Approval and publication are separate decisions.'**
  String get mefd3a660eff1;

  /// No description provided for @m4c3b95e98e8f.
  ///
  /// In en, this message translates to:
  /// **'Approval does not automatically publish a record. Public visibility requires a separate authorized decision.'**
  String get m4c3b95e98e8f;

  /// No description provided for @m3a00d52b1c3d.
  ///
  /// In en, this message translates to:
  /// **'Approval does not mean publication.'**
  String get m3a00d52b1c3d;

  /// No description provided for @m4383d349f11c.
  ///
  /// In en, this message translates to:
  /// **'Approval does not mean publication. These actions open a local confirmation preview only.'**
  String get m4383d349f11c;

  /// No description provided for @m5bac3beb1f7a.
  ///
  /// In en, this message translates to:
  /// **'Approve access'**
  String get m5bac3beb1f7a;

  /// No description provided for @mf861aeaf8915.
  ///
  /// In en, this message translates to:
  /// **'Approve Contribution'**
  String get mf861aeaf8915;

  /// No description provided for @m41b81eb8db1b.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get m41b81eb8db1b;

  /// No description provided for @mbc8932563def.
  ///
  /// In en, this message translates to:
  /// **'Archaeological Recognition'**
  String get mbc8932563def;

  /// No description provided for @mf1a1adfe0141.
  ///
  /// In en, this message translates to:
  /// **'Architectural Detail'**
  String get mf1a1adfe0141;

  /// No description provided for @m2f9a6ca5c0dd.
  ///
  /// In en, this message translates to:
  /// **'Architectural Ensemble'**
  String get m2f9a6ca5c0dd;

  /// No description provided for @m19af078accf4.
  ///
  /// In en, this message translates to:
  /// **'Architectural Heritage'**
  String get m19af078accf4;

  /// No description provided for @m238215d343de.
  ///
  /// In en, this message translates to:
  /// **'Archival Description'**
  String get m238215d343de;

  /// No description provided for @m9b581d1c94f6.
  ///
  /// In en, this message translates to:
  /// **'Archive · BD-SYL'**
  String get m9b581d1c94f6;

  /// No description provided for @m2745debaa64a.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get m2745debaa64a;

  /// No description provided for @m1fbc5ab39864.
  ///
  /// In en, this message translates to:
  /// **'Area filter'**
  String get m1fbc5ab39864;

  /// No description provided for @md8df99f98852.
  ///
  /// In en, this message translates to:
  /// **'Asset Title / ঐতিহ্যবাহী নাম'**
  String get md8df99f98852;

  /// No description provided for @ma9f0887a52b2.
  ///
  /// In en, this message translates to:
  /// **'Associated city landmark • Sylhet'**
  String get ma9f0887a52b2;

  /// No description provided for @m83282838fcb9.
  ///
  /// In en, this message translates to:
  /// **'Associated landmark • Sylhet city'**
  String get m83282838fcb9;

  /// No description provided for @m8bde825e024a.
  ///
  /// In en, this message translates to:
  /// **'Atlas will be available with mapping in a later step.'**
  String get m8bde825e024a;

  /// No description provided for @meae1f776782c.
  ///
  /// In en, this message translates to:
  /// **'Attached field evidence preview'**
  String get meae1f776782c;

  /// No description provided for @m8b39de954e47.
  ///
  /// In en, this message translates to:
  /// **'Attribution and prototype-use notices remain in Image Credits. Detailed rights-management tools are deferred.'**
  String get m8b39de954e47;

  /// No description provided for @macdac205f5e2.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get macdac205f5e2;

  /// No description provided for @m54990a0df396.
  ///
  /// In en, this message translates to:
  /// **'Authentication is not connected. No login or account creation occurred.'**
  String get m54990a0df396;

  /// No description provided for @m0e39c1690b05.
  ///
  /// In en, this message translates to:
  /// **'Authentication not connected'**
  String get m0e39c1690b05;

  /// No description provided for @m3176c188c2f7.
  ///
  /// In en, this message translates to:
  /// **'Authentication preview result'**
  String get m3176c188c2f7;

  /// No description provided for @mdd45bf5970a3.
  ///
  /// In en, this message translates to:
  /// **'Auto-saved'**
  String get mdd45bf5970a3;

  /// No description provided for @m567eca845413.
  ///
  /// In en, this message translates to:
  /// **'Auto-saved just now'**
  String get m567eca845413;

  /// No description provided for @m71fceff68d9d.
  ///
  /// In en, this message translates to:
  /// **'Avoid presenting one performance as representative of every Sylheti community.'**
  String get m71fceff68d9d;

  /// No description provided for @mb52b36b7269f.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get mb52b36b7269f;

  /// No description provided for @md0de7c013cc3.
  ///
  /// In en, this message translates to:
  /// **'Back to Activity & Audit'**
  String get md0de7c013cc3;

  /// No description provided for @m666367165a4f.
  ///
  /// In en, this message translates to:
  /// **'Back to Activity &amp; Audit'**
  String get m666367165a4f;

  /// No description provided for @mdd11a43a772b.
  ///
  /// In en, this message translates to:
  /// **'Back to Add Heritage'**
  String get mdd11a43a772b;

  /// No description provided for @m1db51bab78b1.
  ///
  /// In en, this message translates to:
  /// **'Back to Admin Dashboard'**
  String get m1db51bab78b1;

  /// No description provided for @mc97bc895fa9d.
  ///
  /// In en, this message translates to:
  /// **'Back to Administrators'**
  String get mc97bc895fa9d;

  /// No description provided for @m7e1434b4a3c2.
  ///
  /// In en, this message translates to:
  /// **'Back to Citizen App'**
  String get m7e1434b4a3c2;

  /// No description provided for @m589b5259619c.
  ///
  /// In en, this message translates to:
  /// **'Back to disconnected queue'**
  String get m589b5259619c;

  /// No description provided for @m24295cd5e0fa.
  ///
  /// In en, this message translates to:
  /// **'Back to Editing'**
  String get m24295cd5e0fa;

  /// No description provided for @m38824a3d1818.
  ///
  /// In en, this message translates to:
  /// **'Back to Explore'**
  String get m38824a3d1818;

  /// No description provided for @m18f00e1900c8.
  ///
  /// In en, this message translates to:
  /// **'Back to Heritage Records'**
  String get m18f00e1900c8;

  /// No description provided for @ma4f524eff464.
  ///
  /// In en, this message translates to:
  /// **'Back to Media Library'**
  String get ma4f524eff464;

  /// No description provided for @m03aa25acbd14.
  ///
  /// In en, this message translates to:
  /// **'Back to My Drafts'**
  String get m03aa25acbd14;

  /// No description provided for @m55f5e08a5901.
  ///
  /// In en, this message translates to:
  /// **'Back to My Submissions'**
  String get m55f5e08a5901;

  /// No description provided for @m50d13f8a471a.
  ///
  /// In en, this message translates to:
  /// **'Back to Places Vault'**
  String get m50d13f8a471a;

  /// No description provided for @m14f5f8853df1.
  ///
  /// In en, this message translates to:
  /// **'Back to Requests'**
  String get m14f5f8853df1;

  /// No description provided for @me3a45b0c6351.
  ///
  /// In en, this message translates to:
  /// **'Back to Review Queue'**
  String get me3a45b0c6351;

  /// No description provided for @ma9d4ce08e5b2.
  ///
  /// In en, this message translates to:
  /// **'Back to Status Manager'**
  String get ma9d4ce08e5b2;

  /// No description provided for @m2780eb7e4bb4.
  ///
  /// In en, this message translates to:
  /// **'Back to Tags Manager'**
  String get m2780eb7e4bb4;

  /// No description provided for @m67bbedbe4131.
  ///
  /// In en, this message translates to:
  /// **'Back to User Profile'**
  String get m67bbedbe4131;

  /// No description provided for @m80d56263fd58.
  ///
  /// In en, this message translates to:
  /// **'Back to Verification Manager'**
  String get m80d56263fd58;

  /// No description provided for @m82b211c20390.
  ///
  /// In en, this message translates to:
  /// **'Background or Community Connection'**
  String get m82b211c20390;

  /// No description provided for @m9c152541c428.
  ///
  /// In en, this message translates to:
  /// **'Bagerhat Sadar / বাগেরহাট সদর'**
  String get m9c152541c428;

  /// No description provided for @ma6e0a5022ae9.
  ///
  /// In en, this message translates to:
  /// **'Bangla Name'**
  String get ma6e0a5022ae9;

  /// No description provided for @m02e48b1b6b6f.
  ///
  /// In en, this message translates to:
  /// **'Bangla name (optional)'**
  String get m02e48b1b6b6f;

  /// No description provided for @m2cd6a452384e.
  ///
  /// In en, this message translates to:
  /// **'Bangla Title'**
  String get m2cd6a452384e;

  /// No description provided for @m9fd94d8775ed.
  ///
  /// In en, this message translates to:
  /// **'Bhatpara, Jaintiapur'**
  String get m9fd94d8775ed;

  /// No description provided for @m908facaa8e82.
  ///
  /// In en, this message translates to:
  /// **'Bhobanipur Ancient Menhir'**
  String get m908facaa8e82;

  /// No description provided for @m15f9152a6cab.
  ///
  /// In en, this message translates to:
  /// **'Blue-and-white entrance building at the Shah Jalal Dargah complex beneath palm trees'**
  String get m15f9152a6cab;

  /// No description provided for @m91693136414f.
  ///
  /// In en, this message translates to:
  /// **'Bookmark place'**
  String get m91693136414f;

  /// No description provided for @mb6c3eb0442f4.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks could not be saved on this device. Your selection remains available for this session.'**
  String get mb6c3eb0442f4;

  /// No description provided for @m4e1a14348ed6.
  ///
  /// In en, this message translates to:
  /// **'Both landmarks have histories of wartime damage, repair and continuing public concern for their preservation.'**
  String get m4e1a14348ed6;

  /// No description provided for @mdd9381ce8b29.
  ///
  /// In en, this message translates to:
  /// **'Bowls and trays displaying orange and white sweets at Gopal Misti Ghor'**
  String get mdd9381ce8b29;

  /// No description provided for @m161214b3069c.
  ///
  /// In en, this message translates to:
  /// **'Browse existing non-authoritative pilot records and open a local editing preview.'**
  String get m161214b3069c;

  /// No description provided for @m9d4e57a0499e.
  ///
  /// In en, this message translates to:
  /// **'Browse existing pilot photographs and their usage.'**
  String get m9d4e57a0499e;

  /// No description provided for @m278bd8000974.
  ///
  /// In en, this message translates to:
  /// **'Browse illustrative administrators and inspect example access settings.'**
  String get m278bd8000974;

  /// No description provided for @m13337b58aca8.
  ///
  /// In en, this message translates to:
  /// **'Browse illustrative applications and preview access decisions.'**
  String get m13337b58aca8;

  /// No description provided for @me6ad9f14d57b.
  ///
  /// In en, this message translates to:
  /// **'Browse local pilot records without changing verification or publication status.'**
  String get me6ad9f14d57b;

  /// No description provided for @m3dfa00d3378b.
  ///
  /// In en, this message translates to:
  /// **'Browse local pilot records. No live verification queue or saved decisions are available.'**
  String get m3dfa00d3378b;

  /// No description provided for @m544b4655cc49.
  ///
  /// In en, this message translates to:
  /// **'Browse nearby heritage'**
  String get m544b4655cc49;

  /// No description provided for @ma4e23c943507.
  ///
  /// In en, this message translates to:
  /// **'Browse photographs used across the Sylhet pilot.'**
  String get ma4e23c943507;

  /// No description provided for @mcbfb9d22db3a.
  ///
  /// In en, this message translates to:
  /// **'Browse the pilot’s Places, Food and Culture records.'**
  String get mcbfb9d22db3a;

  /// No description provided for @m30282e536390.
  ///
  /// In en, this message translates to:
  /// **'Busy hilltop shrine and mosque complex with steps and courtyards'**
  String get m30282e536390;

  /// No description provided for @m72ba9f86ce52.
  ///
  /// In en, this message translates to:
  /// **'Busy urban riverfront with bridge approaches, steps and mixed traffic'**
  String get m72ba9f86ce52;

  /// No description provided for @m77dfd2135f4d.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get m77dfd2135f4d;

  /// No description provided for @m24adaef74f44.
  ///
  /// In en, this message translates to:
  /// **'Cancel Changes'**
  String get m24adaef74f44;

  /// No description provided for @mb014df8c3b6b.
  ///
  /// In en, this message translates to:
  /// **'Cancel Preview'**
  String get mb014df8c3b6b;

  /// No description provided for @md7d87ee0d9af.
  ///
  /// In en, this message translates to:
  /// **'Candidate does not mean verified heritage'**
  String get md7d87ee0d9af;

  /// No description provided for @m29000ce8bb29.
  ///
  /// In en, this message translates to:
  /// **'Candidate dossier'**
  String get m29000ce8bb29;

  /// No description provided for @m627269270c11.
  ///
  /// In en, this message translates to:
  /// **'Chandnighat, Surma Riverfront, Sylhet Sadar, Bangladesh'**
  String get m627269270c11;

  /// No description provided for @m754a8877cd2d.
  ///
  /// In en, this message translates to:
  /// **'Change Note'**
  String get m754a8877cd2d;

  /// No description provided for @m4b811395d29c.
  ///
  /// In en, this message translates to:
  /// **'Change Notes'**
  String get m4b811395d29c;

  /// No description provided for @m78b2710ee916.
  ///
  /// In en, this message translates to:
  /// **'Change Notes (optional)'**
  String get m78b2710ee916;

  /// No description provided for @mdd75708344b4.
  ///
  /// In en, this message translates to:
  /// **'Change: {arg0}'**
  String mdd75708344b4(String arg0);

  /// No description provided for @m6e2c05f984bc.
  ///
  /// In en, this message translates to:
  /// **'Changes discarded. No tag or record assignment was changed.'**
  String get m6e2c05f984bc;

  /// No description provided for @mfa7c4346c034.
  ///
  /// In en, this message translates to:
  /// **'Changes Preview Summary'**
  String get mfa7c4346c034;

  /// No description provided for @mee8a655e28de.
  ///
  /// In en, this message translates to:
  /// **'Changes Previewed'**
  String get mee8a655e28de;

  /// No description provided for @m624adaa5eee6.
  ///
  /// In en, this message translates to:
  /// **'Changes Requested'**
  String get m624adaa5eee6;

  /// No description provided for @mb986c9551603.
  ///
  /// In en, this message translates to:
  /// **'Changes stay in this screen only. No record will be updated or published.'**
  String get mb986c9551603;

  /// No description provided for @mc87a9f188a2b.
  ///
  /// In en, this message translates to:
  /// **'Changes Summary'**
  String get mc87a9f188a2b;

  /// No description provided for @m9e818e332a35.
  ///
  /// In en, this message translates to:
  /// **'Changing district clears an incompatible upazila.'**
  String get m9e818e332a35;

  /// No description provided for @mb9ba3848e0ec.
  ///
  /// In en, this message translates to:
  /// **'Chant narration excerpt'**
  String get mb9ba3848e0ec;

  /// No description provided for @m6d042e3303df.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted fields before previewing your request.'**
  String get m6d042e3303df;

  /// No description provided for @me95303eeec18.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted fields. No login or account creation occurred.'**
  String get me95303eeec18;

  /// No description provided for @md4b06bff134d.
  ///
  /// In en, this message translates to:
  /// **'Checklist Selections'**
  String get md4b06bff134d;

  /// No description provided for @m478407e21f25.
  ///
  /// In en, this message translates to:
  /// **'Checklist selections are for this local preview only.'**
  String get m478407e21f25;

  /// No description provided for @m8731adaaaa20.
  ///
  /// In en, this message translates to:
  /// **'checks selected in this preview'**
  String get m8731adaaaa20;

  /// No description provided for @m3f241a676b86.
  ///
  /// In en, this message translates to:
  /// **'Choose a decision for this local preview. No application is processed.'**
  String get m3f241a676b86;

  /// No description provided for @mefbb0234ba34.
  ///
  /// In en, this message translates to:
  /// **'Choose a district'**
  String get mefbb0234ba34;

  /// No description provided for @m93d690d04037.
  ///
  /// In en, this message translates to:
  /// **'Choose a pillar'**
  String get m93d690d04037;

  /// No description provided for @m1371da2c9477.
  ///
  /// In en, this message translates to:
  /// **'Choose a pillar for this preview.'**
  String get m1371da2c9477;

  /// No description provided for @mb6bbb794af81.
  ///
  /// In en, this message translates to:
  /// **'Choose a pilot district.'**
  String get mb6bbb794af81;

  /// No description provided for @m212ee097912b.
  ///
  /// In en, this message translates to:
  /// **'Choose a proposed decision.'**
  String get m212ee097912b;

  /// No description provided for @m0de0e3ec55ca.
  ///
  /// In en, this message translates to:
  /// **'Choose a proposed publication visibility for this preview.'**
  String get m0de0e3ec55ca;

  /// No description provided for @m7154efdaa4b8.
  ///
  /// In en, this message translates to:
  /// **'Choose a proposed review outcome for this preview.'**
  String get m7154efdaa4b8;

  /// No description provided for @m9a813c118186.
  ///
  /// In en, this message translates to:
  /// **'Choose an example access status.'**
  String get m9a813c118186;

  /// No description provided for @m4292a0b77dd0.
  ///
  /// In en, this message translates to:
  /// **'Choose an upazila'**
  String get m4292a0b77dd0;

  /// No description provided for @m7f7805a9c33a.
  ///
  /// In en, this message translates to:
  /// **'Choose an upazila within the selected district.'**
  String get m7f7805a9c33a;

  /// No description provided for @m6c2e4498538d.
  ///
  /// In en, this message translates to:
  /// **'Choose only the listed example permissions.'**
  String get m6c2e4498538d;

  /// No description provided for @m4083f9235f49.
  ///
  /// In en, this message translates to:
  /// **'Choose pilot location'**
  String get m4083f9235f49;

  /// No description provided for @m4f0d4a3e5807.
  ///
  /// In en, this message translates to:
  /// **'Choose survey scope'**
  String get m4f0d4a3e5807;

  /// No description provided for @m1ee9cc3793a0.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get m1ee9cc3793a0;

  /// No description provided for @m41fe657dafa1.
  ///
  /// In en, this message translates to:
  /// **'Choosing an option does not configure real access permissions or server rules.'**
  String get m41fe657dafa1;

  /// No description provided for @m7897e9d46823.
  ///
  /// In en, this message translates to:
  /// **'Circular group formation'**
  String get m7897e9d46823;

  /// No description provided for @m7800c9883b5e.
  ///
  /// In en, this message translates to:
  /// **'Citizen contributions must be reviewed before publication.'**
  String get m7800c9883b5e;

  /// No description provided for @mc7dc17e1b312.
  ///
  /// In en, this message translates to:
  /// **'Citizen contributions will appear here when submission services are connected. Review access depends on assigned scope and permissions.'**
  String get mc7dc17e1b312;

  /// No description provided for @m55d38f061c44.
  ///
  /// In en, this message translates to:
  /// **'Citizen stewardship'**
  String get m55d38f061c44;

  /// No description provided for @m482cfd887ed1.
  ///
  /// In en, this message translates to:
  /// **'Citizen workspace'**
  String get m482cfd887ed1;

  /// No description provided for @m9c6ad7b413db.
  ///
  /// In en, this message translates to:
  /// **'Classifications'**
  String get m9c6ad7b413db;

  /// No description provided for @m853f18fd6216.
  ///
  /// In en, this message translates to:
  /// **'Clear culture search'**
  String get m853f18fd6216;

  /// No description provided for @m664b15556ca6.
  ///
  /// In en, this message translates to:
  /// **'Clear Example Fields'**
  String get m664b15556ca6;

  /// No description provided for @m381c4bf1d409.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get m381c4bf1d409;

  /// No description provided for @m6ce262e420d2.
  ///
  /// In en, this message translates to:
  /// **'Clear food search'**
  String get m6ce262e420d2;

  /// No description provided for @m52ad21922449.
  ///
  /// In en, this message translates to:
  /// **'Clear saved heritage search'**
  String get m52ad21922449;

  /// No description provided for @m67300d0fed7c.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get m67300d0fed7c;

  /// No description provided for @ma5654a379120.
  ///
  /// In en, this message translates to:
  /// **'Cleared'**
  String get ma5654a379120;

  /// No description provided for @md5ea61f89a91.
  ///
  /// In en, this message translates to:
  /// **'CLEARED'**
  String get md5ea61f89a91;

  /// No description provided for @md493bc8b06aa.
  ///
  /// In en, this message translates to:
  /// **'Clock tower: 1874 • Keane Bridge: opened 1936 • Surma Riverfront'**
  String get md493bc8b06aa;

  /// No description provided for @mc8669528f031.
  ///
  /// In en, this message translates to:
  /// **'Close access preview'**
  String get mc8669528f031;

  /// No description provided for @m36e1f9571ba4.
  ///
  /// In en, this message translates to:
  /// **'Close changes preview'**
  String get m36e1f9571ba4;

  /// No description provided for @m5b13d152f309.
  ///
  /// In en, this message translates to:
  /// **'Close draft summary'**
  String get m5b13d152f309;

  /// No description provided for @m25d23f824379.
  ///
  /// In en, this message translates to:
  /// **'Close Evidence Preview'**
  String get m25d23f824379;

  /// No description provided for @m5f86867256b9.
  ///
  /// In en, this message translates to:
  /// **'Close language selector'**
  String get m5f86867256b9;

  /// No description provided for @m6d6a8c423f90.
  ///
  /// In en, this message translates to:
  /// **'Close location selector'**
  String get m6d6a8c423f90;

  /// No description provided for @m5541f1e82c84.
  ///
  /// In en, this message translates to:
  /// **'Close new tag preview'**
  String get m5541f1e82c84;

  /// No description provided for @med326ddc1511.
  ///
  /// In en, this message translates to:
  /// **'Close Preview'**
  String get med326ddc1511;

  /// No description provided for @mdc5c841922ee.
  ///
  /// In en, this message translates to:
  /// **'Close preview dialog'**
  String get mdc5c841922ee;

  /// No description provided for @mec38a81772c6.
  ///
  /// In en, this message translates to:
  /// **'Close Super Admin menu'**
  String get mec38a81772c6;

  /// No description provided for @mc222149daa5c.
  ///
  /// In en, this message translates to:
  /// **'Close workspace menu'**
  String get mc222149daa5c;

  /// No description provided for @m110f0eb42a4c.
  ///
  /// In en, this message translates to:
  /// **'Collective singing'**
  String get m110f0eb42a4c;

  /// No description provided for @m5aa930542398.
  ///
  /// In en, this message translates to:
  /// **'Colonial Landmark'**
  String get m5aa930542398;

  /// No description provided for @m1a8c6ac0f256.
  ///
  /// In en, this message translates to:
  /// **'Community evidence'**
  String get m1a8c6ac0f256;

  /// No description provided for @md0f5c0876202.
  ///
  /// In en, this message translates to:
  /// **'Community Festival'**
  String get md0f5c0876202;

  /// No description provided for @m902bab706b99.
  ///
  /// In en, this message translates to:
  /// **'Community Memory'**
  String get m902bab706b99;

  /// No description provided for @m6e26928d02cc.
  ///
  /// In en, this message translates to:
  /// **'Community significance supported by reliable local evidence'**
  String get m6e26928d02cc;

  /// No description provided for @m45d06f1ada71.
  ///
  /// In en, this message translates to:
  /// **'Community Traditions'**
  String get m45d06f1ada71;

  /// No description provided for @ma343ecc3309c.
  ///
  /// In en, this message translates to:
  /// **'Community visibility does not automatically make cultural knowledge appropriate for unrestricted publication. Records must respect consent, sacred boundaries, localized oral memory, and community publication decisions.'**
  String get ma343ecc3309c;

  /// No description provided for @m369d04875d6f.
  ///
  /// In en, this message translates to:
  /// **'Community volunteer'**
  String get m369d04875d6f;

  /// No description provided for @m81e6c2856136.
  ///
  /// In en, this message translates to:
  /// **'Community-reviewed terminology'**
  String get m81e6c2856136;

  /// No description provided for @m2a03ee43fbae.
  ///
  /// In en, this message translates to:
  /// **'Compare proposed changes locally. No record is updated or published.'**
  String get m2a03ee43fbae;

  /// No description provided for @me19e83849714.
  ///
  /// In en, this message translates to:
  /// **'Completed in example'**
  String get me19e83849714;

  /// No description provided for @m54c860e3d9ab.
  ///
  /// In en, this message translates to:
  /// **'Compressed for web delivery.'**
  String get m54c860e3d9ab;

  /// No description provided for @me68aa117519a.
  ///
  /// In en, this message translates to:
  /// **'Confirm Decision Preview'**
  String get me68aa117519a;

  /// No description provided for @m311de40d0db0.
  ///
  /// In en, this message translates to:
  /// **'Confirm Local Preview'**
  String get m311de40d0db0;

  /// No description provided for @m6d115e17db3a.
  ///
  /// In en, this message translates to:
  /// **'confirm password'**
  String get m6d115e17db3a;

  /// No description provided for @mc2d404cb7bad.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get mc2d404cb7bad;

  /// No description provided for @m9b86a06df395.
  ///
  /// In en, this message translates to:
  /// **'Confirm preview: {arg0}'**
  String m9b86a06df395(String arg0);

  /// No description provided for @md506af4e365a.
  ///
  /// In en, this message translates to:
  /// **'Connected Heritage'**
  String get md506af4e365a;

  /// No description provided for @m4fb98421e098.
  ///
  /// In en, this message translates to:
  /// **'Connected Pilot Records'**
  String get m4fb98421e098;

  /// No description provided for @mdf8048e4761f.
  ///
  /// In en, this message translates to:
  /// **'Consent and publication level'**
  String get mdf8048e4761f;

  /// No description provided for @m8bdaac17a669.
  ///
  /// In en, this message translates to:
  /// **'Consider community consent, private residences, sensitive locations and media permission before public release.'**
  String get m8bdaac17a669;

  /// No description provided for @m67f5a5461bad.
  ///
  /// In en, this message translates to:
  /// **'Content Status'**
  String get m67f5a5461bad;

  /// No description provided for @m62a3f290d34e.
  ///
  /// In en, this message translates to:
  /// **'Content status comes from existing prototype fixtures. Publication metadata is not connected.'**
  String get m62a3f290d34e;

  /// No description provided for @m52286d055d0d.
  ///
  /// In en, this message translates to:
  /// **'Content status is not the same as official verification.'**
  String get m52286d055d0d;

  /// No description provided for @mcc715dfcd85d.
  ///
  /// In en, this message translates to:
  /// **'Continue Editing'**
  String get mcc715dfcd85d;

  /// No description provided for @mad25f3c2f754.
  ///
  /// In en, this message translates to:
  /// **'Continue your heritage draft and follow your contributions.'**
  String get mad25f3c2f754;

  /// No description provided for @m22fdcee1c005.
  ///
  /// In en, this message translates to:
  /// **'Continue your local heritage draft.'**
  String get m22fdcee1c005;

  /// No description provided for @m58e227e6ca35.
  ///
  /// In en, this message translates to:
  /// **'Continue your locally saved heritage draft. Submission tracking is not connected in this pilot.'**
  String get m58e227e6ca35;

  /// No description provided for @m296a567c029c.
  ///
  /// In en, this message translates to:
  /// **'Continuing devotional practice, oral traditions and public visitation connect the site to generations of local memory.'**
  String get m296a567c029c;

  /// No description provided for @md8df687485ee.
  ///
  /// In en, this message translates to:
  /// **'Contribute an Asset'**
  String get md8df687485ee;

  /// No description provided for @m97e6243b3fb9.
  ///
  /// In en, this message translates to:
  /// **'Contribute Heritage'**
  String get m97e6243b3fb9;

  /// No description provided for @md1039ca21cbe.
  ///
  /// In en, this message translates to:
  /// **'Contribute Heritage / অবদান রাখুন'**
  String get md1039ca21cbe;

  /// No description provided for @m80ca2f38ed22.
  ///
  /// In en, this message translates to:
  /// **'Contribution approval, verification and publication are separate decisions.'**
  String get m80ca2f38ed22;

  /// No description provided for @m9c2f194b4d4c.
  ///
  /// In en, this message translates to:
  /// **'Contribution approval, verification and publication are separate decisions. Source Reviewed does not mean officially verified.'**
  String get m9c2f194b4d4c;

  /// No description provided for @mf2115b9c77d9.
  ///
  /// In en, this message translates to:
  /// **'Contribution progress: step 1 of 4'**
  String get mf2115b9c77d9;

  /// No description provided for @m19f22a970083.
  ///
  /// In en, this message translates to:
  /// **'Contribution Queue'**
  String get m19f22a970083;

  /// No description provided for @m35cd9eaefbe5.
  ///
  /// In en, this message translates to:
  /// **'Contribution Review'**
  String get m35cd9eaefbe5;

  /// No description provided for @mb80593c52c9e.
  ///
  /// In en, this message translates to:
  /// **'Contribution review example'**
  String get mb80593c52c9e;

  /// No description provided for @mccc87382cd24.
  ///
  /// In en, this message translates to:
  /// **'Contribution review, verification and publication are separate responsibilities.'**
  String get mccc87382cd24;

  /// No description provided for @m7fa3cf2b133a.
  ///
  /// In en, this message translates to:
  /// **'Contribution Reviews'**
  String get m7fa3cf2b133a;

  /// No description provided for @m0f4746ef0e5e.
  ///
  /// In en, this message translates to:
  /// **'Contribution title'**
  String get m0f4746ef0e5e;

  /// No description provided for @m978b8635bc17.
  ///
  /// In en, this message translates to:
  /// **'Contribution workspace'**
  String get m978b8635bc17;

  /// No description provided for @m40dd198b5323.
  ///
  /// In en, this message translates to:
  /// **'Contributions Awaiting Review'**
  String get m40dd198b5323;

  /// No description provided for @m706e250b3d42.
  ///
  /// In en, this message translates to:
  /// **'Contributions will appear when submission services are connected. Viewing this workspace does not grant review access.'**
  String get m706e250b3d42;

  /// No description provided for @m7e73524b4868.
  ///
  /// In en, this message translates to:
  /// **'Contributor workspace'**
  String get m7e73524b4868;

  /// No description provided for @mf6e7b2027577.
  ///
  /// In en, this message translates to:
  /// **'Coordinates copied: {arg0}'**
  String mf6e7b2027577(String arg0);

  /// No description provided for @m2a243e774d71.
  ///
  /// In en, this message translates to:
  /// **'Coordinates copied.'**
  String get m2a243e774d71;

  /// No description provided for @md0b6ea0384e0.
  ///
  /// In en, this message translates to:
  /// **'Coordinates pending verification'**
  String get md0b6ea0384e0;

  /// No description provided for @m980873e25e60.
  ///
  /// In en, this message translates to:
  /// **'Coordinates: {arg0}'**
  String m980873e25e60(String arg0);

  /// No description provided for @maf74f7c5362a.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get maf74f7c5362a;

  /// No description provided for @m9d9082bf017a.
  ///
  /// In en, this message translates to:
  /// **'Count unavailable'**
  String get m9d9082bf017a;

  /// No description provided for @meff4fd865f1a.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get meff4fd865f1a;

  /// No description provided for @m817b79b0af2d.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get m817b79b0af2d;

  /// No description provided for @m1db19285e437.
  ///
  /// In en, this message translates to:
  /// **'Culture'**
  String get m1db19285e437;

  /// No description provided for @m0c3bc674838b.
  ///
  /// In en, this message translates to:
  /// **'Culture detail photograph'**
  String get m0c3bc674838b;

  /// No description provided for @mdb02f3033a0c.
  ///
  /// In en, this message translates to:
  /// **'Culture record'**
  String get mdb02f3033a0c;

  /// No description provided for @me9c5c27447e5.
  ///
  /// In en, this message translates to:
  /// **'Culture records'**
  String get me9c5c27447e5;

  /// No description provided for @mf113eed5937d.
  ///
  /// In en, this message translates to:
  /// **'Culture Vault'**
  String get mf113eed5937d;

  /// No description provided for @mb7f184d2bf70.
  ///
  /// In en, this message translates to:
  /// **'Curatorial Change Note'**
  String get mb7f184d2bf70;

  /// No description provided for @m4fc0e2bc8073.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get m4fc0e2bc8073;

  /// No description provided for @m06db444e9a7e.
  ///
  /// In en, this message translates to:
  /// **'Current content status'**
  String get m06db444e9a7e;

  /// No description provided for @m61b9570b246a.
  ///
  /// In en, this message translates to:
  /// **'Current Content Status'**
  String get m61b9570b246a;

  /// No description provided for @ma17ccb36cfcc.
  ///
  /// In en, this message translates to:
  /// **'Current Content Status (Unchanged)'**
  String get ma17ccb36cfcc;

  /// No description provided for @m3ae44a7ec788.
  ///
  /// In en, this message translates to:
  /// **'Current example'**
  String get m3ae44a7ec788;

  /// No description provided for @me6f53afed574.
  ///
  /// In en, this message translates to:
  /// **'Current example value'**
  String get me6f53afed574;

  /// No description provided for @m3e3ffcd4b574.
  ///
  /// In en, this message translates to:
  /// **'Current in example'**
  String get m3e3ffcd4b574;

  /// No description provided for @m7f05befcb064.
  ///
  /// In en, this message translates to:
  /// **'Current pilot'**
  String get m7f05befcb064;

  /// No description provided for @m34ff405d20d1.
  ///
  /// In en, this message translates to:
  /// **'Current prototype record'**
  String get m34ff405d20d1;

  /// No description provided for @m3fde292d9a5f.
  ///
  /// In en, this message translates to:
  /// **'Current record status'**
  String get m3fde292d9a5f;

  /// No description provided for @mb934352f18c8.
  ///
  /// In en, this message translates to:
  /// **'Current reference'**
  String get mb934352f18c8;

  /// No description provided for @ma2deaeecd29d.
  ///
  /// In en, this message translates to:
  /// **'Current References'**
  String get ma2deaeecd29d;

  /// No description provided for @m6b20cda506b3.
  ///
  /// In en, this message translates to:
  /// **'Current Wording (Example)'**
  String get m6b20cda506b3;

  /// No description provided for @m42926f02910c.
  ///
  /// In en, this message translates to:
  /// **'Custodial ethics'**
  String get m42926f02910c;

  /// No description provided for @m568ce96da425.
  ///
  /// In en, this message translates to:
  /// **'Custodial ethics protocol'**
  String get m568ce96da425;

  /// No description provided for @md89b89cfffde.
  ///
  /// In en, this message translates to:
  /// **'Damage, Repair and Continuity'**
  String get md89b89cfffde;

  /// No description provided for @mf727b12816e4.
  ///
  /// In en, this message translates to:
  /// **'Dargah Mahalla'**
  String get mf727b12816e4;

  /// No description provided for @m7bea571e8e4a.
  ///
  /// In en, this message translates to:
  /// **'Dargah Mahalla, Sylhet Sadar'**
  String get m7bea571e8e4a;

  /// No description provided for @m13e75b86d373.
  ///
  /// In en, this message translates to:
  /// **'Dargah Mahalla, Sylhet Sadar, Bangladesh'**
  String get m13e75b86d373;

  /// No description provided for @md87f47b47e4d.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get md87f47b47e4d;

  /// No description provided for @me3735431828c.
  ///
  /// In en, this message translates to:
  /// **'Decision Actions'**
  String get me3735431828c;

  /// No description provided for @ma5858aa46030.
  ///
  /// In en, this message translates to:
  /// **'Decision preview only. Nothing was sent to a server or published.'**
  String get ma5858aa46030;

  /// No description provided for @m9b9ba6115dd0.
  ///
  /// In en, this message translates to:
  /// **'Decision Preview Summary'**
  String get m9b9ba6115dd0;

  /// No description provided for @m9a76f3cbfe0f.
  ///
  /// In en, this message translates to:
  /// **'Decision Summary'**
  String get m9a76f3cbfe0f;

  /// No description provided for @md4ad89e07c49.
  ///
  /// In en, this message translates to:
  /// **'Demo counts'**
  String get md4ad89e07c49;

  /// No description provided for @m4e58fe70a4ed.
  ///
  /// In en, this message translates to:
  /// **'Demo distances'**
  String get m4e58fe70a4ed;

  /// No description provided for @m39339e8244ca.
  ///
  /// In en, this message translates to:
  /// **'Demo grid: 25.1322° N, 92.1198° E'**
  String get m39339e8244ca;

  /// No description provided for @m896391e6695c.
  ///
  /// In en, this message translates to:
  /// **'Demo location: {arg0}'**
  String m896391e6695c(String arg0);

  /// No description provided for @m8ad6844bb04e.
  ///
  /// In en, this message translates to:
  /// **'Demo scope'**
  String get m8ad6844bb04e;

  /// No description provided for @m62e83e6f7d17.
  ///
  /// In en, this message translates to:
  /// **'Describe your proposed changes'**
  String get m62e83e6f7d17;

  /// No description provided for @m55f8ebc805e6.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get m55f8ebc805e6;

  /// No description provided for @m388de6fa3aa3.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get m388de6fa3aa3;

  /// No description provided for @me04c578c75dc.
  ///
  /// In en, this message translates to:
  /// **'Description & Cultural Lore'**
  String get me04c578c75dc;

  /// No description provided for @m54438a051e1e.
  ///
  /// In en, this message translates to:
  /// **'Description & Cultural Lore / বিবরণ ও মৌখিক ইতিহাস'**
  String get m54438a051e1e;

  /// No description provided for @m38306867fe17.
  ///
  /// In en, this message translates to:
  /// **'Description & Verified Chronology'**
  String get m38306867fe17;

  /// No description provided for @m741b38f5db9a.
  ///
  /// In en, this message translates to:
  /// **'Descriptive Alt Text'**
  String get m741b38f5db9a;

  /// No description provided for @m773a3b986de1.
  ///
  /// In en, this message translates to:
  /// **'destinations'**
  String get m773a3b986de1;

  /// No description provided for @mbd09fabc4b32.
  ///
  /// In en, this message translates to:
  /// **'Details are sufficiently clear.'**
  String get mbd09fabc4b32;

  /// No description provided for @mc4bb4b3c0690.
  ///
  /// In en, this message translates to:
  /// **'Device storage is unavailable. Saved drafts cannot be read or restored here.'**
  String get mc4bb4b3c0690;

  /// No description provided for @ma7c9156ac0cd.
  ///
  /// In en, this message translates to:
  /// **'Device storage is unavailable. You can still browse and save temporarily, but bookmarks may be lost when this page is reloaded.'**
  String get ma7c9156ac0cd;

  /// No description provided for @m61262874d55d.
  ///
  /// In en, this message translates to:
  /// **'Device storage is unavailable. Your bookmarks are kept for this session only.'**
  String get m61262874d55d;

  /// No description provided for @m3103b6ce81ab.
  ///
  /// In en, this message translates to:
  /// **'Device storage is unavailable. Your edits can be used here, but cannot be saved or restored after leaving this page.'**
  String get m3103b6ce81ab;

  /// No description provided for @m570de4d3846c.
  ///
  /// In en, this message translates to:
  /// **'Device storage unavailable'**
  String get m570de4d3846c;

  /// No description provided for @m4c4821cd1c55.
  ///
  /// In en, this message translates to:
  /// **'Dhamail is a communal performance tradition associated with Sylheti social and ceremonial gatherings. Participants commonly move in a circle while singing and clapping in rhythm. This prototype record remains under source review and should not be treated as an authoritative cultural registry entry.'**
  String get m4c4821cd1c55;

  /// No description provided for @mc30d54766413.
  ///
  /// In en, this message translates to:
  /// **'Dhamail is documented as a participatory form sustained through collective performance.'**
  String get mc30d54766413;

  /// No description provided for @m139b0436891d.
  ///
  /// In en, this message translates to:
  /// **'Did a local village elder or master artisan share this lore with you? Record their name to preserve community custodianship.'**
  String get m139b0436891d;

  /// No description provided for @md8316ad33094.
  ///
  /// In en, this message translates to:
  /// **'Digital Heritage Ecosystem'**
  String get md8316ad33094;

  /// No description provided for @m19c89b225b31.
  ///
  /// In en, this message translates to:
  /// **'DIGITAL HERITAGE ECOSYSTEM'**
  String get m19c89b225b31;

  /// No description provided for @m1a182e0d98f2.
  ///
  /// In en, this message translates to:
  /// **'Digital Heritage Ecosystem emblem'**
  String get m1a182e0d98f2;

  /// No description provided for @mf814a9fb4687.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get mf814a9fb4687;

  /// No description provided for @m4df01071b29f.
  ///
  /// In en, this message translates to:
  /// **'Directions remain deferred until the map phase.'**
  String get m4df01071b29f;

  /// No description provided for @m8173108cbca2.
  ///
  /// In en, this message translates to:
  /// **'Directions will be available with mapping in a later step.'**
  String get m8173108cbca2;

  /// No description provided for @m771e05f27b99.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get m771e05f27b99;

  /// No description provided for @m1c0919538e3a.
  ///
  /// In en, this message translates to:
  /// **'Disconnected administrative workspace preview for the Sylhet pilot. Viewing this dashboard grants no permissions.'**
  String get m1c0919538e3a;

  /// No description provided for @me5f08dfbfecf.
  ///
  /// In en, this message translates to:
  /// **'Disconnected Sylhet pilot review queue with explicitly illustrative samples. No submissions or administrative permissions are connected.'**
  String get me5f08dfbfecf;

  /// No description provided for @mc0cb139cce34.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get mc0cb139cce34;

  /// No description provided for @mfaf360323c26.
  ///
  /// In en, this message translates to:
  /// **'District filters'**
  String get mfaf360323c26;

  /// No description provided for @mbbbec4441626.
  ///
  /// In en, this message translates to:
  /// **'Division'**
  String get mbbbec4441626;

  /// No description provided for @meb1e28542319.
  ///
  /// In en, this message translates to:
  /// **'Division (read-only)'**
  String get meb1e28542319;

  /// No description provided for @m68c4157f3d6d.
  ///
  /// In en, this message translates to:
  /// **'Do not publish restricted ceremonial knowledge.'**
  String get m68c4157f3d6d;

  /// No description provided for @m687553a1276a.
  ///
  /// In en, this message translates to:
  /// **'Do not publish unverified claims automatically.'**
  String get m687553a1276a;

  /// No description provided for @m4242342a3069.
  ///
  /// In en, this message translates to:
  /// **'Document living traditions, community practices, music, festivals, and cultural knowledge with dignity, evidence, and custodial consent.'**
  String get m4242342a3069;

  /// No description provided for @m8a75ad6ca85d.
  ///
  /// In en, this message translates to:
  /// **'Document traditional foods and generational food businesses without promoting unverified history as fact.'**
  String get m8a75ad6ca85d;

  /// No description provided for @m9e9cf3221a30.
  ///
  /// In en, this message translates to:
  /// **'Documentation'**
  String get m9e9cf3221a30;

  /// No description provided for @m2a59919f80c2.
  ///
  /// In en, this message translates to:
  /// **'Dossiers'**
  String get m2a59919f80c2;

  /// No description provided for @m23d33e22acfc.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get m23d33e22acfc;

  /// No description provided for @ma25fa23ce2e8.
  ///
  /// In en, this message translates to:
  /// **'Draft could not be saved. Device storage may be unavailable or contain an unreadable draft. Your edits remain on this page only.'**
  String get ma25fa23ce2e8;

  /// No description provided for @m6625fc23828b.
  ///
  /// In en, this message translates to:
  /// **'Draft could not be saved. Your edits remain on this page only.'**
  String get m6625fc23828b;

  /// No description provided for @mb95c181889a2.
  ///
  /// In en, this message translates to:
  /// **'Draft reset.'**
  String get mb95c181889a2;

  /// No description provided for @m2ec4699fc101.
  ///
  /// In en, this message translates to:
  /// **'Draft saved on this device.'**
  String get m2ec4699fc101;

  /// No description provided for @m53678a24ab44.
  ///
  /// In en, this message translates to:
  /// **'Draft status'**
  String get m53678a24ab44;

  /// No description provided for @m94398011f8ae.
  ///
  /// In en, this message translates to:
  /// **'Draft storage is unavailable. Your edits remain on this page only.'**
  String get m94398011f8ae;

  /// No description provided for @m4e141c6d3967.
  ///
  /// In en, this message translates to:
  /// **'Draft Summary'**
  String get m4e141c6d3967;

  /// No description provided for @m22a31d86e018.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get m22a31d86e018;

  /// No description provided for @meafe19b49444.
  ///
  /// In en, this message translates to:
  /// **'Drafts ({arg0})'**
  String meafe19b49444(String arg0);

  /// No description provided for @m4ee98ee00285.
  ///
  /// In en, this message translates to:
  /// **'Drafts are unavailable on this device'**
  String get m4ee98ee00285;

  /// No description provided for @mb74a7827efa7.
  ///
  /// In en, this message translates to:
  /// **'Dress respectfully, keep prayer areas clear, follow instructions from site caretakers, and obtain consent before photographing people, worship or restricted spaces.'**
  String get mb74a7827efa7;

  /// No description provided for @mb366032da0e2.
  ///
  /// In en, this message translates to:
  /// **'Edit decision preview'**
  String get mb366032da0e2;

  /// No description provided for @me39ca6011b55.
  ///
  /// In en, this message translates to:
  /// **'Edit Heritage Record Preview'**
  String get me39ca6011b55;

  /// No description provided for @mb592c7fda797.
  ///
  /// In en, this message translates to:
  /// **'Edit Preview'**
  String get mb592c7fda797;

  /// No description provided for @me654f118ce55.
  ///
  /// In en, this message translates to:
  /// **'Edit Preview: {arg0}'**
  String me654f118ce55(String arg0);

  /// No description provided for @m98da958d04ff.
  ///
  /// In en, this message translates to:
  /// **'Edit records'**
  String get m98da958d04ff;

  /// No description provided for @m35c5b60ab34a.
  ///
  /// In en, this message translates to:
  /// **'Edit Request Details'**
  String get m35c5b60ab34a;

  /// No description provided for @m8771f908ff19.
  ///
  /// In en, this message translates to:
  /// **'editorial images are included only in this private prototype. They must be licensed or replaced before a public production release.'**
  String get m8771f908ff19;

  /// No description provided for @m09ba557fd106.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get m09ba557fd106;

  /// No description provided for @mb4ec66a7d634.
  ///
  /// In en, this message translates to:
  /// **'Engineering Heritage'**
  String get mb4ec66a7d634;

  /// No description provided for @m930e4769ed67.
  ///
  /// In en, this message translates to:
  /// **'English Title'**
  String get m930e4769ed67;

  /// No description provided for @m646ed1699089.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason for rejecting the contribution.'**
  String get m646ed1699089;

  /// No description provided for @md77efbd6dbbe.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason for requesting changes.'**
  String get md77efbd6dbbe;

  /// No description provided for @m5a65ec2db9ee.
  ///
  /// In en, this message translates to:
  /// **'Enter a short description.'**
  String get m5a65ec2db9ee;

  /// No description provided for @mbaaa3029f9f9.
  ///
  /// In en, this message translates to:
  /// **'Enter a tag name.'**
  String get mbaaa3029f9f9;

  /// No description provided for @m3879e80b8fc5.
  ///
  /// In en, this message translates to:
  /// **'Enter an English title.'**
  String get m3879e80b8fc5;

  /// No description provided for @m5213de2b3d82.
  ///
  /// In en, this message translates to:
  /// **'Enter observations, required revisions, or reasons for your decision…'**
  String get m5213de2b3d82;

  /// No description provided for @m8c5f32402bf8.
  ///
  /// In en, this message translates to:
  /// **'Entered Notes'**
  String get m8c5f32402bf8;

  /// No description provided for @mff9f97759088.
  ///
  /// In en, this message translates to:
  /// **'Estate associated with clock patronage • Kulaura'**
  String get mff9f97759088;

  /// No description provided for @ma908417351f0.
  ///
  /// In en, this message translates to:
  /// **'Every documentary photograph used by this prototype is stored locally. Its original source, creator, license status, and delivery changes are recorded below.'**
  String get ma908417351f0;

  /// No description provided for @mb172017ef579.
  ///
  /// In en, this message translates to:
  /// **'Every photograph used by this prototype is registered below with its source, license information, modifications and release status.'**
  String get mb172017ef579;

  /// No description provided for @m00640566efe0.
  ///
  /// In en, this message translates to:
  /// **'Evidence checklist'**
  String get m00640566efe0;

  /// No description provided for @me944e1f1e131.
  ///
  /// In en, this message translates to:
  /// **'Evidence Preview'**
  String get me944e1f1e131;

  /// No description provided for @m3fdb73f6de72.
  ///
  /// In en, this message translates to:
  /// **'Evidence Still Needed'**
  String get m3fdb73f6de72;

  /// No description provided for @md2f1a43e4018.
  ///
  /// In en, this message translates to:
  /// **'Examine Record'**
  String get md2f1a43e4018;

  /// No description provided for @m8f297e90938a.
  ///
  /// In en, this message translates to:
  /// **'Example Access Baseline'**
  String get m8f297e90938a;

  /// No description provided for @m32d75672e5d6.
  ///
  /// In en, this message translates to:
  /// **'Example access setting:'**
  String get m32d75672e5d6;

  /// No description provided for @m09cf7470173f.
  ///
  /// In en, this message translates to:
  /// **'Example access status'**
  String get m09cf7470173f;

  /// No description provided for @meb473f2d81a0.
  ///
  /// In en, this message translates to:
  /// **'Example activity filter'**
  String get meb473f2d81a0;

  /// No description provided for @m9e6440de1760.
  ///
  /// In en, this message translates to:
  /// **'Example activity results'**
  String get m9e6440de1760;

  /// No description provided for @mffb0618b18d0.
  ///
  /// In en, this message translates to:
  /// **'Example Administrator {arg0}'**
  String mffb0618b18d0(String arg0);

  /// No description provided for @m46a51921cf60.
  ///
  /// In en, this message translates to:
  /// **'Example administrator not found'**
  String get m46a51921cf60;

  /// No description provided for @m9829e2198b70.
  ///
  /// In en, this message translates to:
  /// **'Example Applicant A'**
  String get m9829e2198b70;

  /// No description provided for @m73b5eff94a9c.
  ///
  /// In en, this message translates to:
  /// **'Example Applicant B'**
  String get m73b5eff94a9c;

  /// No description provided for @m7dac1e166e99.
  ///
  /// In en, this message translates to:
  /// **'Example Applicant C'**
  String get m7dac1e166e99;

  /// No description provided for @me0fa627bb3ee.
  ///
  /// In en, this message translates to:
  /// **'Example Change Comparison'**
  String get me0fa627bb3ee;

  /// No description provided for @m79b1d179b139.
  ///
  /// In en, this message translates to:
  /// **'Example change: {arg0}'**
  String m79b1d179b139(String arg0);

  /// No description provided for @mb37e334be72d.
  ///
  /// In en, this message translates to:
  /// **'Example contribution'**
  String get mb37e334be72d;

  /// No description provided for @m2827843def6d.
  ///
  /// In en, this message translates to:
  /// **'Example cultural contribution'**
  String get m2827843def6d;

  /// No description provided for @m3ee282a0ccb4.
  ///
  /// In en, this message translates to:
  /// **'Example current description for a record edit.'**
  String get m3ee282a0ccb4;

  /// No description provided for @m23ba3fbd9aca.
  ///
  /// In en, this message translates to:
  /// **'Example current visitor guidance.'**
  String get m23ba3fbd9aca;

  /// No description provided for @m7910d59da938.
  ///
  /// In en, this message translates to:
  /// **'Example directory filters'**
  String get m7910d59da938;

  /// No description provided for @m252f0740afa4.
  ///
  /// In en, this message translates to:
  /// **'Example directory results'**
  String get m252f0740afa4;

  /// No description provided for @md24a069faae0.
  ///
  /// In en, this message translates to:
  /// **'Example fields have been cleared.'**
  String get md24a069faae0;

  /// No description provided for @m828cebfad154.
  ///
  /// In en, this message translates to:
  /// **'Example food contribution'**
  String get m828cebfad154;

  /// No description provided for @m6b955e2f84ac.
  ///
  /// In en, this message translates to:
  /// **'Example heritage contribution'**
  String get m6b955e2f84ac;

  /// No description provided for @mcb744c2ac385.
  ///
  /// In en, this message translates to:
  /// **'Example label for exploring local sweet-shop candidates.'**
  String get mcb744c2ac385;

  /// No description provided for @mc0cf2e7fc9ce.
  ///
  /// In en, this message translates to:
  /// **'Example label for historic residential estates.'**
  String get mc0cf2e7fc9ce;

  /// No description provided for @m690c4c4a2157.
  ///
  /// In en, this message translates to:
  /// **'Example label for traditional dance practices.'**
  String get m690c4c4a2157;

  /// No description provided for @m896268ec88d5.
  ///
  /// In en, this message translates to:
  /// **'Example labels, not an official taxonomy or saved assignments.'**
  String get m896268ec88d5;

  /// No description provided for @m3b3c3ae0ec5d.
  ///
  /// In en, this message translates to:
  /// **'Example name'**
  String get m3b3c3ae0ec5d;

  /// No description provided for @m08781084cc92.
  ///
  /// In en, this message translates to:
  /// **'Example note explaining a proposed wording change.'**
  String get m08781084cc92;

  /// No description provided for @mb06f793344a8.
  ///
  /// In en, this message translates to:
  /// **'Example note explaining how a contribution could be reviewed. No decision has been saved.'**
  String get mb06f793344a8;

  /// No description provided for @ma9ba653a8c1a.
  ///
  /// In en, this message translates to:
  /// **'Example note requesting clarification of a culture contribution. No request has been sent.'**
  String get ma9ba653a8c1a;

  /// No description provided for @me79b4767afd4.
  ///
  /// In en, this message translates to:
  /// **'Example only'**
  String get me79b4767afd4;

  /// No description provided for @madcac1d7c233.
  ///
  /// In en, this message translates to:
  /// **'Example password'**
  String get madcac1d7c233;

  /// No description provided for @mb6abfcef5b22.
  ///
  /// In en, this message translates to:
  /// **'Example permissions'**
  String get mb6abfcef5b22;

  /// No description provided for @m40f860e68e53.
  ///
  /// In en, this message translates to:
  /// **'Example place contribution'**
  String get m40f860e68e53;

  /// No description provided for @maa4409b15a29.
  ///
  /// In en, this message translates to:
  /// **'Example proposed description for review.'**
  String get maa4409b15a29;

  /// No description provided for @m141c46a53d04.
  ///
  /// In en, this message translates to:
  /// **'Example proposed visitor guidance for review.'**
  String get m141c46a53d04;

  /// No description provided for @m8739d752d71b.
  ///
  /// In en, this message translates to:
  /// **'Example request not found'**
  String get m8739d752d71b;

  /// No description provided for @m962d39880b36.
  ///
  /// In en, this message translates to:
  /// **'Example Review Note'**
  String get m962d39880b36;

  /// No description provided for @m202cc65b6139.
  ///
  /// In en, this message translates to:
  /// **'Example reviewer'**
  String get m202cc65b6139;

  /// No description provided for @m227173d9e413.
  ///
  /// In en, this message translates to:
  /// **'Example scope'**
  String get m227173d9e413;

  /// No description provided for @mc458bfd851af.
  ///
  /// In en, this message translates to:
  /// **'Example Scope'**
  String get mc458bfd851af;

  /// No description provided for @m348835bbe51c.
  ///
  /// In en, this message translates to:
  /// **'Example stage: awaiting initial review'**
  String get m348835bbe51c;

  /// No description provided for @m01deb7ddd8ba.
  ///
  /// In en, this message translates to:
  /// **'Example stage: clarification requested'**
  String get m01deb7ddd8ba;

  /// No description provided for @m001e37cde6a7.
  ///
  /// In en, this message translates to:
  /// **'Example stage: information being considered'**
  String get m001e37cde6a7;

  /// No description provided for @m7a6e8633ce3d.
  ///
  /// In en, this message translates to:
  /// **'Example tag not available'**
  String get m7a6e8633ce3d;

  /// No description provided for @m9a60a1d266d6.
  ///
  /// In en, this message translates to:
  /// **'Example tag results'**
  String get m9a60a1d266d6;

  /// No description provided for @mef796e2dba2c.
  ///
  /// In en, this message translates to:
  /// **'Example tag search and filters'**
  String get mef796e2dba2c;

  /// No description provided for @mcec74777b8b8.
  ///
  /// In en, this message translates to:
  /// **'Example Tags'**
  String get mcec74777b8b8;

  /// No description provided for @m7e216e66f004.
  ///
  /// In en, this message translates to:
  /// **'Existing Example Description'**
  String get m7e216e66f004;

  /// No description provided for @m139890072548.
  ///
  /// In en, this message translates to:
  /// **'Existing location values only, displayed read-only; no GPS or map.'**
  String get m139890072548;

  /// No description provided for @m8755238bba0f.
  ///
  /// In en, this message translates to:
  /// **'Existing Media'**
  String get m8755238bba0f;

  /// No description provided for @m4996ff8868bc.
  ///
  /// In en, this message translates to:
  /// **'Existing Media Retained'**
  String get m4996ff8868bc;

  /// No description provided for @m4a8ce16110dd.
  ///
  /// In en, this message translates to:
  /// **'Existing non-authoritative pilot heritage records'**
  String get m4a8ce16110dd;

  /// No description provided for @mdcdd48eec439.
  ///
  /// In en, this message translates to:
  /// **'Existing photograph retained · Contain view'**
  String get mdcdd48eec439;

  /// No description provided for @mb2a74decb261.
  ///
  /// In en, this message translates to:
  /// **'Existing photograph retained. Media replacement is not included in this step. Alt-text edits are previewed only and do not change the media register.'**
  String get mb2a74decb261;

  /// No description provided for @m0c30972a89cd.
  ///
  /// In en, this message translates to:
  /// **'Existing photograph retained. Uploads, replacements and media editing are not included in this step.'**
  String get m0c30972a89cd;

  /// No description provided for @m8476c4675c22.
  ///
  /// In en, this message translates to:
  /// **'Existing photograph, descriptive alt text and actual pilot usage destinations. Media editing is deferred.'**
  String get m8476c4675c22;

  /// No description provided for @m7fcdcb448e0a.
  ///
  /// In en, this message translates to:
  /// **'Existing prototype information; no definitive chronology is implied. Unprovided information starts blank.'**
  String get m7fcdcb448e0a;

  /// No description provided for @m31d1eccb2d2e.
  ///
  /// In en, this message translates to:
  /// **'Existing Record Description'**
  String get m31d1eccb2d2e;

  /// No description provided for @m4e68998a9b3d.
  ///
  /// In en, this message translates to:
  /// **'Existing Record Photograph'**
  String get m4e68998a9b3d;

  /// No description provided for @m86caeaaef399.
  ///
  /// In en, this message translates to:
  /// **'Existing record photograph; editing media is deferred'**
  String get m86caeaaef399;

  /// No description provided for @m5b5aafe6b9e2.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get m5b5aafe6b9e2;

  /// No description provided for @m3982ffb416b3.
  ///
  /// In en, this message translates to:
  /// **'Explain your review or identify information still needed.'**
  String get m3982ffb416b3;

  /// No description provided for @mb965ae66fcc4.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get mb965ae66fcc4;

  /// No description provided for @mea8ef9fbfb8f.
  ///
  /// In en, this message translates to:
  /// **'Explore Atlas'**
  String get mea8ef9fbfb8f;

  /// No description provided for @m48f70a9659b3.
  ///
  /// In en, this message translates to:
  /// **'Explore Culture Record'**
  String get m48f70a9659b3;

  /// No description provided for @mfe8b0d3347c3.
  ///
  /// In en, this message translates to:
  /// **'Explore example applications before access management is connected.'**
  String get mfe8b0d3347c3;

  /// No description provided for @m5223cb7026c9.
  ///
  /// In en, this message translates to:
  /// **'Explore example tags and preview local label changes.'**
  String get m5223cb7026c9;

  /// No description provided for @mfbda671cde52.
  ///
  /// In en, this message translates to:
  /// **'Explore example tags for organizing Food, Places and Culture.'**
  String get mfbda671cde52;

  /// No description provided for @m51b31972ae1e.
  ///
  /// In en, this message translates to:
  /// **'Explore Heritage'**
  String get m51b31972ae1e;

  /// No description provided for @m400db7b63576.
  ///
  /// In en, this message translates to:
  /// **'Explore protected monoliths, culinary heritage, and living traditions across the Surma Valley.'**
  String get m400db7b63576;

  /// No description provided for @m4959ec5e13c6.
  ///
  /// In en, this message translates to:
  /// **'Explore Record'**
  String get m4959ec5e13c6;

  /// No description provided for @m1b6f082cba19.
  ///
  /// In en, this message translates to:
  /// **'Explore the admin request form. Only Super Admin can approve access and assign permissions.'**
  String get m1b6f082cba19;

  /// No description provided for @m76fed6afa3db.
  ///
  /// In en, this message translates to:
  /// **'Explore the source-reviewed prototype dossier for Irabati Panthashala near Sarighat, Jaintiapur, Sylhet.'**
  String get m76fed6afa3db;

  /// No description provided for @m340b807ca0af.
  ///
  /// In en, this message translates to:
  /// **'Festivals'**
  String get m340b807ca0af;

  /// No description provided for @m2da0b68df884.
  ///
  /// In en, this message translates to:
  /// **'field'**
  String get m2da0b68df884;

  /// No description provided for @m11794b1f34e1.
  ///
  /// In en, this message translates to:
  /// **'Field evidence'**
  String get m11794b1f34e1;

  /// No description provided for @me9f51507c2c3.
  ///
  /// In en, this message translates to:
  /// **'Field Evidence'**
  String get me9f51507c2c3;

  /// No description provided for @m441a78b7b2be.
  ///
  /// In en, this message translates to:
  /// **'Field:'**
  String get m441a78b7b2be;

  /// No description provided for @m70f132fe13e6.
  ///
  /// In en, this message translates to:
  /// **'fields'**
  String get m70f132fe13e6;

  /// No description provided for @m537603f203dc.
  ///
  /// In en, this message translates to:
  /// **'File and metadata'**
  String get m537603f203dc;

  /// No description provided for @m64b268df9ef9.
  ///
  /// In en, this message translates to:
  /// **'File selection is not available on this device.'**
  String get m64b268df9ef9;

  /// No description provided for @m6a975ad95683.
  ///
  /// In en, this message translates to:
  /// **'Filter by Area'**
  String get m6a975ad95683;

  /// No description provided for @m2431b83e9222.
  ///
  /// In en, this message translates to:
  /// **'Focus heritage search'**
  String get m2431b83e9222;

  /// No description provided for @m6b2009a62790.
  ///
  /// In en, this message translates to:
  /// **'Folk Dance'**
  String get m6b2009a62790;

  /// No description provided for @m92e31ba2614a.
  ///
  /// In en, this message translates to:
  /// **'Follow the review and publication journey of your heritage contribution.'**
  String get m92e31ba2614a;

  /// No description provided for @m35b259290ec3.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get m35b259290ec3;

  /// No description provided for @m896fabfcaa69.
  ///
  /// In en, this message translates to:
  /// **'Food candidate detail photograph'**
  String get m896fabfcaa69;

  /// No description provided for @m434f1c5aa727.
  ///
  /// In en, this message translates to:
  /// **'Food Heritage Candidate'**
  String get m434f1c5aa727;

  /// No description provided for @mf48efc9fa3c1.
  ///
  /// In en, this message translates to:
  /// **'Food heritage candidates'**
  String get mf48efc9fa3c1;

  /// No description provided for @mfd07ded3a89b.
  ///
  /// In en, this message translates to:
  /// **'Food Heritage Vault'**
  String get mfd07ded3a89b;

  /// No description provided for @m7a5b4f004164.
  ///
  /// In en, this message translates to:
  /// **'Food Vault'**
  String get m7a5b4f004164;

  /// No description provided for @m041a5dec481d.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get m041a5dec481d;

  /// No description provided for @m8fa1dadcd5f9.
  ///
  /// In en, this message translates to:
  /// **'Founder or family lineage'**
  String get m8fa1dadcd5f9;

  /// No description provided for @me926b81f4d08.
  ///
  /// In en, this message translates to:
  /// **'Founding history and establishment date'**
  String get me926b81f4d08;

  /// No description provided for @me837b5593dae.
  ///
  /// In en, this message translates to:
  /// **'Fourteenth-century association • Living Sufi shrine complex • Central Sylhet'**
  String get me837b5593dae;

  /// No description provided for @m64346b483c0a.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get m64346b483c0a;

  /// No description provided for @m4ed16b058b6c.
  ///
  /// In en, this message translates to:
  /// **'Further local evidence may still be required.'**
  String get m4ed16b058b6c;

  /// No description provided for @m476a60406e15.
  ///
  /// In en, this message translates to:
  /// **'Geographic location'**
  String get m476a60406e15;

  /// No description provided for @md3bf89394a46.
  ///
  /// In en, this message translates to:
  /// **'Geographic scope'**
  String get md3bf89394a46;

  /// No description provided for @m2aa70b732286.
  ///
  /// In en, this message translates to:
  /// **'Geographic Scope'**
  String get m2aa70b732286;

  /// No description provided for @m6590b3663ca8.
  ///
  /// In en, this message translates to:
  /// **'Geographic scope and permissions are separate choices.'**
  String get m6590b3663ca8;

  /// No description provided for @md63075a52aba.
  ///
  /// In en, this message translates to:
  /// **'Geographical Demarcation'**
  String get md63075a52aba;

  /// No description provided for @m0e16b52652e2.
  ///
  /// In en, this message translates to:
  /// **'Get Directions'**
  String get m0e16b52652e2;

  /// No description provided for @m9b3736939212.
  ///
  /// In en, this message translates to:
  /// **'Go back to Explore'**
  String get m9b3736939212;

  /// No description provided for @m6ebab3581244.
  ///
  /// In en, this message translates to:
  /// **'Google Place ID'**
  String get m6ebab3581244;

  /// No description provided for @m8ac1b60e1cc8.
  ///
  /// In en, this message translates to:
  /// **'Gopal Mishty Ghor'**
  String get m8ac1b60e1cc8;

  /// No description provided for @m5e5b25f74973.
  ///
  /// In en, this message translates to:
  /// **'Gowainghat'**
  String get m5e5b25f74973;

  /// No description provided for @m6191c69f8719.
  ///
  /// In en, this message translates to:
  /// **'Gowainghat, Sylhet / গোয়াইনঘাট'**
  String get m6191c69f8719;

  /// No description provided for @mf868c4010dc1.
  ///
  /// In en, this message translates to:
  /// **'GPS Matched • High Precision'**
  String get mf868c4010dc1;

  /// No description provided for @m139ba2db7fc0.
  ///
  /// In en, this message translates to:
  /// **'Greater Sylhet'**
  String get m139ba2db7fc0;

  /// No description provided for @m66a13c3aeaf3.
  ///
  /// In en, this message translates to:
  /// **'Help preserve local heritage'**
  String get m66a13c3aeaf3;

  /// No description provided for @mfff66e3b63c3.
  ///
  /// In en, this message translates to:
  /// **'Heritage Atlas'**
  String get mfff66e3b63c3;

  /// No description provided for @mbf719eebc1ae.
  ///
  /// In en, this message translates to:
  /// **'Heritage detail photograph'**
  String get mbf719eebc1ae;

  /// No description provided for @mf555c6ff2187.
  ///
  /// In en, this message translates to:
  /// **'Heritage Details'**
  String get mf555c6ff2187;

  /// No description provided for @m2d0841495e6d.
  ///
  /// In en, this message translates to:
  /// **'Heritage Ecosystem'**
  String get m2d0841495e6d;

  /// No description provided for @m339de4ced222.
  ///
  /// In en, this message translates to:
  /// **'Heritage Pillar'**
  String get m339de4ced222;

  /// No description provided for @m9fb42e200c3f.
  ///
  /// In en, this message translates to:
  /// **'Heritage Place Detail'**
  String get m9fb42e200c3f;

  /// No description provided for @mf9e38bad2d29.
  ///
  /// In en, this message translates to:
  /// **'Heritage place detail photograph'**
  String get mf9e38bad2d29;

  /// No description provided for @m77763e5094bf.
  ///
  /// In en, this message translates to:
  /// **'Heritage places'**
  String get m77763e5094bf;

  /// No description provided for @mb9961a329889.
  ///
  /// In en, this message translates to:
  /// **'Heritage record not available'**
  String get mb9961a329889;

  /// No description provided for @m64eacdd376b0.
  ///
  /// In en, this message translates to:
  /// **'Heritage Records'**
  String get m64eacdd376b0;

  /// No description provided for @m373f7a3ba285.
  ///
  /// In en, this message translates to:
  /// **'Heritage researcher'**
  String get m373f7a3ba285;

  /// No description provided for @m87028512444a.
  ///
  /// In en, this message translates to:
  /// **'Heritage Vault'**
  String get m87028512444a;

  /// No description provided for @m34d8b60fe253.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get m34d8b60fe253;

  /// No description provided for @me40123b4e787.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get me40123b4e787;

  /// No description provided for @m1f9c9c4e9b69.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get m1f9c9c4e9b69;

  /// No description provided for @ma34b1f69cd01.
  ///
  /// In en, this message translates to:
  /// **'Historic Estate'**
  String get ma34b1f69cd01;

  /// No description provided for @mdf2cd48cabcd.
  ///
  /// In en, this message translates to:
  /// **'Historic Estates'**
  String get mdf2cd48cabcd;

  /// No description provided for @mf0a90a748c67.
  ///
  /// In en, this message translates to:
  /// **'Historic Rest House'**
  String get mf0a90a748c67;

  /// No description provided for @me39b21fcbe96.
  ///
  /// In en, this message translates to:
  /// **'Historic river gateway commissioned by Zamindar Ali Amjad Khan, exemplifying late 19th-century municipal iron engineering.'**
  String get me39b21fcbe96;

  /// No description provided for @md60b0c96fbe9.
  ///
  /// In en, this message translates to:
  /// **'Historic Roadside Setting'**
  String get md60b0c96fbe9;

  /// No description provided for @m2c3aecc8d646.
  ///
  /// In en, this message translates to:
  /// **'Historic Urban Landmark'**
  String get m2c3aecc8d646;

  /// No description provided for @m84e3aaf605f9.
  ///
  /// In en, this message translates to:
  /// **'Historical Context'**
  String get m84e3aaf605f9;

  /// No description provided for @m2104e7a93c45.
  ///
  /// In en, this message translates to:
  /// **'Historical Lineage'**
  String get m2104e7a93c45;

  /// No description provided for @m70f8bb9a8a53.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get m70f8bb9a8a53;

  /// No description provided for @mcdc815897da3.
  ///
  /// In en, this message translates to:
  /// **'How It Is Practiced'**
  String get mcdc815897da3;

  /// No description provided for @m54b33977bb89.
  ///
  /// In en, this message translates to:
  /// **'I understand that only Super Admin can approve access and assign my scope and permissions.'**
  String get m54b33977bb89;

  /// No description provided for @m9ebf522d6849.
  ///
  /// In en, this message translates to:
  /// **'Illustrated stages'**
  String get m9ebf522d6849;

  /// No description provided for @m910e0290988f.
  ///
  /// In en, this message translates to:
  /// **'illustrative'**
  String get m910e0290988f;

  /// No description provided for @m3fbffcedab27.
  ///
  /// In en, this message translates to:
  /// **'Illustrative'**
  String get m3fbffcedab27;

  /// No description provided for @m8219b0517450.
  ///
  /// In en, this message translates to:
  /// **'Illustrative Activity Examples'**
  String get m8219b0517450;

  /// No description provided for @m3155c910b8ca.
  ///
  /// In en, this message translates to:
  /// **'Illustrative administrator'**
  String get m3155c910b8ca;

  /// No description provided for @m6bf625ff42fc.
  ///
  /// In en, this message translates to:
  /// **'Illustrative Associated Record'**
  String get m6bf625ff42fc;

  /// No description provided for @m5f54b0591f7d.
  ///
  /// In en, this message translates to:
  /// **'Illustrative Associations'**
  String get m5f54b0591f7d;

  /// No description provided for @m1998e26e341c.
  ///
  /// In en, this message translates to:
  /// **'Illustrative contribution'**
  String get m1998e26e341c;

  /// No description provided for @m26611c038d5a.
  ///
  /// In en, this message translates to:
  /// **'Illustrative contribution review and decision preview. No live submission, administrative permission or publication action is connected.'**
  String get m26611c038d5a;

  /// No description provided for @m39c37bc67d71.
  ///
  /// In en, this message translates to:
  /// **'Illustrative cultural documentation and supporting evidence for the review interface.'**
  String get m39c37bc67d71;

  /// No description provided for @m3c17d2d50e95.
  ///
  /// In en, this message translates to:
  /// **'Illustrative example'**
  String get m3c17d2d50e95;

  /// No description provided for @mad66229ffdd5.
  ///
  /// In en, this message translates to:
  /// **'illustrative examples'**
  String get mad66229ffdd5;

  /// No description provided for @m68e064949737.
  ///
  /// In en, this message translates to:
  /// **'Illustrative examples'**
  String get m68e064949737;

  /// No description provided for @mfff34cb534c0.
  ///
  /// In en, this message translates to:
  /// **'Illustrative food documentation and supporting evidence for the review interface.'**
  String get mfff34cb534c0;

  /// No description provided for @mca1479a68a15.
  ///
  /// In en, this message translates to:
  /// **'Illustrative place documentation and supporting evidence for the review interface.'**
  String get mca1479a68a15;

  /// No description provided for @m8925a6de0415.
  ///
  /// In en, this message translates to:
  /// **'Illustrative preview of incoming contributions. No real contributor identities, tracking numbers, dates or reviewer decisions are shown. These are not your saved drafts or actual submissions.'**
  String get m8925a6de0415;

  /// No description provided for @m8950796e9915.
  ///
  /// In en, this message translates to:
  /// **'Illustrative request'**
  String get m8950796e9915;

  /// No description provided for @mb113913da1a9.
  ///
  /// In en, this message translates to:
  /// **'Illustrative review stages'**
  String get mb113913da1a9;

  /// No description provided for @m904743f83688.
  ///
  /// In en, this message translates to:
  /// **'Illustrative sample contributions, not a live review queue'**
  String get m904743f83688;

  /// No description provided for @m9d511f0afc24.
  ///
  /// In en, this message translates to:
  /// **'Illustrative tag — not an assigned record classification.'**
  String get m9d511f0afc24;

  /// No description provided for @m37703c6e8ac7.
  ///
  /// In en, this message translates to:
  /// **'Illustrative time'**
  String get m37703c6e8ac7;

  /// No description provided for @md3e99cd5eed7.
  ///
  /// In en, this message translates to:
  /// **'Image Credits'**
  String get md3e99cd5eed7;

  /// No description provided for @m4a6ab646aa62.
  ///
  /// In en, this message translates to:
  /// **'Image credits & media rights'**
  String get m4a6ab646aa62;

  /// No description provided for @mb42cb016e700.
  ///
  /// In en, this message translates to:
  /// **'Image Credits & Rights'**
  String get mb42cb016e700;

  /// No description provided for @m1df918c87766.
  ///
  /// In en, this message translates to:
  /// **'Image credits &amp; media rights'**
  String get m1df918c87766;

  /// No description provided for @m45e271c60ff5.
  ///
  /// In en, this message translates to:
  /// **'immediately. Archival reviews by regional historians or Department of Archaeology (DoA) curators will upgrade status to'**
  String get m45e271c60ff5;

  /// No description provided for @med836fc285fb.
  ///
  /// In en, this message translates to:
  /// **'in your collection'**
  String get med836fc285fb;

  /// No description provided for @mb25e7c97077c.
  ///
  /// In en, this message translates to:
  /// **'Include a tradition bearer'**
  String get mb25e7c97077c;

  /// No description provided for @m1351fc1c6f20.
  ///
  /// In en, this message translates to:
  /// **'Inspect Audio Metadata'**
  String get m1351fc1c6f20;

  /// No description provided for @ma64e440a792f.
  ///
  /// In en, this message translates to:
  /// **'Inspect contribution details and supporting evidence before making a review decision.'**
  String get ma64e440a792f;

  /// No description provided for @m04d6c0839bf8.
  ///
  /// In en, this message translates to:
  /// **'Inspect example administrators and preview scope or permission changes.'**
  String get m04d6c0839bf8;

  /// No description provided for @mfeb41912b204.
  ///
  /// In en, this message translates to:
  /// **'Inspect submitted information and supporting evidence.'**
  String get mfeb41912b204;

  /// No description provided for @m1452bfac8287.
  ///
  /// In en, this message translates to:
  /// **'Intended for a defined audience; access rules are not configured.'**
  String get m1452bfac8287;

  /// No description provided for @m49b126e4e5ef.
  ///
  /// In en, this message translates to:
  /// **'Intended for controlled access to sensitive information.'**
  String get m49b126e4e5ef;

  /// No description provided for @mefe757c14941.
  ///
  /// In en, this message translates to:
  /// **'Intended for general public viewing.'**
  String get mefe757c14941;

  /// No description provided for @m515435fcacf0.
  ///
  /// In en, this message translates to:
  /// **'Intended to remain outside public publication.'**
  String get m515435fcacf0;

  /// No description provided for @mb685cac013c6.
  ///
  /// In en, this message translates to:
  /// **'Interested in helping document local heritage.'**
  String get mb685cac013c6;

  /// No description provided for @m16ca3df08250.
  ///
  /// In en, this message translates to:
  /// **'Interested in researching local heritage places.'**
  String get m16ca3df08250;

  /// No description provided for @m38222f3e0293.
  ///
  /// In en, this message translates to:
  /// **'Interested in supporting community heritage contributions.'**
  String get m38222f3e0293;

  /// No description provided for @m6220d3ccd85d.
  ///
  /// In en, this message translates to:
  /// **'Intergenerational Cultural Memory'**
  String get m6220d3ccd85d;

  /// No description provided for @m5b51333ec89a.
  ///
  /// In en, this message translates to:
  /// **'Intergenerational Transmission'**
  String get m5b51333ec89a;

  /// No description provided for @me667de66a219.
  ///
  /// In en, this message translates to:
  /// **'Interlocking clapping patterns help establish the pulse.'**
  String get me667de66a219;

  /// No description provided for @m522e3aa4c064.
  ///
  /// In en, this message translates to:
  /// **'Irabati Panthashala'**
  String get m522e3aa4c064;

  /// No description provided for @ma1a53e1e2ca6.
  ///
  /// In en, this message translates to:
  /// **'Irabati Panthashala is listed among Sylhet\'s archaeological sites by the Department of Archaeology. The Sylhet District Administration describes a historic structure named after Princess Irabati of the Jaintia kingdom, just beyond Sarighat on the route toward Jaintiapur and Lalakhal. The reviewed sources do not establish a reliable construction date.'**
  String get ma1a53e1e2ca6;

  /// No description provided for @m3ee52fa46b66.
  ///
  /// In en, this message translates to:
  /// **'It remains an active destination for prayer, remembrance and year-round visitation rather than a static monument.'**
  String get m3ee52fa46b66;

  /// No description provided for @m7316c8b2e748.
  ///
  /// In en, this message translates to:
  /// **'items'**
  String get m7316c8b2e748;

  /// No description provided for @md3b1f96f0e05.
  ///
  /// In en, this message translates to:
  /// **'Its association with Princess Irabati connects the structure to the remembered heritage of the Jaintia region.'**
  String get md3b1f96f0e05;

  /// No description provided for @m49480406fedc.
  ///
  /// In en, this message translates to:
  /// **'Its hilltop setting in Dargah Mahalla forms a long-established landmark within central Sylhet.'**
  String get m49480406fedc;

  /// No description provided for @maade2cae8697.
  ///
  /// In en, this message translates to:
  /// **'Its location near Sarighat connects it with the route toward Jaintiapur and Lalakhal described in district tourism records.'**
  String get maade2cae8697;

  /// No description provided for @m7e7221466e26.
  ///
  /// In en, this message translates to:
  /// **'Jaintapur Megaliths'**
  String get m7e7221466e26;

  /// No description provided for @mbca3d14212d9.
  ///
  /// In en, this message translates to:
  /// **'Jaintapur Rajbari Ruins'**
  String get mbca3d14212d9;

  /// No description provided for @mc8be9a0e9da1.
  ///
  /// In en, this message translates to:
  /// **'Jaintapur, Sylhet / জৈন্তাপুর, সিলেট'**
  String get mc8be9a0e9da1;

  /// No description provided for @m7f14bf8abe19.
  ///
  /// In en, this message translates to:
  /// **'Jaintia Cultural Memory'**
  String get m7f14bf8abe19;

  /// No description provided for @md4d1de3d546f.
  ///
  /// In en, this message translates to:
  /// **'Jaintia regional heritage • Construction date unresolved • Historic roadside structure'**
  String get md4d1de3d546f;

  /// No description provided for @mbaf0a6463d2d.
  ///
  /// In en, this message translates to:
  /// **'Jaintiapur'**
  String get mbaf0a6463d2d;

  /// No description provided for @m43ab00448160.
  ///
  /// In en, this message translates to:
  /// **'Jaintiapur Pilot Grid'**
  String get m43ab00448160;

  /// No description provided for @m5dee1747968d.
  ///
  /// In en, this message translates to:
  /// **'Jaintiapur, Sylhet'**
  String get m5dee1747968d;

  /// No description provided for @ma9ee666d028a.
  ///
  /// In en, this message translates to:
  /// **'JavaScript is needed for local tag previews. No tag can be created from this page.'**
  String get ma9ee666d028a;

  /// No description provided for @me1ed1a9c97de.
  ///
  /// In en, this message translates to:
  /// **'JavaScript is needed for the local preview. No decision can be submitted from this page.'**
  String get me1ed1a9c97de;

  /// No description provided for @m25b220699495.
  ///
  /// In en, this message translates to:
  /// **'JavaScript is needed for the local preview. No publication decision can be submitted from this page.'**
  String get m25b220699495;

  /// No description provided for @mb7dbf2b829bb.
  ///
  /// In en, this message translates to:
  /// **'JavaScript is needed for the local preview. No tag change can be submitted from this page.'**
  String get mb7dbf2b829bb;

  /// No description provided for @m2e0c32560aa9.
  ///
  /// In en, this message translates to:
  /// **'JavaScript is needed for the local preview. No verification decision can be submitted from this page.'**
  String get m2e0c32560aa9;

  /// No description provided for @m59995b5c096b.
  ///
  /// In en, this message translates to:
  /// **'JavaScript is required for a local preview. No fields can be submitted.'**
  String get m59995b5c096b;

  /// No description provided for @m34c1f9d84440.
  ///
  /// In en, this message translates to:
  /// **'Kamalganj'**
  String get m34c1f9d84440;

  /// No description provided for @mddeff513d935.
  ///
  /// In en, this message translates to:
  /// **'Kamalganj, Moulvibazar'**
  String get mddeff513d935;

  /// No description provided for @m4ca51569f819.
  ///
  /// In en, this message translates to:
  /// **'Keane Bridge and Ali Amjad\'s Clock beside the Surma River in Sylhet'**
  String get m4ca51569f819;

  /// No description provided for @m0acda8ba7d1f.
  ///
  /// In en, this message translates to:
  /// **'Keane Bridge belongs to a later chapter of the riverfront. Construction began in the 1930s, and the iron-and-steel bridge opened in 1936, named after Michael Keane, then governor of Assam. It linked the two sides of Sylhet across the Surma, was damaged during the 1971 Liberation War, and underwent post-war repair and reconstruction, including work completed in 1977.'**
  String get m0acda8ba7d1f;

  /// No description provided for @me2d9a72da93c.
  ///
  /// In en, this message translates to:
  /// **'Keane Bridge preserves the visual character of a twentieth-century steel crossing and its historic role in connecting the city\'s two riverbanks.'**
  String get me2d9a72da93c;

  /// No description provided for @me99dcf8fdd34.
  ///
  /// In en, this message translates to:
  /// **'Keep the places, food, and traditions you want to revisit.'**
  String get me99dcf8fdd34;

  /// No description provided for @md80197da2419.
  ///
  /// In en, this message translates to:
  /// **'Khaiyachhara Pathar Para'**
  String get md80197da2419;

  /// No description provided for @mf39775989ef8.
  ///
  /// In en, this message translates to:
  /// **'Khasi performers at the 2025 Seng Kut Snem celebration in Kamalganj'**
  String get mf39775989ef8;

  /// No description provided for @m490ce4328cbc.
  ///
  /// In en, this message translates to:
  /// **'Khasi Seng Kut Snem'**
  String get m490ce4328cbc;

  /// No description provided for @m1f91ddde514b.
  ///
  /// In en, this message translates to:
  /// **'Know this history?'**
  String get m1f91ddde514b;

  /// No description provided for @m5ee1f56bb56c.
  ///
  /// In en, this message translates to:
  /// **'Kulaura'**
  String get m5ee1f56bb56c;

  /// No description provided for @mf15069b03ab0.
  ///
  /// In en, this message translates to:
  /// **'Lamabazar Settlement'**
  String get mf15069b03ab0;

  /// No description provided for @m3229609e1543.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get m3229609e1543;

  /// No description provided for @mceeaa744c45b.
  ///
  /// In en, this message translates to:
  /// **'Limited'**
  String get mceeaa744c45b;

  /// No description provided for @m2b8e2b665a40.
  ///
  /// In en, this message translates to:
  /// **'Linked Records'**
  String get m2b8e2b665a40;

  /// No description provided for @m38c613cb0780.
  ///
  /// In en, this message translates to:
  /// **'Listen & Observe'**
  String get m38c613cb0780;

  /// No description provided for @mc38d5b6dbbfc.
  ///
  /// In en, this message translates to:
  /// **'Live mapping is deferred.'**
  String get mc38d5b6dbbfc;

  /// No description provided for @m1f2b9fabf094.
  ///
  /// In en, this message translates to:
  /// **'Living'**
  String get m1f2b9fabf094;

  /// No description provided for @m5bf9f2f61400.
  ///
  /// In en, this message translates to:
  /// **'Living Community Practice'**
  String get m5bf9f2f61400;

  /// No description provided for @m295741f923af.
  ///
  /// In en, this message translates to:
  /// **'Living Craft'**
  String get m295741f923af;

  /// No description provided for @me3f1c649874e.
  ///
  /// In en, this message translates to:
  /// **'Living Folklore'**
  String get me3f1c649874e;

  /// No description provided for @ma08fc850d876.
  ///
  /// In en, this message translates to:
  /// **'Living Folklore · Communal Song and Dance'**
  String get ma08fc850d876;

  /// No description provided for @m827882c7959f.
  ///
  /// In en, this message translates to:
  /// **'Living Muharram Heritage'**
  String get m827882c7959f;

  /// No description provided for @mb2a1ff6ec736.
  ///
  /// In en, this message translates to:
  /// **'Living Pilgrimage Site'**
  String get mb2a1ff6ec736;

  /// No description provided for @mb08bd9abd176.
  ///
  /// In en, this message translates to:
  /// **'Living Religious Practice'**
  String get mb08bd9abd176;

  /// No description provided for @md00e0218831a.
  ///
  /// In en, this message translates to:
  /// **'Living Tapestry of Sylhet'**
  String get md00e0218831a;

  /// No description provided for @me9b1d2dfed3d.
  ///
  /// In en, this message translates to:
  /// **'Living Zamindari Residence'**
  String get me9b1d2dfed3d;

  /// No description provided for @mac1eda2cd554.
  ///
  /// In en, this message translates to:
  /// **'Loading draft…'**
  String get mac1eda2cd554;

  /// No description provided for @m72fa5e076134.
  ///
  /// In en, this message translates to:
  /// **'Loading saved heritage…'**
  String get m72fa5e076134;

  /// No description provided for @mb98820f523d4.
  ///
  /// In en, this message translates to:
  /// **'Loading your collection…'**
  String get mb98820f523d4;

  /// No description provided for @mb83bfb7effda.
  ///
  /// In en, this message translates to:
  /// **'Loading your draft…'**
  String get mb83bfb7effda;

  /// No description provided for @m112361104939.
  ///
  /// In en, this message translates to:
  /// **'Loading your local draft…'**
  String get m112361104939;

  /// No description provided for @m33ce417454bf.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get m33ce417454bf;

  /// No description provided for @mdd995d87ac7f.
  ///
  /// In en, this message translates to:
  /// **'Local browser activity'**
  String get mdd995d87ac7f;

  /// No description provided for @m4fdcefd61dc4.
  ///
  /// In en, this message translates to:
  /// **'Local changes'**
  String get m4fdcefd61dc4;

  /// No description provided for @m21acb5474170.
  ///
  /// In en, this message translates to:
  /// **'Local demonstration'**
  String get m21acb5474170;

  /// No description provided for @m83a3413f1661.
  ///
  /// In en, this message translates to:
  /// **'Local drafts only · Tracking not connected'**
  String get m83a3413f1661;

  /// No description provided for @m00f89032acda.
  ///
  /// In en, this message translates to:
  /// **'Local examples could not be loaded'**
  String get m00f89032acda;

  /// No description provided for @m1012043dc25b.
  ///
  /// In en, this message translates to:
  /// **'Local field audio'**
  String get m1012043dc25b;

  /// No description provided for @m279a2bb4f3fc.
  ///
  /// In en, this message translates to:
  /// **'Local field photograph'**
  String get m279a2bb4f3fc;

  /// No description provided for @mda3afd273eb0.
  ///
  /// In en, this message translates to:
  /// **'Local heritage enthusiast'**
  String get mda3afd273eb0;

  /// No description provided for @m1636764dc8db.
  ///
  /// In en, this message translates to:
  /// **'Local pilot record — no official registry designation, publication state or reviewer permissions are established by this preview.'**
  String get m1636764dc8db;

  /// No description provided for @m2075d5153ed7.
  ///
  /// In en, this message translates to:
  /// **'local pilot records'**
  String get m2075d5153ed7;

  /// No description provided for @m558d76f3e467.
  ///
  /// In en, this message translates to:
  /// **'Local preview completed.'**
  String get m558d76f3e467;

  /// No description provided for @m0cdea663ac6c.
  ///
  /// In en, this message translates to:
  /// **'Local preview only'**
  String get m0cdea663ac6c;

  /// No description provided for @m1cd9a131d8dc.
  ///
  /// In en, this message translates to:
  /// **'Local preview only — no tag changes have been saved.'**
  String get m1cd9a131d8dc;

  /// No description provided for @ma261f9127b3a.
  ///
  /// In en, this message translates to:
  /// **'Local preview only — no visibility changes will be saved or published.'**
  String get ma261f9127b3a;

  /// No description provided for @m6101bd283493.
  ///
  /// In en, this message translates to:
  /// **'Local preview only. No tag will be created or assigned.'**
  String get m6101bd283493;

  /// No description provided for @m7b09cdfd244a.
  ///
  /// In en, this message translates to:
  /// **'Local preview only. Nothing is sent to a server or saved as an access assignment.'**
  String get m7b09cdfd244a;

  /// No description provided for @md72d15789f78.
  ///
  /// In en, this message translates to:
  /// **'Local prototype'**
  String get md72d15789f78;

  /// No description provided for @m9b8473a855af.
  ///
  /// In en, this message translates to:
  /// **'Local prototype — no access or permissions are changed.'**
  String get m9b8473a855af;

  /// No description provided for @m5cf2cf139eae.
  ///
  /// In en, this message translates to:
  /// **'Local prototype — no administrative access granted.'**
  String get m5cf2cf139eae;

  /// No description provided for @m3ababc138b82.
  ///
  /// In en, this message translates to:
  /// **'Local prototype — no administrative changes are sent to a server.'**
  String get m3ababc138b82;

  /// No description provided for @m677de4154532.
  ///
  /// In en, this message translates to:
  /// **'Local prototype — no publication decisions or visibility changes are sent to a server.'**
  String get m677de4154532;

  /// No description provided for @md9c0942687ad.
  ///
  /// In en, this message translates to:
  /// **'Local prototype — no tags or record assignments are saved or sent to a server.'**
  String get md9c0942687ad;

  /// No description provided for @md04bcb627cbc.
  ///
  /// In en, this message translates to:
  /// **'Local prototype — no verification decisions are saved or sent to a server.'**
  String get md04bcb627cbc;

  /// No description provided for @m19b2b2f83352.
  ///
  /// In en, this message translates to:
  /// **'Local prototype media. Viewing a photograph does not verify its associated heritage record.'**
  String get m19b2b2f83352;

  /// No description provided for @m080a3b1d5393.
  ///
  /// In en, this message translates to:
  /// **'Local prototype records. Editing opens a preview and does not change published content.'**
  String get m080a3b1d5393;

  /// No description provided for @m77273776b5da.
  ///
  /// In en, this message translates to:
  /// **'Local record editing preview'**
  String get m77273776b5da;

  /// No description provided for @mc99966c48755.
  ///
  /// In en, this message translates to:
  /// **'Local researcher, educator or heritage enthusiast'**
  String get mc99966c48755;

  /// No description provided for @mcbb515f2a544.
  ///
  /// In en, this message translates to:
  /// **'local tag examples'**
  String get mcbb515f2a544;

  /// No description provided for @m9611921b41a1.
  ///
  /// In en, this message translates to:
  /// **'Local tag preview — nothing has been created or assigned.'**
  String get m9611921b41a1;

  /// No description provided for @mb95472ac66b6.
  ///
  /// In en, this message translates to:
  /// **'Local Verification Note'**
  String get mb95472ac66b6;

  /// No description provided for @m53c44115dfb5.
  ///
  /// In en, this message translates to:
  /// **'Local-only review outcomes; no official verification, publication or saved decisions.'**
  String get m53c44115dfb5;

  /// No description provided for @mb058a9b22f57.
  ///
  /// In en, this message translates to:
  /// **'Locality'**
  String get mb058a9b22f57;

  /// No description provided for @md219c68101f5.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get md219c68101f5;

  /// No description provided for @med090470c68e.
  ///
  /// In en, this message translates to:
  /// **'Location & Coordinates'**
  String get med090470c68e;

  /// No description provided for @m7a8df45a9eb8.
  ///
  /// In en, this message translates to:
  /// **'Location Context / ভৌগোলিক পরিচয়'**
  String get m7a8df45a9eb8;

  /// No description provided for @m9e26bd24661c.
  ///
  /// In en, this message translates to:
  /// **'Location Data'**
  String get m9e26bd24661c;

  /// No description provided for @m11d5399fa90e.
  ///
  /// In en, this message translates to:
  /// **'Location Information'**
  String get m11d5399fa90e;

  /// No description provided for @m47fd842218ac.
  ///
  /// In en, this message translates to:
  /// **'Location information has been considered.'**
  String get m47fd842218ac;

  /// No description provided for @m27021c96307b.
  ///
  /// In en, this message translates to:
  /// **'Location information is consistent.'**
  String get m27021c96307b;

  /// No description provided for @md4ba78b386f4.
  ///
  /// In en, this message translates to:
  /// **'Location not selected'**
  String get md4ba78b386f4;

  /// No description provided for @m2b14f3b5cfd5.
  ///
  /// In en, this message translates to:
  /// **'Maintain heritage records'**
  String get m2b14f3b5cfd5;

  /// No description provided for @ma8787c591408.
  ///
  /// In en, this message translates to:
  /// **'Maintain Heritage Records'**
  String get ma8787c591408;

  /// No description provided for @m34fbfb323c33.
  ///
  /// In en, this message translates to:
  /// **'Manage Food, Places and Culture within assigned scope.'**
  String get m34fbfb323c33;

  /// No description provided for @mcacb00bef07d.
  ///
  /// In en, this message translates to:
  /// **'Manage publication'**
  String get mcacb00bef07d;

  /// No description provided for @ma1d220a2eec9.
  ///
  /// In en, this message translates to:
  /// **'Manage publication visibility'**
  String get ma1d220a2eec9;

  /// No description provided for @mb2f3136b1ace.
  ///
  /// In en, this message translates to:
  /// **'Manage tags'**
  String get mb2f3136b1ace;

  /// No description provided for @m79dea2d02e27.
  ///
  /// In en, this message translates to:
  /// **'Manipuri Weaving Guild'**
  String get m79dea2d02e27;

  /// No description provided for @mab478f3efc84.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mab478f3efc84;

  /// No description provided for @m5e99cfe83bb4.
  ///
  /// In en, this message translates to:
  /// **'Map view'**
  String get m5e99cfe83bb4;

  /// No description provided for @maf2dfa9fef94.
  ///
  /// In en, this message translates to:
  /// **'Map view will be available in a later step.'**
  String get maf2dfa9fef94;

  /// No description provided for @m171c2cefd46d.
  ///
  /// In en, this message translates to:
  /// **'Map will be available in a later build step.'**
  String get m171c2cefd46d;

  /// No description provided for @me62dbef2ab1f.
  ///
  /// In en, this message translates to:
  /// **'Media Detail Preview'**
  String get me62dbef2ab1f;

  /// No description provided for @m490b38f739b0.
  ///
  /// In en, this message translates to:
  /// **'Media Library'**
  String get m490b38f739b0;

  /// No description provided for @mde43f986a2dd.
  ///
  /// In en, this message translates to:
  /// **'Media pillar filter'**
  String get mde43f986a2dd;

  /// No description provided for @m8bbaff8b2968.
  ///
  /// In en, this message translates to:
  /// **'Media provenance register'**
  String get m8bbaff8b2968;

  /// No description provided for @m925a018492f0.
  ///
  /// In en, this message translates to:
  /// **'MEDIA REGISTER'**
  String get m925a018492f0;

  /// No description provided for @m43d4136edcbe.
  ///
  /// In en, this message translates to:
  /// **'Media results'**
  String get m43d4136edcbe;

  /// No description provided for @m9fab02b92682.
  ///
  /// In en, this message translates to:
  /// **'Megalithic Stone Tombs'**
  String get m9fab02b92682;

  /// No description provided for @mcb635e80bcc4.
  ///
  /// In en, this message translates to:
  /// **'Megaliths'**
  String get mcb635e80bcc4;

  /// No description provided for @m90d7feb43ef9.
  ///
  /// In en, this message translates to:
  /// **'Mobile primary'**
  String get m90d7feb43ef9;

  /// No description provided for @m9c437ae6181b.
  ///
  /// In en, this message translates to:
  /// **'Mobile workspace'**
  String get m9c437ae6181b;

  /// No description provided for @md6a06199cc12.
  ///
  /// In en, this message translates to:
  /// **'Motivation'**
  String get md6a06199cc12;

  /// No description provided for @m8a56ee6c3c5c.
  ///
  /// In en, this message translates to:
  /// **'Moulvibazar'**
  String get m8a56ee6c3c5c;

  /// No description provided for @m28258312f143.
  ///
  /// In en, this message translates to:
  /// **'My Submissions'**
  String get m28258312f143;

  /// No description provided for @m32580b7a4abc.
  ///
  /// In en, this message translates to:
  /// **'Name not provided yet'**
  String get m32580b7a4abc;

  /// No description provided for @m9b42ba7ce6ff.
  ///
  /// In en, this message translates to:
  /// **'Nawab Ali Amjad Khan'**
  String get m9b42ba7ce6ff;

  /// No description provided for @mf5da65e3d9ec.
  ///
  /// In en, this message translates to:
  /// **'Nawab Ali Amjad Khan Legacy'**
  String get mf5da65e3d9ec;

  /// No description provided for @mcc061f45796d.
  ///
  /// In en, this message translates to:
  /// **'Near Sarighat'**
  String get mcc061f45796d;

  /// No description provided for @m6d14172ecfe9.
  ///
  /// In en, this message translates to:
  /// **'Near Sarighat, Jaintiapur, Sylhet'**
  String get m6d14172ecfe9;

  /// No description provided for @mde91d1e67d27.
  ///
  /// In en, this message translates to:
  /// **'Near Sarighat, Sylhet–Tamabil Road, Jaintiapur, Sylhet'**
  String get mde91d1e67d27;

  /// No description provided for @mf1536c351720.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get mf1536c351720;

  /// No description provided for @m844dca1b02ac.
  ///
  /// In en, this message translates to:
  /// **'Nearby heritage'**
  String get m844dca1b02ac;

  /// No description provided for @m98559790ecc4.
  ///
  /// In en, this message translates to:
  /// **'New tag fields'**
  String get m98559790ecc4;

  /// No description provided for @mf132585bf68b.
  ///
  /// In en, this message translates to:
  /// **'New Tag Preview'**
  String get mf132585bf68b;

  /// No description provided for @m1244c4986c2d.
  ///
  /// In en, this message translates to:
  /// **'No administrator scope, permissions or access status was changed.'**
  String get m1244c4986c2d;

  /// No description provided for @m6537bfdfa517.
  ///
  /// In en, this message translates to:
  /// **'No change note entered.'**
  String get m6537bfdfa517;

  /// No description provided for @mde952f466475.
  ///
  /// In en, this message translates to:
  /// **'No changes to preview.'**
  String get mde952f466475;

  /// No description provided for @m8b5cd8f73abf.
  ///
  /// In en, this message translates to:
  /// **'No confirmed public hours; check access locally'**
  String get m8b5cd8f73abf;

  /// No description provided for @mf7036c617e98.
  ///
  /// In en, this message translates to:
  /// **'No contributions to review yet'**
  String get mf7036c617e98;

  /// No description provided for @m5b944b8b0549.
  ///
  /// In en, this message translates to:
  /// **'No culture records found'**
  String get m5b944b8b0549;

  /// No description provided for @mc7734c408594.
  ///
  /// In en, this message translates to:
  /// **'No dedicated heritage detail page is available for this photograph. Use the existing destinations above.'**
  String get mc7734c408594;

  /// No description provided for @mc81fe7915eb2.
  ///
  /// In en, this message translates to:
  /// **'No draft saved yet'**
  String get mc81fe7915eb2;

  /// No description provided for @m645f21c82a5b.
  ///
  /// In en, this message translates to:
  /// **'No field changes to preview. Edit a record field first.'**
  String get m645f21c82a5b;

  /// No description provided for @m60abe9730abe.
  ///
  /// In en, this message translates to:
  /// **'No field-level change comparison is included in this review example.'**
  String get m60abe9730abe;

  /// No description provided for @m3a7da6684367.
  ///
  /// In en, this message translates to:
  /// **'No fixed public hours; prior permission advised'**
  String get m3a7da6684367;

  /// No description provided for @m49ad656af305.
  ///
  /// In en, this message translates to:
  /// **'No food candidates found'**
  String get m49ad656af305;

  /// No description provided for @m7983bd984e33.
  ///
  /// In en, this message translates to:
  /// **'No heritage found'**
  String get m7983bd984e33;

  /// No description provided for @mbd5edfbfa380.
  ///
  /// In en, this message translates to:
  /// **'No heritage records found'**
  String get mbd5edfbfa380;

  /// No description provided for @m49b05b7bddcd.
  ///
  /// In en, this message translates to:
  /// **'No highlights found'**
  String get m49b05b7bddcd;

  /// No description provided for @m7b6d9291b3be.
  ///
  /// In en, this message translates to:
  /// **'No illustrative examples match these filters. This is not a live directory.'**
  String get m7b6d9291b3be;

  /// No description provided for @m5b740dbfba5d.
  ///
  /// In en, this message translates to:
  /// **'No illustrative matches found'**
  String get m5b740dbfba5d;

  /// No description provided for @md2cb867cf595.
  ///
  /// In en, this message translates to:
  /// **'No live review queue is connected.'**
  String get md2cb867cf595;

  /// No description provided for @m8f8421497b0c.
  ///
  /// In en, this message translates to:
  /// **'No live submission, assigned permissions or administrative decisions are connected.'**
  String get m8f8421497b0c;

  /// No description provided for @m83955b642c0d.
  ///
  /// In en, this message translates to:
  /// **'No matching contributions'**
  String get m83955b642c0d;

  /// No description provided for @m0e7a9493f962.
  ///
  /// In en, this message translates to:
  /// **'No matching example'**
  String get m0e7a9493f962;

  /// No description provided for @md68cc46d052b.
  ///
  /// In en, this message translates to:
  /// **'No matching example {arg0}.'**
  String md68cc46d052b(String arg0);

  /// No description provided for @m52b29e3af2b2.
  ///
  /// In en, this message translates to:
  /// **'No matching example administrators.'**
  String get m52b29e3af2b2;

  /// No description provided for @me5e80acf917a.
  ///
  /// In en, this message translates to:
  /// **'No matching example requests.'**
  String get me5e80acf917a;

  /// No description provided for @m57fa52554d19.
  ///
  /// In en, this message translates to:
  /// **'No matching example tags.'**
  String get m57fa52554d19;

  /// No description provided for @m1a1994508d1e.
  ///
  /// In en, this message translates to:
  /// **'No matching heritage found'**
  String get m1a1994508d1e;

  /// No description provided for @mbe234fa65e99.
  ///
  /// In en, this message translates to:
  /// **'No matching photographs'**
  String get mbe234fa65e99;

  /// No description provided for @m4e99a2d61534.
  ///
  /// In en, this message translates to:
  /// **'No matching pilot records'**
  String get m4e99a2d61534;

  /// No description provided for @m8cce9c0f1b4e.
  ///
  /// In en, this message translates to:
  /// **'No matching places'**
  String get m8cce9c0f1b4e;

  /// No description provided for @m748bd377da02.
  ///
  /// In en, this message translates to:
  /// **'No matching records'**
  String get m748bd377da02;

  /// No description provided for @mf89c6de0c226.
  ///
  /// In en, this message translates to:
  /// **'No matching sample contributions'**
  String get mf89c6de0c226;

  /// No description provided for @m6223f8990047.
  ///
  /// In en, this message translates to:
  /// **'No notes entered.'**
  String get m6223f8990047;

  /// No description provided for @m2dcc2d3efb17.
  ///
  /// In en, this message translates to:
  /// **'No notes provided.'**
  String get m2dcc2d3efb17;

  /// No description provided for @m1ef1d7053879.
  ///
  /// In en, this message translates to:
  /// **'No photographs found'**
  String get m1ef1d7053879;

  /// No description provided for @mcc4100f8a828.
  ///
  /// In en, this message translates to:
  /// **'No pilot records found'**
  String get mcc4100f8a828;

  /// No description provided for @mb9317f10235f.
  ///
  /// In en, this message translates to:
  /// **'No places found'**
  String get mb9317f10235f;

  /// No description provided for @m58eb8e51f8df.
  ///
  /// In en, this message translates to:
  /// **'No publication settings, record status or access permissions were changed.'**
  String get m58eb8e51f8df;

  /// No description provided for @m8adec66822d9.
  ///
  /// In en, this message translates to:
  /// **'No published record, media credit, saved draft, queue status or permission was changed.'**
  String get m8adec66822d9;

  /// No description provided for @m5ed8b21d3ae1.
  ///
  /// In en, this message translates to:
  /// **'No queue status, citizen submission, heritage record or permission was changed.'**
  String get m5ed8b21d3ae1;

  /// No description provided for @m38bcfa3e392b.
  ///
  /// In en, this message translates to:
  /// **'No readable local draft'**
  String get m38bcfa3e392b;

  /// No description provided for @m519dd114de77.
  ///
  /// In en, this message translates to:
  /// **'No real attachment exists. This dialog demonstrates evidence inspection only.'**
  String get m519dd114de77;

  /// No description provided for @m88a207bb4e82.
  ///
  /// In en, this message translates to:
  /// **'No real photo or audio is attached. These placeholders demonstrate the evidence interface only.'**
  String get m88a207bb4e82;

  /// No description provided for @m07462c00d590.
  ///
  /// In en, this message translates to:
  /// **'No record was updated or published.'**
  String get m07462c00d590;

  /// No description provided for @mbcadefb3d0a2.
  ///
  /// In en, this message translates to:
  /// **'No request was processed and no administrator access was granted or removed.'**
  String get mbcadefb3d0a2;

  /// No description provided for @m6dd6ec10b802.
  ///
  /// In en, this message translates to:
  /// **'No request was sent and no permissions changed.'**
  String get m6dd6ec10b802;

  /// No description provided for @ma626bf878739.
  ///
  /// In en, this message translates to:
  /// **'No reviewer feedback entered.'**
  String get ma626bf878739;

  /// No description provided for @mf408152ba429.
  ///
  /// In en, this message translates to:
  /// **'No saved heritage found'**
  String get mf408152ba429;

  /// No description provided for @m2e040ce0b459.
  ///
  /// In en, this message translates to:
  /// **'No saved records in this category'**
  String get m2e040ce0b459;

  /// No description provided for @mec8d54c1b31e.
  ///
  /// In en, this message translates to:
  /// **'No saved records match your search.'**
  String get mec8d54c1b31e;

  /// No description provided for @ma69e46bb7ace.
  ///
  /// In en, this message translates to:
  /// **'No scope assigned'**
  String get ma69e46bb7ace;

  /// No description provided for @md1c2cb77846c.
  ///
  /// In en, this message translates to:
  /// **'No tag was created or assigned to a heritage record.'**
  String get md1c2cb77846c;

  /// No description provided for @m9b632a671edd.
  ///
  /// In en, this message translates to:
  /// **'No tag, record association or heritage classification was changed.'**
  String get m9b632a671edd;

  /// No description provided for @m73874b66f231.
  ///
  /// In en, this message translates to:
  /// **'Non-authoritative prototype candidate'**
  String get m73874b66f231;

  /// No description provided for @m6eef6648406c.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get m6eef6648406c;

  /// No description provided for @m55d15c4777ae.
  ///
  /// In en, this message translates to:
  /// **'None provided.'**
  String get m55d15c4777ae;

  /// No description provided for @m5798946a6382.
  ///
  /// In en, this message translates to:
  /// **'None selected'**
  String get m5798946a6382;

  /// No description provided for @m8b02f3de3906.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get m8b02f3de3906;

  /// No description provided for @mae0bf46cb41c.
  ///
  /// In en, this message translates to:
  /// **'Not included in this draft'**
  String get mae0bf46cb41c;

  /// No description provided for @m20a0418296f5.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get m20a0418296f5;

  /// No description provided for @meba93a6713bf.
  ///
  /// In en, this message translates to:
  /// **'Not provided in this example'**
  String get meba93a6713bf;

  /// No description provided for @mbd5a8567993d.
  ///
  /// In en, this message translates to:
  /// **'Not provided yet'**
  String get mbd5a8567993d;

  /// No description provided for @me7909a8ee8e6.
  ///
  /// In en, this message translates to:
  /// **'Not Published'**
  String get me7909a8ee8e6;

  /// No description provided for @m3d56409d02fb.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get m3d56409d02fb;

  /// No description provided for @m0a1dc843dfd0.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet'**
  String get m0a1dc843dfd0;

  /// No description provided for @m8a850a51bb13.
  ///
  /// In en, this message translates to:
  /// **'Not selected:'**
  String get m8a850a51bb13;

  /// No description provided for @m19795c9a1d8d.
  ///
  /// In en, this message translates to:
  /// **'Not selected: {arg0}'**
  String m19795c9a1d8d(String arg0);

  /// No description provided for @m25fa1c122fde.
  ///
  /// In en, this message translates to:
  /// **'Not supplied'**
  String get m25fa1c122fde;

  /// No description provided for @m8f05b70e62e4.
  ///
  /// In en, this message translates to:
  /// **'Not supplied. No filename, duration, size, coordinates or documentary image is available.'**
  String get m8f05b70e62e4;

  /// No description provided for @m355a36cb6fb6.
  ///
  /// In en, this message translates to:
  /// **'Notes stay in memory and are discarded when you leave or reload.'**
  String get m355a36cb6fb6;

  /// No description provided for @me85572b74016.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this prototype matches “{arg0}”.'**
  String me85572b74016(String arg0);

  /// No description provided for @mb75c41b44af2.
  ///
  /// In en, this message translates to:
  /// **'Nothing was saved, published or sent to a server. Existing records and public pages remain unchanged.'**
  String get mb75c41b44af2;

  /// No description provided for @me3074ee7194c.
  ///
  /// In en, this message translates to:
  /// **'Nothing was saved, published or sent to a server. The record’s status is unchanged.'**
  String get me3074ee7194c;

  /// No description provided for @m8f83c71d766e.
  ///
  /// In en, this message translates to:
  /// **'Nothing will be sent to a server. Confirming only displays these proposed changes in memory.'**
  String get m8f83c71d766e;

  /// No description provided for @mdcd624d0233c.
  ///
  /// In en, this message translates to:
  /// **'Obtain consent before photographing or recording participants.'**
  String get mdcd624d0233c;

  /// No description provided for @mde04fa0e29f9.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get mde04fa0e29f9;

  /// No description provided for @mf4c38a377bd3.
  ///
  /// In en, this message translates to:
  /// **'Offline prototype draft saved on this device.'**
  String get mf4c38a377bd3;

  /// No description provided for @ma7f9620cca32.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get ma7f9620cca32;

  /// No description provided for @m83119d9d7986.
  ///
  /// In en, this message translates to:
  /// **'Only if approved'**
  String get m83119d9d7986;

  /// No description provided for @mb6614601333b.
  ///
  /// In en, this message translates to:
  /// **'Only selected pilot locations are available. Requested scope is never assumed.'**
  String get mb6614601333b;

  /// No description provided for @ma9624754c7f8.
  ///
  /// In en, this message translates to:
  /// **'Only Super Admin can approve admin access and assign geographic scope and permissions.'**
  String get ma9624754c7f8;

  /// No description provided for @m8f5af24efa5e.
  ///
  /// In en, this message translates to:
  /// **'Only Super Admin can assign geographic scope and permissions.'**
  String get m8f5af24efa5e;

  /// No description provided for @mc87a385f6988.
  ///
  /// In en, this message translates to:
  /// **'Open Administrator Preview'**
  String get mc87a385f6988;

  /// No description provided for @me8b0df24592e.
  ///
  /// In en, this message translates to:
  /// **'Open Administrator Preview: {arg0}'**
  String me8b0df24592e(String arg0);

  /// No description provided for @ma488b0da8dac.
  ///
  /// In en, this message translates to:
  /// **'Open Administrators'**
  String get ma488b0da8dac;

  /// No description provided for @mcc55d42335e9.
  ///
  /// In en, this message translates to:
  /// **'Open archive search'**
  String get mcc55d42335e9;

  /// No description provided for @maa1d6fc199b2.
  ///
  /// In en, this message translates to:
  /// **'Open citizen profile'**
  String get maa1d6fc199b2;

  /// No description provided for @m7e7a56c90a0f.
  ///
  /// In en, this message translates to:
  /// **'Open Heritage Record'**
  String get m7e7a56c90a0f;

  /// No description provided for @m318024e1fe13.
  ///
  /// In en, this message translates to:
  /// **'Open Image Credits'**
  String get m318024e1fe13;

  /// No description provided for @m838ee218c3b4.
  ///
  /// In en, this message translates to:
  /// **'Open location selector'**
  String get m838ee218c3b4;

  /// No description provided for @md50e22d717b6.
  ///
  /// In en, this message translates to:
  /// **'Open original source ↗'**
  String get md50e22d717b6;

  /// No description provided for @m3146b0083dd0.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get m3146b0083dd0;

  /// No description provided for @m1867933176a3.
  ///
  /// In en, this message translates to:
  /// **'Open Publication Preview'**
  String get m1867933176a3;

  /// No description provided for @mf2d511fc8eff.
  ///
  /// In en, this message translates to:
  /// **'Open Publication Preview: {arg0}'**
  String mf2d511fc8eff(String arg0);

  /// No description provided for @ma833b648fafa.
  ///
  /// In en, this message translates to:
  /// **'Open Record'**
  String get ma833b648fafa;

  /// No description provided for @m14e3c831e61e.
  ///
  /// In en, this message translates to:
  /// **'Open Record Edit Preview'**
  String get m14e3c831e61e;

  /// No description provided for @m5953dc31522a.
  ///
  /// In en, this message translates to:
  /// **'Open Request Preview'**
  String get m5953dc31522a;

  /// No description provided for @m82862bb55756.
  ///
  /// In en, this message translates to:
  /// **'Open Request Preview: {arg0}'**
  String m82862bb55756(String arg0);

  /// No description provided for @m85879967a0b1.
  ///
  /// In en, this message translates to:
  /// **'Open Requests'**
  String get m85879967a0b1;

  /// No description provided for @md2ca9041e78b.
  ///
  /// In en, this message translates to:
  /// **'Open Review Queue'**
  String get md2ca9041e78b;

  /// No description provided for @md8e10d359318.
  ///
  /// In en, this message translates to:
  /// **'Open riverfront setting; confirm current bridge access locally'**
  String get md8e10d359318;

  /// No description provided for @m177081a455ed.
  ///
  /// In en, this message translates to:
  /// **'Open Sample Submission Review'**
  String get m177081a455ed;

  /// No description provided for @m5b003aff8e46.
  ///
  /// In en, this message translates to:
  /// **'Open search'**
  String get m5b003aff8e46;

  /// No description provided for @m1547b95f2483.
  ///
  /// In en, this message translates to:
  /// **'Open Super Admin menu'**
  String get m1547b95f2483;

  /// No description provided for @mb63deddaac22.
  ///
  /// In en, this message translates to:
  /// **'Open Tag Preview'**
  String get mb63deddaac22;

  /// No description provided for @md794c16eeaae.
  ///
  /// In en, this message translates to:
  /// **'Open Tag Preview: {arg0}'**
  String md794c16eeaae(String arg0);

  /// No description provided for @m7386c810d07c.
  ///
  /// In en, this message translates to:
  /// **'Open Verification Preview'**
  String get m7386c810d07c;

  /// No description provided for @mbdb9525077e5.
  ///
  /// In en, this message translates to:
  /// **'Open Verification Preview: {arg0}'**
  String mbdb9525077e5(String arg0);

  /// No description provided for @mee0d9b4ecddd.
  ///
  /// In en, this message translates to:
  /// **'Open workspace menu'**
  String get mee0d9b4ecddd;

  /// No description provided for @m0c6c4102d4df.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get m0c6c4102d4df;

  /// No description provided for @mbd539d1bc618.
  ///
  /// In en, this message translates to:
  /// **'Optional notes remain in memory and are discarded when you leave or reload.'**
  String get mbd539d1bc618;

  /// No description provided for @m30ed2f4455fa.
  ///
  /// In en, this message translates to:
  /// **'Optional. This note is included in the local preview only.'**
  String get m30ed2f4455fa;

  /// No description provided for @m3b9470cb2367.
  ///
  /// In en, this message translates to:
  /// **'Other / অন্যান্য অঞ্চল...'**
  String get m3b9470cb2367;

  /// No description provided for @m02c7da5b079e.
  ///
  /// In en, this message translates to:
  /// **'Outcome Preview Summary'**
  String get m02c7da5b079e;

  /// No description provided for @mbb259a49b4ee.
  ///
  /// In en, this message translates to:
  /// **'Overgrown domed brick ruin at Jaintapur Rajbari'**
  String get mbb259a49b4ee;

  /// No description provided for @m0efc2e6be4c2.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get m0efc2e6be4c2;

  /// No description provided for @mbc3023b36063.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get mbc3023b36063;

  /// No description provided for @mba5d330f005c.
  ///
  /// In en, this message translates to:
  /// **'Paharpur, Naogaon / পাহাড়পুর'**
  String get mba5d330f005c;

  /// No description provided for @m1d7f0b8b6194.
  ///
  /// In en, this message translates to:
  /// **'Paired City Icons'**
  String get m1d7f0b8b6194;

  /// No description provided for @m975d358d98c5.
  ///
  /// In en, this message translates to:
  /// **'Participants commonly move together in a circle.'**
  String get m975d358d98c5;

  /// No description provided for @m8c85020f8c83.
  ///
  /// In en, this message translates to:
  /// **'Participatory Heritage'**
  String get m8c85020f8c83;

  /// No description provided for @m8be3c943b160.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get m8be3c943b160;

  /// No description provided for @mf7c3cd475924.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get mf7c3cd475924;

  /// No description provided for @m5b2a7acd999a.
  ///
  /// In en, this message translates to:
  /// **'Pause voice note'**
  String get m5b2a7acd999a;

  /// No description provided for @md70865c58120.
  ///
  /// In en, this message translates to:
  /// **'People, requests and assignments shown below are illustrative examples.'**
  String get md70865c58120;

  /// No description provided for @m9be3dcec26e8.
  ///
  /// In en, this message translates to:
  /// **'Performer and tradition-bearer testimony'**
  String get m9be3dcec26e8;

  /// No description provided for @m4cdc171e2376.
  ///
  /// In en, this message translates to:
  /// **'Permission not confirmed'**
  String get m4cdc171e2376;

  /// No description provided for @mbbf5391d5184.
  ///
  /// In en, this message translates to:
  /// **'Permission not documented'**
  String get mbbf5391d5184;

  /// No description provided for @md06d55570938.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get md06d55570938;

  /// No description provided for @m3a989d86a1c6.
  ///
  /// In en, this message translates to:
  /// **'Personal collection'**
  String get m3a989d86a1c6;

  /// No description provided for @md01d900383e4.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get md01d900383e4;

  /// No description provided for @m79a1ccddbec9.
  ///
  /// In en, this message translates to:
  /// **'Photo and audio attachments are session-only and may need to be reattached.'**
  String get m79a1ccddbec9;

  /// No description provided for @meeeba73a15a3.
  ///
  /// In en, this message translates to:
  /// **'Photograph'**
  String get meeeba73a15a3;

  /// No description provided for @mad04915760f2.
  ///
  /// In en, this message translates to:
  /// **'Photograph creator and publication permission'**
  String get mad04915760f2;

  /// No description provided for @m1827b86b1daa.
  ///
  /// In en, this message translates to:
  /// **'Photograph Details'**
  String get m1827b86b1daa;

  /// No description provided for @mb6c4ea839195.
  ///
  /// In en, this message translates to:
  /// **'Photograph not found'**
  String get mb6c4ea839195;

  /// No description provided for @mab299e9653c0.
  ///
  /// In en, this message translates to:
  /// **'Photograph register'**
  String get mab299e9653c0;

  /// No description provided for @ma66feca153a4.
  ///
  /// In en, this message translates to:
  /// **'Photograph Register'**
  String get ma66feca153a4;

  /// No description provided for @m65cebbc6ce29.
  ///
  /// In en, this message translates to:
  /// **'photographs'**
  String get m65cebbc6ce29;

  /// No description provided for @m3f5bfad480d8.
  ///
  /// In en, this message translates to:
  /// **'Photographs could not be loaded'**
  String get m3f5bfad480d8;

  /// No description provided for @m0f7bbd915982.
  ///
  /// In en, this message translates to:
  /// **'Pillar'**
  String get m0f7bbd915982;

  /// No description provided for @m977ecd2922c8.
  ///
  /// In en, this message translates to:
  /// **'Pillar (Read-only)'**
  String get m977ecd2922c8;

  /// No description provided for @md7770da41300.
  ///
  /// In en, this message translates to:
  /// **'Pillar (Unchanged)'**
  String get md7770da41300;

  /// No description provided for @m01d1ede1efe6.
  ///
  /// In en, this message translates to:
  /// **'Pillar Classification'**
  String get m01d1ede1efe6;

  /// No description provided for @m07bc0f1ece54.
  ///
  /// In en, this message translates to:
  /// **'Pillar filter'**
  String get m07bc0f1ece54;

  /// No description provided for @med61064d15fc.
  ///
  /// In en, this message translates to:
  /// **'Pillar Filter'**
  String get med61064d15fc;

  /// No description provided for @m29abbbc242df.
  ///
  /// In en, this message translates to:
  /// **'Pillar is fixed to'**
  String get m29abbbc242df;

  /// No description provided for @mcdbba5f1c0b9.
  ///
  /// In en, this message translates to:
  /// **'Pillar, location and record status are read-only. Editing does not change verification or publication status.'**
  String get mcdbba5f1c0b9;

  /// No description provided for @mc12297138c8d.
  ///
  /// In en, this message translates to:
  /// **'Pillar:'**
  String get mc12297138c8d;

  /// No description provided for @m2727a73fb171.
  ///
  /// In en, this message translates to:
  /// **'Pillars'**
  String get m2727a73fb171;

  /// No description provided for @m614fd13a923c.
  ///
  /// In en, this message translates to:
  /// **'Pilot archive'**
  String get m614fd13a923c;

  /// No description provided for @me0517df0cd3f.
  ///
  /// In en, this message translates to:
  /// **'Pilot feedback'**
  String get me0517df0cd3f;

  /// No description provided for @mdcd63a136c5e.
  ///
  /// In en, this message translates to:
  /// **'Pilot geography: Sylhet Division.'**
  String get mdcd63a136c5e;

  /// No description provided for @m34cc9da1fa23.
  ///
  /// In en, this message translates to:
  /// **'Pilot highlight photograph'**
  String get m34cc9da1fa23;

  /// No description provided for @m1bd1aa28f42b.
  ///
  /// In en, this message translates to:
  /// **'Pilot mode: drafts are saved on this device. Submission tracking is not connected yet.'**
  String get m1bd1aa28f42b;

  /// No description provided for @m20d01f133de9.
  ///
  /// In en, this message translates to:
  /// **'Pilot mode: submission tracking is not connected. Drafts are saved on this device.'**
  String get m20d01f133de9;

  /// No description provided for @m392a23eb9dfc.
  ///
  /// In en, this message translates to:
  /// **'Pilot Phase Notice'**
  String get m392a23eb9dfc;

  /// No description provided for @m2813c52ad681.
  ///
  /// In en, this message translates to:
  /// **'Pilot preview — no account will be created.'**
  String get m2813c52ad681;

  /// No description provided for @m2375482c3c6f.
  ///
  /// In en, this message translates to:
  /// **'Pilot preview — no login will occur.'**
  String get m2375482c3c6f;

  /// No description provided for @mea11cf1c4d1d.
  ///
  /// In en, this message translates to:
  /// **'Pilot record not available'**
  String get mea11cf1c4d1d;

  /// No description provided for @maf6e0ae28080.
  ///
  /// In en, this message translates to:
  /// **'Pilot record results'**
  String get maf6e0ae28080;

  /// No description provided for @m82f342f93488.
  ///
  /// In en, this message translates to:
  /// **'Pilot record search and filters'**
  String get m82f342f93488;

  /// No description provided for @ma572eb869dc5.
  ///
  /// In en, this message translates to:
  /// **'Pilot Records'**
  String get ma572eb869dc5;

  /// No description provided for @md65e1381565a.
  ///
  /// In en, this message translates to:
  /// **'Pilot scope'**
  String get md65e1381565a;

  /// No description provided for @m5533cc411f19.
  ///
  /// In en, this message translates to:
  /// **'Pilot scope boundaries'**
  String get m5533cc411f19;

  /// No description provided for @mae8b41a4b3ba.
  ///
  /// In en, this message translates to:
  /// **'Pilot v1.0'**
  String get mae8b41a4b3ba;

  /// No description provided for @m248375a02557.
  ///
  /// In en, this message translates to:
  /// **'PILOT V1.0'**
  String get m248375a02557;

  /// No description provided for @mff5543534583.
  ///
  /// In en, this message translates to:
  /// **'placeholder'**
  String get mff5543534583;

  /// No description provided for @m0cd3597453ab.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get m0cd3597453ab;

  /// No description provided for @md830574c7e42.
  ///
  /// In en, this message translates to:
  /// **'Places · Sylhet pilot'**
  String get md830574c7e42;

  /// No description provided for @m9aed8c363e7e.
  ///
  /// In en, this message translates to:
  /// **'Places Vault'**
  String get m9aed8c363e7e;

  /// No description provided for @m11e91b9bd997.
  ///
  /// In en, this message translates to:
  /// **'Planned heritage maintenance tools'**
  String get m11e91b9bd997;

  /// No description provided for @m945526859f1c.
  ///
  /// In en, this message translates to:
  /// **'Planned review and publication workflow'**
  String get m945526859f1c;

  /// No description provided for @m12aacf1d78b1.
  ///
  /// In en, this message translates to:
  /// **'Planned workflow'**
  String get m12aacf1d78b1;

  /// No description provided for @m7e351e2f1fa3.
  ///
  /// In en, this message translates to:
  /// **'Plate I: Clock tower and Keane Bridge'**
  String get m7e351e2f1fa3;

  /// No description provided for @m65835d662e68.
  ///
  /// In en, this message translates to:
  /// **'Plate I: Dargah complex entrance'**
  String get m65835d662e68;

  /// No description provided for @m9f8047af1205.
  ///
  /// In en, this message translates to:
  /// **'Plate I: Irabati Panthashala'**
  String get m9f8047af1205;

  /// No description provided for @mbcdc28c372c5.
  ///
  /// In en, this message translates to:
  /// **'Plate I: Nawab Bari façade'**
  String get mbcdc28c372c5;

  /// No description provided for @m1e95e9da9556.
  ///
  /// In en, this message translates to:
  /// **'Play voice note'**
  String get m1e95e9da9556;

  /// No description provided for @md78ade5562b1.
  ///
  /// In en, this message translates to:
  /// **'Please acknowledge the Super Admin approval and permissions requirement.'**
  String get md78ade5562b1;

  /// No description provided for @m81e89ba721d9.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password.'**
  String get m81e89ba721d9;

  /// No description provided for @m13c9d732467b.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password.'**
  String get m13c9d732467b;

  /// No description provided for @m77442c074454.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title.'**
  String get m77442c074454;

  /// No description provided for @md2306dd8970f.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get md2306dd8970f;

  /// No description provided for @me61b6eae7b32.
  ///
  /// In en, this message translates to:
  /// **'Please enter an email address.'**
  String get me61b6eae7b32;

  /// No description provided for @m3a8636297cea.
  ///
  /// In en, this message translates to:
  /// **'Please enter the tradition bearer’s name.'**
  String get m3a8636297cea;

  /// No description provided for @m59e7714a7512.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get m59e7714a7512;

  /// No description provided for @mfba7636d00a3.
  ///
  /// In en, this message translates to:
  /// **'Please identify the tradition bearer.'**
  String get mfba7636d00a3;

  /// No description provided for @m137aab4a401f.
  ///
  /// In en, this message translates to:
  /// **'Please provide at least 20 characters.'**
  String get m137aab4a401f;

  /// No description provided for @mc9f35573f468.
  ///
  /// In en, this message translates to:
  /// **'Please select a pilot upazila.'**
  String get mc9f35573f468;

  /// No description provided for @m477633cac98e.
  ///
  /// In en, this message translates to:
  /// **'Possible Review Outcomes'**
  String get m477633cac98e;

  /// No description provided for @mec5dc2a5a1aa.
  ///
  /// In en, this message translates to:
  /// **'Post-approval publication path'**
  String get mec5dc2a5a1aa;

  /// No description provided for @mab7ca861c87a.
  ///
  /// In en, this message translates to:
  /// **'Preferred Geographic Scope'**
  String get mab7ca861c87a;

  /// No description provided for @md8b21a674c89.
  ///
  /// In en, this message translates to:
  /// **'Prepared'**
  String get md8b21a674c89;

  /// No description provided for @m410f47905450.
  ///
  /// In en, this message translates to:
  /// **'Preview an admin request for the Sylhet pilot. Nothing is submitted and no permissions are granted.'**
  String get m410f47905450;

  /// No description provided for @m5fe812282aca.
  ///
  /// In en, this message translates to:
  /// **'Preview cancelled. No access or permissions were changed.'**
  String get m5fe812282aca;

  /// No description provided for @m126e5977d620.
  ///
  /// In en, this message translates to:
  /// **'Preview Changes'**
  String get m126e5977d620;

  /// No description provided for @m49a658871dc3.
  ///
  /// In en, this message translates to:
  /// **'Preview changes to this example label. No actual tag or record assignment is edited.'**
  String get m49a658871dc3;

  /// No description provided for @m8f236b83b41c.
  ///
  /// In en, this message translates to:
  /// **'Preview checklist selections'**
  String get m8f236b83b41c;

  /// No description provided for @m4b70e99c878d.
  ///
  /// In en, this message translates to:
  /// **'Preview confirmation does not change a real account.'**
  String get m4b70e99c878d;

  /// No description provided for @m758709470a97.
  ///
  /// In en, this message translates to:
  /// **'Preview Decision'**
  String get m758709470a97;

  /// No description provided for @mfeccad52c994.
  ///
  /// In en, this message translates to:
  /// **'preview fields'**
  String get mfeccad52c994;

  /// No description provided for @m94f0d57067dc.
  ///
  /// In en, this message translates to:
  /// **'Preview New Tag'**
  String get m94f0d57067dc;

  /// No description provided for @m2579fc4926d2.
  ///
  /// In en, this message translates to:
  /// **'Preview only'**
  String get m2579fc4926d2;

  /// No description provided for @m7da58cd14d39.
  ///
  /// In en, this message translates to:
  /// **'Preview only · No attached file'**
  String get m7da58cd14d39;

  /// No description provided for @ma0f40109e14a.
  ///
  /// In en, this message translates to:
  /// **'Preview Proposed Changes'**
  String get ma0f40109e14a;

  /// No description provided for @mc7a6837a61a3.
  ///
  /// In en, this message translates to:
  /// **'Preview Request'**
  String get mc7a6837a61a3;

  /// No description provided for @m41756385ae4a.
  ///
  /// In en, this message translates to:
  /// **'Preview Review Outcome'**
  String get m41756385ae4a;

  /// No description provided for @m4bf5fe7a3b2f.
  ///
  /// In en, this message translates to:
  /// **'Preview Sign In and Register forms. Authentication is not connected; no login or account creation occurs.'**
  String get m4bf5fe7a3b2f;

  /// No description provided for @m42cb9662ae42.
  ///
  /// In en, this message translates to:
  /// **'Preview state'**
  String get m42cb9662ae42;

  /// No description provided for @me496118ee9b7.
  ///
  /// In en, this message translates to:
  /// **'Preview Tag Changes'**
  String get me496118ee9b7;

  /// No description provided for @m7c566bedce82.
  ///
  /// In en, this message translates to:
  /// **'Preview the sign-in and registration experience.'**
  String get m7c566bedce82;

  /// No description provided for @mf17e7661435c.
  ///
  /// In en, this message translates to:
  /// **'Preview Visibility Change'**
  String get mf17e7661435c;

  /// No description provided for @md776a62293fc.
  ///
  /// In en, this message translates to:
  /// **'previewed in memory only. Reloading or leaving this screen discards the preview.'**
  String get md776a62293fc;

  /// No description provided for @ma9a96ec01949.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get ma9a96ec01949;

  /// No description provided for @m72f70da9c434.
  ///
  /// In en, this message translates to:
  /// **'Prithimpasha'**
  String get m72f70da9c434;

  /// No description provided for @m53d1af0ae2ae.
  ///
  /// In en, this message translates to:
  /// **'Prithimpasha Zamindar Bari'**
  String get m53d1af0ae2ae;

  /// No description provided for @me91d9f73c076.
  ///
  /// In en, this message translates to:
  /// **'Prithimpasha Zamindar Bari, also known as Prithimpasha Nawab Bari, is a historic residential estate in Prithimpasha Union, Kulaura. The complex is associated with a zamindar family prominent in greater Sylhet during the British period; sources differ on its earliest chronology, so no single founding year is asserted here.'**
  String get me91d9f73c076;

  /// No description provided for @m547f3447c0e9.
  ///
  /// In en, this message translates to:
  /// **'Prithimpasha, Kulaura, Moulvibazar'**
  String get m547f3447c0e9;

  /// No description provided for @m330df67a1350.
  ///
  /// In en, this message translates to:
  /// **'Prithimpasha, Kulaura, Moulvibazar, Bangladesh'**
  String get m330df67a1350;

  /// No description provided for @mee0affbc82f7.
  ///
  /// In en, this message translates to:
  /// **'Privacy and sensitive cultural information have been considered.'**
  String get mee0affbc82f7;

  /// No description provided for @mff4fc0276e96.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get mff4fc0276e96;

  /// No description provided for @mf945080fe321.
  ///
  /// In en, this message translates to:
  /// **'Profile will be available in a later build step.'**
  String get mf945080fe321;

  /// No description provided for @m70cbd1d6b10a.
  ///
  /// In en, this message translates to:
  /// **'Proposed'**
  String get m70cbd1d6b10a;

  /// No description provided for @mea3c4a0cb7d0.
  ///
  /// In en, this message translates to:
  /// **'Proposed Access Status'**
  String get mea3c4a0cb7d0;

  /// No description provided for @m9d87597e4734.
  ///
  /// In en, this message translates to:
  /// **'Proposed Bangla Name'**
  String get m9d87597e4734;

  /// No description provided for @m716852927d0b.
  ///
  /// In en, this message translates to:
  /// **'Proposed Changes'**
  String get m716852927d0b;

  /// No description provided for @me212f993e8db.
  ///
  /// In en, this message translates to:
  /// **'Proposed decision'**
  String get me212f993e8db;

  /// No description provided for @mb296ed4bd5a6.
  ///
  /// In en, this message translates to:
  /// **'Proposed Decision'**
  String get mb296ed4bd5a6;

  /// No description provided for @m6bb229278d5e.
  ///
  /// In en, this message translates to:
  /// **'Proposed Description'**
  String get m6bb229278d5e;

  /// No description provided for @m7589bb37d85c.
  ///
  /// In en, this message translates to:
  /// **'Proposed Geographic Scope'**
  String get m7589bb37d85c;

  /// No description provided for @m42c50e64bb03.
  ///
  /// In en, this message translates to:
  /// **'Proposed permissions'**
  String get m42c50e64bb03;

  /// No description provided for @mb61a598e3058.
  ///
  /// In en, this message translates to:
  /// **'Proposed Permissions'**
  String get mb61a598e3058;

  /// No description provided for @m20d0cddc7320.
  ///
  /// In en, this message translates to:
  /// **'Proposed pillar'**
  String get m20d0cddc7320;

  /// No description provided for @mc3195050d190.
  ///
  /// In en, this message translates to:
  /// **'Proposed publication visibility'**
  String get mc3195050d190;

  /// No description provided for @m5f248eefe2a6.
  ///
  /// In en, this message translates to:
  /// **'Proposed record changes, not a server update'**
  String get m5f248eefe2a6;

  /// No description provided for @me961710d50b4.
  ///
  /// In en, this message translates to:
  /// **'Proposed review outcome'**
  String get me961710d50b4;

  /// No description provided for @mfe60754f00db.
  ///
  /// In en, this message translates to:
  /// **'Proposed Review Outcome'**
  String get mfe60754f00db;

  /// No description provided for @m0189adc7d6b7.
  ///
  /// In en, this message translates to:
  /// **'Proposed review outcomes, not changes to the record’s current status.'**
  String get m0189adc7d6b7;

  /// No description provided for @m506c110d1e0d.
  ///
  /// In en, this message translates to:
  /// **'Proposed scope'**
  String get m506c110d1e0d;

  /// No description provided for @m2f046ed90e60.
  ///
  /// In en, this message translates to:
  /// **'Proposed Tag Name'**
  String get m2f046ed90e60;

  /// No description provided for @m1c4d995cc1d3.
  ///
  /// In en, this message translates to:
  /// **'Proposed value'**
  String get m1c4d995cc1d3;

  /// No description provided for @m1c7aa33eb8be.
  ///
  /// In en, this message translates to:
  /// **'Proposed Visibility'**
  String get m1c7aa33eb8be;

  /// No description provided for @m918035bc9125.
  ///
  /// In en, this message translates to:
  /// **'Proposed Wording (Example)'**
  String get m918035bc9125;

  /// No description provided for @mdbbc0da31488.
  ///
  /// In en, this message translates to:
  /// **'Protected Monument'**
  String get mdbbc0da31488;

  /// No description provided for @m9d6147627da7.
  ///
  /// In en, this message translates to:
  /// **'Prototype candidates only'**
  String get m9d6147627da7;

  /// No description provided for @mb6f9b4c06ecc.
  ///
  /// In en, this message translates to:
  /// **'Prototype documentary image · Media rights review pending'**
  String get mb6f9b4c06ecc;

  /// No description provided for @m7637d91d8807.
  ///
  /// In en, this message translates to:
  /// **'Prototype GPS location re-detected.'**
  String get m7637d91d8807;

  /// No description provided for @m1d871785c6f6.
  ///
  /// In en, this message translates to:
  /// **'Prototype GPS location re-detected. No device location was collected.'**
  String get m1d871785c6f6;

  /// No description provided for @m50f38f26e59f.
  ///
  /// In en, this message translates to:
  /// **'Prototype media rights notice'**
  String get m50f38f26e59f;

  /// No description provided for @m451ecc771bea.
  ///
  /// In en, this message translates to:
  /// **'Prototype media—rights review pending'**
  String get m451ecc771bea;

  /// No description provided for @md7acc91d47c5.
  ///
  /// In en, this message translates to:
  /// **'Prototype only'**
  String get md7acc91d47c5;

  /// No description provided for @m43b28288c36f.
  ///
  /// In en, this message translates to:
  /// **'Prototype preview'**
  String get m43b28288c36f;

  /// No description provided for @md4655348f31a.
  ///
  /// In en, this message translates to:
  /// **'Prototype preview — authentication not connected.'**
  String get md4655348f31a;

  /// No description provided for @meb618edda33b.
  ///
  /// In en, this message translates to:
  /// **'Prototype preview — Not submitted'**
  String get meb618edda33b;

  /// No description provided for @m47935a379023.
  ///
  /// In en, this message translates to:
  /// **'Prototype preview — Nothing is sent to a server.'**
  String get m47935a379023;

  /// No description provided for @md57ba1f83edd.
  ///
  /// In en, this message translates to:
  /// **'Prototype preview — requests are not sent.'**
  String get md57ba1f83edd;

  /// No description provided for @m8ebfe060257a.
  ///
  /// In en, this message translates to:
  /// **'Prototype record compiled for design and research review. Formal community and institutional verification remains pending.'**
  String get m8ebfe060257a;

  /// No description provided for @mf2cd6f509546.
  ///
  /// In en, this message translates to:
  /// **'prototype records'**
  String get mf2cd6f509546;

  /// No description provided for @mcb668628fc4d.
  ///
  /// In en, this message translates to:
  /// **'Prototype submitted for curation. Nothing was sent to a server.'**
  String get mcb668628fc4d;

  /// No description provided for @mce7f53fc1850.
  ///
  /// In en, this message translates to:
  /// **'Prototype workspace — no live submissions or administrative permissions are connected.'**
  String get mce7f53fc1850;

  /// No description provided for @mf04bccc11efc.
  ///
  /// In en, this message translates to:
  /// **'Prototype-only'**
  String get mf04bccc11efc;

  /// No description provided for @m797f05f8b0dc.
  ///
  /// In en, this message translates to:
  /// **'PROTOTYPE-ONLY'**
  String get m797f05f8b0dc;

  /// No description provided for @m555c8b0687b4.
  ///
  /// In en, this message translates to:
  /// **'Prototype-only media must be licensed or replaced before public production release.'**
  String get m555c8b0687b4;

  /// No description provided for @mf88881967fbd.
  ///
  /// In en, this message translates to:
  /// **'Prototype-only photographs may be used during private development, but must be licensed or replaced before any public production release.'**
  String get mf88881967fbd;

  /// No description provided for @mdc5eb704bbca.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get mdc5eb704bbca;

  /// No description provided for @m566d30cd6a9e.
  ///
  /// In en, this message translates to:
  /// **'Public riverfront; confirm current bridge access locally'**
  String get m566d30cd6a9e;

  /// No description provided for @m145c4309a7c1.
  ///
  /// In en, this message translates to:
  /// **'Public Timekeeping'**
  String get m145c4309a7c1;

  /// No description provided for @mc771ffc5b08e.
  ///
  /// In en, this message translates to:
  /// **'Public Timekeeping Heritage'**
  String get mc771ffc5b08e;

  /// No description provided for @me00441c49bf6.
  ///
  /// In en, this message translates to:
  /// **'Publication'**
  String get me00441c49bf6;

  /// No description provided for @m416a1adbc245.
  ///
  /// In en, this message translates to:
  /// **'Publication content status filter'**
  String get m416a1adbc245;

  /// No description provided for @m32e4c89635ca.
  ///
  /// In en, this message translates to:
  /// **'Publication Decision'**
  String get m32e4c89635ca;

  /// No description provided for @m8929564b4906.
  ///
  /// In en, this message translates to:
  /// **'Publication notes (optional)'**
  String get m8929564b4906;

  /// No description provided for @m3eb2a0172fbf.
  ///
  /// In en, this message translates to:
  /// **'Publication pillar filter'**
  String get m3eb2a0172fbf;

  /// No description provided for @m6cd8652a9c50.
  ///
  /// In en, this message translates to:
  /// **'Publication Preview'**
  String get m6cd8652a9c50;

  /// No description provided for @mcb1d409e24b6.
  ///
  /// In en, this message translates to:
  /// **'Publication visibility'**
  String get mcb1d409e24b6;

  /// No description provided for @m5a855c925b9c.
  ///
  /// In en, this message translates to:
  /// **'Publication Workflow (Unchanged)'**
  String get m5a855c925b9c;

  /// No description provided for @m77f388668afc.
  ///
  /// In en, this message translates to:
  /// **'Publication workflow not connected'**
  String get m77f388668afc;

  /// No description provided for @m5c0300f524e1.
  ///
  /// In en, this message translates to:
  /// **'Publication workflow: Not connected'**
  String get m5c0300f524e1;

  /// No description provided for @m483bf2075c12.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get m483bf2075c12;

  /// No description provided for @mdb614ed4b400.
  ///
  /// In en, this message translates to:
  /// **'Published accounts connect Dhamail with community occasions.'**
  String get mdb614ed4b400;

  /// No description provided for @m2e4f71088eb8.
  ///
  /// In en, this message translates to:
  /// **'Published accounts offer different interpretations of its original role: a resting place for Princess Iradevi, or a rest house for pilgrims. The Daily Star describes a combination of local, Mughal and Bengali architectural influences. These accounts help explain its heritage context, while its founding history and original function remain open to further documentary and local research.'**
  String get m2e4f71088eb8;

  /// No description provided for @mb24c4fa3531a.
  ///
  /// In en, this message translates to:
  /// **'Published cultural accounts frequently associate Dhamail songs with the lyrical tradition of Radharaman Dutta. Further local research, oral testimony, and source comparison are required before presenting a definitive chronology.'**
  String get mb24c4fa3531a;

  /// No description provided for @m1f1a83eb70e1.
  ///
  /// In en, this message translates to:
  /// **'Published Records'**
  String get m1f1a83eb70e1;

  /// No description provided for @m06a9927ba7df.
  ///
  /// In en, this message translates to:
  /// **'Queue connection'**
  String get m06a9927ba7df;

  /// No description provided for @m8a679948a303.
  ///
  /// In en, this message translates to:
  /// **'Queue disconnected · Count unavailable'**
  String get m8a679948a303;

  /// No description provided for @m1153a72851b7.
  ///
  /// In en, this message translates to:
  /// **'Queue results'**
  String get m1153a72851b7;

  /// No description provided for @ma0969de27ced.
  ///
  /// In en, this message translates to:
  /// **'Queue search and filters'**
  String get ma0969de27ced;

  /// No description provided for @m6275bfa1f741.
  ///
  /// In en, this message translates to:
  /// **'Re-detect'**
  String get m6275bfa1f741;

  /// No description provided for @m9b19a5a212de.
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get m9b19a5a212de;

  /// No description provided for @md1f9e9abfa77.
  ///
  /// In en, this message translates to:
  /// **'Read-only browsing of the nine existing local pilot photographs.'**
  String get md1f9e9abfa77;

  /// No description provided for @m9b0f17da9875.
  ///
  /// In en, this message translates to:
  /// **'Read-only example wording, not saved values from a record history.'**
  String get m9b0f17da9875;

  /// No description provided for @mdefcf18e62ba.
  ///
  /// In en, this message translates to:
  /// **'Read-only preview'**
  String get mdefcf18e62ba;

  /// No description provided for @me1ca515b6cc1.
  ///
  /// In en, this message translates to:
  /// **'Real photographs improve documentation, but historical claims still require reliable sources, community review, and controlled publication.'**
  String get me1ca515b6cc1;

  /// No description provided for @m8aebf36d41d7.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get m8aebf36d41d7;

  /// No description provided for @m9fb1092f32d4.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get m9fb1092f32d4;

  /// No description provided for @m2a59cb3302e9.
  ///
  /// In en, this message translates to:
  /// **'Recommend verification'**
  String get m2a59cb3302e9;

  /// No description provided for @m1c54132b8e5a.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get m1c54132b8e5a;

  /// No description provided for @m72040e0e20db.
  ///
  /// In en, this message translates to:
  /// **'Record area filter'**
  String get m72040e0e20db;

  /// No description provided for @m95ab2fc05a37.
  ///
  /// In en, this message translates to:
  /// **'Record destination feedback'**
  String get m95ab2fc05a37;

  /// No description provided for @mb1286873922a.
  ///
  /// In en, this message translates to:
  /// **'Record details have been examined.'**
  String get mb1286873922a;

  /// No description provided for @mea1516b66ab6.
  ///
  /// In en, this message translates to:
  /// **'Record edit example'**
  String get mea1516b66ab6;

  /// No description provided for @m3c09b61bb2e6.
  ///
  /// In en, this message translates to:
  /// **'Record Edits'**
  String get m3c09b61bb2e6;

  /// No description provided for @m68e0752e0c3c.
  ///
  /// In en, this message translates to:
  /// **'Record Identity'**
  String get m68e0752e0c3c;

  /// No description provided for @m590c96eb1cc8.
  ///
  /// In en, this message translates to:
  /// **'Record location'**
  String get m590c96eb1cc8;

  /// No description provided for @mf3e7ba023602.
  ///
  /// In en, this message translates to:
  /// **'Record overview'**
  String get mf3e7ba023602;

  /// No description provided for @m26e2de134d63.
  ///
  /// In en, this message translates to:
  /// **'Record performer, community, location, occasion, and consent status.'**
  String get m26e2de134d63;

  /// No description provided for @m2930bf130d75.
  ///
  /// In en, this message translates to:
  /// **'Record pillar filter'**
  String get m2930bf130d75;

  /// No description provided for @m91830606715d.
  ///
  /// In en, this message translates to:
  /// **'Record results'**
  String get m91830606715d;

  /// No description provided for @m423286ce91ff.
  ///
  /// In en, this message translates to:
  /// **'Record search and filters'**
  String get m423286ce91ff;

  /// No description provided for @me10e238255d0.
  ///
  /// In en, this message translates to:
  /// **'Record status'**
  String get me10e238255d0;

  /// No description provided for @m98d4071da7ae.
  ///
  /// In en, this message translates to:
  /// **'Record status filter'**
  String get m98d4071da7ae;

  /// No description provided for @meb2a1385ff98.
  ///
  /// In en, this message translates to:
  /// **'Record title'**
  String get meb2a1385ff98;

  /// No description provided for @me51c55255be9.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get me51c55255be9;

  /// No description provided for @mcc5f6b47cbeb.
  ///
  /// In en, this message translates to:
  /// **'Records Directory'**
  String get mcc5f6b47cbeb;

  /// No description provided for @me21df05bee3b.
  ///
  /// In en, this message translates to:
  /// **'Records Needing Updates'**
  String get me21df05bee3b;

  /// No description provided for @m0f217179940c.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get m0f217179940c;

  /// No description provided for @m1881e2073ba3.
  ///
  /// In en, this message translates to:
  /// **'Regional placeholder. No exact site, upazila or coordinates supplied.'**
  String get m1881e2073ba3;

  /// No description provided for @m85f6e702f626.
  ///
  /// In en, this message translates to:
  /// **'Regional Sufi Heritage'**
  String get m85f6e702f626;

  /// No description provided for @m035fa15116ce.
  ///
  /// In en, this message translates to:
  /// **'Regional variations'**
  String get m035fa15116ce;

  /// No description provided for @md672995a1465.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get md672995a1465;

  /// No description provided for @m37d499aa9c08.
  ///
  /// In en, this message translates to:
  /// **'Register preview'**
  String get m37d499aa9c08;

  /// No description provided for @m1fd6a805dae7.
  ///
  /// In en, this message translates to:
  /// **'Registry'**
  String get m1fd6a805dae7;

  /// No description provided for @m6d94f59fe3b2.
  ///
  /// In en, this message translates to:
  /// **'Reject Contribution'**
  String get m6d94f59fe3b2;

  /// No description provided for @m75946dcff21e.
  ///
  /// In en, this message translates to:
  /// **'Reject request'**
  String get m75946dcff21e;

  /// No description provided for @m27eeb7a291bf.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get m27eeb7a291bf;

  /// No description provided for @m917df91e1730.
  ///
  /// In en, this message translates to:
  /// **'Related'**
  String get m917df91e1730;

  /// No description provided for @mfa4980a29300.
  ///
  /// In en, this message translates to:
  /// **'Related community heritage'**
  String get mfa4980a29300;

  /// No description provided for @m56960a7e6392.
  ///
  /// In en, this message translates to:
  /// **'Related culture photograph'**
  String get m56960a7e6392;

  /// No description provided for @m2e4dd9bcc7ef.
  ///
  /// In en, this message translates to:
  /// **'Related Heritage'**
  String get m2e4dd9bcc7ef;

  /// No description provided for @m3de77f365b83.
  ///
  /// In en, this message translates to:
  /// **'Related heritage photograph'**
  String get m3de77f365b83;

  /// No description provided for @m9a3cfd97a773.
  ///
  /// In en, this message translates to:
  /// **'Related Jaintia heritage • Jaintiapur'**
  String get m9a3cfd97a773;

  /// No description provided for @m37e1419d6a85.
  ///
  /// In en, this message translates to:
  /// **'Related Sample Review'**
  String get m37e1419d6a85;

  /// No description provided for @mb60492372530.
  ///
  /// In en, this message translates to:
  /// **'Reliable historical chronology'**
  String get mb60492372530;

  /// No description provided for @md1b9b7809f58.
  ///
  /// In en, this message translates to:
  /// **'Relic slab frontal'**
  String get md1b9b7809f58;

  /// No description provided for @me963907dac5c.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get me963907dac5c;

  /// No description provided for @mc9318bc7a3f1.
  ///
  /// In en, this message translates to:
  /// **'Remove {arg0}'**
  String mc9318bc7a3f1(String arg0);

  /// No description provided for @m2d3ef625c54d.
  ///
  /// In en, this message translates to:
  /// **'Remove {arg0} from saved heritage'**
  String m2d3ef625c54d(String arg0);

  /// No description provided for @m7da72075a1fb.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get m7da72075a1fb;

  /// No description provided for @mb5e77c5c02a9.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get mb5e77c5c02a9;

  /// No description provided for @m3c73341da707.
  ///
  /// In en, this message translates to:
  /// **'Removed {arg0} from Saved Heritage.'**
  String m3c73341da707(String arg0);

  /// No description provided for @mc331654dfaed.
  ///
  /// In en, this message translates to:
  /// **'Removed:'**
  String get mc331654dfaed;

  /// No description provided for @ma4824b6f055e.
  ///
  /// In en, this message translates to:
  /// **'Report Evidence'**
  String get ma4824b6f055e;

  /// No description provided for @m2747fd8a88ad.
  ///
  /// In en, this message translates to:
  /// **'Report Heritage / প্রতিবেদন'**
  String get m2747fd8a88ad;

  /// No description provided for @m29eff21796a6.
  ///
  /// In en, this message translates to:
  /// **'Report Update'**
  String get m29eff21796a6;

  /// No description provided for @mbeba3cd757df.
  ///
  /// In en, this message translates to:
  /// **'Request Changes'**
  String get mbeba3cd757df;

  /// No description provided for @m6ad26035e52c.
  ///
  /// In en, this message translates to:
  /// **'Request decision proposal'**
  String get m6ad26035e52c;

  /// No description provided for @m1cd0f07e5b56.
  ///
  /// In en, this message translates to:
  /// **'Request more information'**
  String get m1cd0f07e5b56;

  /// No description provided for @m083e4b36cad9.
  ///
  /// In en, this message translates to:
  /// **'Request not submitted'**
  String get m083e4b36cad9;

  /// No description provided for @m89a2bc14d84c.
  ///
  /// In en, this message translates to:
  /// **'Request permission before entering, respect the private inner quarters, dress appropriately around religious spaces, and obtain consent before photographing residents or ceremonies.'**
  String get m89a2bc14d84c;

  /// No description provided for @mf4e017c3cb96.
  ///
  /// In en, this message translates to:
  /// **'Request to Become Admin'**
  String get mf4e017c3cb96;

  /// No description provided for @m2a17ca456eb4.
  ///
  /// In en, this message translates to:
  /// **'Request-changes example'**
  String get m2a17ca456eb4;

  /// No description provided for @m85bb4bc0e2f9.
  ///
  /// In en, this message translates to:
  /// **'Requested Geographic Scope'**
  String get m85bb4bc0e2f9;

  /// No description provided for @m7964332d9fdf.
  ///
  /// In en, this message translates to:
  /// **'Requested Scope'**
  String get m7964332d9fdf;

  /// No description provided for @me430baac91cb.
  ///
  /// In en, this message translates to:
  /// **'Requested scope is not assigned access.'**
  String get me430baac91cb;

  /// No description provided for @m54faec366d11.
  ///
  /// In en, this message translates to:
  /// **'requests'**
  String get m54faec366d11;

  /// No description provided for @meed6bfb41051.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get meed6bfb41051;

  /// No description provided for @m817fdccc661a.
  ///
  /// In en, this message translates to:
  /// **'Required for this local preview.'**
  String get m817fdccc661a;

  /// No description provided for @md70dee8e45e7.
  ///
  /// In en, this message translates to:
  /// **'Research Potential'**
  String get md70dee8e45e7;

  /// No description provided for @mcdca2702c421.
  ///
  /// In en, this message translates to:
  /// **'Reset draft'**
  String get mcdca2702c421;

  /// No description provided for @mda8c56912b1b.
  ///
  /// In en, this message translates to:
  /// **'Reset search'**
  String get mda8c56912b1b;

  /// No description provided for @m2275786f8e63.
  ///
  /// In en, this message translates to:
  /// **'Residential buildings, an ornamented mosque and imambara, a large pond and masonry ghats preserve a layered historic compound rather than a single isolated monument.'**
  String get m2275786f8e63;

  /// No description provided for @m09ef66a4d0b5.
  ///
  /// In en, this message translates to:
  /// **'Residential compound with lawn, masonry paths and pond-side ghats'**
  String get m09ef66a4d0b5;

  /// No description provided for @m6063acd014d2.
  ///
  /// In en, this message translates to:
  /// **'Resized and compressed for this private prototype.'**
  String get m6063acd014d2;

  /// No description provided for @mde88eb8d7fc5.
  ///
  /// In en, this message translates to:
  /// **'Resized and compressed for web delivery.'**
  String get mde88eb8d7fc5;

  /// No description provided for @mbe66d3a81b38.
  ///
  /// In en, this message translates to:
  /// **'Respect community privacy and sensitive cultural information.'**
  String get mbe66d3a81b38;

  /// No description provided for @m98d2025255b0.
  ///
  /// In en, this message translates to:
  /// **'Responsible Documentation'**
  String get m98d2025255b0;

  /// No description provided for @m58bd52310ac8.
  ///
  /// In en, this message translates to:
  /// **'Responsible heritage stewardship.'**
  String get m58bd52310ac8;

  /// No description provided for @m9b2e5e71f190.
  ///
  /// In en, this message translates to:
  /// **'Responsible Publication Guidance'**
  String get m9b2e5e71f190;

  /// No description provided for @maa2a08d2afa2.
  ///
  /// In en, this message translates to:
  /// **'Restricted'**
  String get maa2a08d2afa2;

  /// No description provided for @mf54ffdd8a082.
  ///
  /// In en, this message translates to:
  /// **'Restricted Records'**
  String get mf54ffdd8a082;

  /// No description provided for @m536028435f8b.
  ///
  /// In en, this message translates to:
  /// **'Retain permission and privacy guidance. Unconfirmed hours or conditions are not supplied automatically.'**
  String get m536028435f8b;

  /// No description provided for @meaf44da1a178.
  ///
  /// In en, this message translates to:
  /// **'Return to Explore'**
  String get meaf44da1a178;

  /// No description provided for @m85e179a81e3a.
  ///
  /// In en, this message translates to:
  /// **'Return to Heritage Records'**
  String get m85e179a81e3a;

  /// No description provided for @m8500be2c66a3.
  ///
  /// In en, this message translates to:
  /// **'Return to Review Queue'**
  String get m8500be2c66a3;

  /// No description provided for @m0ad128e01807.
  ///
  /// In en, this message translates to:
  /// **'Return to Status Manager'**
  String get m0ad128e01807;

  /// No description provided for @m3a689ff1d843.
  ///
  /// In en, this message translates to:
  /// **'Return to Tags Manager'**
  String get m3a689ff1d843;

  /// No description provided for @m955cfc61e1bd.
  ///
  /// In en, this message translates to:
  /// **'Return to Verification Manager'**
  String get m955cfc61e1bd;

  /// No description provided for @me29a79fe0c34.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get me29a79fe0c34;

  /// No description provided for @m7521f0d1fddc.
  ///
  /// In en, this message translates to:
  /// **'Review & Submit Asset'**
  String get m7521f0d1fddc;

  /// No description provided for @m7387bb1a94a7.
  ///
  /// In en, this message translates to:
  /// **'Review access depends on assigned scope and permissions.'**
  String get m7387bb1a94a7;

  /// No description provided for @m27be6ae89629.
  ///
  /// In en, this message translates to:
  /// **'Review administrator access requests and preview geographic scope and permissions.'**
  String get m27be6ae89629;

  /// No description provided for @m1a5e1472a31c.
  ///
  /// In en, this message translates to:
  /// **'Review Candidate'**
  String get m1a5e1472a31c;

  /// No description provided for @mf490d78010e7.
  ///
  /// In en, this message translates to:
  /// **'Review Checklist'**
  String get mf490d78010e7;

  /// No description provided for @m6516b5a41320.
  ///
  /// In en, this message translates to:
  /// **'Review considerations'**
  String get m6516b5a41320;

  /// No description provided for @m991e6e98ba9e.
  ///
  /// In en, this message translates to:
  /// **'Review Contribution'**
  String get m991e6e98ba9e;

  /// No description provided for @m76657079d5ec.
  ///
  /// In en, this message translates to:
  /// **'Review Contribution: {arg0}'**
  String m76657079d5ec(String arg0);

  /// No description provided for @m14746242b82b.
  ///
  /// In en, this message translates to:
  /// **'Review contributions'**
  String get m14746242b82b;

  /// No description provided for @mf54a4e93ce02.
  ///
  /// In en, this message translates to:
  /// **'Review Contributions'**
  String get mf54a4e93ce02;

  /// No description provided for @mca7d5e3ebf5f.
  ///
  /// In en, this message translates to:
  /// **'Review contributions and maintain heritage information within assigned permissions.'**
  String get mca7d5e3ebf5f;

  /// No description provided for @m3c877bd1fc63.
  ///
  /// In en, this message translates to:
  /// **'Review contributions before they become heritage records.'**
  String get m3c877bd1fc63;

  /// No description provided for @m93ebaf9c7dc7.
  ///
  /// In en, this message translates to:
  /// **'Review contributions carefully.'**
  String get m93ebaf9c7dc7;

  /// No description provided for @m67d253ca9e6a.
  ///
  /// In en, this message translates to:
  /// **'Review decisions belong in the individual review screen. No review or publication actions are connected here.'**
  String get m67d253ca9e6a;

  /// No description provided for @m0970c13957db.
  ///
  /// In en, this message translates to:
  /// **'Review Journey'**
  String get m0970c13957db;

  /// No description provided for @m541ccf54e0eb.
  ///
  /// In en, this message translates to:
  /// **'Review media'**
  String get m541ccf54e0eb;

  /// No description provided for @mf8474ab8ab36.
  ///
  /// In en, this message translates to:
  /// **'Review Media'**
  String get mf8474ab8ab36;

  /// No description provided for @ma76a0e302b5b.
  ///
  /// In en, this message translates to:
  /// **'Review Notes'**
  String get ma76a0e302b5b;

  /// No description provided for @m732bad5e6c42.
  ///
  /// In en, this message translates to:
  /// **'Review Notes (optional)'**
  String get m732bad5e6c42;

  /// No description provided for @m447ff3795612.
  ///
  /// In en, this message translates to:
  /// **'Review pilot records and preview a proposed verification outcome.'**
  String get m447ff3795612;

  /// No description provided for @m070e2e6489a4.
  ///
  /// In en, this message translates to:
  /// **'Review pilot records and supporting information before recommending verification.'**
  String get m070e2e6489a4;

  /// No description provided for @m437a0d05f7ee.
  ///
  /// In en, this message translates to:
  /// **'Review Queue'**
  String get m437a0d05f7ee;

  /// No description provided for @m6404f06cdeb0.
  ///
  /// In en, this message translates to:
  /// **'Review record status and preview publication visibility.'**
  String get m6404f06cdeb0;

  /// No description provided for @m692faccb1a27.
  ///
  /// In en, this message translates to:
  /// **'Review the history of important administrative actions when activity logging is connected.'**
  String get m692faccb1a27;

  /// No description provided for @mf4e1d7a36365.
  ///
  /// In en, this message translates to:
  /// **'Review the proposed visibility for this local preview only.'**
  String get mf4e1d7a36365;

  /// No description provided for @m2525010f904e.
  ///
  /// In en, this message translates to:
  /// **'Review verification'**
  String get m2525010f904e;

  /// No description provided for @mf37641f2f942.
  ///
  /// In en, this message translates to:
  /// **'Review Workflow Guidance'**
  String get mf37641f2f942;

  /// No description provided for @m2ab7ff23f140.
  ///
  /// In en, this message translates to:
  /// **'Review your selected action and feedback in this local demonstration.'**
  String get m2ab7ff23f140;

  /// No description provided for @m110bec35183e.
  ///
  /// In en, this message translates to:
  /// **'Reviewer Feedback'**
  String get m110bec35183e;

  /// No description provided for @m04c932b2ed62.
  ///
  /// In en, this message translates to:
  /// **'Reviewer feedback is not connected in this pilot.'**
  String get m04c932b2ed62;

  /// No description provided for @md4e724b01a4f.
  ///
  /// In en, this message translates to:
  /// **'Reviewer Guidelines & Protocol'**
  String get md4e724b01a4f;

  /// No description provided for @mc0f30979979c.
  ///
  /// In en, this message translates to:
  /// **'Reviewer Guidelines &amp; Protocol'**
  String get mc0f30979979c;

  /// No description provided for @m62aaa6dd40dd.
  ///
  /// In en, this message translates to:
  /// **'Reviewing a local preview does not create an audit event.'**
  String get m62aaa6dd40dd;

  /// No description provided for @m5344ae94ab8d.
  ///
  /// In en, this message translates to:
  /// **'Revisit heritage places, food candidates, and living traditions saved locally on this device.'**
  String get m5344ae94ab8d;

  /// No description provided for @m41b86d9d2dd6.
  ///
  /// In en, this message translates to:
  /// **'Revisit heritage records saved on this device.'**
  String get m41b86d9d2dd6;

  /// No description provided for @m776947109fb6.
  ///
  /// In en, this message translates to:
  /// **'Rhythmic communal clapping and circular pacing celebrating mystic lyrical verses penned by Radharaman Dutta in seasonal rites.'**
  String get m776947109fb6;

  /// No description provided for @mba8ae43356d2.
  ///
  /// In en, this message translates to:
  /// **'Rhythmic hand-clapping'**
  String get mba8ae43356d2;

  /// No description provided for @mea3d704bab15.
  ///
  /// In en, this message translates to:
  /// **'Rights status'**
  String get mea3d704bab15;

  /// No description provided for @mfd764db9baa7.
  ///
  /// In en, this message translates to:
  /// **'Rights Status'**
  String get mfd764db9baa7;

  /// No description provided for @ma712ddec41a3.
  ///
  /// In en, this message translates to:
  /// **'Riverfront Identity'**
  String get ma712ddec41a3;

  /// No description provided for @mefd8f075bb13.
  ///
  /// In en, this message translates to:
  /// **'Roadside Heritage'**
  String get mefd8f075bb13;

  /// No description provided for @mddba42d4b20b.
  ///
  /// In en, this message translates to:
  /// **'Roadside setting with low-lying masonry and surrounding road traffic'**
  String get mddba42d4b20b;

  /// No description provided for @mc8e6eea9d681.
  ///
  /// In en, this message translates to:
  /// **'Role: Administrator'**
  String get mc8e6eea9d681;

  /// No description provided for @m4b6c33b591e2.
  ///
  /// In en, this message translates to:
  /// **'Sacred Heritage'**
  String get m4b6c33b591e2;

  /// No description provided for @m2c0fe2b5a2eb.
  ///
  /// In en, this message translates to:
  /// **'Sample contribution — preview only.'**
  String get m2c0fe2b5a2eb;

  /// No description provided for @m8b458549928f.
  ///
  /// In en, this message translates to:
  /// **'Sample contribution ·'**
  String get m8b458549928f;

  /// No description provided for @m1052f922bc1c.
  ///
  /// In en, this message translates to:
  /// **'Sample contribution not available'**
  String get m1052f922bc1c;

  /// No description provided for @ma9f0fc7ad048.
  ///
  /// In en, this message translates to:
  /// **'Sample contributions'**
  String get ma9f0fc7ad048;

  /// No description provided for @mf6d45ec55071.
  ///
  /// In en, this message translates to:
  /// **'Sample contributions — preview only'**
  String get mf6d45ec55071;

  /// No description provided for @md60fae5ac80d.
  ///
  /// In en, this message translates to:
  /// **'Sample Description'**
  String get md60fae5ac80d;

  /// No description provided for @m98293b75db4e.
  ///
  /// In en, this message translates to:
  /// **'Sample evidence placeholder —'**
  String get m98293b75db4e;

  /// No description provided for @mc009e96a2339.
  ///
  /// In en, this message translates to:
  /// **'Sample evidence placeholder — {arg0}'**
  String mc009e96a2339(String arg0);

  /// No description provided for @ma6e98f843a2c.
  ///
  /// In en, this message translates to:
  /// **'Sample evidence, not a published heritage record'**
  String get ma6e98f843a2c;

  /// No description provided for @me5430dcc646d.
  ///
  /// In en, this message translates to:
  /// **'Samsun Nahar (Sylheti Dialect Narrator, Age 74)'**
  String get me5430dcc646d;

  /// No description provided for @mefc007a393f6.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get mefc007a393f6;

  /// No description provided for @m5ab38b058f70.
  ///
  /// In en, this message translates to:
  /// **'Save {arg0}'**
  String m5ab38b058f70(String arg0);

  /// No description provided for @mb4e10a57f687.
  ///
  /// In en, this message translates to:
  /// **'Save Offline Draft (খসড়া রাখুন)'**
  String get mb4e10a57f687;

  /// No description provided for @md4afb56a89c2.
  ///
  /// In en, this message translates to:
  /// **'Save records while exploring Places, Food, and Culture.'**
  String get md4afb56a89c2;

  /// No description provided for @m726cee05496a.
  ///
  /// In en, this message translates to:
  /// **'Saved drafts are local and unverified. Viewing this screen does not submit or publish them.'**
  String get m726cee05496a;

  /// No description provided for @me502d99da0e8.
  ///
  /// In en, this message translates to:
  /// **'Saved Heritage'**
  String get me502d99da0e8;

  /// No description provided for @ma2eea4e886ce.
  ///
  /// In en, this message translates to:
  /// **'Saved heritage and drafts are local to this browser. They are not synced across devices. Submission tracking is not connected.'**
  String get ma2eea4e886ce;

  /// No description provided for @m5756e01a37a5.
  ///
  /// In en, this message translates to:
  /// **'Saved heritage filters'**
  String get m5756e01a37a5;

  /// No description provided for @m9bec3a5b9c36.
  ///
  /// In en, this message translates to:
  /// **'Saved heritage records'**
  String get m9bec3a5b9c36;

  /// No description provided for @m87b2e3e36a7b.
  ///
  /// In en, this message translates to:
  /// **'Saved Heritage Registry'**
  String get m87b2e3e36a7b;

  /// No description provided for @m7825090a2776.
  ///
  /// In en, this message translates to:
  /// **'Saved just now'**
  String get m7825090a2776;

  /// No description provided for @mf7fe28f54817.
  ///
  /// In en, this message translates to:
  /// **'Saved locally'**
  String get mf7fe28f54817;

  /// No description provided for @m87222e82bf5d.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get m87222e82bf5d;

  /// No description provided for @mef47ceeb5bf2.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. No account required.'**
  String get mef47ceeb5bf2;

  /// No description provided for @mae7e887517b0.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get mae7e887517b0;

  /// No description provided for @m56a2285c5b11.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get m56a2285c5b11;

  /// No description provided for @m4651a34e4df9.
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get m4651a34e4df9;

  /// No description provided for @m471799e199a8.
  ///
  /// In en, this message translates to:
  /// **'Scope Assignments'**
  String get m471799e199a8;

  /// No description provided for @m62610b7361e5.
  ///
  /// In en, this message translates to:
  /// **'Scroll nearby left'**
  String get m62610b7361e5;

  /// No description provided for @ma3d2ce91dbdf.
  ///
  /// In en, this message translates to:
  /// **'Scroll nearby right'**
  String get ma3d2ce91dbdf;

  /// No description provided for @m86dbf1e4899b.
  ///
  /// In en, this message translates to:
  /// **'Search and filters apply to examples only.'**
  String get m86dbf1e4899b;

  /// No description provided for @m545023f5d23f.
  ///
  /// In en, this message translates to:
  /// **'Search archive'**
  String get m545023f5d23f;

  /// No description provided for @m3b0a61687cf0.
  ///
  /// In en, this message translates to:
  /// **'Search contributions'**
  String get m3b0a61687cf0;

  /// No description provided for @medba58726e6c.
  ///
  /// In en, this message translates to:
  /// **'Search contributions…'**
  String get medba58726e6c;

  /// No description provided for @me1e90c867b50.
  ///
  /// In en, this message translates to:
  /// **'Search Culture Vault'**
  String get me1e90c867b50;

  /// No description provided for @m05042bba8eaa.
  ///
  /// In en, this message translates to:
  /// **'Search example'**
  String get m05042bba8eaa;

  /// No description provided for @m031a4ddf5f9f.
  ///
  /// In en, this message translates to:
  /// **'Search example {arg0}'**
  String m031a4ddf5f9f(String arg0);

  /// No description provided for @m419780f88d3a.
  ///
  /// In en, this message translates to:
  /// **'Search example activity or heritage record'**
  String get m419780f88d3a;

  /// No description provided for @m5f12cad59b4c.
  ///
  /// In en, this message translates to:
  /// **'Search example administrators'**
  String get m5f12cad59b4c;

  /// No description provided for @mf657dc23f342.
  ///
  /// In en, this message translates to:
  /// **'Search example requests'**
  String get mf657dc23f342;

  /// No description provided for @mee656934f12a.
  ///
  /// In en, this message translates to:
  /// **'Search example tags'**
  String get mee656934f12a;

  /// No description provided for @mf25ce91c4eda.
  ///
  /// In en, this message translates to:
  /// **'Search example tags…'**
  String get mf25ce91c4eda;

  /// No description provided for @m57c0623021cb.
  ///
  /// In en, this message translates to:
  /// **'Search food heritage candidates...'**
  String get m57c0623021cb;

  /// No description provided for @m07d33702ba8d.
  ///
  /// In en, this message translates to:
  /// **'Search Food Vault'**
  String get m07d33702ba8d;

  /// No description provided for @md57f05e93cb4.
  ///
  /// In en, this message translates to:
  /// **'Search photograph or heritage subject'**
  String get md57f05e93cb4;

  /// No description provided for @m0138494fdcb6.
  ///
  /// In en, this message translates to:
  /// **'Search pilot heritage records'**
  String get m0138494fdcb6;

  /// No description provided for @mc0c20cccd61a.
  ///
  /// In en, this message translates to:
  /// **'Search pilot records'**
  String get mc0c20cccd61a;

  /// No description provided for @m4ff05ee1eb45.
  ///
  /// In en, this message translates to:
  /// **'Search pilot records…'**
  String get m4ff05ee1eb45;

  /// No description provided for @m371d69fce646.
  ///
  /// In en, this message translates to:
  /// **'Search Places Vault'**
  String get m371d69fce646;

  /// No description provided for @m853481807074.
  ///
  /// In en, this message translates to:
  /// **'Search preserved places...'**
  String get m853481807074;

  /// No description provided for @m081315c68230.
  ///
  /// In en, this message translates to:
  /// **'Search relics, recipes, living arts...'**
  String get m081315c68230;

  /// No description provided for @mcf93931a29f1.
  ///
  /// In en, this message translates to:
  /// **'Search saved heritage'**
  String get mcf93931a29f1;

  /// No description provided for @m0af0f340f3a2.
  ///
  /// In en, this message translates to:
  /// **'Search saved heritage…'**
  String get m0af0f340f3a2;

  /// No description provided for @m4006d0000c09.
  ///
  /// In en, this message translates to:
  /// **'Search title or location'**
  String get m4006d0000c09;

  /// No description provided for @m98ecf26e9c00.
  ///
  /// In en, this message translates to:
  /// **'Search traditions, festivals, and communities...'**
  String get m98ecf26e9c00;

  /// No description provided for @mf8db1960ffdc.
  ///
  /// In en, this message translates to:
  /// **'Select a pilot upazila'**
  String get mf8db1960ffdc;

  /// No description provided for @mac72d1357fb9.
  ///
  /// In en, this message translates to:
  /// **'Select a publication visibility level for this local preview. No option is selected initially.'**
  String get mac72d1357fb9;

  /// No description provided for @m5df041fb10af.
  ///
  /// In en, this message translates to:
  /// **'Selected action'**
  String get m5df041fb10af;

  /// No description provided for @mdc3b68e39308.
  ///
  /// In en, this message translates to:
  /// **'Selected action:'**
  String get mdc3b68e39308;

  /// No description provided for @macfd0e4ff22a.
  ///
  /// In en, this message translates to:
  /// **'Selected action: {arg0}'**
  String macfd0e4ff22a(String arg0);

  /// No description provided for @m191d6aa88736.
  ///
  /// In en, this message translates to:
  /// **'Selected Outcome'**
  String get m191d6aa88736;

  /// No description provided for @m09df6c14083b.
  ///
  /// In en, this message translates to:
  /// **'Selected pilot locations within Sylhet Division.'**
  String get m09df6c14083b;

  /// No description provided for @m2e0844789cb4.
  ///
  /// In en, this message translates to:
  /// **'Selected:'**
  String get m2e0844789cb4;

  /// No description provided for @m610d27d6757f.
  ///
  /// In en, this message translates to:
  /// **'Selected: {arg0}'**
  String m610d27d6757f(String arg0);

  /// No description provided for @mf8cd2e68bdd2.
  ///
  /// In en, this message translates to:
  /// **'Sensitive cultural information may require restricted visibility.'**
  String get mf8cd2e68bdd2;

  /// No description provided for @m9d4f9ca695a8.
  ///
  /// In en, this message translates to:
  /// **'Shah Jalal Dargah Complex'**
  String get m9d4f9ca695a8;

  /// No description provided for @me090d5372a7e.
  ///
  /// In en, this message translates to:
  /// **'Short Description'**
  String get me090d5372a7e;

  /// No description provided for @md97d1ee339e4.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get md97d1ee339e4;

  /// No description provided for @m145fc0a1b05f.
  ///
  /// In en, this message translates to:
  /// **'Show all candidates'**
  String get m145fc0a1b05f;

  /// No description provided for @m6de26595915e.
  ///
  /// In en, this message translates to:
  /// **'Show all culture'**
  String get m6de26595915e;

  /// No description provided for @m6bc587cd3dd5.
  ///
  /// In en, this message translates to:
  /// **'Show all heritage'**
  String get m6bc587cd3dd5;

  /// No description provided for @m6b3dc8a69329.
  ///
  /// In en, this message translates to:
  /// **'Show all saved'**
  String get m6b3dc8a69329;

  /// No description provided for @m32b43db75861.
  ///
  /// In en, this message translates to:
  /// **'Show heritage places'**
  String get m32b43db75861;

  /// No description provided for @m044b852f30b6.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get m044b852f30b6;

  /// No description provided for @m5e2b8461de94.
  ///
  /// In en, this message translates to:
  /// **'Showing {arg0} of 3 sample contributions'**
  String m5e2b8461de94(String arg0);

  /// No description provided for @m8352fd5a7427.
  ///
  /// In en, this message translates to:
  /// **'shown · {arg0} total'**
  String m8352fd5a7427(String arg0);

  /// No description provided for @mb6f37b91d9fb.
  ///
  /// In en, this message translates to:
  /// **'Shown only when its heritage record is bookmarked'**
  String get mb6f37b91d9fb;

  /// No description provided for @mf8492cc1deac.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get mf8492cc1deac;

  /// No description provided for @m46b33916db26.
  ///
  /// In en, this message translates to:
  /// **'Sign In / Register'**
  String get m46b33916db26;

  /// No description provided for @m761b70c0e5ef.
  ///
  /// In en, this message translates to:
  /// **'Sign In preview'**
  String get m761b70c0e5ef;

  /// No description provided for @m5dff1ab54192.
  ///
  /// In en, this message translates to:
  /// **'Signature sweets and traditional preparation methods'**
  String get m5dff1ab54192;

  /// No description provided for @m1ae561eb7444.
  ///
  /// In en, this message translates to:
  /// **'Site Conditions'**
  String get m1ae561eb7444;

  /// No description provided for @m443e7ea015b2.
  ///
  /// In en, this message translates to:
  /// **'Skip to activity and audit content'**
  String get m443e7ea015b2;

  /// No description provided for @mb18937380574.
  ///
  /// In en, this message translates to:
  /// **'Skip to activity audit content'**
  String get mb18937380574;

  /// No description provided for @m5fd374a0402a.
  ///
  /// In en, this message translates to:
  /// **'Skip to dashboard content'**
  String get m5fd374a0402a;

  /// No description provided for @m9af46f48a7f6.
  ///
  /// In en, this message translates to:
  /// **'Skip to heritage records content'**
  String get m9af46f48a7f6;

  /// No description provided for @m174e82ea8d1f.
  ///
  /// In en, this message translates to:
  /// **'Skip to media library content'**
  String get m174e82ea8d1f;

  /// No description provided for @mbc6670610bff.
  ///
  /// In en, this message translates to:
  /// **'Skip to publication content'**
  String get mbc6670610bff;

  /// No description provided for @mdc831c83d3f8.
  ///
  /// In en, this message translates to:
  /// **'Skip to review queue content'**
  String get mdc831c83d3f8;

  /// No description provided for @m15a683bf04f0.
  ///
  /// In en, this message translates to:
  /// **'Skip to submission review content'**
  String get m15a683bf04f0;

  /// No description provided for @m6d811d3ef945.
  ///
  /// In en, this message translates to:
  /// **'Skip to Super Admin content'**
  String get m6d811d3ef945;

  /// No description provided for @maf56f9a89281.
  ///
  /// In en, this message translates to:
  /// **'Skip to tag content'**
  String get maf56f9a89281;

  /// No description provided for @mc9d3e776168a.
  ///
  /// In en, this message translates to:
  /// **'Skip to tags content'**
  String get mc9d3e776168a;

  /// No description provided for @m866d1f5955f2.
  ///
  /// In en, this message translates to:
  /// **'Skip to verification content'**
  String get m866d1f5955f2;

  /// No description provided for @ma30cdce0dd9e.
  ///
  /// In en, this message translates to:
  /// **'Social and ceremonial gatherings'**
  String get ma30cdce0dd9e;

  /// No description provided for @ma2452733400c.
  ///
  /// In en, this message translates to:
  /// **'Songs, movement, and social practice can carry cultural knowledge between generations.'**
  String get ma2452733400c;

  /// No description provided for @m1b6f48560470.
  ///
  /// In en, this message translates to:
  /// **'Source register'**
  String get m1b6f48560470;

  /// No description provided for @m686b3af94032.
  ///
  /// In en, this message translates to:
  /// **'Source review does not establish official verification. Contribution approval, verification and publication are separate decisions.'**
  String get m686b3af94032;

  /// No description provided for @m796e9afb9795.
  ///
  /// In en, this message translates to:
  /// **'Source Review Pending'**
  String get m796e9afb9795;

  /// No description provided for @mc0e7cb89b1bb.
  ///
  /// In en, this message translates to:
  /// **'Source Reviewed'**
  String get mc0e7cb89b1bb;

  /// No description provided for @maf2d2f8cef00.
  ///
  /// In en, this message translates to:
  /// **'Source-qualified context'**
  String get maf2d2f8cef00;

  /// No description provided for @m2b180635aa23.
  ///
  /// In en, this message translates to:
  /// **'Source-reviewed prototype: descriptions are compiled from the linked references and are not yet an officially verified project record.'**
  String get m2b180635aa23;

  /// No description provided for @m50aa2ac42a0b.
  ///
  /// In en, this message translates to:
  /// **'Sources & verification'**
  String get m50aa2ac42a0b;

  /// No description provided for @m309602d4479a.
  ///
  /// In en, this message translates to:
  /// **'Sources & Verification'**
  String get m309602d4479a;

  /// No description provided for @m6ccd77ce9894.
  ///
  /// In en, this message translates to:
  /// **'Sources, licenses, and prototype rights status for project photography.'**
  String get m6ccd77ce9894;

  /// No description provided for @m6ddc8a4b6a83.
  ///
  /// In en, this message translates to:
  /// **'Sreemangal'**
  String get m6ddc8a4b6a83;

  /// No description provided for @m856c8df52e2e.
  ///
  /// In en, this message translates to:
  /// **'Sreemangal, Moulvibazar / শ্রীমঙ্গল'**
  String get m856c8df52e2e;

  /// No description provided for @m55dc291ce9a1.
  ///
  /// In en, this message translates to:
  /// **'Standing stones and horizontal megalithic slabs beneath a large tree in Jaintiapur'**
  String get m55dc291ce9a1;

  /// No description provided for @m2839f4b8170e.
  ///
  /// In en, this message translates to:
  /// **'Start a contribution about a place, food, or living tradition in Sylhet.'**
  String get m2839f4b8170e;

  /// No description provided for @mbae7d5be7082.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get mbae7d5be7082;

  /// No description provided for @m4cef5a0909e0.
  ///
  /// In en, this message translates to:
  /// **'Status filter'**
  String get m4cef5a0909e0;

  /// No description provided for @m9c466345d3bf.
  ///
  /// In en, this message translates to:
  /// **'Status Manager'**
  String get m9c466345d3bf;

  /// No description provided for @m761162a8b87b.
  ///
  /// In en, this message translates to:
  /// **'Stored locally on your device only • Max 3 items'**
  String get m761162a8b87b;

  /// No description provided for @m8d183dbdcea3.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get m8d183dbdcea3;

  /// No description provided for @mc7c11c1dedd2.
  ///
  /// In en, this message translates to:
  /// **'Submission'**
  String get mc7c11c1dedd2;

  /// No description provided for @m6c3202538bd5.
  ///
  /// In en, this message translates to:
  /// **'Submission does not mean publication.'**
  String get m6c3202538bd5;

  /// No description provided for @mde82f3384bab.
  ///
  /// In en, this message translates to:
  /// **'Submission Review'**
  String get mde82f3384bab;

  /// No description provided for @m49091d793000.
  ///
  /// In en, this message translates to:
  /// **'Submission Review: Decision Result'**
  String get m49091d793000;

  /// No description provided for @m12db71f26f95.
  ///
  /// In en, this message translates to:
  /// **'Submission Status'**
  String get m12db71f26f95;

  /// No description provided for @m3405bf0ef234.
  ///
  /// In en, this message translates to:
  /// **'Submission tracking is coming later'**
  String get m3405bf0ef234;

  /// No description provided for @m302b5006b1c2.
  ///
  /// In en, this message translates to:
  /// **'Submission tracking is not connected'**
  String get m302b5006b1c2;

  /// No description provided for @m23b48d207695.
  ///
  /// In en, this message translates to:
  /// **'Submission tracking is not connected in this pilot. Explore an explicitly illustrative review and publication workflow.'**
  String get m23b48d207695;

  /// No description provided for @md6f33c151fbb.
  ///
  /// In en, this message translates to:
  /// **'Submissions'**
  String get md6f33c151fbb;

  /// No description provided for @mccead75c05a8.
  ///
  /// In en, this message translates to:
  /// **'Submissions (0)'**
  String get mccead75c05a8;

  /// No description provided for @me1b62a20f994.
  ///
  /// In en, this message translates to:
  /// **'Submissions are marked as'**
  String get me1b62a20f994;

  /// No description provided for @m88b7ba26587c.
  ///
  /// In en, this message translates to:
  /// **'Submissions are marked as Unverified Community Asset immediately. Archival reviews by regional historians or Department of Archaeology (DoA) curators will upgrade status to Verified Archive.'**
  String get m88b7ba26587c;

  /// No description provided for @m9b2673ba6d07.
  ///
  /// In en, this message translates to:
  /// **'Submit a source, interview lead, or field note for later review. Nothing is published automatically.'**
  String get m9b2673ba6d07;

  /// No description provided for @md4c5ec09f473.
  ///
  /// In en, this message translates to:
  /// **'Submit Heritage Asset'**
  String get md4c5ec09f473;

  /// No description provided for @m75b83e8bf408.
  ///
  /// In en, this message translates to:
  /// **'Submit uncataloged shrines, cultivars, or folklore for archival review.'**
  String get m75b83e8bf408;

  /// No description provided for @m2e00359b9802.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get m2e00359b9802;

  /// No description provided for @m767b27eb0ed6.
  ///
  /// In en, this message translates to:
  /// **'Submitted Details'**
  String get m767b27eb0ed6;

  /// No description provided for @me1d59f59d6d4.
  ///
  /// In en, this message translates to:
  /// **'Submitted for Curation!'**
  String get me1d59f59d6d4;

  /// No description provided for @m96913864a91a.
  ///
  /// In en, this message translates to:
  /// **'Submitted for prototype curation. No data was sent to a server.'**
  String get m96913864a91a;

  /// No description provided for @m993d035a2e07.
  ///
  /// In en, this message translates to:
  /// **'Submitting Draft...'**
  String get m993d035a2e07;

  /// No description provided for @m8c4df7a0a29a.
  ///
  /// In en, this message translates to:
  /// **'Sufi Heritage'**
  String get m8c4df7a0a29a;

  /// No description provided for @m8e7859352bfa.
  ///
  /// In en, this message translates to:
  /// **'Suggest Evidence'**
  String get m8e7859352bfa;

  /// No description provided for @m4036397b6c65.
  ///
  /// In en, this message translates to:
  /// **'Summary of Entered Request'**
  String get m4036397b6c65;

  /// No description provided for @m0bb62d4040d5.
  ///
  /// In en, this message translates to:
  /// **'Super Admin Dashboard'**
  String get m0bb62d4040d5;

  /// No description provided for @m69cfc429032f.
  ///
  /// In en, this message translates to:
  /// **'Super Admin menu'**
  String get m69cfc429032f;

  /// No description provided for @m2b7f39d54120.
  ///
  /// In en, this message translates to:
  /// **'Super Admin navigation'**
  String get m2b7f39d54120;

  /// No description provided for @m5c0927768dcb.
  ///
  /// In en, this message translates to:
  /// **'Super Admin Workspace'**
  String get m5c0927768dcb;

  /// No description provided for @m1f015c633e58.
  ///
  /// In en, this message translates to:
  /// **'Super Admin Workspace Preview'**
  String get m1f015c633e58;

  /// No description provided for @m750e84729d95.
  ///
  /// In en, this message translates to:
  /// **'Supplied as a 1600 by 1200 pixel JPEG; rendered with responsive cropping only.'**
  String get m750e84729d95;

  /// No description provided for @mbc0ccd1d3502.
  ///
  /// In en, this message translates to:
  /// **'Supplied as a 723 by 1024 pixel PNG; rendered without cropping in this private prototype.'**
  String get mbc0ccd1d3502;

  /// No description provided for @m02882f00939f.
  ///
  /// In en, this message translates to:
  /// **'Support local heritage'**
  String get m02882f00939f;

  /// No description provided for @mac46398fd352.
  ///
  /// In en, this message translates to:
  /// **'Supporting Evidence'**
  String get mac46398fd352;

  /// No description provided for @m254d93dd2eac.
  ///
  /// In en, this message translates to:
  /// **'Supporting evidence has been examined.'**
  String get m254d93dd2eac;

  /// No description provided for @mdab6d7e033fa.
  ///
  /// In en, this message translates to:
  /// **'Supporting Information'**
  String get mdab6d7e033fa;

  /// No description provided for @m78f24ba8abe6.
  ///
  /// In en, this message translates to:
  /// **'Supporting information has been reviewed.'**
  String get m78f24ba8abe6;

  /// No description provided for @m8ddc56f09a5e.
  ///
  /// In en, this message translates to:
  /// **'Supporting information is available through the heritage dossier. Source review remains separate from official verification.'**
  String get m8ddc56f09a5e;

  /// No description provided for @mc95e78bbbf31.
  ///
  /// In en, this message translates to:
  /// **'Supporting References'**
  String get mc95e78bbbf31;

  /// No description provided for @m8094ff47d77d.
  ///
  /// In en, this message translates to:
  /// **'Surma Riverfront'**
  String get m8094ff47d77d;

  /// No description provided for @m773442e8b7e7.
  ///
  /// In en, this message translates to:
  /// **'Surma Riverfront, Sylhet Sadar'**
  String get m773442e8b7e7;

  /// No description provided for @m8e2f4f4474a2.
  ///
  /// In en, this message translates to:
  /// **'Survey scope'**
  String get m8e2f4f4474a2;

  /// No description provided for @m5848286f48e2.
  ///
  /// In en, this message translates to:
  /// **'SURVEY SCOPE'**
  String get m5848286f48e2;

  /// No description provided for @mfef49cb82bbf.
  ///
  /// In en, this message translates to:
  /// **'Survey scope changed to {arg0}.'**
  String mfef49cb82bbf(String arg0);

  /// No description provided for @m794696a72066.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get m794696a72066;

  /// No description provided for @madf46d2f3c50.
  ///
  /// In en, this message translates to:
  /// **'Suspended Access'**
  String get madf46d2f3c50;

  /// No description provided for @maca9c1ff38e5.
  ///
  /// In en, this message translates to:
  /// **'Suspending this preview does not affect a real account.'**
  String get maca9c1ff38e5;

  /// No description provided for @mc7fb90067f5b.
  ///
  /// In en, this message translates to:
  /// **'Sweet Shops'**
  String get mc7fb90067f5b;

  /// No description provided for @m3e44c920427e.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get m3e44c920427e;

  /// No description provided for @ma46306db9adc.
  ///
  /// In en, this message translates to:
  /// **'Switch to Map View (Coming Later)'**
  String get ma46306db9adc;

  /// No description provided for @mf97c15f86044.
  ///
  /// In en, this message translates to:
  /// **'Sylhet'**
  String get mf97c15f86044;

  /// No description provided for @m0b29aac7fa8c.
  ///
  /// In en, this message translates to:
  /// **'Sylhet &gt;'**
  String get m0b29aac7fa8c;

  /// No description provided for @md35dbf4a06f8.
  ///
  /// In en, this message translates to:
  /// **'Sylhet >'**
  String get md35dbf4a06f8;

  /// No description provided for @m209e95d28395.
  ///
  /// In en, this message translates to:
  /// **'Sylhet > {arg0}'**
  String m209e95d28395(String arg0);

  /// No description provided for @m5413882f8f19.
  ///
  /// In en, this message translates to:
  /// **'Sylhet city'**
  String get m5413882f8f19;

  /// No description provided for @m9407eef008ca.
  ///
  /// In en, this message translates to:
  /// **'Sylhet Division'**
  String get m9407eef008ca;

  /// No description provided for @mf721a840575a.
  ///
  /// In en, this message translates to:
  /// **'Sylhet Division · {arg0} District · {arg1}'**
  String mf721a840575a(String arg0, String arg1);

  /// No description provided for @mf0eef0d92a3f.
  ///
  /// In en, this message translates to:
  /// **'Sylhet Division · {arg0} District · {arg1} Upazila'**
  String mf0eef0d92a3f(String arg0, String arg1);

  /// No description provided for @m236f10774608.
  ///
  /// In en, this message translates to:
  /// **'Sylhet Heritage Hub'**
  String get m236f10774608;

  /// No description provided for @m56ed7b6a23b1.
  ///
  /// In en, this message translates to:
  /// **'SYLHET HERITAGE HUB'**
  String get m56ed7b6a23b1;

  /// No description provided for @mfd925b9823ab.
  ///
  /// In en, this message translates to:
  /// **'Sylhet pilot'**
  String get mfd925b9823ab;

  /// No description provided for @m755b459a75dc.
  ///
  /// In en, this message translates to:
  /// **'Sylhet Pilot'**
  String get m755b459a75dc;

  /// No description provided for @m1f1e7692727e.
  ///
  /// In en, this message translates to:
  /// **'SYLHET PILOT'**
  String get m1f1e7692727e;

  /// No description provided for @m5cbeb110d981.
  ///
  /// In en, this message translates to:
  /// **'Sylhet pilot · Candidate register'**
  String get m5cbeb110d981;

  /// No description provided for @me789f607e167.
  ///
  /// In en, this message translates to:
  /// **'Sylhet pilot · Living heritage'**
  String get me789f607e167;

  /// No description provided for @mbd90c792c94b.
  ///
  /// In en, this message translates to:
  /// **'Sylhet Pilot · No scope assigned.'**
  String get mbd90c792c94b;

  /// No description provided for @mae315db8f19c.
  ///
  /// In en, this message translates to:
  /// **'Sylhet Pilot · Prototype workspace'**
  String get mae315db8f19c;

  /// No description provided for @m1e70b4ae6c1c.
  ///
  /// In en, this message translates to:
  /// **'Sylhet Region'**
  String get m1e70b4ae6c1c;

  /// No description provided for @m33ea14e2ced7.
  ///
  /// In en, this message translates to:
  /// **'Sylhet Sadar'**
  String get m33ea14e2ced7;

  /// No description provided for @m40ccf6363715.
  ///
  /// In en, this message translates to:
  /// **'Sylheti Dhamail'**
  String get m40ccf6363715;

  /// No description provided for @mbf677f8b3db6.
  ///
  /// In en, this message translates to:
  /// **'Sylheti Dhamail Folk Dance'**
  String get mbf677f8b3db6;

  /// No description provided for @m811e34c66494.
  ///
  /// In en, this message translates to:
  /// **'Sylheti Musical Identity'**
  String get m811e34c66494;

  /// No description provided for @m5abc3b9416e6.
  ///
  /// In en, this message translates to:
  /// **'Tag change feedback'**
  String get m5abc3b9416e6;

  /// No description provided for @m675a69b4e955.
  ///
  /// In en, this message translates to:
  /// **'Tag change fields'**
  String get m675a69b4e955;

  /// No description provided for @m1a9bf63ba160.
  ///
  /// In en, this message translates to:
  /// **'Tag Change Preview'**
  String get m1a9bf63ba160;

  /// No description provided for @m582bfe206180.
  ///
  /// In en, this message translates to:
  /// **'Tag Detail Preview'**
  String get m582bfe206180;

  /// No description provided for @m51f1a18cb477.
  ///
  /// In en, this message translates to:
  /// **'Tag management not connected.'**
  String get m51f1a18cb477;

  /// No description provided for @m7f9b24ab8656.
  ///
  /// In en, this message translates to:
  /// **'Tag Manifest Preview'**
  String get m7f9b24ab8656;

  /// No description provided for @mfcf2d565ce96.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get mfcf2d565ce96;

  /// No description provided for @m8e777b52f59c.
  ///
  /// In en, this message translates to:
  /// **'Tag Name'**
  String get m8e777b52f59c;

  /// No description provided for @mbf1920d7a0f2.
  ///
  /// In en, this message translates to:
  /// **'Tag pillar filter'**
  String get mbf1920d7a0f2;

  /// No description provided for @mab1c3af89b31.
  ///
  /// In en, this message translates to:
  /// **'Tags and record associations shown here are illustrative examples.'**
  String get mab1c3af89b31;

  /// No description provided for @m7080292a8ace.
  ///
  /// In en, this message translates to:
  /// **'Tags Manager'**
  String get m7080292a8ace;

  /// No description provided for @m3a4e46a210a7.
  ///
  /// In en, this message translates to:
  /// **'Tap to attach photo or field audio'**
  String get m3a4e46a210a7;

  /// No description provided for @mbb1bdab7d5e3.
  ///
  /// In en, this message translates to:
  /// **'Target example contribution'**
  String get mbb1bdab7d5e3;

  /// No description provided for @m3270ea58b061.
  ///
  /// In en, this message translates to:
  /// **'Target heritage record'**
  String get m3270ea58b061;

  /// No description provided for @m75431a3678e7.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself and the area you would like to support.'**
  String get m75431a3678e7;

  /// No description provided for @m6d8c14772403.
  ///
  /// In en, this message translates to:
  /// **'Temporary bookmarks only. Device storage is unavailable.'**
  String get m6d8c14772403;

  /// No description provided for @m78ddf377d299.
  ///
  /// In en, this message translates to:
  /// **'Temporary collection'**
  String get m78ddf377d299;

  /// No description provided for @me65031c191a0.
  ///
  /// In en, this message translates to:
  /// **'Territorial Topography'**
  String get me65031c191a0;

  /// No description provided for @mb4825f27e241.
  ///
  /// In en, this message translates to:
  /// **'The 1874 clock recalls an era when a prominent public clock helped residents and travellers coordinate daily activity.'**
  String get mb4825f27e241;

  /// No description provided for @m03ed4b1a3c17.
  ///
  /// In en, this message translates to:
  /// **'The adjacent clock tower and bridge form one of Sylhet\'s most recognisable riverfront ensembles despite being built decades apart.'**
  String get m03ed4b1a3c17;

  /// No description provided for @m6cdb87f6da38.
  ///
  /// In en, this message translates to:
  /// **'The complex preserves the memory of a major Sufi figure whose name is closely associated with Sylhet\'s religious history.'**
  String get m6cdb87f6da38;

  /// No description provided for @ma3b822fd2107.
  ///
  /// In en, this message translates to:
  /// **'The compound remains an occupied family residence. Its surviving ensemble includes residential buildings, a mosque, a Shia imambara, a large pond and masonry ghats. Muharram and Ashura observances connect the architecture to continuing religious and community practice.'**
  String get ma3b822fd2107;

  /// No description provided for @m4d6ca7b1623a.
  ///
  /// In en, this message translates to:
  /// **'The contribution is approved after review. Publication remains a separate decision.'**
  String get m4d6ca7b1623a;

  /// No description provided for @m8ebaac665697.
  ///
  /// In en, this message translates to:
  /// **'The contribution is not approved. Reviewer feedback may explain the decision.'**
  String get m8ebaac665697;

  /// No description provided for @m4331f1c3fe52.
  ///
  /// In en, this message translates to:
  /// **'The contributor may be asked for clarification or additional information, then return to review.'**
  String get m4331f1c3fe52;

  /// No description provided for @m56f3ee379bf1.
  ///
  /// In en, this message translates to:
  /// **'The credited photograph documents a sloping roof, small arched openings and decorative relief on weathered masonry.'**
  String get m56f3ee379bf1;

  /// No description provided for @m885bc1718492.
  ///
  /// In en, this message translates to:
  /// **'The dargah in central Sylhet is associated with Shah Jalal, the Sufi figure linked in historical and official regional accounts to Sylhet in the early fourteenth century. His shrine became an enduring reference point in the religious and cultural memory of the region, although sources differ on parts of his biography and chronology.'**
  String get m885bc1718492;

  /// No description provided for @m937784e4eba0.
  ///
  /// In en, this message translates to:
  /// **'The estate is closely associated with Nawab Ali Amjad Khan, remembered in regional public history and through the connected Ali Amjad\'s Clock in Sylhet city.'**
  String get m937784e4eba0;

  /// No description provided for @m58f9d9f8c6ee.
  ///
  /// In en, this message translates to:
  /// **'The following documentation criteria remain unverified for formal inclusion.'**
  String get m58f9d9f8c6ee;

  /// No description provided for @m0503ee9d3142.
  ///
  /// In en, this message translates to:
  /// **'The fortified seat of the erstwhile Jaintia Kingdom, renowned for monolithic coronation stones and matriarchal royal assembly platforms.'**
  String get m0503ee9d3142;

  /// No description provided for @m0038493ed6a7.
  ///
  /// In en, this message translates to:
  /// **'The hilltop complex is centred on Shah Jalal\'s tomb and includes active prayer and visitor spaces. Government tourism records describe it as a year-round place of pilgrimage. Stories about miraculous objects, animals and events remain important community traditions, but this prototype treats them as belief and folklore rather than independently verified history.'**
  String get m0038493ed6a7;

  /// No description provided for @m180e3f54cf03.
  ///
  /// In en, this message translates to:
  /// **'The imambara remains connected with Muharram and Ashura observances, giving the estate continuing religious and community significance.'**
  String get m180e3f54cf03;

  /// No description provided for @maa5cb18663a4.
  ///
  /// In en, this message translates to:
  /// **'The link could not be opened.'**
  String get maa5cb18663a4;

  /// No description provided for @m229f035762ae.
  ///
  /// In en, this message translates to:
  /// **'The local heritage catalogue could not be loaded.'**
  String get m229f035762ae;

  /// No description provided for @m83e3143193b3.
  ///
  /// In en, this message translates to:
  /// **'The local heritage records could not be loaded.'**
  String get m83e3143193b3;

  /// No description provided for @ma61eadc73c5d.
  ///
  /// In en, this message translates to:
  /// **'The local media library could not be loaded. Try again.'**
  String get ma61eadc73c5d;

  /// No description provided for @m97fae3f94a17.
  ///
  /// In en, this message translates to:
  /// **'The local review examples could not be loaded.'**
  String get m97fae3f94a17;

  /// No description provided for @m4b583afe18d7.
  ///
  /// In en, this message translates to:
  /// **'The performance combines group movement and song.'**
  String get m4b583afe18d7;

  /// No description provided for @mbd3208d9da3b.
  ///
  /// In en, this message translates to:
  /// **'The photograph shown above is the existing local pilot image. It does not establish verification.'**
  String get mbd3208d9da3b;

  /// No description provided for @m05d3621957b8.
  ///
  /// In en, this message translates to:
  /// **'The requested screen does not exist in this prototype.'**
  String get m05d3621957b8;

  /// No description provided for @m0b18d9ce6f10.
  ///
  /// In en, this message translates to:
  /// **'The saved draft could not be read. Existing data was left untouched. Open Add Heritage to prepare and manually save a replacement.'**
  String get m0b18d9ce6f10;

  /// No description provided for @mc479b6ea78b8.
  ///
  /// In en, this message translates to:
  /// **'The saved draft could not be read. Existing data was left untouched. Use Save Offline Draft to replace it with the form below.'**
  String get mc479b6ea78b8;

  /// No description provided for @m16fd070b2f42.
  ///
  /// In en, this message translates to:
  /// **'The selected listing identifies a business named Gopal Mishty Ghor in Sylhet city. It is included here for structured food-heritage review. The current prototype does not assert its founding date, founder, signature products, historical continuity, or cultural significance.'**
  String get m16fd070b2f42;

  /// No description provided for @m30c57f6e90d6.
  ///
  /// In en, this message translates to:
  /// **'The source link could not be opened.'**
  String get m30c57f6e90d6;

  /// No description provided for @mf9d9f12ea8c6.
  ///
  /// In en, this message translates to:
  /// **'The structure appears in the Department of Archaeology\'s lists of sites and important archaeological remains in Sylhet.'**
  String get mf9d9f12ea8c6;

  /// No description provided for @maa83c54e1665.
  ///
  /// In en, this message translates to:
  /// **'The tradition contributes to the musical and cultural identity associated with greater Sylhet.'**
  String get maa83c54e1665;

  /// No description provided for @ma47450f5258b.
  ///
  /// In en, this message translates to:
  /// **'These are alternative outcomes of a review, not consecutive completed stages. Requested changes may return to review.'**
  String get ma47450f5258b;

  /// No description provided for @mded9c8e861ba.
  ///
  /// In en, this message translates to:
  /// **'These are illustrative permission choices, not a connected authorization policy. No permissions are automatically enabled.'**
  String get mded9c8e861ba;

  /// No description provided for @m9dfd14ee9e05.
  ///
  /// In en, this message translates to:
  /// **'These are selected pilot locations, not a complete geographic directory.'**
  String get m9dfd14ee9e05;

  /// No description provided for @m54e66f2a0741.
  ///
  /// In en, this message translates to:
  /// **'These checks do not establish official verification. No real evidence attachments were available in this example.'**
  String get m54e66f2a0741;

  /// No description provided for @m2ea2c7029c98.
  ///
  /// In en, this message translates to:
  /// **'These checks do not establish official verification. Selections are optional in this preview.'**
  String get m2ea2c7029c98;

  /// No description provided for @m18f81478e32f.
  ///
  /// In en, this message translates to:
  /// **'These examples explain the planned interface. They are not actual administrative history.'**
  String get m18f81478e32f;

  /// No description provided for @md4afd0749dff.
  ///
  /// In en, this message translates to:
  /// **'These forms are a prototype preview. They do not sign you in or create an account. Use example details only.'**
  String get md4afd0749dff;

  /// No description provided for @m37f78a3827d9.
  ///
  /// In en, this message translates to:
  /// **'These locations come from the supplied pilot UI fixtures.'**
  String get m37f78a3827d9;

  /// No description provided for @m43fa5e8acffb.
  ///
  /// In en, this message translates to:
  /// **'These settings describe an illustrative example, not a real account.'**
  String get m43fa5e8acffb;

  /// No description provided for @m52e93e0972e8.
  ///
  /// In en, this message translates to:
  /// **'This address is not part of the current prototype. You can return to Explore without changing your saved drafts.'**
  String get m52e93e0972e8;

  /// No description provided for @mf44cc19223db.
  ///
  /// In en, this message translates to:
  /// **'This application form is a prototype. Requests are not sent, and no admin access is granted. Use example details only.'**
  String get mf44cc19223db;

  /// No description provided for @m76d79fe0c549.
  ///
  /// In en, this message translates to:
  /// **'This association is an example, not a saved tag assignment.'**
  String get m76d79fe0c549;

  /// No description provided for @m5a6b727bdbae.
  ///
  /// In en, this message translates to:
  /// **'This delivery reproduces the supplied heritage list; tourism records are reserved for a later build step.'**
  String get m5a6b727bdbae;

  /// No description provided for @m5b28980574f4.
  ///
  /// In en, this message translates to:
  /// **'This editing preview needs JavaScript. No record can be submitted or updated.'**
  String get m5b28980574f4;

  /// No description provided for @mc4841b03513e.
  ///
  /// In en, this message translates to:
  /// **'This example does not establish a factual heritage claim.'**
  String get mc4841b03513e;

  /// No description provided for @me23afcb03855.
  ///
  /// In en, this message translates to:
  /// **'This example is not part of the local activity preview. No live audit service is connected.'**
  String get me23afcb03855;

  /// No description provided for @mf03639c80f92.
  ///
  /// In en, this message translates to:
  /// **'This example is separate from your saved draft. It creates no submission, review decision, or published record.'**
  String get mf03639c80f92;

  /// No description provided for @mbe369cf9ae4a.
  ///
  /// In en, this message translates to:
  /// **'This form preview needs JavaScript. Authentication is not connected.'**
  String get mbe369cf9ae4a;

  /// No description provided for @m4f8a1c677d2c.
  ///
  /// In en, this message translates to:
  /// **'This form preview needs JavaScript. No request can be submitted.'**
  String get m4f8a1c677d2c;

  /// No description provided for @m22db7984719a.
  ///
  /// In en, this message translates to:
  /// **'This is a decision preview only. Nothing will be sent to a server or published. No live status or permission will change.'**
  String get m22db7984719a;

  /// No description provided for @ma8272d5f79df.
  ///
  /// In en, this message translates to:
  /// **'This is a design preview, not a real submission or review decision.'**
  String get ma8272d5f79df;

  /// No description provided for @mba2633fda210.
  ///
  /// In en, this message translates to:
  /// **'This is a local review outcome preview. Confirming does not verify, publish or change the record.'**
  String get mba2633fda210;

  /// No description provided for @me9eaf425d336.
  ///
  /// In en, this message translates to:
  /// **'This is an illustrative event, not a saved edit or a live audit entry.'**
  String get me9eaf425d336;

  /// No description provided for @mcdb0898e3a16.
  ///
  /// In en, this message translates to:
  /// **'This is an unverified local draft, not a submitted or published heritage record.'**
  String get mcdb0898e3a16;

  /// No description provided for @m4803c6d9c576.
  ///
  /// In en, this message translates to:
  /// **'This local prototype only provides the three illustrative contributions in the sample queue. No live submission was found or changed.'**
  String get m4803c6d9c576;

  /// No description provided for @mc23c2cc8af5b.
  ///
  /// In en, this message translates to:
  /// **'This page records what still needs investigation. It does not convert the shop into verified heritage or assert a history that the current evidence does not establish.'**
  String get mc23c2cc8af5b;

  /// No description provided for @mcace7e53f7ed.
  ///
  /// In en, this message translates to:
  /// **'This path is not in the archive.'**
  String get mcace7e53f7ed;

  /// No description provided for @m3ac1061249b3.
  ///
  /// In en, this message translates to:
  /// **'This photograph is not in the local pilot media library.'**
  String get m3ac1061249b3;

  /// No description provided for @mc0540dceb78a.
  ///
  /// In en, this message translates to:
  /// **'This pilot does not send contributions to a server. Continue working on your saved draft in My Submissions.'**
  String get mc0540dceb78a;

  /// No description provided for @m411d7447d757.
  ///
  /// In en, this message translates to:
  /// **'This pilot does not send contributions to a server. Your saved draft remains available under Drafts.'**
  String get m411d7447d757;

  /// No description provided for @m2219e2172656.
  ///
  /// In en, this message translates to:
  /// **'This preview does not officially verify or publish a record.'**
  String get m2219e2172656;

  /// No description provided for @m6f4702cf52c1.
  ///
  /// In en, this message translates to:
  /// **'This preview is not saved. Leaving or reloading clears the entered details.'**
  String get m6f4702cf52c1;

  /// No description provided for @m57736b02f0e9.
  ///
  /// In en, this message translates to:
  /// **'This preview only supports the existing local pilot records. No record was found or changed.'**
  String get m57736b02f0e9;

  /// No description provided for @m401e78291a53.
  ///
  /// In en, this message translates to:
  /// **'This record is not part of the local publication preview. No live publication workflow is connected.'**
  String get m401e78291a53;

  /// No description provided for @mcceaa7c4bce4.
  ///
  /// In en, this message translates to:
  /// **'This record is not part of the local verification preview. No live verification service is connected.'**
  String get mcceaa7c4bce4;

  /// No description provided for @m5d1418816058.
  ///
  /// In en, this message translates to:
  /// **'This screen shows local pilot records.'**
  String get m5d1418816058;

  /// No description provided for @m64e24667f9ea.
  ///
  /// In en, this message translates to:
  /// **'This source supports preliminary cultural context. Community review and additional institutional or academic evidence remain necessary.'**
  String get m64e24667f9ea;

  /// No description provided for @m6e688ffac450.
  ///
  /// In en, this message translates to:
  /// **'This tag is not part of the local interface examples. Tag management is not connected.'**
  String get m6e688ffac450;

  /// No description provided for @mbd98b1773bf4.
  ///
  /// In en, this message translates to:
  /// **'This URL does not identify an illustrative example.'**
  String get mbd98b1773bf4;

  /// No description provided for @m6c82e6dd8680.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get m6c82e6dd8680;

  /// No description provided for @mde9fe73fdf21.
  ///
  /// In en, this message translates to:
  /// **'Tourism records are reserved for a later build step.'**
  String get mde9fe73fdf21;

  /// No description provided for @mdb36fc731f36.
  ///
  /// In en, this message translates to:
  /// **'Tourism Vault'**
  String get mdb36fc731f36;

  /// No description provided for @mcfb6154ea985.
  ///
  /// In en, this message translates to:
  /// **'Tourism Vault coming later'**
  String get mcfb6154ea985;

  /// No description provided for @m4048343199ea.
  ///
  /// In en, this message translates to:
  /// **'Tourism Vault records will be added in a later step.'**
  String get m4048343199ea;

  /// No description provided for @mb71b3b9342ce.
  ///
  /// In en, this message translates to:
  /// **'Trace changes and review decisions when the service is connected.'**
  String get mb71b3b9342ce;

  /// No description provided for @md470ca2ae5e1.
  ///
  /// In en, this message translates to:
  /// **'Tracking Not Connected'**
  String get md470ca2ae5e1;

  /// No description provided for @m139e983babba.
  ///
  /// In en, this message translates to:
  /// **'Tracking view mode'**
  String get m139e983babba;

  /// No description provided for @mb1a555d80bec.
  ///
  /// In en, this message translates to:
  /// **'Tradition Bearer'**
  String get mb1a555d80bec;

  /// No description provided for @ma703b09b46f7.
  ///
  /// In en, this message translates to:
  /// **'Tradition bearer name'**
  String get ma703b09b46f7;

  /// No description provided for @m5386f3ecdbd8.
  ///
  /// In en, this message translates to:
  /// **'Traditional Craft'**
  String get m5386f3ecdbd8;

  /// No description provided for @m042c862e4467.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get m042c862e4467;

  /// No description provided for @mc77afd826600.
  ///
  /// In en, this message translates to:
  /// **'Try another area or search term from the current prototype collection.'**
  String get mc77afd826600;

  /// No description provided for @m343fc4ee86aa.
  ///
  /// In en, this message translates to:
  /// **'Try another area or search term from the prototype collection.'**
  String get m343fc4ee86aa;

  /// No description provided for @m42343041d90e.
  ///
  /// In en, this message translates to:
  /// **'Try another name, place, food, or cultural practice from the current demo collection.'**
  String get m42343041d90e;

  /// No description provided for @ma92c091f2b4c.
  ///
  /// In en, this message translates to:
  /// **'Try another search or clear the example filters.'**
  String get ma92c091f2b4c;

  /// No description provided for @m48bfcf8d60a7.
  ///
  /// In en, this message translates to:
  /// **'Try another search or clear the filters.'**
  String get m48bfcf8d60a7;

  /// No description provided for @mf086dc682959.
  ///
  /// In en, this message translates to:
  /// **'Try another search or clear your filters.'**
  String get mf086dc682959;

  /// No description provided for @m865cabaa403d.
  ///
  /// In en, this message translates to:
  /// **'Try another search or clear your filters. Sample locations are regional placeholders, not assigned local areas.'**
  String get m865cabaa403d;

  /// No description provided for @mb84d90326c7a.
  ///
  /// In en, this message translates to:
  /// **'Try another search or show all records in your collection.'**
  String get mb84d90326c7a;

  /// No description provided for @m538aaf69ea8b.
  ///
  /// In en, this message translates to:
  /// **'Try another subject or clear the filters.'**
  String get m538aaf69ea8b;

  /// No description provided for @m973901c4bb1d.
  ///
  /// In en, this message translates to:
  /// **'Try Dhamail, Seng Kut Snem, or reset the current filters.'**
  String get m973901c4bb1d;

  /// No description provided for @macae7e981fa7.
  ///
  /// In en, this message translates to:
  /// **'Try Gopal, Sylhet, or reset the current area filter.'**
  String get macae7e981fa7;

  /// No description provided for @m3deb74565196.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get m3deb74565196;

  /// No description provided for @m43e97f5ea21b.
  ///
  /// In en, this message translates to:
  /// **'Unable to verify'**
  String get m43e97f5ea21b;

  /// No description provided for @m18afed2395f9.
  ///
  /// In en, this message translates to:
  /// **'Under Review'**
  String get m18afed2395f9;

  /// No description provided for @ma3519d208587.
  ///
  /// In en, this message translates to:
  /// **'Under Review — Preview'**
  String get ma3519d208587;

  /// No description provided for @m117846818b6c.
  ///
  /// In en, this message translates to:
  /// **'Unknown; user-supplied prototype photograph'**
  String get m117846818b6c;

  /// No description provided for @m5e15e6382847.
  ///
  /// In en, this message translates to:
  /// **'Unlike an abandoned ruin, the estate continues to be inhabited and maintained by descendants of the Prithimpasha Nawab family.'**
  String get m5e15e6382847;

  /// No description provided for @m5bc342b08e38.
  ///
  /// In en, this message translates to:
  /// **'Untitled draft'**
  String get m5bc342b08e38;

  /// No description provided for @m3970aaa879b1.
  ///
  /// In en, this message translates to:
  /// **'Unverified Community Asset'**
  String get m3970aaa879b1;

  /// No description provided for @m406feff2ea8f.
  ///
  /// In en, this message translates to:
  /// **'Unverified Draft • খসড়া'**
  String get m406feff2ea8f;

  /// No description provided for @m97fbf94be118.
  ///
  /// In en, this message translates to:
  /// **'Upazila'**
  String get m97fbf94be118;

  /// No description provided for @m2c7e24b2c353.
  ///
  /// In en, this message translates to:
  /// **'Upazila or region'**
  String get m2c7e24b2c353;

  /// No description provided for @m74b031a635e0.
  ///
  /// In en, this message translates to:
  /// **'Use designated pedestrian space, follow current traffic and maintenance restrictions, do not climb the clock structure, and avoid blocking local movement while photographing the landmarks.'**
  String get m74b031a635e0;

  /// No description provided for @m09f41f11f393.
  ///
  /// In en, this message translates to:
  /// **'Use example contact details for this preview.'**
  String get m09f41f11f393;

  /// No description provided for @m22fa85232989.
  ///
  /// In en, this message translates to:
  /// **'Use example details to preview the form.'**
  String get m22fa85232989;

  /// No description provided for @m91ffd964718f.
  ///
  /// In en, this message translates to:
  /// **'Used as supplied in this private prototype.'**
  String get m91ffd964718f;

  /// No description provided for @mb33d127a204b.
  ///
  /// In en, this message translates to:
  /// **'Used In'**
  String get mb33d127a204b;

  /// No description provided for @m5f38c2b87329.
  ///
  /// In en, this message translates to:
  /// **'User Profile'**
  String get m5f38c2b87329;

  /// No description provided for @m78cf70c9ce7b.
  ///
  /// In en, this message translates to:
  /// **'User-supplied field image'**
  String get m78cf70c9ce7b;

  /// No description provided for @m6f1bd2f70058.
  ///
  /// In en, this message translates to:
  /// **'User-supplied file • No source link provided'**
  String get m6f1bd2f70058;

  /// No description provided for @m4ae04f620414.
  ///
  /// In en, this message translates to:
  /// **'User-supplied file; original source not provided.'**
  String get m4ae04f620414;

  /// No description provided for @m94013d84815f.
  ///
  /// In en, this message translates to:
  /// **'User-supplied prototype image'**
  String get m94013d84815f;

  /// No description provided for @mb8526ef772f5.
  ///
  /// In en, this message translates to:
  /// **'User-supplied prototype photograph; original creator not stated'**
  String get mb8526ef772f5;

  /// No description provided for @m35a91833af6f.
  ///
  /// In en, this message translates to:
  /// **'Vault card photograph'**
  String get m35a91833af6f;

  /// No description provided for @m6ec34417523e.
  ///
  /// In en, this message translates to:
  /// **'Vault selection'**
  String get m6ec34417523e;

  /// No description provided for @m03128bed9062.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get m03128bed9062;

  /// No description provided for @m283bf77c27d9.
  ///
  /// In en, this message translates to:
  /// **'Verification and publication are separate decisions.'**
  String get m283bf77c27d9;

  /// No description provided for @m544ffffe6a7d.
  ///
  /// In en, this message translates to:
  /// **'Verification content status filter'**
  String get m544ffffe6a7d;

  /// No description provided for @m45dbd5d681d5.
  ///
  /// In en, this message translates to:
  /// **'Verification Detail Preview'**
  String get m45dbd5d681d5;

  /// No description provided for @mbc47f1ec458f.
  ///
  /// In en, this message translates to:
  /// **'Verification Manager'**
  String get mbc47f1ec458f;

  /// No description provided for @mfb9b6829385f.
  ///
  /// In en, this message translates to:
  /// **'Verification pillar filter'**
  String get mfb9b6829385f;

  /// No description provided for @m06b7d933d936.
  ///
  /// In en, this message translates to:
  /// **'Verification review considerations'**
  String get m06b7d933d936;

  /// No description provided for @mce89fdef852e.
  ///
  /// In en, this message translates to:
  /// **'Verification service not connected'**
  String get mce89fdef852e;

  /// No description provided for @m760fa1d0a21b.
  ///
  /// In en, this message translates to:
  /// **'Verification status'**
  String get m760fa1d0a21b;

  /// No description provided for @mb66599c826da.
  ///
  /// In en, this message translates to:
  /// **'Verification still needed'**
  String get mb66599c826da;

  /// No description provided for @mee18922e77a7.
  ///
  /// In en, this message translates to:
  /// **'Verification Transparency Note'**
  String get mee18922e77a7;

  /// No description provided for @m4d5a7dff8a54.
  ///
  /// In en, this message translates to:
  /// **'Verified Archive'**
  String get m4d5a7dff8a54;

  /// No description provided for @mefd83559209c.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get mefd83559209c;

  /// No description provided for @mbd8614fc4003.
  ///
  /// In en, this message translates to:
  /// **'View Draft'**
  String get mbd8614fc4003;

  /// No description provided for @m2dc1c9f1a02b.
  ///
  /// In en, this message translates to:
  /// **'View Drafts'**
  String get m2dc1c9f1a02b;

  /// No description provided for @m3afcd1dece89.
  ///
  /// In en, this message translates to:
  /// **'View Evidence Details'**
  String get m3afcd1dece89;

  /// No description provided for @m92f5f14a7e15.
  ///
  /// In en, this message translates to:
  /// **'View Example Activity'**
  String get m92f5f14a7e15;

  /// No description provided for @mc04ec41ed2af.
  ///
  /// In en, this message translates to:
  /// **'View Example Details'**
  String get mc04ec41ed2af;

  /// No description provided for @m80842fa9e5ee.
  ///
  /// In en, this message translates to:
  /// **'View Example Details: {arg0}'**
  String m80842fa9e5ee(String arg0);

  /// No description provided for @m13624322387f.
  ///
  /// In en, this message translates to:
  /// **'View illustrative access-management screens. This does not grant Super Admin access.'**
  String get m13624322387f;

  /// No description provided for @m816a57631d94.
  ///
  /// In en, this message translates to:
  /// **'View illustrative samples'**
  String get m816a57631d94;

  /// No description provided for @m8a9b391af8d7.
  ///
  /// In en, this message translates to:
  /// **'View Media Details'**
  String get m8a9b391af8d7;

  /// No description provided for @mdaaccc2a19c8.
  ///
  /// In en, this message translates to:
  /// **'View Media Details: {arg0}'**
  String mdaaccc2a19c8(String arg0);

  /// No description provided for @me7780caa7aba.
  ///
  /// In en, this message translates to:
  /// **'View My Drafts'**
  String get me7780caa7aba;

  /// No description provided for @m702852a3b282.
  ///
  /// In en, this message translates to:
  /// **'View Record'**
  String get m702852a3b282;

  /// No description provided for @m75af66c074c6.
  ///
  /// In en, this message translates to:
  /// **'View Record: {arg0}'**
  String m75af66c074c6(String arg0);

  /// No description provided for @m31a7604a3c74.
  ///
  /// In en, this message translates to:
  /// **'View source'**
  String get m31a7604a3c74;

  /// No description provided for @meaad2ea4ebe8.
  ///
  /// In en, this message translates to:
  /// **'View Submission Status'**
  String get meaad2ea4ebe8;

  /// No description provided for @m1d03cd812b4d.
  ///
  /// In en, this message translates to:
  /// **'View the disconnected dashboard. This does not grant admin access.'**
  String get m1d03cd812b4d;

  /// No description provided for @m2f57f0f4bac6.
  ///
  /// In en, this message translates to:
  /// **'View the pilot tracking state and illustrative workflow.'**
  String get m2f57f0f4bac6;

  /// No description provided for @m809afcc83532.
  ///
  /// In en, this message translates to:
  /// **'Viewing this dashboard does not grant administrative control or permissions.'**
  String get m809afcc83532;

  /// No description provided for @m76d489e4cfaf.
  ///
  /// In en, this message translates to:
  /// **'Viewing this example does not update a record, grant permissions or create an audit log.'**
  String get m76d489e4cfaf;

  /// No description provided for @m9435af5a88fc.
  ///
  /// In en, this message translates to:
  /// **'Village, Mauza or Local Landmark'**
  String get m9435af5a88fc;

  /// No description provided for @m8f4d8c8a75db.
  ///
  /// In en, this message translates to:
  /// **'Village, mauza, or local landmark'**
  String get m8f4d8c8a75db;

  /// No description provided for @mcf1429b28b02.
  ///
  /// In en, this message translates to:
  /// **'Visibility Preview Summary'**
  String get mcf1429b28b02;

  /// No description provided for @mcae0cb9c3887.
  ///
  /// In en, this message translates to:
  /// **'Visiting Hours'**
  String get mcae0cb9c3887;

  /// No description provided for @m27af587e94c4.
  ///
  /// In en, this message translates to:
  /// **'Visitor Etiquette'**
  String get m27af587e94c4;

  /// No description provided for @m7775462a6f8c.
  ///
  /// In en, this message translates to:
  /// **'Visitor Etiquette:'**
  String get m7775462a6f8c;

  /// No description provided for @m568cb74eb299.
  ///
  /// In en, this message translates to:
  /// **'Visitor Guidance'**
  String get m568cb74eb299;

  /// No description provided for @m3789616e5683.
  ///
  /// In en, this message translates to:
  /// **'Visitor Guidance & Site Status'**
  String get m3789616e5683;

  /// No description provided for @m5bd306e0ff5a.
  ///
  /// In en, this message translates to:
  /// **'Visitor Guide & Stewardship'**
  String get m5bd306e0ff5a;

  /// No description provided for @m90f5bace9493.
  ///
  /// In en, this message translates to:
  /// **'Voice Note'**
  String get m90f5bace9493;

  /// No description provided for @m454b9ccd592d.
  ///
  /// In en, this message translates to:
  /// **'Weathered masonry building with a sloping roof and arched openings at Irabati Panthashala in Jaintiapur'**
  String get m454b9ccd592d;

  /// No description provided for @m811b8a5e0294.
  ///
  /// In en, this message translates to:
  /// **'What is currently known'**
  String get m811b8a5e0294;

  /// No description provided for @mfd7fa81e03af.
  ///
  /// In en, this message translates to:
  /// **'White heritage building with arched verandas and a red roof at Prithimpasha Zamindar Bari'**
  String get mfd7fa81e03af;

  /// No description provided for @m6d54a67328c1.
  ///
  /// In en, this message translates to:
  /// **'Why It Matters'**
  String get m6d54a67328c1;

  /// No description provided for @mc8078919af70.
  ///
  /// In en, this message translates to:
  /// **'Women in colorful saris performing Dhamail in a circle with live musicians'**
  String get mc8078919af70;

  /// No description provided for @medf09eaabd6f.
  ///
  /// In en, this message translates to:
  /// **'Work only within assigned geographic scope and permissions.'**
  String get medf09eaabd6f;

  /// No description provided for @md5665e87591b.
  ///
  /// In en, this message translates to:
  /// **'Workflow Preview'**
  String get md5665e87591b;

  /// No description provided for @mc2d13c079eab.
  ///
  /// In en, this message translates to:
  /// **'Workflow Preview — Example Only'**
  String get mc2d13c079eab;

  /// No description provided for @mf736638625de.
  ///
  /// In en, this message translates to:
  /// **'Workflow Status'**
  String get mf736638625de;

  /// No description provided for @me2a481c5499a.
  ///
  /// In en, this message translates to:
  /// **'Workspace feedback'**
  String get me2a481c5499a;

  /// No description provided for @m811b560fc611.
  ///
  /// In en, this message translates to:
  /// **'Workspace sidebar'**
  String get m811b560fc611;

  /// No description provided for @m10fbcb7f04c1.
  ///
  /// In en, this message translates to:
  /// **'Workspace Tools'**
  String get m10fbcb7f04c1;

  /// No description provided for @m8a6082e6d4df.
  ///
  /// In en, this message translates to:
  /// **'You can attach a maximum of three files.'**
  String get m8a6082e6d4df;

  /// No description provided for @m5ae4d6679b4a.
  ///
  /// In en, this message translates to:
  /// **'Your Change Note'**
  String get m5ae4d6679b4a;

  /// No description provided for @m8ffc5e950807.
  ///
  /// In en, this message translates to:
  /// **'Your Feedback'**
  String get m8ffc5e950807;

  /// No description provided for @mfa4716492439.
  ///
  /// In en, this message translates to:
  /// **'Your personal collection, not an official heritage register.'**
  String get mfa4716492439;

  /// No description provided for @mb971dc0fdb9c.
  ///
  /// In en, this message translates to:
  /// **'Your preferred area is a request, not an assigned permission.'**
  String get mb971dc0fdb9c;

  /// No description provided for @m1cdd459837b0.
  ///
  /// In en, this message translates to:
  /// **'Your saved draft needs attention'**
  String get m1cdd459837b0;

  /// No description provided for @mf140d6b21171.
  ///
  /// In en, this message translates to:
  /// **'Your saved heritage starts here'**
  String get mf140d6b21171;

  /// No description provided for @md250cc1849bd.
  ///
  /// In en, this message translates to:
  /// **'Your Workspace'**
  String get md250cc1849bd;

  /// No description provided for @m882cd4958705.
  ///
  /// In en, this message translates to:
  /// **'Zamindari-era residential estate • Approximately two centuries of heritage • Prithimpasha Nawab family'**
  String get m882cd4958705;

  /// No description provided for @mb6ad6b7d78f3.
  ///
  /// In en, this message translates to:
  /// **'বাংলাদেশের ঐতিহ্য · Explore'**
  String get mb6ad6b7d78f3;

  /// No description provided for @mba1b49d2cc1b.
  ///
  /// In en, this message translates to:
  /// **'বাংলাদেশের ঐতিহ্য · Food Vault'**
  String get mba1b49d2cc1b;

  /// No description provided for @mfe8e9b983f5f.
  ///
  /// In en, this message translates to:
  /// **'বাংলাদেশের ঐতিহ্য · Places Vault'**
  String get mfe8e9b983f5f;

  /// No description provided for @m9d0979506ab9.
  ///
  /// In en, this message translates to:
  /// **'বাংলাদেশের ঐতিহ্য · Registry'**
  String get m9d0979506ab9;

  /// No description provided for @mf40340b97511.
  ///
  /// In en, this message translates to:
  /// **'文 Can be entered in English or বাংলা'**
  String get mf40340b97511;

  /// No description provided for @mdf775c369c79.
  ///
  /// In en, this message translates to:
  /// **'Secure account access'**
  String get mdf775c369c79;

  /// No description provided for @m7fccfc2103db.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create your citizen account.'**
  String get m7fccfc2103db;

  /// No description provided for @mb7b60b7ad847.
  ///
  /// In en, this message translates to:
  /// **'Signing in does not upload local drafts, sync saved heritage, or grant administrative access.'**
  String get mb7b60b7ad847;

  /// No description provided for @md7f43d894dd5.
  ///
  /// In en, this message translates to:
  /// **'Browse heritage and keep local drafts without signing in, or connect your citizen account.'**
  String get md7f43d894dd5;

  /// No description provided for @m1b6c524ffb71.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get m1b6c524ffb71;

  /// No description provided for @m848d80ca32cf.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get m848d80ca32cf;

  /// No description provided for @ma7d4149abf51.
  ///
  /// In en, this message translates to:
  /// **'Account access unavailable'**
  String get ma7d4149abf51;

  /// No description provided for @madf7ab25a8d8.
  ///
  /// In en, this message translates to:
  /// **'Checking account connection…'**
  String get madf7ab25a8d8;

  /// No description provided for @mb403fa961391.
  ///
  /// In en, this message translates to:
  /// **'Enter your account details to continue.'**
  String get mb403fa961391;

  /// No description provided for @m0be9d57a2c30.
  ///
  /// In en, this message translates to:
  /// **'Email confirmation is required before signing in.'**
  String get m0be9d57a2c30;

  /// No description provided for @m8120ca2025ed.
  ///
  /// In en, this message translates to:
  /// **'Your password is never saved in browser storage.'**
  String get m8120ca2025ed;

  /// No description provided for @mb426a311728d.
  ///
  /// In en, this message translates to:
  /// **'Sylhet pilot account'**
  String get mb426a311728d;

  /// No description provided for @md9047642f7c4.
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get md9047642f7c4;

  /// No description provided for @m26d745d486c1.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get m26d745d486c1;

  /// No description provided for @m9f818a97f680.
  ///
  /// In en, this message translates to:
  /// **'Place type'**
  String get m9f818a97f680;

  /// No description provided for @m70734c104e83.
  ///
  /// In en, this message translates to:
  /// **'Heritage'**
  String get m70734c104e83;

  /// No description provided for @m7d62dd12affd.
  ///
  /// In en, this message translates to:
  /// **'Tourism'**
  String get m7d62dd12affd;

  /// No description provided for @m5afeca73bef6.
  ///
  /// In en, this message translates to:
  /// **'Please wait…'**
  String get m5afeca73bef6;

  /// No description provided for @mb1c6938113b9.
  ///
  /// In en, this message translates to:
  /// **'Contributions & evidence'**
  String get mb1c6938113b9;

  /// No description provided for @mc4d2dd4f100e.
  ///
  /// In en, this message translates to:
  /// **'Offline drafts and selected files stay on this device. Example text and attachments are illustrative. Replace them with your own contribution before review.'**
  String get mc4d2dd4f100e;

  /// No description provided for @mfab9f40578d8.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get mfab9f40578d8;

  /// No description provided for @m123f6c26de6b.
  ///
  /// In en, this message translates to:
  /// **'Submit for Review'**
  String get m123f6c26de6b;

  /// No description provided for @m3e92303dcf8a.
  ///
  /// In en, this message translates to:
  /// **'Resubmit for Review'**
  String get m3e92303dcf8a;

  /// No description provided for @m99aa0b5012d5.
  ///
  /// In en, this message translates to:
  /// **'Account pilot location'**
  String get m99aa0b5012d5;

  /// No description provided for @m124b82e81bc9.
  ///
  /// In en, this message translates to:
  /// **'Choose an enabled pilot location'**
  String get m124b82e81bc9;

  /// No description provided for @m25aa84caa549.
  ///
  /// In en, this message translates to:
  /// **'Historical context (optional)'**
  String get m25aa84caa549;

  /// No description provided for @ma481784aab3f.
  ///
  /// In en, this message translates to:
  /// **'Save account draft'**
  String get ma481784aab3f;

  /// No description provided for @m59a64148c070.
  ///
  /// In en, this message translates to:
  /// **'Retry account connection'**
  String get m59a64148c070;

  /// No description provided for @m76571c7cc9ca.
  ///
  /// In en, this message translates to:
  /// **'Retry pending request'**
  String get m76571c7cc9ca;

  /// No description provided for @me1323d517806.
  ///
  /// In en, this message translates to:
  /// **'Submit contribution for review?'**
  String get me1323d517806;

  /// No description provided for @m54cc0a082700.
  ///
  /// In en, this message translates to:
  /// **'Only the saved text and explicitly uploaded private evidence will be sent for review. This does not verify or publish a heritage record.'**
  String get m54cc0a082700;

  /// No description provided for @m94c263c16578.
  ///
  /// In en, this message translates to:
  /// **'Account changed'**
  String get m94c263c16578;

  /// No description provided for @mf4cc8b28a1ad.
  ///
  /// In en, this message translates to:
  /// **'Account contribution content is hidden. Sign in to the original account or reopen Add Heritage.'**
  String get mf4cc8b28a1ad;

  /// No description provided for @m02118339680d.
  ///
  /// In en, this message translates to:
  /// **'Account draft'**
  String get m02118339680d;

  /// No description provided for @mafd8b23de95c.
  ///
  /// In en, this message translates to:
  /// **'Play private audio'**
  String get mafd8b23de95c;

  /// No description provided for @m79d7d747c0e1.
  ///
  /// In en, this message translates to:
  /// **'Pause private audio'**
  String get m79d7d747c0e1;

  /// No description provided for @m75e26343858a.
  ///
  /// In en, this message translates to:
  /// **'The private audio could not be played on this device.'**
  String get m75e26343858a;

  /// No description provided for @me7289c036e4e.
  ///
  /// In en, this message translates to:
  /// **'The private file could not be displayed.'**
  String get me7289c036e4e;

  /// No description provided for @m7a7e76b6d6e9.
  ///
  /// In en, this message translates to:
  /// **'Contribution submitted for review with its explicitly uploaded private evidence, if any. It is not verified or published.'**
  String get m7a7e76b6d6e9;

  /// No description provided for @mae3e8ff76764.
  ///
  /// In en, this message translates to:
  /// **'Text draft saved to your account. Your offline draft and attachments were not removed.'**
  String get mae3e8ff76764;

  /// No description provided for @m5e3c8f614b66.
  ///
  /// In en, this message translates to:
  /// **'Private evidence saved to this account draft. It is unverified and not published.'**
  String get m5e3c8f614b66;

  /// No description provided for @m3e81820da0ae.
  ///
  /// In en, this message translates to:
  /// **'Account Contributions'**
  String get m3e81820da0ae;

  /// No description provided for @m645608f34007.
  ///
  /// In en, this message translates to:
  /// **'Your offline draft stays on this device. Signing in does not upload it.'**
  String get m645608f34007;

  /// No description provided for @m50fa0af29ec6.
  ///
  /// In en, this message translates to:
  /// **'Loading contribution…'**
  String get m50fa0af29ec6;

  /// No description provided for @mb59f9dd135c9.
  ///
  /// In en, this message translates to:
  /// **'Upload selected file privately'**
  String get mb59f9dd135c9;

  /// No description provided for @ma17075d48eac.
  ///
  /// In en, this message translates to:
  /// **'JPEG, PNG, WebP, MP3, WAV, OGG or M4A · Maximum 5 MiB. Basic file checks are not malware scanning or heritage verification.'**
  String get ma17075d48eac;

  /// No description provided for @m6410ab0014b8.
  ///
  /// In en, this message translates to:
  /// **'Evidence description'**
  String get m6410ab0014b8;

  /// No description provided for @me01a483c86c5.
  ///
  /// In en, this message translates to:
  /// **'Photographer or recorder (optional)'**
  String get me01a483c86c5;

  /// No description provided for @m6222dbecd632.
  ///
  /// In en, this message translates to:
  /// **'I have permission to share this file privately with the pilot and its assigned Admins. This is not public publication or a verified license.'**
  String get m6222dbecd632;

  /// No description provided for @m9678457735bc.
  ///
  /// In en, this message translates to:
  /// **'Upload privately'**
  String get m9678457735bc;

  /// No description provided for @m09eece7e571a.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save or submit to your account. Your offline draft stays on this device.'**
  String get m09eece7e571a;

  /// No description provided for @m0f6a0a9c235f.
  ///
  /// In en, this message translates to:
  /// **'Account access could not be confirmed. Please sign in again or contact the pilot administrator.'**
  String get m0f6a0a9c235f;

  /// No description provided for @m817e872a27d8.
  ///
  /// In en, this message translates to:
  /// **'This contribution is unavailable or does not belong to your account.'**
  String get m817e872a27d8;

  /// No description provided for @mf5f36158909a.
  ///
  /// In en, this message translates to:
  /// **'This contribution changed elsewhere. Reopen it from My Submissions before saving again. Your edits remain here.'**
  String get mf5f36158909a;

  /// No description provided for @m4a8250c4322e.
  ///
  /// In en, this message translates to:
  /// **'This contribution cannot be edited or submitted in its current state.'**
  String get m4a8250c4322e;

  /// No description provided for @m20f719b22bd8.
  ///
  /// In en, this message translates to:
  /// **'Add a title, description, place type and enabled pilot location before submitting.'**
  String get m20f719b22bd8;

  /// No description provided for @mea1550d7c1f4.
  ///
  /// In en, this message translates to:
  /// **'Choose an enabled pilot location before submitting. Other locations can be saved offline.'**
  String get mea1550d7c1f4;

  /// No description provided for @md16f5511d467.
  ///
  /// In en, this message translates to:
  /// **'A maximum of three private evidence items can be attached to a draft.'**
  String get md16f5511d467;

  /// No description provided for @m041d5f160ee4.
  ///
  /// In en, this message translates to:
  /// **'This account reached the pilot upload allocation limit. Contact the pilot administrator.'**
  String get m041d5f160ee4;

  /// No description provided for @m557fad55daa2.
  ///
  /// In en, this message translates to:
  /// **'This upload reservation expired or the draft changed. Reopen the account draft and choose the file again.'**
  String get m557fad55daa2;

  /// No description provided for @m2fae797175a2.
  ///
  /// In en, this message translates to:
  /// **'Choose a supported photo or audio file, up to 5 MiB, and complete its description and consent.'**
  String get m2fae797175a2;

  /// No description provided for @m04c4be3c8f7a.
  ///
  /// In en, this message translates to:
  /// **'The save result could not be confirmed. Retry the pending request before editing; it will use the same request key.'**
  String get m04c4be3c8f7a;

  /// No description provided for @m87ccdcc7254e.
  ///
  /// In en, this message translates to:
  /// **'Check the contribution fields and try again.'**
  String get m87ccdcc7254e;

  /// No description provided for @mf41972d1289c.
  ///
  /// In en, this message translates to:
  /// **'The contribution service is unavailable. Your local draft has not been removed.'**
  String get mf41972d1289c;

  /// No description provided for @md9ef381a1cff.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view account contributions'**
  String get md9ef381a1cff;

  /// No description provided for @mc144b895b919.
  ///
  /// In en, this message translates to:
  /// **'Account Submission Status'**
  String get mc144b895b919;

  /// No description provided for @m3fb2220cdb72.
  ///
  /// In en, this message translates to:
  /// **'Account drafts and submissions are private to your signed-in account. Offline drafts remain separate.'**
  String get m3fb2220cdb72;

  /// No description provided for @ma998b8641dfa.
  ///
  /// In en, this message translates to:
  /// **'Refresh contributions'**
  String get ma998b8641dfa;

  /// No description provided for @ma37fe4ad97e7.
  ///
  /// In en, this message translates to:
  /// **'Loading account contributions…'**
  String get ma37fe4ad97e7;

  /// No description provided for @m3ced09c34aac.
  ///
  /// In en, this message translates to:
  /// **'No account contributions yet. Open Add Heritage to save your first text draft.'**
  String get m3ced09c34aac;

  /// No description provided for @me4ea1eff7bbd.
  ///
  /// In en, this message translates to:
  /// **'Edit account draft'**
  String get me4ea1eff7bbd;

  /// No description provided for @m533205d68a61.
  ///
  /// In en, this message translates to:
  /// **'Previous contributions'**
  String get m533205d68a61;

  /// No description provided for @m9f16d87930c1.
  ///
  /// In en, this message translates to:
  /// **'Next contributions'**
  String get m9f16d87930c1;

  /// No description provided for @made15a52e213.
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get made15a52e213;

  /// No description provided for @maf5713db8c8e.
  ///
  /// In en, this message translates to:
  /// **'This account draft has not been submitted for review.'**
  String get maf5713db8c8e;

  /// No description provided for @ma1a75aea50ee.
  ///
  /// In en, this message translates to:
  /// **'Changes were requested. Edit your account draft and explicitly resubmit it for review.'**
  String get ma1a75aea50ee;

  /// No description provided for @mb93032ab4780.
  ///
  /// In en, this message translates to:
  /// **'Approved by an Admin. This does not verify or publish a heritage record.'**
  String get mb93032ab4780;

  /// No description provided for @mbe6a7ad57faf.
  ///
  /// In en, this message translates to:
  /// **'This contribution was not approved. Read any citizen-visible feedback below.'**
  String get mbe6a7ad57faf;

  /// No description provided for @md77a82103b8d.
  ///
  /// In en, this message translates to:
  /// **'This contribution is waiting for or undergoing review. It is not verified or published.'**
  String get md77a82103b8d;

  /// No description provided for @m900da765aee5.
  ///
  /// In en, this message translates to:
  /// **'Admin Feedback'**
  String get m900da765aee5;

  /// No description provided for @mba04cc864ad6.
  ///
  /// In en, this message translates to:
  /// **'No citizen-visible Admin feedback yet.'**
  String get mba04cc864ad6;

  /// No description provided for @m788b50a4a2f4.
  ///
  /// In en, this message translates to:
  /// **'Private account evidence'**
  String get m788b50a4a2f4;

  /// No description provided for @mc35d8cdf3e30.
  ///
  /// In en, this message translates to:
  /// **'Loading private evidence…'**
  String get mc35d8cdf3e30;

  /// No description provided for @ma56a72a3c713.
  ///
  /// In en, this message translates to:
  /// **'Retry evidence details'**
  String get ma56a72a3c713;

  /// No description provided for @m0a870a1de1a1.
  ///
  /// In en, this message translates to:
  /// **'No uploaded evidence is attached to this account contribution.'**
  String get m0a870a1de1a1;

  /// No description provided for @m85410b2bb752.
  ///
  /// In en, this message translates to:
  /// **'Private prototype evidence · Unverified · Rights review pending'**
  String get m85410b2bb752;

  /// No description provided for @m41b7b8e5e3e6.
  ///
  /// In en, this message translates to:
  /// **'Unfinished upload. The selected file is not restored after reload. Remove this reservation before choosing a replacement.'**
  String get m41b7b8e5e3e6;

  /// No description provided for @maa12c1ad30be.
  ///
  /// In en, this message translates to:
  /// **'Loading private file…'**
  String get maa12c1ad30be;

  /// No description provided for @mad60693d353a.
  ///
  /// In en, this message translates to:
  /// **'Open private evidence'**
  String get mad60693d353a;

  /// No description provided for @mfbd492060e61.
  ///
  /// In en, this message translates to:
  /// **'Remove from account draft'**
  String get mfbd492060e61;

  /// No description provided for @m0ccdc37f3ea6.
  ///
  /// In en, this message translates to:
  /// **'Community contributions remain unverified. Saving, submitting or Admin approval does not automatically verify or publish a heritage record.'**
  String get m0ccdc37f3ea6;

  /// No description provided for @m1cccacd3bad5.
  ///
  /// In en, this message translates to:
  /// **'GPS is not enabled'**
  String get m1cccacd3bad5;

  /// No description provided for @m0831e639f555.
  ///
  /// In en, this message translates to:
  /// **'Choose an account pilot location below'**
  String get m0831e639f555;

  /// No description provided for @m44ef7e40fe47.
  ///
  /// In en, this message translates to:
  /// **'View account contributions and continue your drafts.'**
  String get m44ef7e40fe47;

  /// No description provided for @md37fd078d5da.
  ///
  /// In en, this message translates to:
  /// **'Follow account submissions and citizen-visible Admin feedback.'**
  String get md37fd078d5da;

  /// No description provided for @m9f402d8072de.
  ///
  /// In en, this message translates to:
  /// **'Offline drafts and saved heritage stay on this device. Account contributions sync only through explicit account actions.'**
  String get m9f402d8072de;

  /// No description provided for @me0d11bfea4fa.
  ///
  /// In en, this message translates to:
  /// **'Review actions are sent only after your explicit confirmation. Verification and publication remain separate.'**
  String get me0d11bfea4fa;

  /// No description provided for @m5aa8c55af83b.
  ///
  /// In en, this message translates to:
  /// **'Account review is connected'**
  String get m5aa8c55af83b;

  /// No description provided for @m9c0e304140f8.
  ///
  /// In en, this message translates to:
  /// **'The Review Queue uses your account and server-assigned permissions. Other administrative tools and dashboard totals remain previews.'**
  String get m9c0e304140f8;

  /// No description provided for @mfdf48e05915e.
  ///
  /// In en, this message translates to:
  /// **'Scope and review access are checked by the server for each request. No area or total is inferred from your role label.'**
  String get mfdf48e05915e;

  /// No description provided for @mec0526e42e9d.
  ///
  /// In en, this message translates to:
  /// **'View dashboard preview'**
  String get mec0526e42e9d;

  /// No description provided for @m6c6d69ae8fa8.
  ///
  /// In en, this message translates to:
  /// **'Pilot location names are unavailable. Area identifiers are shown instead.'**
  String get m6c6d69ae8fa8;

  /// No description provided for @mfa484e7bfd18.
  ///
  /// In en, this message translates to:
  /// **'The private evidence did not pass file checks. No file was opened.'**
  String get mfa484e7bfd18;

  /// No description provided for @m70af37fc4a93.
  ///
  /// In en, this message translates to:
  /// **'You are reviewing the last explicitly submitted snapshot.'**
  String get m70af37fc4a93;

  /// No description provided for @m55c3041dd1bd.
  ///
  /// In en, this message translates to:
  /// **'Unfinished citizen corrections are private until resubmitted.'**
  String get m55c3041dd1bd;

  /// No description provided for @m519a1a18a493.
  ///
  /// In en, this message translates to:
  /// **'Admin Workspace'**
  String get m519a1a18a493;

  /// No description provided for @me522a601fb30.
  ///
  /// In en, this message translates to:
  /// **'Open the account review workspace. The server checks your assigned permissions.'**
  String get me522a601fb30;

  /// No description provided for @m5ec1e1ca1bb0.
  ///
  /// In en, this message translates to:
  /// **'Begin Review'**
  String get m5ec1e1ca1bb0;

  /// No description provided for @m7f6ce73f3125.
  ///
  /// In en, this message translates to:
  /// **'Sign in to open the live review queue.'**
  String get m7f6ce73f3125;

  /// No description provided for @mfd380ab88bd2.
  ///
  /// In en, this message translates to:
  /// **'Review access requires an active Admin or Super Admin account. Opening this page does not grant access.'**
  String get mfd380ab88bd2;

  /// No description provided for @m64ba97be3bac.
  ///
  /// In en, this message translates to:
  /// **'This submission is unavailable, outside your review area, or belongs to your own account.'**
  String get m64ba97be3bac;

  /// No description provided for @m0b9242c4e984.
  ///
  /// In en, this message translates to:
  /// **'Account access could not be confirmed. Refresh account access or contact the pilot administrator.'**
  String get m0b9242c4e984;

  /// No description provided for @m81b0e6b7d7c6.
  ///
  /// In en, this message translates to:
  /// **'This submission changed elsewhere. Reload the submission and review its latest version before deciding again. Your notes remain here.'**
  String get m81b0e6b7d7c6;

  /// No description provided for @m7267e2daea60.
  ///
  /// In en, this message translates to:
  /// **'This decision is not available in the submission\'s current state. Reload before continuing.'**
  String get m7267e2daea60;

  /// No description provided for @m66fb68f2e398.
  ///
  /// In en, this message translates to:
  /// **'Check the decision and feedback fields. Corrections and rejection require an explanation for the citizen.'**
  String get m66fb68f2e398;

  /// No description provided for @m105a570e94e1.
  ///
  /// In en, this message translates to:
  /// **'The review result could not be confirmed. Retry the pending decision with the same request key before making another decision.'**
  String get m105a570e94e1;

  /// No description provided for @mf343e6e9bc0c.
  ///
  /// In en, this message translates to:
  /// **'The review service is temporarily unavailable. No successful decision has been confirmed.'**
  String get mf343e6e9bc0c;

  /// No description provided for @m5572db50132f.
  ///
  /// In en, this message translates to:
  /// **'Checking Admin access…'**
  String get m5572db50132f;

  /// No description provided for @ma1c966a66817.
  ///
  /// In en, this message translates to:
  /// **'Refresh account access'**
  String get ma1c966a66817;

  /// No description provided for @m60d6433a0c22.
  ///
  /// In en, this message translates to:
  /// **'Sign in to review'**
  String get m60d6433a0c22;

  /// No description provided for @m737b16b6a8b5.
  ///
  /// In en, this message translates to:
  /// **'Admin access required'**
  String get m737b16b6a8b5;

  /// No description provided for @m16fd200645bf.
  ///
  /// In en, this message translates to:
  /// **'Server-enforced review access'**
  String get m16fd200645bf;

  /// No description provided for @m3055f6efddc3.
  ///
  /// In en, this message translates to:
  /// **'Only submissions in your assigned review area are available. You cannot review your own submissions.'**
  String get m3055f6efddc3;

  /// No description provided for @m3b271a1ef541.
  ///
  /// In en, this message translates to:
  /// **'Approval creates an internal candidate. Verification and publication remain separate, deferred decisions.'**
  String get m3b271a1ef541;

  /// No description provided for @md7d8309d910f.
  ///
  /// In en, this message translates to:
  /// **'Admin Guidelines & Protocol'**
  String get md7d8309d910f;

  /// No description provided for @m787a135c75bb.
  ///
  /// In en, this message translates to:
  /// **'Search this queue page'**
  String get m787a135c75bb;

  /// No description provided for @mc64654ccb43e.
  ///
  /// In en, this message translates to:
  /// **'Search contribution titles…'**
  String get mc64654ccb43e;

  /// No description provided for @m2995c0a5d6f5.
  ///
  /// In en, this message translates to:
  /// **'Filters apply to this page.'**
  String get m2995c0a5d6f5;

  /// No description provided for @m50c3cf3e0732.
  ///
  /// In en, this message translates to:
  /// **'Refresh queue'**
  String get m50c3cf3e0732;

  /// No description provided for @mf378a57da6db.
  ///
  /// In en, this message translates to:
  /// **'Loading authorized submissions…'**
  String get mf378a57da6db;

  /// No description provided for @ma2d198e65209.
  ///
  /// In en, this message translates to:
  /// **'No submissions on this queue page'**
  String get ma2d198e65209;

  /// No description provided for @m6d0c9dfceb28.
  ///
  /// In en, this message translates to:
  /// **'There may be no pending submissions in your assigned area, no review permission assigned, or no matches for these page filters. Your own submissions never appear here.'**
  String get m6d0c9dfceb28;

  /// No description provided for @m3726dbc53deb.
  ///
  /// In en, this message translates to:
  /// **'This writes a real review decision. Approval does not verify or publish this contribution.'**
  String get m3726dbc53deb;

  /// No description provided for @mccec04868977.
  ///
  /// In en, this message translates to:
  /// **'Citizen-visible feedback'**
  String get mccec04868977;

  /// No description provided for @mf084e1956280.
  ///
  /// In en, this message translates to:
  /// **'No feedback entered.'**
  String get mf084e1956280;

  /// No description provided for @mdc7d2b921a95.
  ///
  /// In en, this message translates to:
  /// **'Internal Admin note'**
  String get mdc7d2b921a95;

  /// No description provided for @m140dafb43d95.
  ///
  /// In en, this message translates to:
  /// **'Keep reviewing'**
  String get m140dafb43d95;

  /// No description provided for @m9307ceeb353a.
  ///
  /// In en, this message translates to:
  /// **'Confirm Review Decision'**
  String get m9307ceeb353a;

  /// No description provided for @ma73e34b89197.
  ///
  /// In en, this message translates to:
  /// **'Review saved. The citizen can see the new status and citizen feedback. Internal notes remain private to authorized Admins.'**
  String get ma73e34b89197;

  /// No description provided for @m71b8fe36467a.
  ///
  /// In en, this message translates to:
  /// **'Contribution Details'**
  String get m71b8fe36467a;

  /// No description provided for @mf008c8c96f5e.
  ///
  /// In en, this message translates to:
  /// **'Local area'**
  String get mf008c8c96f5e;

  /// No description provided for @me0f63302fcb3.
  ///
  /// In en, this message translates to:
  /// **'Historical context'**
  String get me0f63302fcb3;

  /// No description provided for @m57a7a9e905d5.
  ///
  /// In en, this message translates to:
  /// **'No uploaded photo or audio evidence was included in this submitted snapshot. Local example previews are not evidence.'**
  String get m57a7a9e905d5;

  /// No description provided for @me09125ef5dc3.
  ///
  /// In en, this message translates to:
  /// **'Private evidence from the last submitted snapshot. Files are unverified and not publicly published.'**
  String get me09125ef5dc3;

  /// No description provided for @mf015ed3cb086.
  ///
  /// In en, this message translates to:
  /// **'Review History'**
  String get mf015ed3cb086;

  /// No description provided for @m13381a45742a.
  ///
  /// In en, this message translates to:
  /// **'No review decisions have been recorded yet.'**
  String get m13381a45742a;

  /// No description provided for @mf6e17f294305.
  ///
  /// In en, this message translates to:
  /// **'Review Decision'**
  String get mf6e17f294305;

  /// No description provided for @m7c1e5004f702.
  ///
  /// In en, this message translates to:
  /// **'Citizen feedback is visible to the contributor. Internal notes are visible only to authorized Admins. No verification or publication is performed here.'**
  String get m7c1e5004f702;

  /// No description provided for @m3b0ba061c4cd.
  ///
  /// In en, this message translates to:
  /// **'No further review action is available in this state. Requested corrections must be explicitly resubmitted by the citizen.'**
  String get m3b0ba061c4cd;

  /// No description provided for @m8e22401b1a62.
  ///
  /// In en, this message translates to:
  /// **'Reload submission'**
  String get m8e22401b1a62;

  /// No description provided for @m669f8ae85a5b.
  ///
  /// In en, this message translates to:
  /// **'Retry pending decision'**
  String get m669f8ae85a5b;

  /// No description provided for @m37e338a8247d.
  ///
  /// In en, this message translates to:
  /// **'Loading submitted snapshot…'**
  String get m37e338a8247d;

  /// No description provided for @m1b235ae014bc.
  ///
  /// In en, this message translates to:
  /// **'Account review'**
  String get m1b235ae014bc;

  /// No description provided for @m50f94286ba30.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get m50f94286ba30;

  /// No description provided for @mbc981983e7f5.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get mbc981983e7f5;

  /// No description provided for @m2da600bf9404.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get m2da600bf9404;

  /// No description provided for @m25057758d362.
  ///
  /// In en, this message translates to:
  /// **'Review access is checked on the server. Other workspace tools remain previews.'**
  String get m25057758d362;

  /// No description provided for @m0751309fa3ac.
  ///
  /// In en, this message translates to:
  /// **'Open Account Records'**
  String get m0751309fa3ac;

  /// No description provided for @m45ac6ca01a65.
  ///
  /// In en, this message translates to:
  /// **'Account records'**
  String get m45ac6ca01a65;

  /// No description provided for @m63d37447f314.
  ///
  /// In en, this message translates to:
  /// **'Record changes are sent only after explicit confirmation. Verification and publication remain separate.'**
  String get m63d37447f314;

  /// No description provided for @mda7c3533584f.
  ///
  /// In en, this message translates to:
  /// **'Access is checked on the server. Record maintenance requires separate permission; some tools remain previews.'**
  String get mda7c3533584f;

  /// No description provided for @me5e319b476e2.
  ///
  /// In en, this message translates to:
  /// **'Review and record maintenance use separate server-assigned permissions. Super Admin tools and dashboard totals remain previews.'**
  String get me5e319b476e2;

  /// No description provided for @m3beb9ad4036d.
  ///
  /// In en, this message translates to:
  /// **'Revision'**
  String get m3beb9ad4036d;

  /// No description provided for @m73666b8c5fc1.
  ///
  /// In en, this message translates to:
  /// **'Bangla title'**
  String get m73666b8c5fc1;

  /// No description provided for @mf63f56df02e2.
  ///
  /// In en, this message translates to:
  /// **'Visiting hours'**
  String get mf63f56df02e2;

  /// No description provided for @mb54306d7765f.
  ///
  /// In en, this message translates to:
  /// **'Site conditions'**
  String get mb54306d7765f;

  /// No description provided for @mabaeb4022403.
  ///
  /// In en, this message translates to:
  /// **'Visitor etiquette'**
  String get mabaeb4022403;

  /// No description provided for @m7c1ae999d322.
  ///
  /// In en, this message translates to:
  /// **'View revision'**
  String get m7c1ae999d322;

  /// No description provided for @m17f5c7d6eeeb.
  ///
  /// In en, this message translates to:
  /// **'Account Heritage Records'**
  String get m17f5c7d6eeeb;

  /// No description provided for @mfa183e5d0905.
  ///
  /// In en, this message translates to:
  /// **'An active Admin assignment for the record area is required to maintain heritage records.'**
  String get mfa183e5d0905;

  /// No description provided for @mab4ee4f5daba.
  ///
  /// In en, this message translates to:
  /// **'Record changes saved. A new revision and audit entry were created. Nothing was published.'**
  String get mab4ee4f5daba;

  /// No description provided for @m4d516955762f.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the separate editor account to open account records.'**
  String get m4d516955762f;

  /// No description provided for @m07669e91a698.
  ///
  /// In en, this message translates to:
  /// **'Account access could not be confirmed. Please refresh your account access.'**
  String get m07669e91a698;

  /// No description provided for @m6b81578ae921.
  ///
  /// In en, this message translates to:
  /// **'This record or revision is unavailable, or your account does not have maintenance permission for its area.'**
  String get m6b81578ae921;

  /// No description provided for @mb2d74f7e71a3.
  ///
  /// In en, this message translates to:
  /// **'This record changed since you opened it. Your proposed text is retained. Reload the latest record before comparing and saving again.'**
  String get mb2d74f7e71a3;

  /// No description provided for @m2bb924bd61a6.
  ///
  /// In en, this message translates to:
  /// **'Check the required fields, text limits and change note before trying again.'**
  String get m2bb924bd61a6;

  /// No description provided for @m70931ea47b56.
  ///
  /// In en, this message translates to:
  /// **'The save result could not be confirmed. Keep this page open and retry the same save before making further edits.'**
  String get m70931ea47b56;

  /// No description provided for @m7fcf385db445.
  ///
  /// In en, this message translates to:
  /// **'Account records could not be loaded. Try again; your proposed text has not been cleared.'**
  String get m7fcf385db445;

  /// No description provided for @m0faf9035938c.
  ///
  /// In en, this message translates to:
  /// **'Checking record access…'**
  String get m0faf9035938c;

  /// No description provided for @m06b867842478.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage records'**
  String get m06b867842478;

  /// No description provided for @m3fecb479f409.
  ///
  /// In en, this message translates to:
  /// **'Record maintenance access required'**
  String get m3fecb479f409;

  /// No description provided for @m245efd5a9442.
  ///
  /// In en, this message translates to:
  /// **'Demo Records'**
  String get m245efd5a9442;

  /// No description provided for @mf135ca1d00a9.
  ///
  /// In en, this message translates to:
  /// **'Account Records'**
  String get mf135ca1d00a9;

  /// No description provided for @m3d90e9f4f84d.
  ///
  /// In en, this message translates to:
  /// **'Edit Account Record'**
  String get m3d90e9f4f84d;

  /// No description provided for @mbac4e863a852.
  ///
  /// In en, this message translates to:
  /// **'Private account workspace'**
  String get mbac4e863a852;

  /// No description provided for @m2ae0a3b300b1.
  ///
  /// In en, this message translates to:
  /// **'Maintain approved submission candidates within your assigned area.'**
  String get m2ae0a3b300b1;

  /// No description provided for @mf7d2e1212c31.
  ///
  /// In en, this message translates to:
  /// **'These are unpublished, non-authoritative prototype candidates. Editing does not approve sources, verify heritage claims or publish a public dossier.'**
  String get mf7d2e1212c31;

  /// No description provided for @mb6c91e3c2480.
  ///
  /// In en, this message translates to:
  /// **'Private account records are separate from the seven demo records. Demo records are never uploaded by this directory.'**
  String get mb6c91e3c2480;

  /// No description provided for @meb15f013f90f.
  ///
  /// In en, this message translates to:
  /// **'Search and filters apply to this page of up to ten account records.'**
  String get meb15f013f90f;

  /// No description provided for @ma518d8e0b3b7.
  ///
  /// In en, this message translates to:
  /// **'Search this records page'**
  String get ma518d8e0b3b7;

  /// No description provided for @mab1f738bd4b1.
  ///
  /// In en, this message translates to:
  /// **'Record pillar'**
  String get mab1f738bd4b1;

  /// No description provided for @m899176798bd4.
  ///
  /// In en, this message translates to:
  /// **'Reload account records'**
  String get m899176798bd4;

  /// No description provided for @md31374fe77b2.
  ///
  /// In en, this message translates to:
  /// **'Loading account records…'**
  String get md31374fe77b2;

  /// No description provided for @m4b744f97ebf4.
  ///
  /// In en, this message translates to:
  /// **'No account records on this page'**
  String get m4b744f97ebf4;

  /// No description provided for @mecd97366fa12.
  ///
  /// In en, this message translates to:
  /// **'Heritage records in your assigned Admin areas will appear here.'**
  String get mecd97366fa12;

  /// No description provided for @recordsOriginalCatalog.
  ///
  /// In en, this message translates to:
  /// **'Original catalog entry'**
  String get recordsOriginalCatalog;

  /// No description provided for @m28b95873befa.
  ///
  /// In en, this message translates to:
  /// **'Open Account Record'**
  String get m28b95873befa;

  /// No description provided for @me0955eddb93a.
  ///
  /// In en, this message translates to:
  /// **'Latest record loaded. Your proposed fields and change note are retained. Compare them before saving.'**
  String get me0955eddb93a;

  /// No description provided for @m51a32a8842f5.
  ///
  /// In en, this message translates to:
  /// **'Confirm Record Changes'**
  String get m51a32a8842f5;

  /// No description provided for @m0497a557090b.
  ///
  /// In en, this message translates to:
  /// **'This saves a private prototype revision and audit entry. It does not publish or verify the record.'**
  String get m0497a557090b;

  /// No description provided for @m1040d8759770.
  ///
  /// In en, this message translates to:
  /// **'Previously saved:'**
  String get m1040d8759770;

  /// No description provided for @m1fbf6967083b.
  ///
  /// In en, this message translates to:
  /// **'Change note:'**
  String get m1fbf6967083b;

  /// No description provided for @md4d9e382a983.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get md4d9e382a983;

  /// No description provided for @m15c84156c7dc.
  ///
  /// In en, this message translates to:
  /// **'Confirm Record Save'**
  String get m15c84156c7dc;

  /// No description provided for @m3535b44941de.
  ///
  /// In en, this message translates to:
  /// **'Private record editing'**
  String get m3535b44941de;

  /// No description provided for @mddb4cd106ac4.
  ///
  /// In en, this message translates to:
  /// **'Category, geographic scope, evidence, verification and publication status cannot be changed here. Entered text is never automatically translated.'**
  String get mddb4cd106ac4;

  /// No description provided for @m29223b5fee46.
  ///
  /// In en, this message translates to:
  /// **'Compare with the latest revision'**
  String get m29223b5fee46;

  /// No description provided for @m18d204d21008.
  ///
  /// In en, this message translates to:
  /// **'Reloading updates the saved baseline only; it does not clear your proposed text.'**
  String get m18d204d21008;

  /// No description provided for @mc4659c1658c6.
  ///
  /// In en, this message translates to:
  /// **'Reload latest record'**
  String get mc4659c1658c6;

  /// No description provided for @m605aa0b3392c.
  ///
  /// In en, this message translates to:
  /// **'Latest saved text:'**
  String get m605aa0b3392c;

  /// No description provided for @m9fccdfef3611.
  ///
  /// In en, this message translates to:
  /// **'Your proposed text:'**
  String get m9fccdfef3611;

  /// No description provided for @m6e5cfb59ba44.
  ///
  /// In en, this message translates to:
  /// **'Editable record fields'**
  String get m6e5cfb59ba44;

  /// No description provided for @m2a0f8a81348e.
  ///
  /// In en, this message translates to:
  /// **'Required. Explain the correction and its evidence; do not include private contact details.'**
  String get m2a0f8a81348e;

  /// No description provided for @m3a792a9bcfe0.
  ///
  /// In en, this message translates to:
  /// **'Change note'**
  String get m3a792a9bcfe0;

  /// No description provided for @m5598eb44fee8.
  ///
  /// In en, this message translates to:
  /// **'Review and Save Changes'**
  String get m5598eb44fee8;

  /// No description provided for @me5981441d24c.
  ///
  /// In en, this message translates to:
  /// **'Back to Account Records'**
  String get me5981441d24c;

  /// No description provided for @mc8c30ccdfead.
  ///
  /// In en, this message translates to:
  /// **'Retry same record save'**
  String get mc8c30ccdfead;

  /// No description provided for @md75dea895c6b.
  ///
  /// In en, this message translates to:
  /// **'Loading account record…'**
  String get md75dea895c6b;

  /// No description provided for @m386545aaa7a0.
  ///
  /// In en, this message translates to:
  /// **'View saved record'**
  String get m386545aaa7a0;

  /// No description provided for @m2b2c4b21f69d.
  ///
  /// In en, this message translates to:
  /// **'Open latest revision'**
  String get m2b2c4b21f69d;

  /// No description provided for @m0e1bbb1379c5.
  ///
  /// In en, this message translates to:
  /// **'Original approved submission snapshot'**
  String get m0e1bbb1379c5;

  /// No description provided for @mbf9df96d47bb.
  ///
  /// In en, this message translates to:
  /// **'Record edits do not change the citizen’s submitted evidence or the original approval.'**
  String get mbf9df96d47bb;

  /// No description provided for @m7c756d07cc96.
  ///
  /// In en, this message translates to:
  /// **'Record revision history'**
  String get m7c756d07cc96;

  /// No description provided for @m9e16336609c6.
  ///
  /// In en, this message translates to:
  /// **'Every saved correction creates an immutable revision and an audit entry. Earlier versions remain available.'**
  String get m9e16336609c6;

  /// No description provided for @md202d96ca664.
  ///
  /// In en, this message translates to:
  /// **'Loading revision history…'**
  String get md202d96ca664;

  /// No description provided for @m0771334104eb.
  ///
  /// In en, this message translates to:
  /// **'Candidate created'**
  String get m0771334104eb;

  /// No description provided for @m1c5107f807b9.
  ///
  /// In en, this message translates to:
  /// **'Record updated'**
  String get m1c5107f807b9;

  /// No description provided for @m8de266cb016d.
  ///
  /// In en, this message translates to:
  /// **'Latest revisions'**
  String get m8de266cb016d;

  /// No description provided for @m36f17badf27f.
  ///
  /// In en, this message translates to:
  /// **'Earlier revisions'**
  String get m36f17badf27f;

  /// No description provided for @m1c9218429d2a.
  ///
  /// In en, this message translates to:
  /// **'Registered heritage records'**
  String get m1c9218429d2a;

  /// No description provided for @m2f725ee955d4.
  ///
  /// In en, this message translates to:
  /// **'Pending submissions'**
  String get m2f725ee955d4;

  /// No description provided for @m04c88275739c.
  ///
  /// In en, this message translates to:
  /// **'Live dashboard totals'**
  String get m04c88275739c;

  /// No description provided for @mae89dd961e80.
  ///
  /// In en, this message translates to:
  /// **'Totals cover your authorized areas, not just the current queue page. Registered records include unpublished candidates.'**
  String get mae89dd961e80;

  /// No description provided for @m404324dc623c.
  ///
  /// In en, this message translates to:
  /// **'Loading dashboard totals…'**
  String get m404324dc623c;

  /// No description provided for @mbad1cdea58b8.
  ///
  /// In en, this message translates to:
  /// **'Dashboard totals could not be confirmed. Refresh totals or check account access. No zero has been assumed.'**
  String get mbad1cdea58b8;

  /// No description provided for @m72a95a74a97f.
  ///
  /// In en, this message translates to:
  /// **'No permission assigned for this total.'**
  String get m72a95a74a97f;

  /// No description provided for @m2c9f3ab5b84c.
  ///
  /// In en, this message translates to:
  /// **'Refresh totals'**
  String get m2c9f3ab5b84c;

  /// No description provided for @me9004207afcf.
  ///
  /// In en, this message translates to:
  /// **'Review, record maintenance and live totals use server-assigned permissions. Other Super Admin tools remain previews.'**
  String get me9004207afcf;

  /// No description provided for @homeUpazila.
  ///
  /// In en, this message translates to:
  /// **'Home Upazila'**
  String get homeUpazila;

  /// No description provided for @homeAreaRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select your home Upazila.'**
  String get homeAreaRequired;

  /// No description provided for @homeLocationsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading pilot locations…'**
  String get homeLocationsLoading;

  /// No description provided for @homeLocationsError.
  ///
  /// In en, this message translates to:
  /// **'Pilot locations could not be loaded. Check your connection and retry.'**
  String get homeLocationsError;

  /// No description provided for @homeLocationsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry locations'**
  String get homeLocationsRetry;

  /// No description provided for @homeAreaUnset.
  ///
  /// In en, this message translates to:
  /// **'Area not set'**
  String get homeAreaUnset;

  /// No description provided for @homeAreaLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading your home area…'**
  String get homeAreaLoading;

  /// No description provided for @homeAreaReadError.
  ///
  /// In en, this message translates to:
  /// **'Your home area could not be loaded. No profile data was changed.'**
  String get homeAreaReadError;

  /// No description provided for @homeAreaRetry.
  ///
  /// In en, this message translates to:
  /// **'Reload home area'**
  String get homeAreaRetry;

  /// No description provided for @homeAreaOnlyProfile.
  ///
  /// In en, this message translates to:
  /// **'Your home area updates your profile only. It does not change Admin areas or permissions.'**
  String get homeAreaOnlyProfile;

  /// No description provided for @homeAreaDisabled.
  ///
  /// In en, this message translates to:
  /// **'This saved area is no longer available for new selections. You can choose another enabled pilot area.'**
  String get homeAreaDisabled;

  /// No description provided for @homeAreaChoose.
  ///
  /// In en, this message translates to:
  /// **'Set or change home area'**
  String get homeAreaChoose;

  /// No description provided for @homeAreaSave.
  ///
  /// In en, this message translates to:
  /// **'Save home area'**
  String get homeAreaSave;

  /// No description provided for @homeAreaSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving home area…'**
  String get homeAreaSaving;

  /// No description provided for @homeAreaSaved.
  ///
  /// In en, this message translates to:
  /// **'Home area saved.'**
  String get homeAreaSaved;

  /// No description provided for @homeAreaSaveError.
  ///
  /// In en, this message translates to:
  /// **'The change could not be confirmed. Retry saving, or reopen Profile to check the saved area.'**
  String get homeAreaSaveError;

  /// No description provided for @homeAreaCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel area change'**
  String get homeAreaCancel;

  /// No description provided for @adminDashboardQueue.
  ///
  /// In en, this message translates to:
  /// **'Dashboard & Review Queue'**
  String get adminDashboardQueue;

  /// No description provided for @sampleRevisionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sample revision history is not connected.'**
  String get sampleRevisionUnavailable;

  /// No description provided for @superPeople.
  ///
  /// In en, this message translates to:
  /// **'People & Admin Access'**
  String get superPeople;

  /// No description provided for @superServerAccess.
  ///
  /// In en, this message translates to:
  /// **'Super Admin access is checked by the server.'**
  String get superServerAccess;

  /// No description provided for @superIndependent.
  ///
  /// In en, this message translates to:
  /// **'Home areas and Admin assignments are independent.'**
  String get superIndependent;

  /// No description provided for @superConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect the shared backend to load this workspace. No live totals are available.'**
  String get superConnect;

  /// No description provided for @superAuditNotice.
  ///
  /// In en, this message translates to:
  /// **'Access changes require a reason and explicit confirmation. Every saved change is audited.'**
  String get superAuditNotice;

  /// No description provided for @superNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No account access has been changed.'**
  String get superNoChanges;

  /// No description provided for @superChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking Super Admin access…'**
  String get superChecking;

  /// No description provided for @superSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to open the Super Admin workspace.'**
  String get superSignIn;

  /// No description provided for @superRequired.
  ///
  /// In en, this message translates to:
  /// **'Verified, active Super Admin access is required.'**
  String get superRequired;

  /// No description provided for @superInputs.
  ///
  /// In en, this message translates to:
  /// **'Choose an area and enter a reason before confirming.'**
  String get superInputs;

  /// No description provided for @superConflict.
  ///
  /// In en, this message translates to:
  /// **'Access changed elsewhere. Reload the person and review your choices again. Your proposed choices are retained.'**
  String get superConflict;

  /// No description provided for @superUnsupportedChange.
  ///
  /// In en, this message translates to:
  /// **'This assignment cannot be changed here. Reload the person and check the existing permissions.'**
  String get superUnsupportedChange;

  /// No description provided for @superPersonUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This person is unavailable or is not eligible for this directory.'**
  String get superPersonUnavailable;

  /// No description provided for @superUncertain.
  ///
  /// In en, this message translates to:
  /// **'The access-change result is uncertain. Retry the same change before editing or leaving this person.'**
  String get superUncertain;

  /// No description provided for @superUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Super Admin data could not be confirmed. Try again. No zero has been assumed.'**
  String get superUnavailable;

  /// No description provided for @superScopeTotals.
  ///
  /// In en, this message translates to:
  /// **'Pilot area totals'**
  String get superScopeTotals;

  /// No description provided for @superScopeExplanation.
  ///
  /// In en, this message translates to:
  /// **'Registered records include unpublished candidates. Pending totals include all submitted and under-review contributions, including your own. Self-review remains forbidden in the Review Queue.'**
  String get superScopeExplanation;

  /// No description provided for @superChooseScope.
  ///
  /// In en, this message translates to:
  /// **'Select a district or Upazila to load totals.'**
  String get superChooseScope;

  /// No description provided for @superLoadingTotals.
  ///
  /// In en, this message translates to:
  /// **'Loading area totals…'**
  String get superLoadingTotals;

  /// No description provided for @superChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Registered heritage records and pending submissions'**
  String get superChartTitle;

  /// No description provided for @superExactTotals.
  ///
  /// In en, this message translates to:
  /// **'Exact totals for the selected area'**
  String get superExactTotals;

  /// No description provided for @superSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email'**
  String get superSearchLabel;

  /// No description provided for @superHomeFilter.
  ///
  /// In en, this message translates to:
  /// **'Home-area filter'**
  String get superHomeFilter;

  /// No description provided for @superAllHomes.
  ///
  /// In en, this message translates to:
  /// **'All home areas'**
  String get superAllHomes;

  /// No description provided for @superChooseHome.
  ///
  /// In en, this message translates to:
  /// **'Choose home Upazila'**
  String get superChooseHome;

  /// No description provided for @superSearchPeople.
  ///
  /// In en, this message translates to:
  /// **'Search people'**
  String get superSearchPeople;

  /// No description provided for @superFilterHome.
  ///
  /// In en, this message translates to:
  /// **'Choose a home Upazila to apply this filter.'**
  String get superFilterHome;

  /// No description provided for @superLoadingPeople.
  ///
  /// In en, this message translates to:
  /// **'Loading registered people…'**
  String get superLoadingPeople;

  /// No description provided for @superNoPeople.
  ///
  /// In en, this message translates to:
  /// **'No registered people match these filters.'**
  String get superNoPeople;

  /// No description provided for @superAssignedAreas.
  ///
  /// In en, this message translates to:
  /// **'Assigned Admin areas'**
  String get superAssignedAreas;

  /// No description provided for @superNoAreas.
  ///
  /// In en, this message translates to:
  /// **'No Admin areas assigned'**
  String get superNoAreas;

  /// No description provided for @superSelectPerson.
  ///
  /// In en, this message translates to:
  /// **'Select person'**
  String get superSelectPerson;

  /// No description provided for @superBackPeople.
  ///
  /// In en, this message translates to:
  /// **'Back to People'**
  String get superBackPeople;

  /// No description provided for @superLoadingPerson.
  ///
  /// In en, this message translates to:
  /// **'Loading selected person…'**
  String get superLoadingPerson;

  /// No description provided for @superConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Admin access change'**
  String get superConfirmTitle;

  /// No description provided for @superAssignedArea.
  ///
  /// In en, this message translates to:
  /// **'Assigned Admin area'**
  String get superAssignedArea;

  /// No description provided for @superReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get superReason;

  /// No description provided for @superHomeUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Home area will not change. This changes Admin access and creates an audit entry.'**
  String get superHomeUnchanged;

  /// No description provided for @superConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm access change'**
  String get superConfirmAction;

  /// No description provided for @superSaved.
  ///
  /// In en, this message translates to:
  /// **'Admin access change saved and audited.'**
  String get superSaved;

  /// No description provided for @superIneligible.
  ///
  /// In en, this message translates to:
  /// **'This account is not eligible for Admin assignment.'**
  String get superIneligible;

  /// No description provided for @superEditAssignment.
  ///
  /// In en, this message translates to:
  /// **'Edit this assignment'**
  String get superEditAssignment;

  /// No description provided for @superChooseAccess.
  ///
  /// In en, this message translates to:
  /// **'Choose Admin access explicitly'**
  String get superChooseAccess;

  /// No description provided for @superExplicitHelp.
  ///
  /// In en, this message translates to:
  /// **'An active Admin assignment includes reviewing submissions and maintaining heritage records in the selected area.'**
  String get superExplicitHelp;

  /// No description provided for @superChooseAssignment.
  ///
  /// In en, this message translates to:
  /// **'Choose an assignment area.'**
  String get superChooseAssignment;

  /// No description provided for @superSuspendArea.
  ///
  /// In en, this message translates to:
  /// **'Suspension ends the review and record maintenance access provided by this assignment.'**
  String get superSuspendArea;

  /// No description provided for @superAssignmentStatus.
  ///
  /// In en, this message translates to:
  /// **'Assignment status'**
  String get superAssignmentStatus;

  /// No description provided for @superUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This assignment has unsupported existing permissions. They will not be silently removed.'**
  String get superUnsupported;

  /// No description provided for @superReloadPerson.
  ///
  /// In en, this message translates to:
  /// **'Reload person'**
  String get superReloadPerson;

  /// No description provided for @superReviewAction.
  ///
  /// In en, this message translates to:
  /// **'Review access change'**
  String get superReviewAction;

  /// No description provided for @superRetrySame.
  ///
  /// In en, this message translates to:
  /// **'Retry same access change'**
  String get superRetrySame;

  /// No description provided for @superReviewPermission.
  ///
  /// In en, this message translates to:
  /// **'Review submissions'**
  String get superReviewPermission;

  /// No description provided for @superMaintainPermission.
  ///
  /// In en, this message translates to:
  /// **'Maintain heritage records'**
  String get superMaintainPermission;

  /// No description provided for @superCitizenRole.
  ///
  /// In en, this message translates to:
  /// **'Citizen'**
  String get superCitizenRole;

  /// No description provided for @superAdminRole.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get superAdminRole;

  /// No description provided for @evidenceVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get evidenceVideo;

  /// No description provided for @evidenceAllTypes.
  ///
  /// In en, this message translates to:
  /// **'Photo, audio and video attachments'**
  String get evidenceAllTypes;

  /// No description provided for @evidenceAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach a photo, audio or video'**
  String get evidenceAttach;

  /// No description provided for @evidenceSelectSupported.
  ///
  /// In en, this message translates to:
  /// **'Choose a supported photo, audio or video file, up to 5 MiB, and complete its description and consent.'**
  String get evidenceSelectSupported;

  /// No description provided for @evidenceSupportedFormats.
  ///
  /// In en, this message translates to:
  /// **'JPEG, PNG, WebP, MP3, WAV, OGG, M4A, MP4 or WebM · Maximum 5 MiB. Basic file checks are not malware scanning or heritage verification.'**
  String get evidenceSupportedFormats;

  /// No description provided for @evidenceNoneSubmitted.
  ///
  /// In en, this message translates to:
  /// **'No uploaded photo, audio or video evidence was included in this submitted snapshot. Local example previews are not evidence.'**
  String get evidenceNoneSubmitted;

  /// No description provided for @videoPlay.
  ///
  /// In en, this message translates to:
  /// **'Play private video'**
  String get videoPlay;

  /// No description provided for @videoPause.
  ///
  /// In en, this message translates to:
  /// **'Pause private video'**
  String get videoPause;

  /// No description provided for @videoLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading private video…'**
  String get videoLoading;

  /// No description provided for @videoFailed.
  ///
  /// In en, this message translates to:
  /// **'The private video could not be played on this device. Try MP4 (H.264/AAC) or WebM.'**
  String get videoFailed;

  /// No description provided for @pubef595b9ef174.
  ///
  /// In en, this message translates to:
  /// **'Published pilot records'**
  String get pubef595b9ef174;

  /// No description provided for @pub41edc95ddd3e.
  ///
  /// In en, this message translates to:
  /// **'Selected pilot area'**
  String get pub41edc95ddd3e;

  /// No description provided for @pubf48b22c66532.
  ///
  /// In en, this message translates to:
  /// **'Choose pilot area'**
  String get pubf48b22c66532;

  /// No description provided for @pubf7c3b1e2514b.
  ///
  /// In en, this message translates to:
  /// **'Change area'**
  String get pubf7c3b1e2514b;

  /// No description provided for @pubc73deb234dfe.
  ///
  /// In en, this message translates to:
  /// **'Refresh catalog'**
  String get pubc73deb234dfe;

  /// No description provided for @pub19c93fbcfc1c.
  ///
  /// In en, this message translates to:
  /// **'Loading published heritage…'**
  String get pub19c93fbcfc1c;

  /// No description provided for @puba228bd36bf07.
  ///
  /// In en, this message translates to:
  /// **'Discover public contributions approved by an Admin. Approval is not official heritage verification.'**
  String get puba228bd36bf07;

  /// No description provided for @pub7adc2f1caa49.
  ///
  /// In en, this message translates to:
  /// **'Search published heritage in English or Bangla'**
  String get pub7adc2f1caa49;

  /// No description provided for @pub704638aae9f8.
  ///
  /// In en, this message translates to:
  /// **'The public catalog could not be loaded. No sample records are shown.'**
  String get pub704638aae9f8;

  /// No description provided for @pub474a1aadb03b.
  ///
  /// In en, this message translates to:
  /// **'published records'**
  String get pub474a1aadb03b;

  /// No description provided for @pub7e00235076cf.
  ///
  /// In en, this message translates to:
  /// **'No published heritage matches this search or area.'**
  String get pub7e00235076cf;

  /// No description provided for @pub3376fee6bcda.
  ///
  /// In en, this message translates to:
  /// **'No public photograph'**
  String get pub3376fee6bcda;

  /// No description provided for @pubebe729f0c549.
  ///
  /// In en, this message translates to:
  /// **'Admin approved · Not officially verified'**
  String get pubebe729f0c549;

  /// No description provided for @pub420ed2cd8c29.
  ///
  /// In en, this message translates to:
  /// **'Saved heritage could not be updated.'**
  String get pub420ed2cd8c29;

  /// No description provided for @pub69a3a2ae5a27.
  ///
  /// In en, this message translates to:
  /// **'Heritage Record'**
  String get pub69a3a2ae5a27;

  /// No description provided for @pub3ab328640e19.
  ///
  /// In en, this message translates to:
  /// **'This record is not published or is unavailable.'**
  String get pub3ab328640e19;

  /// No description provided for @pub53ea7ab4aea7.
  ///
  /// In en, this message translates to:
  /// **'Only approved public fields are shown. Private evidence, personal details and reviewer notes are not public.'**
  String get pub53ea7ab4aea7;

  /// No description provided for @pubb44508df45ae.
  ///
  /// In en, this message translates to:
  /// **'Visiting information'**
  String get pubb44508df45ae;

  /// No description provided for @pub1701b257af02.
  ///
  /// In en, this message translates to:
  /// **'No saved published heritage yet.'**
  String get pub1701b257af02;

  /// No description provided for @pub2a9a00fe8f8f.
  ///
  /// In en, this message translates to:
  /// **'A saved record is currently unavailable.'**
  String get pub2a9a00fe8f8f;

  /// No description provided for @pub85e864e945eb.
  ///
  /// In en, this message translates to:
  /// **'Approval Certificate'**
  String get pub85e864e945eb;

  /// No description provided for @pube39a3b849959.
  ///
  /// In en, this message translates to:
  /// **'Checking certificate…'**
  String get pube39a3b849959;

  /// No description provided for @pub931f0737bea3.
  ///
  /// In en, this message translates to:
  /// **'The certificate service is unavailable. Your approval has not been changed.'**
  String get pub931f0737bea3;

  /// No description provided for @pube2029f62c49a.
  ///
  /// In en, this message translates to:
  /// **'This older approval needs a separate publication decision. No certificate was issued by the new workflow.'**
  String get pube2029f62c49a;

  /// No description provided for @puba82284c93346.
  ///
  /// In en, this message translates to:
  /// **'Your approval is saved. The private PDF is being prepared automatically; failed generation retries without another Admin decision.'**
  String get puba82284c93346;

  /// No description provided for @pub4f99cd49cd0c.
  ///
  /// In en, this message translates to:
  /// **'Your private certificate records the approval-time names, record and approval date. It is not official heritage verification.'**
  String get pub4f99cd49cd0c;

  /// No description provided for @pub4dca04c758eb.
  ///
  /// In en, this message translates to:
  /// **'Download Approval Certificate'**
  String get pub4dca04c758eb;

  /// No description provided for @pub82a3a127bf30.
  ///
  /// In en, this message translates to:
  /// **'Refresh certificate'**
  String get pub82a3a127bf30;

  /// No description provided for @pube736d217d187.
  ///
  /// In en, this message translates to:
  /// **'Open published record'**
  String get pube736d217d187;

  /// No description provided for @pub636a6aa2b5cd.
  ///
  /// In en, this message translates to:
  /// **'Certificate download started.'**
  String get pub636a6aa2b5cd;

  /// No description provided for @pub3f38107b6b98.
  ///
  /// In en, this message translates to:
  /// **'Certificate save cancelled.'**
  String get pub3f38107b6b98;

  /// No description provided for @pub08d3525953a4.
  ///
  /// In en, this message translates to:
  /// **'The certificate could not be downloaded. Retry without approving again.'**
  String get pub08d3525953a4;

  /// No description provided for @pubfa9d1c89c889.
  ///
  /// In en, this message translates to:
  /// **'Approved by an Admin. New approvals publish approved public fields; private evidence stays private. This is not official heritage verification.'**
  String get pubfa9d1c89c889;

  /// No description provided for @pub94621de30906.
  ///
  /// In en, this message translates to:
  /// **'Approval publishes the title, category, description, historical context and pilot location, and queues a private certificate. Private evidence, personal details and Admin notes stay private. Approval is not official heritage verification.'**
  String get pub94621de30906;

  /// No description provided for @pub9f8fe0d0a5d1.
  ///
  /// In en, this message translates to:
  /// **'Approval publishes approved public fields and queues a private applicant certificate. Evidence and Admin notes remain private; official verification is not granted.'**
  String get pub9f8fe0d0a5d1;

  /// No description provided for @pub52bfa98ab255.
  ///
  /// In en, this message translates to:
  /// **'Approval publishes public fields, not private evidence or official verification.'**
  String get pub52bfa98ab255;

  /// No description provided for @pubf846ca04f055.
  ///
  /// In en, this message translates to:
  /// **'Citizen feedback is visible to the contributor. Internal notes remain private. Approval publishes only approved public fields and does not grant official heritage verification.'**
  String get pubf846ca04f055;

  /// No description provided for @pubdbd2e03de6b0.
  ///
  /// In en, this message translates to:
  /// **'Public status in record details'**
  String get pubdbd2e03de6b0;

  /// No description provided for @pub42254aa42f2e.
  ///
  /// In en, this message translates to:
  /// **'New approvals have a public snapshot. Record edits remain private until a separate publication decision. Editing does not verify heritage claims or publish private evidence.'**
  String get pub42254aa42f2e;

  /// No description provided for @pub8944be6a888d.
  ///
  /// In en, this message translates to:
  /// **'Apply area'**
  String get pub8944be6a888d;

  /// No description provided for @pub639fb4ddc009.
  ///
  /// In en, this message translates to:
  /// **'Approved certificates'**
  String get pub639fb4ddc009;

  /// No description provided for @puba0b00843fdd3.
  ///
  /// In en, this message translates to:
  /// **'Loading certificates…'**
  String get puba0b00843fdd3;

  /// No description provided for @pub5f8a2868a9cc.
  ///
  /// In en, this message translates to:
  /// **'No approval certificates are available for this account.'**
  String get pub5f8a2868a9cc;

  /// No description provided for @pubeba3d26d0433.
  ///
  /// In en, this message translates to:
  /// **'Approved certificates could not be loaded.'**
  String get pubeba3d26d0433;

  /// No description provided for @pub17af55a274b9.
  ///
  /// In en, this message translates to:
  /// **'Back to certificates'**
  String get pub17af55a274b9;

  /// No description provided for @pubbc41158f7775.
  ///
  /// In en, this message translates to:
  /// **'Open certificate'**
  String get pubbc41158f7775;

  /// No description provided for @pubb82bee9a5ad2.
  ///
  /// In en, this message translates to:
  /// **'This certificate could not be opened.'**
  String get pubb82bee9a5ad2;

  /// No description provided for @pubc51f18d96edb.
  ///
  /// In en, this message translates to:
  /// **'The certificate is being prepared.'**
  String get pubc51f18d96edb;

  /// No description provided for @pubbbfa773e5a63.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get pubbbfa773e5a63;

  /// No description provided for @pub9f5cd8a2e880.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get pub9f5cd8a2e880;

  /// No description provided for @pub406ed3e05a24.
  ///
  /// In en, this message translates to:
  /// **'Are you Bangladeshi?'**
  String get pub406ed3e05a24;

  /// No description provided for @pub48045d832b79.
  ///
  /// In en, this message translates to:
  /// **'Select Yes or No.'**
  String get pub48045d832b79;

  /// No description provided for @pub5397e0583f14.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get pub5397e0583f14;

  /// No description provided for @pub816c52fd2bdd.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get pub816c52fd2bdd;

  /// No description provided for @pub45e9a47255b6.
  ///
  /// In en, this message translates to:
  /// **'Explore pilot examples and community contributions from Sylhet.'**
  String get pub45e9a47255b6;

  /// No description provided for @pub413ed791aa5f.
  ///
  /// In en, this message translates to:
  /// **'Pilot example · Not officially verified'**
  String get pub413ed791aa5f;

  /// No description provided for @pubecc5a586a66e.
  ///
  /// In en, this message translates to:
  /// **'This record is an example from the Sylhet pilot.'**
  String get pubecc5a586a66e;

  /// No description provided for @registryEmptyHeading.
  ///
  /// In en, this message translates to:
  /// **'Start your heritage collection'**
  String get registryEmptyHeading;

  /// No description provided for @registryEmptyQuote.
  ///
  /// In en, this message translates to:
  /// **'“Bangladesh’s heritage lives in the places we protect, the traditions we share, and the stories we pass on.”'**
  String get registryEmptyQuote;

  /// No description provided for @registryEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Save a place, food, or tradition from Explore to find it here later.'**
  String get registryEmptyHint;

  /// No description provided for @polishLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get polishLanguage;

  /// No description provided for @polishEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get polishEnglish;

  /// No description provided for @polishBangla.
  ///
  /// In en, this message translates to:
  /// **'Bangla'**
  String get polishBangla;

  /// No description provided for @polishSiteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Heritage of Bangladesh'**
  String get polishSiteSubtitle;

  /// No description provided for @polishAllPilotRecords.
  ///
  /// In en, this message translates to:
  /// **'All published pilot record'**
  String get polishAllPilotRecords;

  /// No description provided for @polishTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get polishTitle;

  /// No description provided for @polishDraft.
  ///
  /// In en, this message translates to:
  /// **'Unverified Draft'**
  String get polishDraft;

  /// No description provided for @polishSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save Offline Draft'**
  String get polishSaveDraft;

  /// No description provided for @polishEnterEitherLanguage.
  ///
  /// In en, this message translates to:
  /// **'Can be entered in English or Bangla'**
  String get polishEnterEitherLanguage;

  /// No description provided for @polishWhoShared.
  ///
  /// In en, this message translates to:
  /// **'4. Who shared this with you?'**
  String get polishWhoShared;

  /// No description provided for @polishAddName.
  ///
  /// In en, this message translates to:
  /// **'Add their name'**
  String get polishAddName;

  /// No description provided for @polishPersonName.
  ///
  /// In en, this message translates to:
  /// **'Person’s name'**
  String get polishPersonName;

  /// No description provided for @polishOptionalAttribution.
  ///
  /// In en, this message translates to:
  /// **'If someone told you about this heritage, you can add their name.'**
  String get polishOptionalAttribution;

  /// No description provided for @polishWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Digital Heritage'**
  String get polishWelcome;

  /// No description provided for @polishWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get polishWelcomeBack;

  /// No description provided for @polishAccountIntro.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create an account to share your local heritage.'**
  String get polishAccountIntro;

  /// No description provided for @polishAccountSignedInIntro.
  ///
  /// In en, this message translates to:
  /// **'You can now manage your contributions and profile.'**
  String get polishAccountSignedInIntro;

  /// No description provided for @polishRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get polishRole;

  /// No description provided for @polishCitizenRole.
  ///
  /// In en, this message translates to:
  /// **'Citizen'**
  String get polishCitizenRole;

  /// No description provided for @polishAdminRole.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get polishAdminRole;

  /// No description provided for @polishSuperAdminRole.
  ///
  /// In en, this message translates to:
  /// **'Super Admin'**
  String get polishSuperAdminRole;

  /// No description provided for @polishWorkspaceAction.
  ///
  /// In en, this message translates to:
  /// **'Open workspace'**
  String get polishWorkspaceAction;

  /// No description provided for @polishChooseArea.
  ///
  /// In en, this message translates to:
  /// **'Choose area'**
  String get polishChooseArea;

  /// No description provided for @polishFirstSubmissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Start your first submission'**
  String get polishFirstSubmissionTitle;

  /// No description provided for @polishFirstSubmissionBody.
  ///
  /// In en, this message translates to:
  /// **'Add a place, food, or tradition to begin.'**
  String get polishFirstSubmissionBody;

  /// No description provided for @polishSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get polishSource;

  /// No description provided for @polishContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get polishContinue;

  /// No description provided for @polishSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get polishSignOut;

  /// No description provided for @polishVideoError.
  ///
  /// In en, this message translates to:
  /// **'Video playback is unavailable.'**
  String get polishVideoError;

  /// No description provided for @polishCreator.
  ///
  /// In en, this message translates to:
  /// **'Creator:'**
  String get polishCreator;

  /// No description provided for @polishProposed.
  ///
  /// In en, this message translates to:
  /// **'Proposed:'**
  String get polishProposed;

  /// No description provided for @polishReport.
  ///
  /// In en, this message translates to:
  /// **'Report Heritage'**
  String get polishReport;

  /// No description provided for @polishSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get polishSaved;

  /// No description provided for @heritageBearerHeading.
  ///
  /// In en, this message translates to:
  /// **'4. Heritage Bearer'**
  String get heritageBearerHeading;

  /// No description provided for @heritageBearerLabel.
  ///
  /// In en, this message translates to:
  /// **'Heritage Bearer'**
  String get heritageBearerLabel;

  /// No description provided for @addHeritageBearer.
  ///
  /// In en, this message translates to:
  /// **'Add a heritage bearer'**
  String get addHeritageBearer;

  /// No description provided for @heritageBearerHelp.
  ///
  /// In en, this message translates to:
  /// **'If someone shared this heritage with you, add their name and what they said.'**
  String get heritageBearerHelp;

  /// No description provided for @heritageBearerWords.
  ///
  /// In en, this message translates to:
  /// **'What they said (optional)'**
  String get heritageBearerWords;

  /// No description provided for @pilotUpazilaLabel.
  ///
  /// In en, this message translates to:
  /// **'Pilot Upazila'**
  String get pilotUpazilaLabel;

  /// No description provided for @pube6a8534b3c3a.
  ///
  /// In en, this message translates to:
  /// **'Around Jaintiapur stand large upright stones and stone slabs supported above the ground. These megalithic monuments are distinct from the nearby Rajbari ruins and Jainteshwari temple.'**
  String get pube6a8534b3c3a;

  /// No description provided for @pubd5ce06b554b5.
  ///
  /// In en, this message translates to:
  /// **'The remains of the Jainteshwari temple complex stand in Jaintiapur. Its enclosure wall has plaster reliefs depicting animals and winged figures.'**
  String get pubd5ce06b554b5;

  /// No description provided for @pub3baafec7354c.
  ///
  /// In en, this message translates to:
  /// **'Hazrat Shah Paran’s shrine and mosque stand on a hill in Khadimpara. The shrine is a place of devotion and pilgrimage in the Sylhet area.'**
  String get pub3baafec7354c;

  /// No description provided for @pube72090c81d72.
  ///
  /// In en, this message translates to:
  /// **'Several Khasi villages, known as punjis, are located around Jaflong in Gowainghat. Community-led visits introduce guests to village life and the local practice of growing betel leaves.'**
  String get pube72090c81d72;

  /// No description provided for @pub40b3a6bd10dc.
  ///
  /// In en, this message translates to:
  /// **'Tea shops in Sreemangal are known for serving tea in visible layers. A clear glass shows the different shades that give seven-colour tea its name.'**
  String get pub40b3a6bd10dc;

  /// No description provided for @pubc38d626c6349.
  ///
  /// In en, this message translates to:
  /// **'Chunga pitha is a winter preparation made by cooking sticky rice inside bamboo tubes over a fire. Cooks in Kulaura have used dhalu bamboo and local birun rice for it.'**
  String get pubc38d626c6349;

  /// No description provided for @pubbfa899f40c1a.
  ///
  /// In en, this message translates to:
  /// **'This strongly flavoured Sylheti mash uses hidol, a fermented fish preparation. Cooks season it with ingredients such as chilli and serve it as a side with rice.'**
  String get pubbfa899f40c1a;

  /// No description provided for @pub6ee209bb7d4c.
  ///
  /// In en, this message translates to:
  /// **'Hash-Bash pairs duck meat with tender bamboo shoots, known locally as korul. A documented version was served at a tea estate in Sreemangal.'**
  String get pub6ee209bb7d4c;

  /// No description provided for @pub00d2e073fe58.
  ///
  /// In en, this message translates to:
  /// **'Kurol is a local name for young bamboo shoots used as a vegetable. In Sreemangal, a documented use is cooking the shoots with duck in Hash-Bash.'**
  String get pub00d2e073fe58;

  /// No description provided for @pub1cd44f24dd88.
  ///
  /// In en, this message translates to:
  /// **'Thoikor tenga is a sour Sylheti fish curry. The local fruit called thoikor gives the light broth its tart flavour.'**
  String get pub1cd44f24dd88;

  /// No description provided for @pubf0e7bffb2352.
  ///
  /// In en, this message translates to:
  /// **'A Baul ganer asor brings singers and listeners together for live Baul songs. A documented Sylhet gathering took place beneath a banyan tree at Daldali Tea Garden near East Shahi Eidgah.'**
  String get pubf0e7bffb2352;

  /// No description provided for @pubaf5f2ffc5d4c.
  ///
  /// In en, this message translates to:
  /// **'Nizpat in Jaintiapur is associated with the former Jaintia kingdom and is home to a living Jaintia community. Local accounts connect the area’s history with traditions and community memories that continue today.'**
  String get pubaf5f2ffc5d4c;

  /// No description provided for @pub3fd2f58f3f2a.
  ///
  /// In en, this message translates to:
  /// **'Karam Utsab brings together several tea-garden communities in Sreemangal. At a documented gathering in Kakiyachhara, participants carried branches and baskets of grain, then joined in ritual, song, and dance.'**
  String get pub3fd2f58f3f2a;

  /// No description provided for @pub1cf2923c6ac7.
  ///
  /// In en, this message translates to:
  /// **'Overgrown arched gate at the Jainteshwari temple complex'**
  String get pub1cf2923c6ac7;

  /// No description provided for @pub60bfeaa47046.
  ///
  /// In en, this message translates to:
  /// **'Steps and a large tree at the Shah Paran shrine complex'**
  String get pub60bfeaa47046;

  /// No description provided for @pub6663b7cfde9f.
  ///
  /// In en, this message translates to:
  /// **'A path between houses in a Khasi village near Jaflong'**
  String get pub6663b7cfde9f;

  /// No description provided for @puba3c88e6f786c.
  ///
  /// In en, this message translates to:
  /// **'A glass of tea with distinct layers of colour'**
  String get puba3c88e6f786c;

  /// No description provided for @pubad59e8f13afb.
  ///
  /// In en, this message translates to:
  /// **'Bamboo tubes of sticky rice cooking over an open flame'**
  String get pubad59e8f13afb;

  /// No description provided for @pub38b65237f4c0.
  ///
  /// In en, this message translates to:
  /// **'Jainteshwari Bari'**
  String get pub38b65237f4c0;

  /// No description provided for @pubfbf7d1fd9130.
  ///
  /// In en, this message translates to:
  /// **'Hazrat Shah Paran Dargah'**
  String get pubfbf7d1fd9130;

  /// No description provided for @pub1eba6323ce76.
  ///
  /// In en, this message translates to:
  /// **'Jaflong Khasi Punji Area'**
  String get pub1eba6323ce76;

  /// No description provided for @pub463c5b0d4e50.
  ///
  /// In en, this message translates to:
  /// **'Seven-Colour Tea (7 Rong Cha)'**
  String get pub463c5b0d4e50;

  /// No description provided for @pub380939b0cea9.
  ///
  /// In en, this message translates to:
  /// **'Chunga Pitha'**
  String get pub380939b0cea9;

  /// No description provided for @pub2fe71b27be32.
  ///
  /// In en, this message translates to:
  /// **'Hidol Shira is a Sylheti Hutki Shira made with hidol hutki, a fermented dried fish. The fish gives this broth with vegetables or greens its distinctive flavour.'**
  String get pub2fe71b27be32;

  /// No description provided for @pub59ae25830c93.
  ///
  /// In en, this message translates to:
  /// **'Birun bhat is cooked sticky rice. One Sylheti family account describes serving it with thick milk and jaggery.'**
  String get pub59ae25830c93;

  /// No description provided for @pub26c29738763a.
  ///
  /// In en, this message translates to:
  /// **'Handesh is a sweet fried pitha made in Sylheti households for occasions such as Eid. Jaggery or sugar gives it its sweetness.'**
  String get pub26c29738763a;

  /// No description provided for @pub15958840390d.
  ///
  /// In en, this message translates to:
  /// **'Loading more records…'**
  String get pub15958840390d;

  /// No description provided for @pubf8ca24d8ab8f.
  ///
  /// In en, this message translates to:
  /// **'More records could not be loaded.'**
  String get pubf8ca24d8ab8f;

  /// No description provided for @pub033c76ab9aab.
  ///
  /// In en, this message translates to:
  /// **'Peeled bamboo shoots at a market in Kathmandu'**
  String get pub033c76ab9aab;

  /// No description provided for @pubae16062dbbd9.
  ///
  /// In en, this message translates to:
  /// **'Bash Kurol (Bamboo Shoots)'**
  String get pubae16062dbbd9;

  /// No description provided for @pub927bbf1edc3c.
  ///
  /// In en, this message translates to:
  /// **'King\'s tomb beside Dibir Haor in Jaintiapur'**
  String get pub927bbf1edc3c;

  /// No description provided for @pub6ce182831ed2.
  ///
  /// In en, this message translates to:
  /// **'Jaintia Historical and Cultural Identity'**
  String get pub6ce182831ed2;

  /// No description provided for @pub65cf1f94f206.
  ///
  /// In en, this message translates to:
  /// **'Cooked Birun Bhat with fried fish at a Sylheti breakfast'**
  String get pub65cf1f94f206;

  /// No description provided for @pub5ec6b4154c3a.
  ///
  /// In en, this message translates to:
  /// **'Birun Bhat'**
  String get pub5ec6b4154c3a;

  /// No description provided for @pub566fe20d3ca5.
  ///
  /// In en, this message translates to:
  /// **'Sylheti Handesh rice cakes on a plate'**
  String get pub566fe20d3ca5;

  /// No description provided for @pub9e5f688329f1.
  ///
  /// In en, this message translates to:
  /// **'Handesh'**
  String get pub9e5f688329f1;

  /// No description provided for @pub0d800fab88cc.
  ///
  /// In en, this message translates to:
  /// **'Hidol bhorta served over white rice'**
  String get pub0d800fab88cc;

  /// No description provided for @pubfb6406662ca3.
  ///
  /// In en, this message translates to:
  /// **'Hidol Bhorta'**
  String get pubfb6406662ca3;

  /// No description provided for @pub4e7afea6c768.
  ///
  /// In en, this message translates to:
  /// **'Duck cooked with bamboo shoots from a Jaflong restaurant'**
  String get pub4e7afea6c768;

  /// No description provided for @pub1c49d17ee8be.
  ///
  /// In en, this message translates to:
  /// **'Hash-Bash (Duck with Bamboo Shoots)'**
  String get pub1c49d17ee8be;

  /// No description provided for @pub565d4b86ddd5.
  ///
  /// In en, this message translates to:
  /// **'Small fish in thoikor curry with fresh thoikor beside the bowl'**
  String get pub565d4b86ddd5;

  /// No description provided for @pubaf24cf9c0e92.
  ///
  /// In en, this message translates to:
  /// **'Thoikor Tenga'**
  String get pubaf24cf9c0e92;

  /// No description provided for @pubcf39dab306ff.
  ///
  /// In en, this message translates to:
  /// **'Hidol shira with mixed vegetables and leafy greens'**
  String get pubcf39dab306ff;

  /// No description provided for @pub90a83e66843e.
  ///
  /// In en, this message translates to:
  /// **'Hidol Shira'**
  String get pub90a83e66843e;

  /// No description provided for @pubbe8d527adbe6.
  ///
  /// In en, this message translates to:
  /// **'Singer and musicians at the Baul gathering at Daldali Tea Garden'**
  String get pubbe8d527adbe6;

  /// No description provided for @pub7ef80302a7d6.
  ///
  /// In en, this message translates to:
  /// **'Baul Ganer Asor'**
  String get pub7ef80302a7d6;

  /// No description provided for @puba7b79c57ffc7.
  ///
  /// In en, this message translates to:
  /// **'Participants carry baskets at the Karam festival in Kakiyachhara, Sreemangal'**
  String get puba7b79c57ffc7;

  /// No description provided for @pub520bb6044f1e.
  ///
  /// In en, this message translates to:
  /// **'Karam Utsab'**
  String get pub520bb6044f1e;

  /// No description provided for @pubfad004894601.
  ///
  /// In en, this message translates to:
  /// **'Assigned areas could not be loaded.'**
  String get pubfad004894601;

  /// No description provided for @pubd2262dfa1e96.
  ///
  /// In en, this message translates to:
  /// **'Refresh assigned areas'**
  String get pubd2262dfa1e96;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask Heritage'**
  String get chatTitle;

  /// No description provided for @chatIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask about places, food, or traditions in the pilot catalog. Chat is available during scheduled demos.'**
  String get chatIntro;

  /// No description provided for @chatQuestion.
  ///
  /// In en, this message translates to:
  /// **'Ask a heritage question'**
  String get chatQuestion;

  /// No description provided for @chatTravelSuggestion.
  ///
  /// In en, this message translates to:
  /// **'I want to visit Sylhet. Suggest the best places.'**
  String get chatTravelSuggestion;

  /// No description provided for @chatUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Heritage chat is temporarily unavailable. You can still explore the catalog.'**
  String get chatUnavailable;

  /// No description provided for @chatSessionChanged.
  ///
  /// In en, this message translates to:
  /// **'Your session changed. Try asking again.'**
  String get chatSessionChanged;

  /// No description provided for @chatDenied.
  ///
  /// In en, this message translates to:
  /// **'Your account access could not be confirmed.'**
  String get chatDenied;

  /// No description provided for @chatBusy.
  ///
  /// In en, this message translates to:
  /// **'Heritage chat is busy. Try again shortly.'**
  String get chatBusy;

  /// No description provided for @chatRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get chatRetry;

  /// No description provided for @chatClear.
  ///
  /// In en, this message translates to:
  /// **'Clear conversation'**
  String get chatClear;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send question'**
  String get chatSend;

  /// No description provided for @chatSearching.
  ///
  /// In en, this message translates to:
  /// **'Checking the pilot catalog…'**
  String get chatSearching;

  /// No description provided for @chatSources.
  ///
  /// In en, this message translates to:
  /// **'Catalog sources'**
  String get chatSources;

  /// No description provided for @catalogRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered in the app'**
  String get catalogRegistered;

  /// No description provided for @chatSourceEnglish.
  ///
  /// In en, this message translates to:
  /// **'Source passage in English'**
  String get chatSourceEnglish;

  /// No description provided for @heritageMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Heritage Map'**
  String get heritageMapTitle;

  /// No description provided for @heritageMapIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a pin or a place from the list. Some pins mark the general area.'**
  String get heritageMapIntro;

  /// No description provided for @heritageMapApproximate.
  ///
  /// In en, this message translates to:
  /// **'Approximate location'**
  String get heritageMapApproximate;

  /// No description provided for @heritageMapNoPoint.
  ///
  /// In en, this message translates to:
  /// **'Map location unavailable'**
  String get heritageMapNoPoint;

  /// No description provided for @heritageMapList.
  ///
  /// In en, this message translates to:
  /// **'Places on the map'**
  String get heritageMapList;

  /// No description provided for @heritageMapEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no heritage places to show on the map yet.'**
  String get heritageMapEmpty;

  /// No description provided for @heritageMapPlacesError.
  ///
  /// In en, this message translates to:
  /// **'Heritage places could not be loaded. Check your connection and try again.'**
  String get heritageMapPlacesError;

  /// No description provided for @heritageMapTilesError.
  ///
  /// In en, this message translates to:
  /// **'Some map tiles could not load. You can still choose a place from the list.'**
  String get heritageMapTilesError;

  /// No description provided for @heritageMapViewPlace.
  ///
  /// In en, this message translates to:
  /// **'View on map'**
  String get heritageMapViewPlace;

  /// No description provided for @heritageMapOpenRecord.
  ///
  /// In en, this message translates to:
  /// **'Open record'**
  String get heritageMapOpenRecord;

  /// No description provided for @heritageMapZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get heritageMapZoomIn;

  /// No description provided for @heritageMapZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get heritageMapZoomOut;

  /// No description provided for @heritageMapFitAll.
  ///
  /// In en, this message translates to:
  /// **'Show all places'**
  String get heritageMapFitAll;

  /// No description provided for @heritageMapContributors.
  ///
  /// In en, this message translates to:
  /// **'contributors'**
  String get heritageMapContributors;

  /// No description provided for @heritageMapLinkError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the map link.'**
  String get heritageMapLinkError;

  /// No description provided for @heritageMapCluster.
  ///
  /// In en, this message translates to:
  /// **'Zoom to {count} nearby places'**
  String heritageMapCluster(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
