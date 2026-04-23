import 'package:flutter/material.dart';
import 'package:zenverse/util/appstyles.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zenverse/features/user_management/data/event_repository.dart';

class SavedEventsScreen extends StatelessWidget {
  const SavedEventsScreen({super.key});

  Stream<List<String>> _savedIdsStream() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return Stream.value(const <String>[]);
    }
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((snap) {
      final data = snap.data();
      final List<dynamic> raw = data?['savedEvents'] as List<dynamic>? ?? [];
      return raw.map((e) => e.toString()).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            
            // Title
            Text(
              'Saved Events',
              style: Appstyles.headingTextStyle.copyWith(
                color: Appstyles.mainBlue,
              ),
            ),
            const SizedBox(height: 20),
            
            // Content Area
            Expanded(
              child: StreamBuilder<List<String>>(
                stream: _savedIdsStream(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final savedIds = snap.data ?? const <String>[];
                  if (savedIds.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.bookmark_border,
                            size: 80,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No saved events',
                            style: Appstyles.titleTextStyle.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Save events you\'re interested in',
                            style: Appstyles.normalTextStyle.copyWith(
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('events')
                        .where(FieldPath.documentId, whereIn: savedIds.length > 10
                            ? savedIds.sublist(0, 10)
                            : savedIds)
                        .snapshots(),
                    builder: (context, evSnap) {
                      if (evSnap.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final docs = evSnap.data?.docs ?? [];
                      return ListView.separated(
                        itemCount: docs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final data = doc.data() as Map<String, dynamic>;
                          final posterUrl = data['posterUrl'] as String?;
                          final festName = (data['festName'] ?? '') as String;
                          final venue = (data['venue'] ?? '') as String;
                          final city = (data['city'] ?? '') as String;
                          final startDate = (data['startDate'] ?? '') as String;
                          final String startDateText = () {
                            if (startDate.isEmpty) return '-';
                            final String iso = startDate.contains('T')
                                ? startDate.split('T').first
                                : startDate;
                            final List<String> parts = iso.split('-');
                            if (parts.length == 3 && parts[0].length >= 2) {
                              final String y = parts[0];
                              final String m = parts[1];
                              final String d = parts[2];
                              return '${d}/${m}/${y.substring(y.length - 2)}';
                            }
                            return iso;
                          }();

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              festName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Appstyles.titleTextStyle.copyWith(
                                                color: Appstyles.mainBlue,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            startDateText,
                                            style: Appstyles.titleTextStyle.copyWith(
                                              color: Appstyles.mainBlue,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        venue.isNotEmpty ? venue : '-',
                                        style: Appstyles.normalTextStyle.copyWith(
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        city.isNotEmpty ? city : '-',
                                        style: Appstyles.normalTextStyle.copyWith(
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (posterUrl != null && posterUrl.isNotEmpty)
                                  ClipRRect(
                                    borderRadius: BorderRadius.zero,
                                    child: Image.network(
                                      posterUrl,
                                      height: 180,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  child: Row(
                                    children: [
                                      const Spacer(),
                                      TextButton.icon(
                                        onPressed: () async {
                                          await EventRepository().toggleSave(doc.id);
                                        },
                                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                                        label: Text(
                                          'Remove',
                                          style: Appstyles.normalTextStyle.copyWith(color: Colors.red),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
