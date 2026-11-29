import 'package:flutter/material.dart';

/// A presentation gate, not a route: it never replaces the requested URL.
/// No timer, splash route, locale change or artificial startup delay.
class AppStartup extends StatefulWidget {
  const AppStartup({required this.initialize, super.key});
  final Future<Widget> Function() initialize;
  @override
  State<AppStartup> createState() => _AppStartupState();
}

class _AppStartupState extends State<AppStartup> {
  late Future<Widget> _ready;
  @override
  void initState() {
    super.initState();
    _ready = Future.sync(widget.initialize);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Widget>(
    future: _ready,
    builder: (context, snapshot) {
      if (snapshot.hasData) return snapshot.data!;
      return Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery.fromView(
          view: View.of(context),
          child: Theme(
            data: ThemeData(
              useMaterial3: true,
              fontFamily: 'PlusJakartaSans',
              fontFamilyFallback: const ['NotoSerifBengali'],
            ),
            child: Material(
              color: const Color(0xFFF8F7F2),
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/heritage-logo.png',
                          width: 96,
                          height: 96,
                          key: const Key('startup-logo'),
                          semanticLabel:
                              'Digital Heritage Ecosystem / বাংলাদেশের ঐতিহ্য',
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Digital Heritage Ecosystem',
                          textAlign: TextAlign.center,
                        ),
                        const Text(
                          'বাংলাদেশের ঐতিহ্য',
                          textAlign: TextAlign.center,
                        ),
                        if (snapshot.hasError) ...[
                          const SizedBox(height: 20),
                          const Text(
                            'The app could not start. Please retry.\nঅ্যাপ চালু করা যায়নি। আবার চেষ্টা করুন।',
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            key: const Key('startup-retry'),
                            onPressed: () => setState(() {
                              _ready = Future.sync(widget.initialize);
                            }),
                            child: const Text('Retry / আবার চেষ্টা করুন'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
