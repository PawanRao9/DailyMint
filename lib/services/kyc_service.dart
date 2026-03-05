/// KYC service — validates and stores identity verification data
library;

import 'package:uuid/uuid.dart';
import '../models/kyc_model.dart';

class KycService {
  static final KycService _instance = KycService._internal();
  factory KycService() => _instance;
  KycService._internal();

  final List<KycModel> _kycRecords = [];
  final _uuid = const Uuid();

  /// Validates that Aadhaar is exactly 12 digits
  bool validateAadhaar(String aadhaar) {
    final cleaned = aadhaar.replaceAll(RegExp(r'\s'), '');
    return RegExp(r'^\d{12}$').hasMatch(cleaned);
  }

  /// Validates PAN format: 5 uppercase letters + 4 digits + 1 uppercase letter
  bool validatePan(String pan) {
    return RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(pan.toUpperCase());
  }

  /// Submit and approve KYC for a user (prototype: auto-verified)
  KycModel submitKyc({
    required String userId,
    required String aadhaar,
    required String pan,
  }) {
    if (!validateAadhaar(aadhaar)) {
      throw Exception('Invalid Aadhaar number. Must be exactly 12 digits.');
    }
    if (!validatePan(pan)) {
      throw Exception('Invalid PAN number. Format must be ABCDE1234F.');
    }

    // Remove spaces from aadhaar before storing
    final cleanedAadhaar = aadhaar.replaceAll(RegExp(r'\s'), '');

    final kyc = KycModel(
      id: _uuid.v4(),
      userId: userId,
      aadhaarNumber: cleanedAadhaar,
      panNumber: pan.toUpperCase(),
      status: KycStatus.verified, // auto-verified in prototype
    );
    _kycRecords.add(kyc);
    return kyc;
  }

  /// Get KYC record for a user
  KycModel? getKycByUserId(String userId) {
    final matches = _kycRecords.where((k) => k.userId == userId).toList();
    return matches.isNotEmpty ? matches.first : null;
  }
}
