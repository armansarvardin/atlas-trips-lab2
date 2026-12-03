import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'session_repository.dart';

class FakeSessionRepository implements SessionRepository {
  FakeSessionRepository(this.store);
  final SecureStore store;
  @override
  Future<void> login(String email, String password) async {
    if (email.trim().toLowerCase() == 'blocked@example.org' ||
        password.length < 8) {
      throw const UnauthorizedException();
    }
    await store.saveToken('offline-demo');
  }

  @override
  Future<void> logout() => store.clear();
}
