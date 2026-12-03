enum MemberRole { cook, planner, manager }

class Member {
  Member({required this.name, required this.role});

  final String name;
  final MemberRole role;

  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();

  String get roleLabel {
    switch (role) {
      case MemberRole.cook:
        return 'Cook';
      case MemberRole.planner:
        return 'Planner';
      case MemberRole.manager:
        return 'Manager';
    }
  }

  Map<String, dynamic> toMap() => {'name': name, 'role': role.name};

  factory Member.fromMap(Map<String, dynamic> data) {
    return Member(
      name: data['name']?.toString() ?? 'Member',
      role: MemberRole.values.asNameMap()[data['role']] ?? MemberRole.cook,
    );
  }
}
