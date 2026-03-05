/// KYC model for identity verification
library;

enum KycStatus { pending, verified, rejected }

class KycModel {
  final String id;
  final String userId;
  final String aadhaarNumber; // stored as-is (prototype; encrypt in production)
  final String panNumber;
  final KycStatus status;
  final DateTime createdAt;

  KycModel({
    required this.id,
    required this.userId,
    required this.aadhaarNumber,
    required this.panNumber,
    this.status = KycStatus.pending,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  KycModel copyWith({
    String? id,
    String? userId,
    String? aadhaarNumber,
    String? panNumber,
    KycStatus? status,
    DateTime? createdAt,
  }) {
    return KycModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      panNumber: panNumber ?? this.panNumber,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'aadhaarNumber': aadhaarNumber,
      'panNumber': panNumber,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory KycModel.fromMap(Map<String, dynamic> map) {
    return KycModel(
      id: map['id'],
      userId: map['userId'],
      aadhaarNumber: map['aadhaarNumber'],
      panNumber: map['panNumber'],
      status: KycStatus.values.firstWhere((s) => s.name == map['status']),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
