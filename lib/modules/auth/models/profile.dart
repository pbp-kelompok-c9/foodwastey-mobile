/// Profil pengguna dari /api/auth/profile/ dan /api/auth/users/.
///
/// [phone] dan [lineId] bernilai null bila server tidak mengirimkan kontak
/// (pengunjung yang belum login).
class Profile {
  const Profile({
    required this.username,
    required this.displayName,
    required this.name,
    required this.city,
    required this.bio,
    required this.joined,
    this.phone,
    this.lineId,
  });

  final String username;
  final String displayName;
  final String name;
  final String city;
  final String bio;
  final DateTime? joined;
  final String? phone;
  final String? lineId;

  bool get hasContactInfo => phone != null || lineId != null;

  String get initial => name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        username: json['username'] as String,
        displayName: (json['display_name'] as String?) ?? '',
        name: (json['name'] as String?) ?? json['username'] as String,
        city: (json['city'] as String?) ?? '',
        bio: (json['bio'] as String?) ?? '',
        joined: DateTime.tryParse((json['joined'] as String?) ?? ''),
        phone: json['phone'] as String?,
        lineId: json['line_id'] as String?,
      );
}

/// Satu halaman hasil direktori pengguna.
class UserPage {
  const UserPage({
    required this.results,
    required this.page,
    required this.numPages,
    required this.count,
    required this.cities,
  });

  final List<Profile> results;
  final int page;
  final int numPages;
  final int count;
  final List<String> cities;

  bool get hasNext => page < numPages;

  factory UserPage.fromJson(Map<String, dynamic> json) => UserPage(
        results: [
          for (final item in json['results'] as List) Profile.fromJson(item as Map<String, dynamic>),
        ],
        page: json['page'] as int,
        numPages: json['num_pages'] as int,
        count: json['count'] as int,
        cities: [for (final c in (json['cities'] as List? ?? const [])) c as String],
      );
}
