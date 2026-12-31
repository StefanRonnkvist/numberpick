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

/// A web-only store badge that keeps its HTML anchor aligned with its Flutter
/// layout box.
///
/// The badge is a real HTML `<a href target="_self"><img></a>` embedded as a
/// platform view, so clicks hit an actual hyperlink instead of a Flutter
/// gesture. Flutter's platform-view slot may keep its native position at the
/// top-left of the view instead of following the app bar layout, so the badge
/// anchor's global offset is measured and applied on every frame.
class StoreBadge extends StatefulWidget {
  const StoreBadge({
    super.key,
    required this.url,
    required this.imageUrl,
    required this.alt,
    required this.width,
    required this.height,
  });

  /// Store page the badge hyperlink opens.
  final String url;

  /// Badge artwork shown inside the hyperlink.
  final String imageUrl;

  /// Accessible text for the badge image.
  final String alt;

  /// Badge width in logical pixels.
  final double width;

  /// Badge height in logical pixels.
  final double height;

  @override
  State<StoreBadge> createState() => _StoreBadgeState();
}

class _StoreBadgeState extends State<StoreBadge>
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
      positionStoreBadgeElement(widget.url, globalOffset, renderObject.size);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget badge = kIsWeb
        // The tag itself is the <a href target="_self"> anchor with the <img>
        // inserted by onElementCreated, so clicks hit a real hyperlink.
        ? HtmlElementView.fromTagName(
            tagName: 'a',
            onElementCreated: (Object host) {
              initializeStoreBadgeElement(
                host,
                widget.url,
                widget.imageUrl,
                widget.alt,
                widget.width,
                widget.height,
              );
            },
          )
        : const SizedBox.shrink();
    return SizedBox(
      key: _boxKey,
      width: widget.width,
      height: widget.height,
      child: badge,
    );
  }
}