import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// The anchor element created for the Microsoft Store app badge.
web.Element? _badgeAnchor;

/// Opens [url] in a new browser tab (noopener) on the web platform.
bool openStorePageOnWebImpl(String url) {
  web.window.open(url, '_blank', 'noopener');
  return true;
}

/// Turns the freshly created `<a>` host into the Microsoft Store app badge:
/// `<a href="..." target="_self"><img src="..." width="200"/></a>`.
void initializeMicrosoftStoreBadgeElement(Object host) {
  final web.Element anchor = host as web.Element;
  _badgeAnchor = anchor;
  anchor
    ..setAttribute(
      'href',
      'https://get.microsoft.com/installer/download/9MZBPV125NR7?referrer=appbadge',
    )
    ..setAttribute('target', '_self')
    ..setAttribute(
      'style',
      'display: block; line-height: 0; width: 200px; height: auto;',
    );
  final web.HTMLImageElement image = web.HTMLImageElement()
    ..src = 'https://get.microsoft.com/images/en-us%20dark.svg'
    ..alt = 'Get it from Microsoft';
  image.setAttribute('width', '200');
  image.setAttribute('style', 'width: 200px; height: auto; display: block;');
  anchor.appendChild(image);
}

/// Moves the badge's `<a>` element so it lines up with the Flutter layout box
/// of the badge at [globalOffset].
///
/// Flutter's platform-view slot keeps its own inline style and may sit at the
/// top-left of the view, so the translation is applied to the anchor itself,
/// relative to the slot's current position.
void positionMicrosoftStoreBadgeElement(Offset globalOffset, Size size) {
  final web.Element? anchor = _badgeAnchor;
  if (anchor == null || !anchor.isConnected) {
    return;
  }
  final web.Element? slot = web.document
      .querySelector('flt-glass-pane')
      ?.shadowRoot
      ?.querySelector('flt-platform-view-slot');
  final web.HTMLElement anchorElement = anchor as web.HTMLElement;
  double slotLeft = 0;
  double slotTop = 0;
  if (slot != null) {
    final web.DOMRect rect = slot.getBoundingClientRect();
    // The anchor is translated from the slot's origin; subtract the slot's
    // own position so the anchor lands on the global offset.
    slotLeft = rect.left;
    slotTop = rect.top;
  }
  anchorElement.style.transform =
      'translate(${globalOffset.dx - slotLeft}px, ${globalOffset.dy - slotTop}px)';
}
