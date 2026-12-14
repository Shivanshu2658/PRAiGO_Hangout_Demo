// simple local user model since we dont have real auth yet
class UserIdentity {
  const UserIdentity({required this.id, required this.displayName});

  final String id;
  final String displayName;

  Map<String, dynamic> toJson() {
    return {'id': id, 'displayName': displayName};
  }

  factory UserIdentity.fromJson(Map<String, dynamic> json) {
    return UserIdentity(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserIdentity &&
        other.id == id &&
        other.displayName == displayName;
  }

  @override
  int get hashCode => Object.hash(id, displayName);
}
