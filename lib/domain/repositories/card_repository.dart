import '../entities/loyalty_card.dart';

abstract class CardRepository {
  Future<List<LoyaltyCard>> getCards();
  Future<void> addCard(LoyaltyCard card);
  Future<void> updateCard(LoyaltyCard card);
  Future<void> deleteCard(String id);
  Future<void> syncWithRemote();
  Stream<List<LoyaltyCard>> watchCards();
}
Stream<List<LoyaltyCard>>? _cardStream;
