import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final CloudinaryPublic _cloudinary = CloudinaryPublic('armobile', 'AR_Mobile', cache: false);
  final Uuid _uuid = const Uuid();

  Future<String> uploadMobileImage(dynamic imageFile, String mobileId) async {
    try {
      final String fileName = '${_uuid.v4()}_$mobileId';
      
      CloudinaryResponse response;
      
      // Handle XFile (Cross-platform)
      if (imageFile.runtimeType.toString().contains('XFile')) {
         response = await _cloudinary.uploadFile(
          await CloudinaryFile.fromFutureByteData(
            (imageFile).readAsBytes(), 
            identifier: 'mobile_images/$fileName',
            resourceType: CloudinaryResourceType.Image,
          ),
        );
      } 
      // Handle legacy dart:io File (Mobile only)
      else if (imageFile is File) {
         response = await _cloudinary.uploadFile(
          CloudinaryFile.fromFile(
            imageFile.path, 
            folder: 'mobile_images',
            publicId: fileName,
            resourceType: CloudinaryResourceType.Image,
          ),
        );
      } else {
        throw Exception('Unsupported image file type');
      }

      return response.secureUrl;
    } catch (e) {
      print('StorageService Error (uploadMobileImage): $e');
      throw Exception('Image upload failed. Please check your internet connection. ${e.toString()}');
    }
  }

  Future<void> deleteMobileImage(String imageUrl) async {
    // Client-side deletion is restricted for security in unsigned mode.
    // To implement strict deletion, a backend server with Cloudinary API Secret is required.
    // For this app, we will skip deletion to avoid exposing secrets.
    print('StorageService: Deletion skipped for Cloudinary image (requires backend).');
  }
}

