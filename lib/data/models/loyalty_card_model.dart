import 'package:hive/hive.dart';
import '../../domain/entities/loyalty_card.dart';

part 'loyalty_card_model.g.dart';

@HiveType(typeId: 0)
class LoyaltyCardModel extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final String encryptedCardNumber; 
  
  @HiveField(3)
  final String barcodeValue;
  
  @HiveField(4)
  final String barcodeType;
  
  @HiveField(5)
  final DateTime? expiryDate; // Nullable
  
  @HiveField(6)
  final DateTime updatedAt;
  
  @HiveField(7)
  final bool isSynced;
  
  @HiveField(8)
  final String colorHex;

  LoyaltyCardModel({
    required this.id,
    required this.name,
    required this.encryptedCardNumber,
    required this.barcodeValue,
    required this.barcodeType,
    this.expiryDate,
    required this.updatedAt,
    required this.isSynced,
    required this.colorHex,
  });

  factory LoyaltyCardModel.fromEntity(LoyaltyCard entity, {required String encryptedValue}) {
    return LoyaltyCardModel(
      id: entity.id,
      name: entity.name,
      encryptedCardNumber: encryptedValue,
      barcodeValue: entity.barcodeValue,
      barcodeType: entity.barcodeType,
      expiryDate: entity.expiryDate,
      updatedAt: entity.updatedAt,
      isSynced: entity.isSynced,
      colorHex: entity.colorHex,
    );
  }

  LoyaltyCard toEntity({required String decryptedValue}) {
    return LoyaltyCard(
      id: id,
      name: name,
      cardNumber: decryptedValue,
      barcodeValue: barcodeValue,
      barcodeType: barcodeType,
      expiryDate: expiryDate,
      updatedAt: updatedAt,
      isSynced: isSynced,
      colorHex: colorHex,
    );
  }

  factory LoyaltyCardModel.fromJson(Map<String, dynamic> json) {
    return LoyaltyCardModel(
      id: json['id'],
      name: json['name'],
      encryptedCardNumber: json['encrypted_card_number'],
      barcodeValue: json['barcode_value'],
      barcodeType: json['barcode_type'] ?? 'CODE_128',
      expiryDate: json['expiry_date'] != null ? DateTime.fromMicrosecondsSinceEpoch(json['expiry_date']) : null,
      updatedAt: DateTime.fromMicrosecondsSinceEpoch(json['updated_at']),
      isSynced: json['is_synced'] ?? true,
      colorHex: json['color_hex'] ?? '#2196F3',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'encrypted_card_number': encryptedCardNumber,
      'barcode_value': barcodeValue,
      'barcode_type': barcodeType,
      'expiry_date': expiryDate?.microsecondsSinceEpoch, // Null-safe
      'updated_at': updatedAt.microsecondsSinceEpoch,
      'is_synced': isSynced,
      'color_hex': colorHex,
    };
  }
}
