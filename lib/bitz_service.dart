import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Skillora Bitz — free Firebase Spark MVP.
///
/// verifiedBitz is reserved for trusted/admin-confirmed rewards.
/// Client-reported claims are unverified and are not secure currency.
class BitzService {
  BitzService._();

  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Please sign in to use Bitz.');
    }
    return user.uid;
  }

  static DocumentReference<Map<String, dynamic>> _wallet(String uid) =>
      _db.collection('bitzWallets').doc(uid);

  static CollectionReference<Map<String, dynamic>> _claims(String uid) =>
      _wallet(uid).collection('unverifiedClaims');

  static Stream<DocumentSnapshot<Map<String, dynamic>>> watchMyWallet() =>
      _wallet(_uid).snapshots();

  /// Official leaderboard: verified Bitz only.
  static Stream<QuerySnapshot<Map<String, dynamic>>> watchLeaderboard() {
    return _db
        .collection('bitzWallets')
        .orderBy('verifiedBitz', descending: true)
        .limit(50)
        .snapshots();
  }

  /// Total client-reported Bitz. These remain UNVERIFIED.
  static Stream<QuerySnapshot<Map<String, dynamic>>> watchMyClaims() {
    return _claims(_uid).orderBy('createdAt', descending: true).snapshots();
  }

  /// Creates the wallet only if it does not exist.
  static Future<void> ensureWallet() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Please sign in to use Bitz.');
    }

    final ref = _wallet(user.uid);
    final snapshot = await ref.get();
    if (snapshot.exists) return;

    final displayName = user.displayName?.trim();
    final fallbackName = user.email?.split('@').first;

    await ref.set({
      'displayName': displayName != null && displayName.isNotEmpty
          ? displayName
          : (fallbackName != null && fallbackName.isNotEmpty
                ? fallbackName
                : 'Skillora Learner'),
      'verifiedBitz': 0,
      'unverifiedBitz': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Saves a client-reported reward claim.
  /// Duplicate event IDs are ignored. This is NOT cheat-proof.
  static Future<void> addUnverifiedReward({
    required String eventId,
    required int bitz,
    required String reason,
  }) async {
    final id = eventId.trim();
    final cleanReason = reason.trim();

    if (id.isEmpty || bitz <= 0 || cleanReason.isEmpty) {
      throw ArgumentError('Invalid reward claim.');
    }

    if (id.contains('/')) {
      throw ArgumentError('Event ID cannot contain "/".');
    }

    final uid = _uid;
    final claim = _claims(uid).doc(id);

    // Ensure the wallet exists first.
    await ensureWallet();

    // Claims are create-only under the supplied Firestore rules.
    await _db.runTransaction((transaction) async {
      final existing = await transaction.get(claim);
      if (existing.exists) return;

      transaction.set(claim, {
        'bitz': bitz,
        'reason': cleanReason,
        'status': 'unverified',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
