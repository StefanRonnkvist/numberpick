import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'open_store_page_web_stub.dart'
    if (dart.library.js_interop) 'open_store_page_web.dart';

/// Opens [url] in a new browser tab when the app runs as a web build.
///
/// Other platforms do nothing and return `false`; the link is only shown on
/// the web version.
bool openStorePageOnWeb(String url) {
  if (!kIsWeb) {
    return false;
  }
  return openStorePageOnWebImpl(url);
}

/// The interactive Microsoft Store app badge, or a blank placeholder when not
/// running on the web.
Widget buildMicrosoftStoreBadge() {
  if (!kIsWeb) {
    return const SizedBox.shrink();
  }
  // The tag itself is the <a href target="_self"> anchor with the <img>
  // inserted by onElementCreated, so clicks hit a real hyperlink.
  return HtmlElementView.fromTagName(
    tagName: 'a',
    onElementCreated: (Object host) {
      initializeMicrosoftStoreBadgeElement(host);
    },
  );
}

/// A web-only Microsoft Store app badge that keeps its HTML anchor aligned
/// with its Flutter layout box.
///
/// Flutter's platform-view slot for this badge may keep its native position at
/// the top-left of the view instead of following the tab bar layout, so the
/// badge anchor's global offset is measured and applied on every frame.
class MicrosoftStoreBadge extends StatefulWidget {
  const MicrosoftStoreBadge({super.key});

  @override
  State<MicrosoftStoreBadge> createState() => _MicrosoftStoreBadgeState();
}

class _MicrosoftStoreBadgeState extends State<MicrosoftStoreBadge>
    with SingleTickerProviderStateMixin {
  final GlobalKey _boxKey = GlobalKey();
  Ticker? _ticker;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      // The platform-view slot can be reset by Flutter whenever it
      // recomposites, so re-apply the badge position on every frame.
      _ticker = createTicker((Duration _) => _positionBadge())..start();
      WidgetsBinding.instance.addPostFrameCallback((_) => _positionBadge());
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  void _positionBadge() {
    if (!mounted) {
      return;
    }
    final RenderObject? renderObject = _boxKey.currentContext
        ?.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      final Offset globalOffset = renderObject.localToGlobal(Offset.zero);
      positionMicrosoftStoreBadgeElement(globalOffset, renderObject.size);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: _boxKey,
      width: 200,
      height: 72,
      child: buildMicrosoftStoreBadge(),
    );
  }
}
