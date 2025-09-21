import 'package:flutter/material.dart';

/// Drop-in Scaffold wrapper that reserves a bottom ad area.
/// Swap [ad] for a real ad widget later (e.g., GoogleMobileAds BannerAd).
class AppScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final FloatingActionButton? floatingActionButton;

  /// Show/hide the ad area (e.g., hide for Premium users)
  final bool showAd;

  /// Height of the ad area
  final double adHeight;

  /// The widget to render in the ad slot (placeholder by default)
  final Widget? ad;

  /// If true, adds bottom padding to [body] equal to [adHeight]
  /// so scrollables aren’t obscured by the ad.
  final bool padBodyForAd;

  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.showAd = true,
    this.adHeight = 60,
    this.ad,
    this.padBodyForAd = true,
  });

  @override
  Widget build(BuildContext context) {
    final paddedBody = padBodyForAd && showAd
        ? Padding(
            padding: EdgeInsets.only(bottom: adHeight),
            child: body,
          )
        : body;

    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: paddedBody,
      // body: SafeArea(
      //   // keep bottom false so the ad can hug the bottom edge on iOS
      //   bottom: false,
      //   child: paddedBody,
      // ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: showAd
          
          ? SizedBox(
              height: adHeight + MediaQuery.of(context).padding.bottom, // handle iOS home indicator
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _AdBannerPlaceholder(height: adHeight),
                  // Spacer for safe-area bottom inset
                  SizedBox(height: MediaQuery.of(context).padding.bottom),
                ],
              ),
            )
          : null,
    );
  }
}

/// Simple placeholder banner. Replace with a real ad widget later.
class _AdBannerPlaceholder extends StatelessWidget {
  final double height;
  const _AdBannerPlaceholder({required this.height});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.orange,
        border: Border(top: BorderSide(color: scheme.outlineVariant, width: 0.5)),
      ),
      child: Text(
        'Ad Placeholder – Upgrade to Premium Plan!',
        style: TextStyle(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
