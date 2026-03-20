import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/loyalty_card.dart';
import '../../domain/repositories/card_repository.dart';

class CardProvider with ChangeNotifier {
  final CardRepository _repository;
  
  List<LoyaltyCard> _cards = [];
  bool _isLoading = false;
  bool _isSyncing = false;
  String? _error;

  CardProvider(this._repository) {
    _init();
  }

  List<LoyaltyCard> get cards => _cards;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  String? get error => _error;

  void _init() {
    _isLoading = true;
    _repository.watchCards().listen((cards) {
      _cards = cards;
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addCard(LoyaltyCard card) async {
    await _repository.addCard(card);
  }

  Future<void> updateCard(LoyaltyCard card) async {
    final updatedCard = card.copyWith(updatedAt: DateTime.now(), isSynced: false);
    await _repository.updateCard(updatedCard);
  }

  Future<void> deleteCard(String id) async {
    await _repository.deleteCard(id);
  }

  Future<void> sync() async {
    _isSyncing = true;
    notifyListeners();
    await _repository.syncWithRemote();
    _isSyncing = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
