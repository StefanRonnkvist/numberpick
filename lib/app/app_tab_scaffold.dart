import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'package:numberpick/app/app_metadata.dart';
import 'package:numberpick/app/privacy_policy_tab.dart';
import 'package:numberpick/app/store_page_link.dart';

/// Microsoft Store page for the Windows build, used by the web tab bar link.
const String microsoftStoreUrl =
    'https://apps.microsoft.com/detail/9MZBPV125NR7';

/// Microsoft Store badge artwork.
const String microsoftStoreBadgeImageUrl =
    'https://get.microsoft.com/images/en-us%20dark.svg';

/// Google Play page for the Android build, used by the web tab bar link.
const String googlePlayStoreUrl =
    'https://play.google.com/store/apps/details?id=$appPackageName';

/// Google Play badge artwork. The generic PNG has built-in padding, so it is
/// drawn slightly wider than tall to show the badge face at a matching size.
const String googlePlayStoreBadgeImageUrl =
    'https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png';

/// Microsoft Store badge aspect ratio (161x44 artwork).
const double microsoftStoreBadgeAspectRatio = 161 / 44;

/// Google Play badge aspect ratio (646x250 artwork, including padding).
const double googlePlayStoreBadgeAspectRatio = 646 / 250;

/// A [Tab] label that shrinks its text to fit narrow widths rather than clipping.
class ShrinkingTabContent extends StatelessWidget {
  const ShrinkingTabContent({
    super.key,
    required this.text,
    required this.icon,
  });

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    // Matches the 72px icon-and-text tab height used by Flutter's TabBar.
    return SizedBox(
      height: 72,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24),
          const SizedBox(height: 2),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(text, maxLines: 1, softWrap: false),
            ),
          ),
        ],
      ),
    );
  }
}

/// One top-level navigation entry shared by the phone TabBar and the
/// tablet/desktop NavigationRail.
///
/// Items with an [index] switch to a tab; an item with no [index] is an
/// action (the Privacy Policy button) and opens the policy page instead.
class AppTabItem {
  const AppTabItem({required this.icon, required this.label, this.index});

  final IconData icon;
  final String label;
  final int? index;
}

/// Top-level sections, in tab order, followed by the Privacy Policy action.
const List<AppTabItem> appTabItems = <AppTabItem>[
  AppTabItem(icon: Icons.sports_esports_outlined, label: 'Game', index: 0),
  AppTabItem(icon: Icons.settings_outlined, label: 'Setting', index: 1),
  AppTabItem(icon: Icons.help_outline, label: 'Help', index: 2),
  AppTabItem(icon: Icons.info_outline, label: 'Information', index: 3),
  AppTabItem(icon: Icons.privacy_tip_outlined, label: 'Privacy Policy'),
];

/// Builds the phone-layout AppBar: title, Privacy Policy action, and the
/// tab bar driven by [controller].
///
/// On the web build, the tab bar row ends with Microsoft Store and Google Play
/// app badges that link to the store pages.
AppBar buildPhoneAppBar({
  required TabController controller,
  required VoidCallback onPrivacyPolicyPressed,
}) {
  final TabBar tabBar = TabBar(
    controller: controller,
    // Four icon-and-label tabs do not fit on phone widths, so let each
    // label shrink instead of being clipped by its tab.
    labelPadding: const EdgeInsets.symmetric(horizontal: 2),
    tabs: [
      for (final AppTabItem item in appTabItems)
        if (item.index != null)
          Tab(
            child: ShrinkingTabContent(text: item.label, icon: item.icon),
          ),
    ],
  );
  return AppBar(
    backgroundColor: const Color(0xFF1A1F29),
    foregroundColor: Colors.white,
    title: const Text('Number Pick'),
    actions: [
      IconButton(
        tooltip: 'Privacy Policy',
        icon: const Icon(Icons.privacy_tip_outlined),
        onPressed: onPrivacyPolicyPressed,
      ),
    ],
    bottom: kIsWeb
        ? PreferredSize(
            preferredSize: tabBar.preferredSize,
            child: Row(
              children: [
                Expanded(child: tabBar),
                // Real HTML <a href target="_self"><img .../></a> platform
                // views, so they are actual hyperlinks. Both badges share one
                // fixed-width slot and scale down together on narrow phones so
                // the tab labels keep their room.
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: SizedBox(
                    width: 170,
                    height: 72,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StoreBadge(
                            url: microsoftStoreUrl,
                            imageUrl: microsoftStoreBadgeImageUrl,
                            alt: 'Get it from Microsoft',
                            width: 80,
                            height: 80 / microsoftStoreBadgeAspectRatio,
                          ),
                          SizedBox(width: 6),
                          StoreBadge(
                            url: googlePlayStoreUrl,
                            imageUrl: googlePlayStoreBadgeImageUrl,
                            alt: 'Get it on Google Play',
                            width: 80,
                            height: 80 / googlePlayStoreBadgeAspectRatio,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        : tabBar,
  );
}

/// Builds the tablet/desktop shared AppBar.
///
/// On the web build, the right end of the AppBar holds the Microsoft Store and
/// Google Play app badges that link to the store pages.
AppBar buildWideAppBar() {
  return AppBar(
    backgroundColor: const Color(0xFF1A1F29),
    foregroundColor: Colors.white,
    title: const Text('Number Pick'),
    actions: kIsWeb
        ? const [
            Padding(
              padding: EdgeInsets.only(right: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StoreBadge(
                    url: microsoftStoreUrl,
                    imageUrl: microsoftStoreBadgeImageUrl,
                    alt: 'Get it from Microsoft',
                    width: 150,
                    height: 150 / microsoftStoreBadgeAspectRatio,
                  ),
                  SizedBox(width: 8),
                  StoreBadge(
                    url: googlePlayStoreUrl,
                    imageUrl: googlePlayStoreBadgeImageUrl,
                    alt: 'Get it on Google Play',
                    width: 150,
                    height: 150 / googlePlayStoreBadgeAspectRatio,
                  ),
                ],
              ),
            ),
          ]
        : null,
  );
}

/// Builds the tablet/desktop NavigationRail from [appTabItems].
///
/// Tapping the Privacy Policy item (no index) calls [onPrivacyPolicyPressed]
/// instead of changing the selected tab.
NavigationRail buildNavigationRail({
  required int selectedIndex,
  required VoidCallback onPrivacyPolicyPressed,
  required ValueChanged<int> onTabSelected,
}) {
  return NavigationRail(
        backgroundColor: const Color(0xFF1A1F29),
        selectedIndex: selectedIndex,
        onDestinationSelected: (int index) {
          final AppTabItem item = appTabItems[index];
          if (item.index == null) {
            onPrivacyPolicyPressed();
            return;
          }
          onTabSelected(item.index!);
        },
        labelType: NavigationRailLabelType.all,
        destinations: [
          for (final AppTabItem item in appTabItems)
            NavigationRailDestination(
              icon: Icon(item.icon),
              label: Text(item.label),
            ),
        ],
      );
}

/// Opens the privacy policy using the given context's Navigator.
void openPrivacyPolicy(BuildContext context) => showPrivacyPolicy(context);
