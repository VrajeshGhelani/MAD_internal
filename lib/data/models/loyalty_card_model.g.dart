// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loyalty_card_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LoyaltyCardModelAdapter extends TypeAdapter<LoyaltyCardModel> {
  @override
  final int typeId = 0;

  @override
  LoyaltyCardModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LoyaltyCardModel(
      id: fields[0] as String,
      name: fields[1] as String,
      encryptedCardNumber: fields[2] as String,
      barcodeValue: fields[3] as String,
      barcodeType: fields[4] as String,
      expiryDate: fields[5] as DateTime?,
      updatedAt: fields[6] as DateTime,
      isSynced: fields[7] as bool,
      colorHex: fields[8] as String,
    );
  }

  @override
  void write(BinaryWriter writer, LoyaltyCardModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.encryptedCardNumber)
      ..writeByte(3)
      ..write(obj.barcodeValue)
      ..writeByte(4)
      ..write(obj.barcodeType)
      ..writeByte(5)
      ..write(obj.expiryDate)
      ..writeByte(6)
      ..write(obj.updatedAt)
      ..writeByte(7)
      ..write(obj.isSynced)
      ..writeByte(8)
      ..write(obj.colorHex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoyaltyCardModelAdapter &&
      runtimeType == other.runtimeType &&
      typeId == other.typeId;
}
