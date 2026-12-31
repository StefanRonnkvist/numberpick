import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// One badge pair: the anchor element and the image inside it.
class _BadgeElements {
  _BadgeElements(this.anchor, this.image);

  final web.HTMLElement anchor;
  final web.HTMLImageElement image;
}

/// The badge elements created for the store badges, keyed by store page URL.
final Map<String, _BadgeElements> _badges = <String, _BadgeElements>{};

/// Opens [url] in a new browser tab (noopener) on the web platform.
bool openStorePageOnWebImpl(String url) {
  web.window.open(url, '_blank', 'noopener');
  return true;
}

/// Turns the freshly created `<a>` host into a store badge:
/// `<a href="..." target="_self"><img src="..." width="..."/></a>`.
void initializeStoreBadgeElement(
  Object host,
  String url,
  String imageUrl,
  String alt,
  double width,
  double height,
) {
  final web.HTMLElement anchor = host as web.HTMLElement;
  anchor
    ..setAttribute('href', url)
    ..setAttribute('target', '_self')
    ..setAttribute(
      'style',
      'display: block; line-height: 0; width: ${width}px; height: ${height}px;',
    );
  final web.HTMLImageElement image = web.HTMLImageElement()
    ..src = imageUrl
    ..alt = alt;
  image.setAttribute('width', '${width.toInt()}');
  image.setAttribute(
    'style',
    'width: ${width}px; height: ${height}px; display: block; object-fit: contain;',
  );
  anchor.appendChild(image);
  _badges[url] = _BadgeElements(anchor, image);
}

/// Moves the badge's `<a>` element for [url] so it lines up with the Flutter
/// layout box of the badge at [globalOffset].
///
/// Flutter's platform-view slot keeps its own inline style and may sit at the
/// top-left of the view, so the translation is applied to the anchor itself,
/// relative to the slot's current position. The badge is also resized to the
/// layout box, which may be scaled down by a FittedBox on narrow phones.
void positionStoreBadgeElement(String url, Offset globalOffset, Size size) {
  final _BadgeElements? badge = _badges[url];
  if (badge == null || !badge.anchor.isConnected) {
    return;
  }
  // Each badge lives in its own platform-view slot; find the slot that
  // holds this anchor rather than assuming the first one on the page.
  final web.Element? slot = _findSlotForAnchor(badge.anchor);
  double slotLeft = 0;
  double slotTop = 0;
  if (slot != null) {
    final web.DOMRect rect = slot.getBoundingClientRect();
    // The anchor is translated from the slot's origin; subtract the slot's
    // own position so the anchor lands on the global offset.
    slotLeft = rect.left;
    slotTop = rect.top;
  }
  if (size.width > 0 && size.height > 0) {
    badge.anchor.style.width = '${size.width}px';
    badge.anchor.style.height = '${size.height}px';
    badge.image.style.width = '${size.width}px';
    badge.image.style.height = '${size.height}px';
  }
  badge.anchor.style.transform =
      'translate(${globalOffset.dx - slotLeft}px, ${globalOffset.dy - slotTop}px)';
}

/// Returns the platform-view slot element that hosts [anchor], or null.
web.Element? _findSlotForAnchor(web.Element anchor) {
  // Flutter wraps the anchor in <flt-platform-view slot="flt-pv-slot-N">
  // and renders it inside <flt-platform-view-slot><slot name="flt-pv-slot-N">
  // in the glass pane's shadow root. Match the slot by that name so each
  // badge uses its own slot origin.
  final String? slotName = anchor.parentElement?.getAttribute('slot');
  if (slotName == null) {
    return null;
  }
  final web.Element? pane = web.document.querySelector('flt-glass-pane');
  final web.ShadowRoot? root = pane?.shadowRoot;
  if (root == null) {
    return null;
  }
  final web.NodeList slotElements = root.querySelectorAll('slot');
  for (int i = 0; i < slotElements.length; i++) {
    final web.Element? slotElement = slotElements.item(i) as web.Element?;
    if (slotElement == null ||
        slotElement.getAttribute('name') != slotName) {
      continue;
    }
    // The flt-platform-view-slot wraps the <slot> element.
    return slotElement.parentElement ?? slotElement;
  }
  return null;
}