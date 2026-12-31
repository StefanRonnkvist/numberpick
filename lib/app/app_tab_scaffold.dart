import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'package:numberpick/app/privacy_policy_tab.dart';
import 'package:numberpick/app/store_page_link.dart';

/// Microsoft Store page for the Windows build, used by the web tab bar link.
const String microsoftStoreUrl =
    'https://apps.microsoft.com/detail/9MZBPV125NR7';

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
/// On the web build, the tab bar row ends with a Microsoft Store app badge
/// that links to the store installer page.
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
                // Real HTML <a href target="_self"><img width="200"/></a>
                // embedded as a platform view, so it is an actual hyperlink.
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: const MicrosoftStoreBadge(),
                ),
              ],
            ),
          )
        : tabBar,
  );
}

/// Builds the tablet/desktop shared AppBar.
///
/// On the web build, the right end of the AppBar holds the Microsoft Store app
/// badge that links to the store installer page.
AppBar buildWideAppBar() {
  return AppBar(
    backgroundColor: const Color(0xFF1A1F29),
    foregroundColor: Colors.white,
    title: const Text('Number Pick'),
    actions: kIsWeb
        ? const [
            Padding(
              padding: EdgeInsets.only(right: 8),
              child: MicrosoftStoreBadge(),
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
