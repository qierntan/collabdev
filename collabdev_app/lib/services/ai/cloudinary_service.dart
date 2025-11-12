import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';

class CloudinaryService {
  static const String _cloudName = "dhbrpulbe";
  static const String _apiKey = "152345661937471";
  static const String _apiSecret = "V_2S87Dozx5KUHGz1Cn7iRki4GQ";

  /// Fetch profile image from Cloudinary
  Future<String?> fetchProfileImage(String userEmail) async {
    try {
      final String basicAuth =
          'Basic ${base64Encode(utf8.encode('$_apiKey:$_apiSecret'))}';
      final Uri url = Uri.parse(
        "https://api.cloudinary.com/v1_1/$_cloudName/resources/image/upload?prefix=seaofhope/images/profile/$userEmail",
      );

      final response = await http.get(
        url,
        headers: {'Authorization': basicAuth},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List resources = data['resources'];
        if (resources.isNotEmpty) {
          return resources.first['secure_url'];
        }
      } else {
        throw Exception("Failed to fetch profile image: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error fetching profile image: $e");
    }
    return null;
  }

  /// Upload profile image to Cloudinary
  Future<void> uploadProfileImage(String userEmail, File imageFile) async {
    try {
      const String cloudinaryUrl =
          "https://api.cloudinary.com/v1_1/$_cloudName/image/upload";
      const String uploadPreset = "seaofhope";

      final request = http.MultipartRequest('POST', Uri.parse(cloudinaryUrl));
      request.fields['upload_preset'] = uploadPreset;
      request.fields['folder'] = 'seaofhope/images/profile';
      request.fields['public_id'] = userEmail;
      request.fields['api_key'] = _apiKey;
      request.fields['timestamp'] =
          DateTime.now().millisecondsSinceEpoch.toString();

      // Generate a signature using your API secret
      final String signature = _generateSignature({
        'upload_preset': uploadPreset,
        'folder': 'seaofhope/images/profile',
        'public_id': userEmail,
        'timestamp': request.fields['timestamp']!,
      });

      request.fields['signature'] = signature;

      // Add the file
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      final response = await request.send();
      if (response.statusCode != 200) {
        final responseBody = await response.stream.bytesToString();
        throw Exception("Failed to upload image: $responseBody");
      }
    } catch (e) {
      throw Exception("Error uploading profile image: $e");
    }
  }

  Future<String> uploadWorkshopImage(String workshopId, File imageFile) async {
    try {
      const String cloudinaryUrl =
          "https://api.cloudinary.com/v1_1/$_cloudName/image/upload";
      const String uploadPreset = "seaofhope";

      final request = http.MultipartRequest('POST', Uri.parse(cloudinaryUrl));
      request.fields['upload_preset'] = uploadPreset;
      request.fields['folder'] = "seaofhope/images/workshop";
      request.fields['public_id'] = workshopId;
      request.fields['api_key'] = _apiKey;
      request.fields['timestamp'] =
          DateTime.now().millisecondsSinceEpoch.toString();

      // Generate a signature using your API secret
      final String signature = _generateSignature({
        'upload_preset': uploadPreset,
        'folder': "seaofhope/images/workshop",
        'public_id': workshopId,
        'timestamp': request.fields['timestamp']!,
      });

      request.fields['signature'] = signature;

      // Add the file
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final responseData = jsonDecode(responseBody);
        return responseData['secure_url']; // Return the secure URL of the uploaded image
      } else {
        final responseBody = await response.stream.bytesToString();
        throw Exception("Failed to upload image: $responseBody");
      }
    } catch (e) {
      throw Exception("Error uploading workshop image: $e");
    }
  }

  Future<String> uploadBottleImage(String bottleId, File imageFile) async {
    try {
      const String cloudinaryUrl =
          "https://api.cloudinary.com/v1_1/$_cloudName/image/upload";
      const String uploadPreset = "seaofhope";

      final request = http.MultipartRequest('POST', Uri.parse(cloudinaryUrl));
      request.fields['upload_preset'] = uploadPreset;
      request.fields['folder'] = "seaofhope/images/bottles";
      request.fields['public_id'] = bottleId;
      request.fields['api_key'] = _apiKey;
      request.fields['timestamp'] =
          DateTime.now().millisecondsSinceEpoch.toString();

      // Generate a signature using your API secret
      final String signature = _generateSignature({
        'upload_preset': uploadPreset,
        'folder': "seaofhope/images/bottles",
        'public_id': bottleId,
        'timestamp': request.fields['timestamp']!,
      });

      request.fields['signature'] = signature;

      // Add the file
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final responseData = jsonDecode(responseBody);
        return responseData['secure_url']; // Return the secure URL of the uploaded image
      } else {
        final responseBody = await response.stream.bytesToString();
        throw Exception("Failed to upload image: $responseBody");
      }
    } catch (e) {
      throw Exception("Error uploading bottle image: $e");
    }
  }

  Future<String> uploadBottleIcon(String bottleId, File iconFile) async {
    try {
      const String cloudinaryUrl =
          "https://api.cloudinary.com/v1_1/$_cloudName/image/upload";
      const String uploadPreset = "seaofhope";

      final request = http.MultipartRequest('POST', Uri.parse(cloudinaryUrl));
      request.fields['upload_preset'] = uploadPreset;
      request.fields['folder'] = "seaofhope/images/bottle_icons";
      request.fields['public_id'] = "${bottleId}_icon";
      request.fields['api_key'] = _apiKey;
      request.fields['timestamp'] =
          DateTime.now().millisecondsSinceEpoch.toString();

      // Generate a signature using your API secret
      final String signature = _generateSignature({
        'upload_preset': uploadPreset,
        'folder': "seaofhope/images/bottle_icons",
        'public_id': "${bottleId}_icon",
        'timestamp': request.fields['timestamp']!,
      });

      request.fields['signature'] = signature;

      // Add the file
      request.files.add(
        await http.MultipartFile.fromPath('file', iconFile.path),
      );

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final responseData = jsonDecode(responseBody);
        return responseData['secure_url']; // Return the secure URL of the uploaded icon
      } else {
        final responseBody = await response.stream.bytesToString();
        throw Exception("Failed to upload icon: $responseBody");
      }
    } catch (e) {
      throw Exception("Error uploading bottle icon: $e");
    }
  }

  Future<String?> fetchBottleImage(String bottleId) async {
    try {
      final String basicAuth =
          'Basic ${base64Encode(utf8.encode('$_apiKey:$_apiSecret'))}';
      final Uri url = Uri.parse(
        "https://api.cloudinary.com/v1_1/$_cloudName/resources/image/upload?prefix=seaofhope/images/bottles/$bottleId",
      );

      final response = await http.get(
        url,
        headers: {'Authorization': basicAuth},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List resources = data['resources'];
        if (resources.isNotEmpty) {
          return resources
              .first['secure_url']; // Return the secure URL of the bottle image
        }
      } else {
        throw Exception("Failed to fetch bottle image: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error fetching bottle image: $e");
    }
    return null;
  }

  Future<String?> fetchBottleIconImage(String bottleIconId) async {
    try {
      final String basicAuth =
          'Basic ${base64Encode(utf8.encode('$_apiKey:$_apiSecret'))}';
      final Uri url = Uri.parse(
        "https://api.cloudinary.com/v1_1/$_cloudName/resources/image/upload?prefix=seaofhope/images/bottle_icons/$bottleIconId",
      );

      final response = await http.get(
        url,
        headers: {'Authorization': basicAuth},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List resources = data['resources'];
        if (resources.isNotEmpty) {
          return resources
              .first['secure_url']; // Return the secure URL of the icon
        }
      } else {
        throw Exception("Failed to fetch bottle icon: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error fetching bottle icon: $e");
    }
    return null;
  }

  /// Generate a signature for Cloudinary requests
  String _generateSignature(Map<String, String> params) {
    final sortedKeys = params.keys.toList()..sort();
    final signatureString = sortedKeys
        .map((key) => "$key=${params[key]}")
        .join("&");
    final bytes = utf8.encode(signatureString + _apiSecret);
    return sha1.convert(bytes).toString(); // Use SHA-1 hashing
  }
}
