import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zenverse/util/appstyles.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zenverse/util/size_config.dart';

// To align code in VS Code, select the code and use the shortcut: Shift + Alt + F (Windows/Linux) or Shift + Option + F (Mac).

class EventDetailsScreen extends StatelessWidget {
  final String eventId;
  const EventDetailsScreen({super.key, required this.eventId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('events')
            .doc(eventId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Event not found'));
          }
          final data = snapshot.data!.data() as Map<String, dynamic>;
          final String startDate = dateText(data['startDate'] as String);
          final String endDate = dateText(data['endDate'] as String);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((data['posterUrl'] as String?)?.isNotEmpty == true)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      data['posterUrl'] as String,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  (data['festName'] ?? '') as String,
                  style: Appstyles.headingTextStyle.copyWith(color: Appstyles.mainBlue),
                ),
                const SizedBox(height: 8),
                Text((data['description'] ?? '') as String,
                    style: Appstyles.normalTextStyle.copyWith(
                      color: Appstyles.mainGreen,
                      fontSize: SizeConfig.getProportionateScreenHeight(21))),
                //Text((data['caption'] ?? '') as String, style: Appstyles.normalTextStyle.copyWith(color: Colors.grey[700])),
                    
                const SizedBox(height: 16),
                _kv('Theme', data['theme']),
                _kv('Type', data['type']),
                _kv('Mode', data['mode']),
                _kv('Venue', data['venue']),
                _kv('City', data['city']),
                _kv('State', data['state']),
                _kv('Country', data['country']),
                _kv('Start', startDate),
                _kv('End', endDate),
                _kv('Departments', (data['departments'] as List<dynamic>?)?.join(', ')),
                _kv('Certificate', data['isCertificate']),
                _kv('Reg Fee', data['regFee']?.toString()),
                _buttonLink('Register', data['regLink']),
                _otherLinksSection(data['otherLinks'] as List<dynamic>?),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _kv(String label, dynamic value) {
    if (value == null || (value is String && value.isEmpty)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: Appstyles.normalTextStyle.copyWith(fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value.toString(),
              style: Appstyles.normalTextStyle.copyWith(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }


  Future<void> _launchUrl(String url) async {
    final String trimmed = url.trim();
    final String normalized = (trimmed.startsWith('http://') || trimmed.startsWith('https://'))
        ? trimmed
        : 'https://' + trimmed;
    final Uri uri = Uri.parse(normalized);
    final LaunchMode mode = kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: mode);
    } else {
      // Attempt anyway in case canLaunchUrl is overly strict on some platforms
      await launchUrl(uri, mode: mode);
    }
  }

  Widget _buttonLink(String label, dynamic value) {
    if (value == null) return const SizedBox.shrink();
    final String url = value.toString().trim();
    if (url.isEmpty) return const SizedBox.shrink();
    final bool isValidUrl = url.startsWith('http://') || url.startsWith('https://');
    if (!isValidUrl) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => _launchUrl(url),
          child: Text(label),
        ),
      ),
    );
  }

  Widget _otherLinksSection(List<dynamic>? linksDyn) {
    final List<String> links = (linksDyn ?? <dynamic>[])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (links.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        ...links.map((l) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _launchUrl(l),
                  child: Text(l),
                ),
              ),
            )),
      ],
    );
  }
}

String dateText(String startDate) {
  if (startDate.isEmpty) return '-';
  final String iso = startDate.contains('T')
      ? startDate.split('T').first
      : startDate;
  final List<String> parts = iso.split('-');
  if (parts.length == 3 && parts[0].length >= 2) {
    final String y = parts[0];
    final String m = parts[1];
    final String d = parts[2];
    return '$d/$m/${y.substring(y.length - 2)}';
  }
  return iso;
}


