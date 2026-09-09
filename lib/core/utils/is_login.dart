
import '../services/auth_service.dart';
import '../widgets/custom_appbar.dart';

bool requireLogin() {
  if (!AuthService.instance.isGuestUser) {
    return false;
  }

  showLoginRequiredDialog();
  return true;
}