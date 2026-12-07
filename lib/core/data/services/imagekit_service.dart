
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ImageKitService {
  static const String _publicKey =
      'public_V6L1X43TvGma7rOQjfajxgg8KdQ=';

  static const String _authUrl =
      'https://vogora-imagekit-auth.ktz2452004.workers.dev/';

  static const String _uploadUrl =
      'https://upload.imagekit.io/api/v1/files/upload';

  final FirebaseAuth _firebaseAuth;

  ImageKitService({
    FirebaseAuth? firebaseAuth,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  Future<String> uploadProfilePhoto(XFile image) async {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    // Get Firebase ID token.
    final idToken = await user.getIdToken();

    if (idToken == null || idToken.isEmpty) {
      throw Exception('Unable to authenticate user.');
    }

    // Request ImageKit authentication from Cloudflare Worker.
    final authResponse = await http
        .post(
      Uri.parse(_authUrl),
      headers: {
        'Authorization': 'Bearer $idToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({}),
    )
        .timeout(const Duration(seconds: 30));

    if (authResponse.statusCode != 200) {
      throw Exception(
        'Unable to get upload authentication: '
            '${authResponse.statusCode}',
      );
    }

    final authData = jsonDecode(authResponse.body);

    if (authData is! Map<String, dynamic> ||
        authData['token'] == null ||
        authData['expire'] == null ||
        authData['signature'] == null) {
      throw Exception('Invalid ImageKit authentication response.');
    }

    // Prepare ImageKit upload.
    final extension = image.name.contains('.')
        ? image.name.split('.').last
        : 'jpg';

    final fileName =
        'profile_${user.uid}_${DateTime.now().millisecondsSinceEpoch}.$extension';

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(_uploadUrl),
    );

    request.fields.addAll({
      'publicKey': _publicKey,
      'token': authData['token'].toString(),
      'expire': authData['expire'].toString(),
      'signature': authData['signature'].toString(),
      'fileName': fileName,
      'folder': '/profile_photos',
      'useUniqueFileName': 'true',
    });

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        image.path,
      ),
    );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 60),
    );

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Image upload failed: ${response.body}',
      );
    }

    final uploadData = jsonDecode(response.body);

    final imageUrl = uploadData['url'];

    if (imageUrl is! String || imageUrl.isEmpty) {
      throw Exception('ImageKit did not return an image URL.');
    }

    return imageUrl;
  }
}
