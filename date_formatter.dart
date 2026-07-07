/// Represents the currently authenticated user.
class UserModel {
  final String fullName;
  final String email;

  UserModel({
    required this.fullName,
    required this.email,
  });

  /// Initials used for the avatar bubble (e.g. "Amara Odhiambo" -> "AO").
  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  UserModel copyWith({String? fullName, String? email}) {
    return UserModel(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
    );
  }
}
