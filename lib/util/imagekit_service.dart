import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

class ImageKitService {
  static const String _publicKey = 'public_+AYmscNOG7H2/TxMYJdtOJrPRgU=';
  static const String _privateKey = 'private_bzv07ncibyS9WNWEVI9x9wPb1XA=';
  static const String _urlEndpoint = 'https://ik.imagekit.io/ZenVerse';

  /// Upload image to ImageKit and return the URL
  static Future<String?> uploadImage(File imageFile) async {
    try {
      print('=== ImageKit Upload Started ===');
      print('Public Key: $_publicKey');
      print('File Path: ${imageFile.path}');
      print('File Size: ${await imageFile.length()} bytes');

      // Read the image file
      final List<int> imageBytes = await imageFile.readAsBytes();
      
      // Generate timestamp for signature
      final int timestamp = DateTime.now().millisecondsSinceEpoch;
      final int expire = timestamp + 60000; // 1 minute expiry
      
      // Create signature using the correct format
      final String signature = _generateSignature(expire);
      
      print('Timestamp: $timestamp');
      print('Expire: $expire');
      print('Generated Signature: $signature');

      // Prepare form data using ImageKit's required format
      final Map<String, String> fields = {
        'publicKey': _publicKey,
        'signature': signature,
        'expire': expire.toString(),
        'fileName': 'event_${timestamp}_${path.basename(imageFile.path)}',
        'folder': '/event-posters/',
        'useUniqueFileName': 'true',
      };

      print('Form fields: $fields');

      // Create multipart request
      final http.MultipartRequest request = http.MultipartRequest(
        'POST',
        Uri.parse('https://upload.imagekit.io/api/v1/files/upload'),
      );

      // Add fields
      request.fields.addAll(fields);

      // Add file
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: path.basename(imageFile.path),
        ),
      );

      print('Sending upload request to ImageKit...');
      
      // Send request
      final http.StreamedResponse response = await request.send();
      final String responseBody = await response.stream.bytesToString();

      print('ImageKit Response Status: ${response.statusCode}');
      print('ImageKit Response Body: $responseBody');

      if (response.statusCode == 200) {
        final Map<String, dynamic> result = json.decode(responseBody);
        final String? imageUrl = result['url'] as String?;
        
        if (imageUrl != null) {
          print('SUCCESS: Image uploaded to ImageKit');
          print('Image URL: $imageUrl');
          return imageUrl;
        } else {
          print('ERROR: No URL in response');
          return null;
        }
      } else {
        print('ImageKit upload failed: ${response.statusCode} - $responseBody');
        return null;
      }
    } catch (e) {
      print('Error uploading image to ImageKit: $e');
      return null;
    }
  }

  /// Generate signature for ImageKit authentication
  static String _generateSignature(int expire) {
    // Remove 'private_' prefix if present
    String privateKey = _privateKey;
    if (privateKey.startsWith('private_')) {
      privateKey = privateKey.substring(8); // Remove 'private_' prefix
    }
    
    // Use the correct format: privateKey + expire
    final String data = privateKey + expire.toString();
    print('Data for signature: $data');
    
    final List<int> bytes = utf8.encode(data);
    final String signature = base64.encode(bytes);
    print('Raw signature: $signature');
    
    return signature;
  }

  /// Test ImageKit connection
  static Future<bool> testImageKitConnection() async {
    try {
      print('=== Testing ImageKit Connection ===');
      print('Public Key: $_publicKey');
      print('Private Key: $_privateKey');
      print('URL Endpoint: $_urlEndpoint');
      
      // Remove 'private_' prefix if present
      String privateKey = _privateKey;
      if (privateKey.startsWith('private_')) {
        privateKey = privateKey.substring(8);
        print('Private Key (cleaned): $privateKey');
      }
      
      // Test 1: Basic API connection
      print('\n--- Test 1: Basic API Connection ---');
      final response1 = await http.get(
        Uri.parse('https://api.imagekit.io/v1/files'),
        headers: {
          'Authorization': 'Basic ${base64.encode(utf8.encode('$privateKey:'))}',
        },
      );

      print('API Test Response Status: ${response1.statusCode}');
      print('API Test Response Body: ${response1.body}');

      // Test 2: Generate and test signature
      print('\n--- Test 2: Signature Generation ---');
      final int timestamp = DateTime.now().millisecondsSinceEpoch;
      final int expire = timestamp + 60000;
      final String signature = _generateSignature(expire);
      print('Timestamp: $timestamp');
      print('Expire: $expire');
      print('Generated Signature: $signature');

      return response1.statusCode == 200;
    } catch (e) {
      print('Error testing ImageKit connection: $e');
      return false;
    }
  }

  /// Test upload with minimal data
  static Future<bool> testMinimalUpload() async {
    try {
      print('\n=== Test Minimal Upload to ImageKit ===');
      
      // Create a simple test image (1x1 pixel PNG)
      final List<int> testImageBytes = [
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
        0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
        0x08, 0x02, 0x00, 0x00, 0x00, 0x90, 0x77, 0x53, 0xDE, 0x00, 0x00, 0x00,
        0x0C, 0x49, 0x44, 0x41, 0x54, 0x08, 0xD7, 0x63, 0xF8, 0xCF, 0x00, 0x00,
        0x03, 0x01, 0x01, 0x00, 0x18, 0xDD, 0x8D, 0xB0, 0x00, 0x00, 0x00, 0x00,
        0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82
      ];
      
      // Create a temporary file for testing
      final Directory tempDir = Directory.systemTemp;
      final File testFile = File('${tempDir.path}/test_image.png');
      await testFile.writeAsBytes(testImageBytes);
      
      print('Created test image: ${testFile.path}');
      print('Test image size: ${await testFile.length()} bytes');
      
      // Try to upload the test image
      final String? result = await uploadImage(testFile);
      
      // Clean up test file
      if (await testFile.exists()) {
        await testFile.delete();
      }
      
      if (result != null) {
        print('SUCCESS: Test upload to ImageKit worked!');
        return true;
      } else {
        print('FAILED: Test upload to ImageKit failed');
        return false;
      }
    } catch (e) {
      print('Error in minimal upload test: $e');
      return false;
    }
  }

  /// Delete image from ImageKit (if needed)
  static Future<bool> deleteImage(String fileId) async {
    try {
      print('Attempting to delete image: $fileId');
      
      // Note: Deleting from ImageKit requires server-side implementation
      print('Image deletion not implemented yet (requires server-side)');
      return false;
    } catch (e) {
      print('Error deleting image from ImageKit: $e');
      return false;
    }
  }
}
