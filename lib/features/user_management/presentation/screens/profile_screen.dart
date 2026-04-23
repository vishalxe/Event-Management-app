import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zenverse/util/appstyles.dart';
import 'package:zenverse/features/user_management/presentation/screens/post_event_screen.dart';
import 'package:zenverse/util/cloudinary_service.dart';
import 'package:zenverse/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:zenverse/routes/routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile', style: Appstyles.headingTextStyle.copyWith(color: Appstyles.mainBlue),),
        actions: [
          IconButton(
            onPressed: () => _showLogoutDialog(context, ref),
            icon: const Icon(Icons.logout, color: Colors.red),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            
            // Profile Info Section
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(FirebaseAuth.instance.currentUser?.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          spreadRadius: 1,
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }

                final userData = snapshot.data?.data() as Map<String, dynamic>? ?? {};
                final currentUser = FirebaseAuth.instance.currentUser;
                
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Appstyles.mainBlue.withOpacity(0.1),
                        child: Icon(
                          Icons.person,
                          size: 40,
                          color: Appstyles.mainBlue,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        userData['name'] ?? currentUser?.displayName ?? 'User',
                        style: Appstyles.titleTextStyle.copyWith(
                          color: Appstyles.mainGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentUser?.email ?? 'No email',
                        style: Appstyles.normalTextStyle.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      if (userData['phone'] != null && userData['phone'].toString().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          userData['phone'].toString(),
                          style: Appstyles.normalTextStyle.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                      // const SizedBox(height: 16),
                      // ElevatedButton.icon(
                      //   onPressed: () {
                      //     // TODO: Navigate to edit profile screen
                      //   },
                      //   icon: const Icon(Icons.edit, size: 16),
                      //   label: const Text('Edit Profile'),
                      //   style: ElevatedButton.styleFrom(
                      //     backgroundColor: Appstyles.mainBlue,
                      //     foregroundColor: Colors.white,
                      //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      //     shape: RoundedRectangleBorder(
                      //       borderRadius: BorderRadius.circular(8),
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                );
              },
            ),
            
            const SizedBox(height: 24),
            
            // My Posts Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.post_add, color: Appstyles.mainBlue, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'My Posts',
                        style: Appstyles.titleTextStyle.copyWith(
                          color: Appstyles.mainBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('events')
                        .where('createdBy', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                        .snapshots(),
                    builder: (context, postsSnapshot) {
                      if (postsSnapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (postsSnapshot.hasError) {
                        return Center(
                          child: Text(
                            'Could not load posts',
                            style: Appstyles.normalTextStyle.copyWith(color: Colors.red),
                          ),
                        );
                      }
                      
                      final List<QueryDocumentSnapshot> posts = List<QueryDocumentSnapshot>.from(postsSnapshot.data?.docs ?? const <QueryDocumentSnapshot>[]);
                      // Sort locally by createdAt desc to avoid Firestore composite index requirement
                      posts.sort((a, b) {
                        final Map<String, dynamic> da = (a.data() as Map<String, dynamic>? ?? const <String, dynamic>{});
                        final Map<String, dynamic> db = (b.data() as Map<String, dynamic>? ?? const <String, dynamic>{});
                        final dynamic ta = da['createdAt'];
                        final dynamic tb = db['createdAt'];
                        DateTime? pa;
                        DateTime? pb;
                        if (ta is Timestamp) pa = ta.toDate();
                        if (tb is Timestamp) pb = tb.toDate();
                        // Newest first
                        if (pa == null && pb == null) return 0;
                        if (pa == null) return 1;
                        if (pb == null) return -1;
                        return pb.compareTo(pa);
                      });
                      
                      if (posts.isEmpty) {
                        return Center(
                          child: Column(
                            children: [
                              Icon(Icons.post_add, size: 48, color: Colors.grey[300]),
                              const SizedBox(height: 8),
                              Text(
                                'No posts yet',
                                style: Appstyles.normalTextStyle.copyWith(
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Create your first event post!',
                                style: Appstyles.normalTextStyle.copyWith(
                                  color: Colors.grey[500],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      
                      return Column(
                        children: posts.map((post) {
                          final data = post.data() as Map<String, dynamic>;
                          return _buildPostCard(context, post.id, data);
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildPostCard(BuildContext context, String postId, Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data['festName'] ?? 'Untitled Event',
                      style: Appstyles.titleTextStyle.copyWith(
                        color: Appstyles.mainBlue,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      data['venue'] ?? '',
                      style: Appstyles.normalTextStyle.copyWith(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.grey),
                onSelected: (value) {
                  if (value == 'edit') {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PostEventScreen(eventId: postId, initialData: data),
                      ),
                    );
                  } else if (value == 'delete') {
                    _showDeleteDialog(context, postId);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 16),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 16, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (data['posterUrl'] != null && data['posterUrl'].toString().isNotEmpty) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                data['posterUrl'].toString(),
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            data['caption'] ?? '',
            style: Appstyles.normalTextStyle.copyWith(
              color: Colors.grey[700],
              fontSize: 12,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                _formatDate(data['startDate']),
                style: Appstyles.normalTextStyle.copyWith(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Appstyles.mainGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  data['status'] ?? 'Active',
                  style: Appstyles.normalTextStyle.copyWith(
                    color: Appstyles.mainGreen,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'TBD';
    final String dateStr = date.toString();
    if (dateStr.isEmpty) return 'TBD';
    
    final String iso = dateStr.contains('T') ? dateStr.split('T').first : dateStr;
    final List<String> parts = iso.split('-');
    if (parts.length == 3) {
      return '${parts[2]}/${parts[1]}/${parts[0].substring(parts[0].length - 2)}';
    }
    return dateStr;
  }

  void _showDeleteDialog(BuildContext context, String postId) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Delete post?'),
          content: const Text('This will permanently delete the event and its image.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                await _deletePost(context, postId);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deletePost(BuildContext ctx, String postId) async {
    try {
      // Fetch event to access posterUrl and delete token
      final DocumentSnapshot snap = await FirebaseFirestore.instance.collection('events').doc(postId).get();
      final Map<String, dynamic> data = (snap.data() as Map<String, dynamic>? ?? <String, dynamic>{});
      final String deleteToken = (data['posterDeleteToken']?.toString() ?? '');
      final String publicId = (data['posterPublicId']?.toString() ?? '');

      // Try deleting image first if we have a token
      if (deleteToken.isNotEmpty) {
        await CloudinaryService.deleteByToken(deleteToken);
      } else if (publicId.isNotEmpty) {
        // If token missing (older uploads), we cannot delete without credentials; report gracefully
        // In a secure backend setup, you'd delete by publicId with API key/secret.
      }

      // Delete Firestore record
      await FirebaseFirestore.instance.collection('events').doc(postId).delete();

      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(content: const Text('Post deleted'), backgroundColor: Colors.green[600]),
      );
    } catch (e) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(content: Text('Delete failed: ' + e.toString()), backgroundColor: Colors.red[600]),
      );
    }
  }

  

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          icon: Icon(
            Icons.logout,
            color: Colors.red[400],
            size: 40,
          ),
          title: Text(
            'Logout',
            style: Appstyles.titleTextStyle.copyWith(
              color: Colors.red[400],
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: Appstyles.normalTextStyle.copyWith(
              color: Colors.grey[700],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                
                try {
                  await ref.read(authControllerProvider.notifier).signOut();
                  
                  // Use GoRouter to navigate to sign-in screen
                  if (context.mounted) {
                    ref.read(goRouterProvider).go('/signIn');
                  }
                } catch (e) {
                  // Handle logout error silently or show a snackbar
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[400],
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }
}
