import '../../core/api/api_client.dart';
import '../../core/storage/secure_store.dart';
import 'session_repository.dart';

class HttpSessionRepository implements SessionRepository {
  HttpSessionRepository(this.api, this.store);
  final ApiClient api;
  final SecureStore store;
  @override
  Future<void> login(String email, String password) =>
      api.signIn(email, password);
  @override
  Future<void> logout() => store.clear();
}
