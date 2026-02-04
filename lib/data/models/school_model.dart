import 'package:equatable/equatable.dart';

/// School model representing a school in the system
class SchoolModel extends Equatable {
  final String id;
  final String name;
  final String code;
  final String? address;
  final String type; // primary, junior_high, senior_high
  final String districtId;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const SchoolModel({
    required this.id,
    required this.name,
    required this.code,
    this.address,
    required this.type,
    required this.districtId,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  factory SchoolModel.fromJson(Map<String, dynamic> json) {
    return SchoolModel(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String,
      address: json['address'] as String?,
      type: json['type'] as String,
      districtId: json['district_id'] as String,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'address': address,
      'type': type,
      'district_id': districtId,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    code,
    address,
    type,
    districtId,
    isActive,
    createdAt,
    updatedAt,
  ];
}
