import '../../l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/heritage_theme.dart';
import '../../data/models.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';

class ImageCreditsScreen extends StatelessWidget {
  const ImageCreditsScreen({super.key});

  @override
  Widget build(BuildContext context) => CatalogGate(
    builder: (context, catalog) {
      final images = catalog.images.values.toList(growable: false);
      return Scaffold(
        backgroundColor: Color(0xFFF2F4F1),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              MediaQuery.sizeOf(context).width >= smBreakpoint ? 24 : 16,
              MediaQuery.sizeOf(context).width >= smBreakpoint ? 48 : 32,
              MediaQuery.sizeOf(context).width >= smBreakpoint ? 24 : 16,
              32,
            ),
            child: WithMediaFooter(
              child: ContentWidth(
                maxWidth: 896,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () =>
                            context.canPop() ? context.pop() : context.go('/'),
                        icon: ReferenceIcon('arrow-left', size: 18),
                        label: HeritageText(
                          'Back to Explore',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: context.heritage.heritage,
                          minimumSize: Size(44, 44),
                          padding: EdgeInsets.symmetric(horizontal: 12),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.all(
                        MediaQuery.sizeOf(context).width >= smBreakpoint
                            ? 36
                            : 24,
                      ),
                      decoration: BoxDecoration(
                        color: context.heritage.heritage,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Color(0x261B4332),
                            blurRadius: 40,
                            offset: Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          HeritageText(
                            'Media provenance register',
                            style: context.mono.copyWith(
                              color: Color(0xFFF09A77),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.4,
                            ),
                          ),
                          SizedBox(height: 8),
                          HeritageText(
                            'Image Credits & Rights',
                            style: context.serif.copyWith(
                              color: Colors.white,
                              fontSize:
                                  MediaQuery.sizeOf(context).width >=
                                      smBreakpoint
                                  ? 36
                                  : 30,
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 12),
                          HeritageText(
                            'Every documentary photograph used by this prototype is stored locally. Its original source, creator, license status, and delivery changes are recorded below.',
                            style: TextStyle(
                              color: Color(0xFFE4EFE8),
                              fontSize: 14,
                              height: 1.65,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Color(0xFFFFF1EC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Color(0xFFEFB19F)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          HeritageText(
                            'Prototype media—rights review pending',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF6F2818),
                            ),
                          ),
                          SizedBox(height: 4),
                          HeritageText(
                            '${images.where((image) => image.rightsStatus == RightsStatus.prototypeOnly).length} ${localize(context, 'editorial images are included only in this private prototype. They must be licensed or replaced before a public production release.')}',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.65,
                              color: Color(0xFF6F2818),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 26),
                    HeritageText(
                      'Source register',
                      style: context.serif.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 680 ? 2 : 1;
                        final width =
                            (constraints.maxWidth - (columns - 1) * 16) /
                            columns;
                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: images
                              .map(
                                (image) => SizedBox(
                                  width: width,
                                  child: _CreditCard(image),
                                ),
                              )
                              .toList(growable: false),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _CreditCard extends StatelessWidget {
  const _CreditCard(this.image);
  final HeritageImage image;

  @override
  Widget build(BuildContext context) {
    final prototype = image.rightsStatus == RightsStatus.prototypeOnly;
    return SurfaceCard(
      radius: 22,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              height: 192,
              child: ColoredBox(
                color: Color(0xFFE8ECE9),
                child: HeritageAssetImage(image: image, fit: BoxFit.cover),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            HeritageText(
                              image.id.toUpperCase(),
                              style: context.mono.copyWith(
                                fontSize: 9,
                                color: Color(0xFF7B847E),
                                letterSpacing: 1,
                              ),
                            ),
                            SizedBox(height: 6),
                            HeritageText(
                              image.alt,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: prototype
                              ? Color(0xFFFFE1D8)
                              : Color(0xFFE2F5E9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: HeritageText(
                          prototype ? 'PROTOTYPE-ONLY' : 'CLEARED',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: .4,
                            color: prototype
                                ? Color(0xFF9D321B)
                                : Color(0xFF17633B),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  _Meta(label: 'Creator', value: image.creator),
                  _Meta(label: 'License', value: image.licenseName),
                  _Meta(label: 'Local changes', value: image.modifications),
                  SizedBox(height: 10),
                  if (image.sourceUrl != null)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        OutlinedButton.icon(
                          onPressed: () => _open(context, image.sourceUrl!),
                          icon: ReferenceIcon('arrow-right', size: 15),
                          label: HeritageText(
                            'Open original source ↗',
                            style: TextStyle(fontSize: 12),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: Size(44, 44),
                            foregroundColor: context.heritage.heritage,
                            side: BorderSide(color: Color(0xFFD8DFDA)),
                          ),
                        ),
                        if (image.licenseUrl != null)
                          OutlinedButton(
                            onPressed: () => _open(context, image.licenseUrl!),
                            style: OutlinedButton.styleFrom(
                              minimumSize: Size(44, 44),
                              foregroundColor: context.heritage.heritage,
                              side: BorderSide(color: Color(0xFFD8DFDA)),
                            ),
                            child: HeritageText(
                              'License',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                      ],
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Color(0xFFFFF7F4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Color(0xFFEFD1C7)),
                      ),
                      child: HeritageText(
                        'User-supplied file; original source not provided.',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.45,
                          color: Color(0xFF7D3B2C),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, String url) async {
    await openReferenceLink(context, url);
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 7),
    child: Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(
            text: '${localize(context, label)}\n',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF4B554F),
            ),
          ),
          TextSpan(text: localize(context, value)),
        ],
      ),
      style: TextStyle(fontSize: 12, height: 1.55),
    ),
  );
}
