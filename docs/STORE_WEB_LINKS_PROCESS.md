# Process: web links for the Microsoft Store and Google Play store pages

Use this as a task prompt / checklist for CodeGPT when the web build needs the
Microsoft Store and Google Play links (or when they are missing, broken, or
have to be updated). The goal is that the web build shows two real HTML
hyperlinks — one to the Microsoft Store listing, one to the Google Play listing
— that open the store page in the same browser tab and stop any Flutter
gesture from firing.

## Inputs (get these first)

1. **Microsoft Store product id** for the Windows build (e.g. `9MZBPV125NR7`).
   The URL is `https://apps.microsoft.com/detail/<productId>`.
2. **Android application id / package name** for the Google Play build. It lives
   in `lib/app/app_metadata.dart` as `appPackageName`
   (currently `com.stefanronnkvist.paid.numberpick`). The URL is
   `https://play.google.com/store/apps/details?id=<appPackageName>`.
3. **Badge artwork URLs** (official badge images):
   - Microsoft: `https://get.microsoft.com/images/en-us%20dark.svg`
   - Google Play: `https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png`
4. The store page must be **already published** — if the listing does not exist
   yet, the badge still links to the future URL, but flag that to the user.

## Files involved (read these before editing)

| File | Role |
| --- | --- |
| `lib/app/app_tab_scaffold.dart` | Holds the URL/badge constants (`microsoftStoreUrl`, `microsoftStoreBadgeImageUrl`, `googlePlayStoreUrl`, `googlePlayStoreBadgeImageUrl`, aspect ratios) and places the badges in the phone tab-bar row (`buildPhoneAppBar`, phone layout) and at the right end of the wide AppBar (`buildWideAppBar`, tablet/desktop layout). |
| `lib/app/store_page_link.dart` | `StoreBadge` widget: a Flutter `SizedBox` wrapping an `HtmlElementView.fromTagName(tagName: 'a')` platform view, plus its layout/positioning state. |
| `lib/app/open_store_page_web.dart` | Web implementation: turns the `<a>` host into `<a href="..." target="_self"><img .../></a>`, and repositions it each frame so it lines up with the Flutter layout box. |
| `lib/app/open_store_page_web_stub.dart` | No-op stub for non-web builds (so the app still compiles on Android/iOS/Windows). |
| `lib/app/app_metadata.dart` | `appPackageName` used to build the Google Play URL. |
| `test/app_shell_test.dart` | Assertions that `microsoftStoreUrl` and `googlePlayStoreUrl` point at the right pages. |
| `README.md` | Documents the web-only badges in the Help/Privacy paragraph. |

## What the links are, by target

- **Microsoft Store:** `https://apps.microsoft.com/detail/9MZBPV125NR7` — update
  the product id in `microsoftStoreUrl` if a different listing is used. The URL
  must stay the plain detail URL (no `?cid=` / campaign query) so it matches the
  store page.
- **Google Play:** `https://play.google.com/store/apps/details?id=com.stefanronnkvist.paid.numberpick`
  — built from the `appPackageName` constant so it stays in sync with the
  Android app id. If `appPackageName` changes, the link follows automatically.
  Do not hard-code the package id in the URL constant.

## Required behaviour (acceptance criteria)

1. **Only on the web build.** The badges appear only when `kIsWeb` is true
   (in `buildPhoneAppBar` and `buildWideAppBar`). Non-web builds keep the
   previous layout (`tabBar` / `null` actions) and must still compile via the
   stub file.
2. **Real hyperlinks.** Each badge is an actual HTML anchor
   (`<a href="..." target="_self"><img .../></a>`) embedded via an
   `HtmlElementView.fromTagName('a')` platform view. Do **not** replace it with
   a Flutter `InkWell`/`GestureDetector` or `url_launcher`; the requirement is
   that the browser itself handles the click and the link is a real hyperlink
   (so right-click / copy link / middle-click work).
3. **Same browser tab.** `target="_self"`, not `_blank`. The page navigates to
   the store page in the same tab. No JavaScript `window.open` on tap.
4. **Never changes the selected tab.** The badge sits outside the `TabBar`
   widget (e.g. in a `Row` next to `Expanded(child: tabBar)`), so clicking it
   does not select a Flutter tab or call `TabController`.
5. **Layout.** Phone: badges share one fixed-width slot at the end of the tab
   bar row (currently `SizedBox(width: 170, height: 72)` wrapped in
   `FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight)`) so
   tab labels keep their room on narrow phones. Wide: badges sit in
   `AppBar.actions` at the right end (`Padding(right: 8)` + `Row`, width 150
   each) with an 8 px gap. Aspect ratios are
   `microsoftStoreBadgeAspectRatio = 161 / 44` and
   `googlePlayStoreBadgeAspectRatio = 646 / 250`.
6. **Anchor alignment.** Flutter's platform-view slot may snap the anchor to
   the top-left of the view, so `StoreBadge` measures its `RenderBox` global
   offset each frame (a `Ticker` scheduled in `initState` plus a post-frame
   callback) and `positionStoreBadgeElement` applies a `translate` to the anchor
   relative to the platform-view slot, and resizes anchor + image to the layout
   box. Keep this logic; a plain platform view will misplace/mis-size the badge
   on phones when the `FittedBox` scales it down.
7. **Non-web safety.** `openStorePageOnWeb` returns `false` when `!kIsWeb`;
   the stub provides no-op `initializeStoreBadgeElement` /
   `positionStoreBadgeElement`. The conditional import
   (`if (dart.library.js_interop) 'open_store_page_web.dart'`) must stay.
8. **Tests.** `test/app_shell_test.dart` must keep passing:
   - `microsoftStoreUrl == 'https://apps.microsoft.com/detail/9MZBPV125NR7'`
   - `googlePlayStoreUrl == 'https://play.google.com/store/apps/details?id=$appPackageName'`
   - `googlePlayStoreUrl` contains `id=com.stefanronnkvist.paid.numberpick`.
   If the store URL/id changes, update these assertions in the same change.

## Step-by-step process for CodeGPT

1. Read the files in the table above to confirm the current state (constants,
   badge placement, web/stub implementations, tests).
2. Confirm the inputs in section 1 with the user or from the repo/metadata
   (Microsoft product id, `appPackageName`). Do not invent a product id — if it
   is unknown, ask or leave the existing constant and tell the user what to
   supply.
3. Update the URL constants in `lib/app/app_tab_scaffold.dart`:
   - `microsoftStoreUrl` → `https://apps.microsoft.com/detail/<productId>`
   - `googlePlayStoreUrl` → `'https://play.google.com/store/apps/details?id=$appPackageName'`
   Keep badge image URLs and aspect ratios as they are unless the artwork
   changes.
4. Confirm the badge placement: phone tab-bar row (`buildPhoneAppBar`, `kIsWeb`
   branch, `Row` + `Expanded(tabBar)` + fixed-width `FittedBox` slot) and wide
   AppBar (`buildWideAppBar`, `kIsWeb` branch in `actions`). Keep both.
5. Confirm the web anchor building and positioning in
   `lib/app/open_store_page_web.dart` and the stub in
   `lib/app/open_store_page_web_stub.dart`. If the badge widget or platform
   view API changes, keep the `StoreBadge` contract (url, imageUrl, alt, width,
   height) and the per-frame positioning.
6. Update `test/app_shell_test.dart` assertions (and any new widget test that
   checks `kIsWeb` placement) to match the new URLs/ids.
7. Update `README.md` (and `lib/app/help_tab.dart` only if the wording about
   badge images/loading changes) to describe the links accurately.
8. Run verification: `flutter analyze`, `flutter test test/app_shell_test.dart`,
   then build the web target (`flutter build web`) and, ideally, run it in a
   browser — click each badge and confirm it opens the respective store page in
   the same tab and the selected tab does not change.

## Do not

- Do not hard-code the Google Play package id inside the URL constant.
- Do not switch the badges to `url_launcher`, `InkWell`, or `_blank`.
- Do not show the badges on non-web builds.
- Do not remove the per-frame anchor alignment or the non-web stub.