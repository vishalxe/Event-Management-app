import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Save event to Firebase Firestore
  Future<String?> saveEvent(Map<String, dynamic> eventData) async {
    try {
      // Get current user ID
      final User? currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Add user ID and timestamps
      final Map<String, dynamic> eventWithUser = {
        ...eventData,
        'createdBy': currentUser.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'status': 'active', // You can add status management
        // Social fields (count only)
        'likes': 0,
      };

      // Save to Firestore
      final DocumentReference docRef = await _firestore
          .collection('events')
          .add(eventWithUser);

      return docRef.id;
    } catch (e) {
      print('Error saving event to Firebase: $e');
      rethrow;
    }
  }

  /// Get all events
  Stream<QuerySnapshot> getEvents() {
    return _firestore
        .collection('events')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Toggle like using user doc likedEvents (no likedBy on event)
  Future<void> toggleLike(String eventId) async {
    final User? currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('User not authenticated');

    final DocumentReference<Map<String, dynamic>> userRef =
        _firestore.collection('users').doc(currentUser.uid);
    final DocumentReference<Map<String, dynamic>> eventRef =
        _firestore.collection('events').doc(eventId);

    await _firestore.runTransaction((transaction) async {
      // Read user
      final userSnap = await transaction.get(userRef);
      final Map<String, dynamic> userData =
          (userSnap.data() ?? <String, dynamic>{});
      final List<dynamic> likedEventsDyn =
          (userData['likedEvents'] as List<dynamic>? ?? <dynamic>[]);
      final Set<String> likedEvents =
          likedEventsDyn.map((e) => e.toString()).toSet();

      final bool alreadyLiked = likedEvents.contains(eventId);

      // Read event
      final eventSnap = await transaction.get(eventRef);
      if (!eventSnap.exists) {
        throw Exception('Event not found');
      }
      final Map<String, dynamic> eventData =
          (eventSnap.data() ?? <String, dynamic>{});
      final int currentLikes = (eventData['likes'] as int?) ?? 0;

      if (alreadyLiked) {
        // Unlike
        transaction.update(eventRef, {
          'likes': currentLikes > 0 ? currentLikes - 1 : 0,
        });
        transaction.set(userRef, {
          'likedEvents': FieldValue.arrayRemove([eventId]),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } else {
        // Like
        transaction.update(eventRef, {
          'likes': currentLikes + 1,
        });
        transaction.set(userRef, {
          'likedEvents': FieldValue.arrayUnion([eventId]),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    });
  }

  /// Toggle save for current user (maintain saved event IDs in user doc)
  Future<void> toggleSave(String eventId) async {
    final User? currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('User not authenticated');

    final DocumentReference userRef =
        _firestore.collection('users').doc(currentUser.uid);

    await _firestore.runTransaction((Transaction tx) async {
      final DocumentSnapshot snap = await tx.get(userRef);
      final Map<String, dynamic> data =
          (snap.data() as Map<String, dynamic>?) ?? <String, dynamic>{};
      final List<dynamic> saved = (data['savedEvents'] as List<dynamic>? ?? []);
      final bool alreadySaved = saved.contains(eventId);

      if (alreadySaved) {
        tx.set(userRef, {
          'savedEvents': FieldValue.arrayRemove([eventId]),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } else {
        tx.set(userRef, {
          'savedEvents': FieldValue.arrayUnion([eventId]),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    });
  }

  /// Get events by user
  Stream<QuerySnapshot> getEventsByUser(String userId) {
    return _firestore
        .collection('events')
        .where('createdBy', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Get single event by ID
  Future<DocumentSnapshot?> getEventById(String eventId) async {
    try {
      return await _firestore
          .collection('events')
          .doc(eventId)
          .get();
    } catch (e) {
      print('Error getting event by ID: $e');
      return null;
    }
  }

  /// Update event
  Future<bool> updateEvent(String eventId, Map<String, dynamic> updateData) async {
    try {
      await _firestore
          .collection('events')
          .doc(eventId)
          .update({
        ...updateData,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error updating event: $e');
      return false;
    }
  }

  /// Delete event
  Future<bool> deleteEvent(String eventId) async {
    try {
      await _firestore
          .collection('events')
          .doc(eventId)
          .delete();
      return true;
    } catch (e) {
      print('Error deleting event: $e');
      return false;
    }
  }
}
