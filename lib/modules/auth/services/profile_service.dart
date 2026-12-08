import '../../../core/api_client.dart';
import '../models/profile.dart';

/// Pemanggilan web service profil dan direktori pengguna (modul User & Authentication).
class ProfileService {
  ProfileService(this.api);

  final ApiClient api;

  Future<Profile> fetchOwn() async {
    final data = await api.get('/api/auth/profile/') as Map<String, dynamic>;
    return Profile.fromJson(data['profile'] as Map<String, dynamic>);
  }

  /// Hanya field yang dikirim yang diubah (PATCH).
  Future<Profile> update(Map<String, String> fields) async {
    final data =
        await api.patch('/api/auth/profile/', fields) as Map<String, dynamic>;
    return Profile.fromJson(data['profile'] as Map<String, dynamic>);
  }

  Future<UserPage> listUsers({
    String query = '',
    String city = '',
    int page = 1,
  }) async {
    final data = await api.get(
      '/api/auth/users/',
      query: {'q': query.trim(), 'kota': city, 'page': '$page'},
    ) as Map<String, dynamic>;
    return UserPage.fromJson(data);
  }

  Future<Profile> fetchUser(String username) async {
    final data = await api.get(
      '/api/auth/users/${Uri.encodeComponent(username)}/',
    ) as Map<String, dynamic>;
    return Profile.fromJson(data['profile'] as Map<String, dynamic>);
  }
}
