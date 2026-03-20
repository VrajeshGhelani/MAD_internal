import 'package:hive/hive.dart';
import '../models/loyalty_card_model.dart';

class CardLocalDataSource {
  static const String boxName = 'loyalty_cards_box';
  
  Future<Box<LoyaltyCardModel>> get _box async => await Hive.openBox<LoyaltyCardModel>(boxName);

  Future<List<LoyaltyCardModel>> getCards() async {
    final box = await _box;
    return box.values.toList();
  }

  Future<void> saveCard(LoyaltyCardModel card) async {
    final box = await _box;
    await box.put(card.id, card);
  }

  Future<void> deleteCard(String id) async {
    final box = await _box;
    await box.delete(id);
  }

  Stream<List<LoyaltyCardModel>> watchCards() async* {
    final box = await _box;
    yield box.values.toList();
    await for (final _ in box.watch()) {
      yield box.values.toList();
    }
  }
}
