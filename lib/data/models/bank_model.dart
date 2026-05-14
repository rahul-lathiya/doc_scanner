
import '../../domain/entities/bank_details.dart';

class BankModel extends BankDetails {
  const BankModel({
    super.accountHolderName,
    super.accountNumber,
    super.ifscCode,
  });

  factory BankModel.fromEntity(BankDetails entity) {
    return BankModel(
      accountHolderName: entity.accountHolderName,
      accountNumber: entity.accountNumber,
      ifscCode: entity.ifscCode,
    );
  }

  Map<String, dynamic> toJson() => {
        'account_holder_name': accountHolderName,
        'account_number': accountNumber,
        'ifsc_code': ifscCode,
      };

  factory BankModel.fromJson(Map<String, dynamic> json) => BankModel(
        accountHolderName: json['account_holder_name'] as String?,
        accountNumber: json['account_number'] as String?,
        ifscCode: json['ifsc_code'] as String?,
      );
}
