import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'ios_pwa_state.dart';

IosPwaState detectIosPwaState() {
  try {
    if (_isStandalone()) {
      return IosPwaState.installedStandalone;
    }

    final navigator = web.window.navigator;
    final userAgent = navigator.userAgent.toLowerCase();
    final browserIdentity = [
      navigator.userAgent,
      navigator.appVersion,
      navigator.vendor,
    ].join(' ').toLowerCase();
    final platform = navigator.platform.toLowerCase();
    final isAppleMobile = _isAppleMobileDevice(
      userAgent: userAgent,
      platform: platform,
      maxTouchPoints: navigator.maxTouchPoints,
    );

    if (!isAppleMobile) {
      return IosPwaState.unsupported;
    }

    if (_isKnownInAppBrowser(browserIdentity)) {
      return IosPwaState.inAppBrowser;
    }

    return _isSafari(userAgent)
        ? IosPwaState.safariBrowser
        : IosPwaState.unsupported;
  } catch (_) {
    return IosPwaState.unsupported;
  }
}

String? currentPageUrl() {
  try {
    final url = web.window.location.href.trim();
    return url.isEmpty ? null : url;
  } catch (_) {
    return null;
  }
}

bool _isStandalone() {
  final displayModeStandalone =
      web.window.matchMedia('(display-mode: standalone)').matches;
  if (displayModeStandalone) return true;

  try {
    final value =
        web.window.navigator.getProperty<JSAny?>('standalone'.toJS)?.dartify();
    return value == true;
  } catch (_) {
    return false;
  }
}

bool _isAppleMobileDevice({
  required String userAgent,
  required String platform,
  required int maxTouchPoints,
}) {
  final reportsAsIos = userAgent.contains('iphone') ||
      userAgent.contains('ipad') ||
      userAgent.contains('ipod');
  final isDesktopModeIpad =
      (platform == 'macintel' || userAgent.contains('macintosh')) &&
          maxTouchPoints > 1;
  return reportsAsIos || isDesktopModeIpad;
}

bool _isKnownInAppBrowser(String userAgent) {
  const markers = <String>[
    'instagram',
    'whatsapp',
    'fb_iab',
    'fban/',
    'fbav/',
    'messengerforios',
    'micromessenger',
    ' line/',
    'snapchat',
    'linkedinapp',
  ];
  return markers.any(userAgent.contains);
}

bool _isSafari(String userAgent) {
  if (!userAgent.contains('safari')) return false;

  const otherIosBrowserMarkers = <String>[
    'crios',
    'fxios',
    'edgios',
    'opios',
    'duckduckgo',
  ];
  return !otherIosBrowserMarkers.any(userAgent.contains);
}
