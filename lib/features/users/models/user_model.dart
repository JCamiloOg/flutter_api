class DocumentTypeSummary {
  final int id;
  final String documentType;

  const DocumentTypeSummary({required this.id, required this.documentType});

  factory DocumentTypeSummary.fromJson(Map<String, dynamic> json) {
    return DocumentTypeSummary(
      id: (json['id'] as num).toInt(),
      documentType: json['documentType'] as String? ?? '',
    );
  }
}

class RoleSummary {
  final int id;
  final String name;
  final String? description;

  const RoleSummary({required this.id, required this.name, this.description});

  factory RoleSummary.fromJson(Map<String, dynamic> json) {
    return RoleSummary(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
    );
  }
}

class UserModel {
  final String identityDocument;
  final int documentTypeId;
  final DocumentTypeSummary? documentType;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String? address;
  final bool status;
  final DateTime createdAt;
  final int? roleId;
  final RoleSummary? role;

  const UserModel({
    required this.identityDocument,
    required this.documentTypeId,
    this.documentType,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    this.address,
    required this.status,
    required this.createdAt,
    this.roleId,
    this.role,
  });

  String get fullName => '$firstName$lastName'.trim();

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      identityDocument: json['identityDocument']?.toString() ?? '',
      documentTypeId: (json['documentTypeId'] as num?)?.toInt() ?? 0,
      documentType: json['documentType'] is Map<String, dynamic>
          ? DocumentTypeSummary.fromJson(
              json['documentType'] as Map<String, dynamic>,
            )
          : null,
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String?,
      status: json['status'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      roleId: (json['roleId'] as num?)?.toInt(),
      role: json['role'] is Map<String, dynamic>
          ? RoleSummary.fromJson(json['role'] as Map<String, dynamic>)
          : null,
    );
  }
}
