import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

import '../l10n/app_localizations.dart';

/// Hỏi vân tay, khuôn mặt hoặc mã mở máy qua hộp thoại của hệ điều hành.
abstract class Authenticator {
  /// Máy có đặt khóa màn hình không.
  Future<bool> isAvailable();

  Future<bool> authenticate(AppLocalizations l10n);
}

class DeviceAuthenticator implements Authenticator {
  DeviceAuthenticator();

  final _auth = LocalAuthentication();

  @override
  Future<bool> isAvailable() => _auth.isDeviceSupported();

  @override
  Future<bool> authenticate(AppLocalizations l10n) async {
    try {
      return await _auth.authenticate(
        localizedReason: l10n.lockReason,
        authMessages: [
          AndroidAuthMessages(
            signInTitle: l10n.lockTitle,
            signInHint: '',
            cancelButton: l10n.cancel,
          ),
        ],
      );
    } on LocalAuthException {
      // Đóng hộp thoại, sai quá nhiều lần… đều là chưa mở được.
      return false;
    }
  }
}

/// Thay được trong test.
Authenticator authenticator = DeviceAuthenticator();
