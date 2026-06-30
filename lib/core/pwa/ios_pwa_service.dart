import 'ios_pwa_service_stub.dart'
    if (dart.library.js_interop) 'ios_pwa_service_web.dart' as platform;
import 'ios_pwa_state.dart';

class IosPwaService {
  const IosPwaService();

  IosPwaState detectState() => platform.detectIosPwaState();

  String? currentPageUrl() => platform.currentPageUrl();
}
