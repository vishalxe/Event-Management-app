import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

class CloudinaryService {
  static const String _cloudName = 'dsngsli68';
  static const String _uploadPreset = 'Zenverse';

  // If you ever move to signed uploads, you'll need to handle signature server-side
  static const String _uploadUrl =
      'https://api.cloudinary.com/v1_1/dsngsli68/image/upload';

  static Future<Map<String, String>?> uploadImage(
    File imageFile, {
    String folder = 'event-posters',
    String? publicId,
  }) async {
    try {
      final http.MultipartRequest request = http.MultipartRequest(
        'POST',
        Uri.parse(_uploadUrl),
      );

      // Required unsigned preset
      request.fields['upload_preset'] = _uploadPreset;
      // Ask Cloudinary to return a delete_token so we can delete later without API secret
      request.fields['return_delete_token'] = 'true';

      // Optional helpers
      request.fields['folder'] = folder;
      final String generatedPublicId = publicId ??
          'event_${DateTime.now().millisecondsSinceEpoch}_${p.basename(imageFile.path)}';
      request.fields['public_id'] = generatedPublicId;

      // File
      final List<int> bytes = await imageFile.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: p.basename(imageFile.path),
        ),
      );

      final http.StreamedResponse resp = await request.send();
      final String body = await resp.stream.bytesToString();
      if (resp.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(body) as Map<String, dynamic>;
        final String? url = data['secure_url'] as String?;
        final String? deleteToken = data['delete_token'] as String?;
        final String? returnedPublicId = data['public_id'] as String?;
        if (url != null) {
          return <String, String>{
            'url': url,
            if (deleteToken != null) 'deleteToken': deleteToken,
            if (returnedPublicId != null) 'publicId': returnedPublicId,
          };
        }
      }
      // Log server response for debugging
      // ignore: avoid_print
      print('Cloudinary upload failed ${resp.statusCode}: $body');
      return null;
    } catch (e) {
      // ignore: avoid_print
      print('Cloudinary upload error: $e');
      return null;
    }
  }

  static Future<bool> deleteByToken(String deleteToken) async {
    try {
      final http.Response resp = await http.post(
        Uri.parse('https://api.cloudinary.com/v1_1/' + _cloudName + '/delete_by_token'),
        body: <String, String>{
          'token': deleteToken,
        },
      );
      if (resp.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(resp.body) as Map<String, dynamic>;
        return (data['result'] as String?) == 'ok';
      }
      // ignore: avoid_print
      print('Cloudinary delete_by_token failed ${resp.statusCode}: ${resp.body}');
      return false;
    } catch (e) {
      // ignore: avoid_print
      print('Cloudinary delete_by_token error: $e');
      return false;
    }
  }
}
