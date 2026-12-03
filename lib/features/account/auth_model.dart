import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/api/api_exception.dart';
import 'session_repository.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this.repo, {required this.signedIn});
  final SessionRepository repo;
  bool signedIn, busy = false;
  ApiException? error;
  Future<void> login(String email, String password) =>
      _change(true, () => repo.login(email, password));
  Future<void> logout() => _change(false, repo.logout);
  Future<void> _change(bool next, Future<void> Function() action) async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      signedIn = next;
    } on ApiException catch (e) {
      error = e;
    } on PlatformException {
      error = const StorageException();
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
