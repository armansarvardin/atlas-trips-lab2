abstract interface class SessionRepository {
  Future<void> login(String email, String password);
  Future<void> logout();
}
