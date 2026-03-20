import 'package:equatable/equatable.dart';

class LoyaltyCard extends Equatable {
  final String id;
  final String name;
  final String cardNumber; 
  final String barcodeValue;
  final String barcodeType; 
  final DateTime? expiryDate; // Made nullable
  final DateTime updatedAt;
  final bool isSynced;
  final String colorHex; 

  const LoyaltyCard({
    required this.id,
    required this.name,
    required this.cardNumber,
    required this.barcodeValue,
    this.barcodeType = 'CODE_128',
    this.expiryDate, // Optional
    required this.updatedAt,
    this.isSynced = false,
    this.colorHex = '#2196F3',
  });

  LoyaltyCard copyWith({
    String? id,
    String? name,
    String? cardNumber,
    String? barcodeValue,
    String? barcodeType,
    DateTime? expiryDate,
    DateTime? updatedAt,
    bool? isSynced,
    String? colorHex,
  }) {
    return LoyaltyCard(
      id: id ?? this.id,
      name: name ?? this.name,
      cardNumber: cardNumber ?? this.cardNumber,
      barcodeValue: barcodeValue ?? this.barcodeValue,
      barcodeType: barcodeType ?? this.barcodeType,
      expiryDate: expiryDate ?? this.expiryDate,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      colorHex: colorHex ?? this.colorHex,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        cardNumber,
        barcodeValue,
        barcodeType,
        expiryDate,
        updatedAt,
        isSynced,
        colorHex,
      ];
}
