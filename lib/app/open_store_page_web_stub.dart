import 'package:flutter/widgets.dart';

bool openStorePageOnWebImpl(String url) => false;

/// Stub for non-web builds; there is no HTML anchor to configure.
void initializeStoreBadgeElement(
  Object host,
  String url,
  String imageUrl,
  String alt,
  double width,
  double height,
) {}

/// Stub for non-web builds; there is no platform-view slot to move.
void positionStoreBadgeElement(String url, Offset globalOffset, Size size) {}