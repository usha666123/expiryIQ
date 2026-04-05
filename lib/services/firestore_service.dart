import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/food_item.dart';

class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final StreamController<List<FoodItem>> _controller =
      StreamController<List<FoodItem>>.broadcast();
  static final List<FoodItem> _items = [];
  static bool _initialized = false;
  static bool _firestoreAvailable = true;
  static String? _lastError;
  static StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _itemsSubscription;
  static StreamSubscription<User?>? _authSubscription;

  static bool get firestoreAvailable => _firestoreAvailable;
  static String? get lastError => _lastError;
  static User? get currentUser => _auth.currentUser;

  static Stream<List<FoodItem>> getItems() {
    _ensureInitialized();
    return Stream<List<FoodItem>>.multi((multi) {
      multi.add(List<FoodItem>.unmodifiable(_items));
      final sub = _controller.stream.listen(
        multi.add,
        onError: multi.addError,
      );
      multi.onCancel = sub.cancel;
    });
  }

  static Future<void> addItem(
    String name,
    DateTime date, {
    String source = 'manual',
    String? note,
  }) async {
    _ensureInitialized();

    final localItem = FoodItem(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      expiryDate: date,
      createdAt: DateTime.now(),
      source: source,
      note: note,
    );

    _items.add(localItem);
    _sortAndEmit();

    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw StateError('You must be signed in before saving items.');
      }

      final doc = await _db.collection('foods').add({
        'name': name,
        'expiryDate': Timestamp.fromDate(date),
        'createdAt': FieldValue.serverTimestamp(),
        'source': source,
        'note': note,
        'userId': user.uid,
      });

      final index = _items.indexWhere((item) => item.id == localItem.id);
      if (index != -1) {
        _items[index] = localItem.copyWith(id: doc.id);
        _sortAndEmit();
      }
      _firestoreAvailable = true;
      _lastError = null;
    } catch (error) {
      _firestoreAvailable = false;
      _lastError = _humanizeError(error);
      _sortAndEmit();
    }
  }

  static Future<void> updateItem(
    String id,
    String name,
    DateTime date, {
    String? note,
  }) async {
    _ensureInitialized();

    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      _items[index] = _items[index].copyWith(
        name: name,
        expiryDate: date,
        note: note,
      );
      _sortAndEmit();
    }

    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw StateError('You must be signed in before updating items.');
      }

      await _db.collection('foods').doc(id).update({
        'name': name,
        'expiryDate': Timestamp.fromDate(date),
        'note': note,
        'userId': user.uid,
      });
      _firestoreAvailable = true;
      _lastError = null;
    } catch (error) {
      _firestoreAvailable = false;
      _lastError = _humanizeError(error);
      _sortAndEmit();
    }
  }

  static Future<void> deleteItem(String id) async {
    _ensureInitialized();
    _items.removeWhere((item) => item.id == id);
    _sortAndEmit();

    try {
      if (!id.startsWith('local-')) {
        await _db.collection('foods').doc(id).delete();
      }
      _firestoreAvailable = true;
      _lastError = null;
    } catch (error) {
      _firestoreAvailable = false;
      _lastError = _humanizeError(error);
      _sortAndEmit();
    }
  }

  static void _ensureInitialized() {
    if (_initialized) {
      return;
    }

    _initialized = true;
    _sortAndEmit();
    _authSubscription = _auth.authStateChanges().listen(_handleAuthChanged);
    _handleAuthChanged(_auth.currentUser);
  }

  static void _handleAuthChanged(User? user) {
    _itemsSubscription?.cancel();
    _items.clear();
    _sortAndEmit();

    if (user == null) {
      _firestoreAvailable = true;
      _lastError = null;
      _sortAndEmit();
      return;
    }

    _itemsSubscription = _db
        .collection('foods')
        .where('userId', isEqualTo: user.uid)
        .orderBy('expiryDate')
        .snapshots()
        .listen(
      (snapshot) {
        _items
          ..clear()
          ..addAll(
            snapshot.docs.map(
              (doc) => FoodItem.fromMap(doc.data(), doc.id),
            ),
          );
        _firestoreAvailable = true;
        _lastError = null;
        _sortAndEmit();
      },
      onError: (error) {
        _firestoreAvailable = false;
        _lastError = _humanizeError(error);
        _sortAndEmit();
      },
    );
  }

  static void _sortAndEmit() {
    _items.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    if (!_controller.isClosed) {
      _controller.add(List<FoodItem>.unmodifiable(_items));
    }
  }

  static String _humanizeError(Object error) {
    final message = error.toString();
    if (message.contains('permission-denied')) {
      return 'Cloud save is blocked by Firestore rules for this signed-in user.';
    }
    return 'Cloud sync is unavailable right now. The app is using local-only mode.';
  }
}
