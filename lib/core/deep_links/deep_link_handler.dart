import 'dart:async';
import 'package:app_links/app_links.dart';

enum DeepLinkType {
  emailVerified,
  passwordResetSuccess,
  unknown,
}

class DeepLinkResult {
  final DeepLinkType type;
  final String? accessToken;
  final String? refreshToken;

  const DeepLinkResult({
    required this.type,
    this.accessToken,
    this.refreshToken,
  });
}

class DeepLinkService {
  final AppLinks _appLinks = AppLinks();
  StreamSubscription? _sub;

  Stream<DeepLinkResult> get linkStream {
    return _appLinks.uriLinkStream.map(_parseUri);
  }

  Future<DeepLinkResult?> getInitialLink() async {
    final uri = await _appLinks.getInitialLink();
    if (uri == null) return null;
    return _parseUri(uri);
  }

  DeepLinkResult _parseUri(Uri uri) {
    if (uri.scheme != 'loginpro') {
      return const DeepLinkResult(type: DeepLinkType.unknown);
    }

    if (uri.host == 'verified') {
      return const DeepLinkResult(type: DeepLinkType.emailVerified);
    }

    if (uri.host == 'password-reset-success') {
      return DeepLinkResult(
        type: DeepLinkType.passwordResetSuccess,
        accessToken: uri.queryParameters['access_token'],
        refreshToken: uri.queryParameters['refresh_token'],
      );
    }

    return const DeepLinkResult(type: DeepLinkType.unknown);
  }

  void dispose() {
    _sub?.cancel();
  }
}
