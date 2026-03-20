import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../domain/entities/loyalty_card.dart';
import '../../domain/repositories/card_repository.dart';
import '../../core/services/encryption_service.dart';
import '../local/card_local_datasource.dart';
import '../remote/card_remote_datasource.dart';
import '../models/loyalty_card_model.dart';

class CardRepositoryImpl implements CardRepository {
  final CardLocalDataSource localDataSource;
  final CardRemoteDataSource remoteDataSource;
  final EncryptionService encryptionService;

  CardRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.encryptionService,
  });

  String get _userId {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseAuth.instance.currentUser?.uid ?? 'guest_user';
      }
    } catch (_) {}
    return 'guest_user';
  }

  @override
  Future<List<LoyaltyCard>> getCards() async {
    final models = await localDataSource.getCards();
    return models
        .map((m) => m.toEntity(decryptedValue: encryptionService.decryptValue(m.encryptedCardNumber)))
        .toList();
  }

  @override
  Future<void> addCard(LoyaltyCard card) async {
    final model = LoyaltyCardModel.fromEntity(
      card,
      encryptedValue: encryptionService.encryptValue(card.cardNumber),
    );
    await localDataSource.saveCard(model);
    unawaited(syncWithRemote());
  }

  @override
  Future<void> updateCard(LoyaltyCard card) async {
    final model = LoyaltyCardModel.fromEntity(
      card,
      encryptedValue: encryptionService.encryptValue(card.cardNumber),
    );
    await localDataSource.saveCard(model);
    unawaited(syncWithRemote());
  }

  @override
  Future<void> deleteCard(String id) async {
    await localDataSource.deleteCard(id);
    try {
      if (await _isConnected()) {
        await remoteDataSource.deleteCard(id, _userId);
      }
    } catch (_) {}
  }

  @override
  Stream<List<LoyaltyCard>> watchCards() {
    return localDataSource.watchCards().map((models) => models
        .map((m) => m.toEntity(decryptedValue: encryptionService.decryptValue(m.encryptedCardNumber)))
        .toList());
  }

  @override
  Future<void> syncWithRemote() async {
    if (Firebase.apps.isEmpty || !(await _isConnected())) return;

    try {
      final localModels = await localDataSource.getCards();
      final remoteModels = await remoteDataSource.fetchCards(_userId);

      for (final local in localModels) {
        if (!local.isSynced) {
          await remoteDataSource.saveCard(local, _userId);
          await localDataSource.saveCard(local.toSynced());
        }
      }

      for (final remote in remoteModels) {
        final existingLocal = localModels.where((l) => l.id == remote.id).toList();
        if (existingLocal.isEmpty || remote.updatedAt.isAfter(existingLocal.first.updatedAt)) {
          await localDataSource.saveCard(remote);
        }
      }
    } catch (e) {
      print('Sync suppressed: $e');
    }
  }

  Future<bool> _isConnected() async {
    final connectivity = await Connectivity().checkConnectivity();
    return !connectivity.contains(ConnectivityResult.none);
  }
}

extension SyncHelper on LoyaltyCardModel {
  LoyaltyCardModel toSynced() => LoyaltyCardModel(
        id: id,
        name: name,
        encryptedCardNumber: encryptedCardNumber,
        barcodeValue: barcodeValue,
        barcodeType: barcodeType,
        expiryDate: expiryDate,
        updatedAt: updatedAt,
        isSynced: true,
        colorHex: colorHex,
      );
}
