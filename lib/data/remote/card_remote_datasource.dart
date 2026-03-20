import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/loyalty_card_model.dart';

class CardRemoteDataSource {
  final String _collection = 'loyalty_cards';

  FirebaseFirestore? get _firestore {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseFirestore.instance;
      }
    } catch (_) {}
    return null;
  }

  Future<void> saveCard(LoyaltyCardModel card, String userId) async {
    final db = _firestore;
    if (db == null) return;
    
    await db
        .collection('users')
        .doc(userId)
        .collection(_collection)
        .doc(card.id)
        .set(card.toJson());
  }

  Future<List<LoyaltyCardModel>> fetchCards(String userId) async {
    final db = _firestore;
    if (db == null) return [];
    
    final querySnapshot = await db
        .collection('users')
        .doc(userId)
        .collection(_collection)
        .get();
        
    return querySnapshot.docs.map((doc) => LoyaltyCardModel.fromJson(doc.data())).toList();
  }

  Future<void> deleteCard(String id, String userId) async {
    final db = _firestore;
    if (db == null) return;
    
    await db
        .collection('users')
        .doc(userId)
        .collection(_collection)
        .doc(id)
        .delete();
  }
}
