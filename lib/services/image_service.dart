import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

class ImageService {
  static Future<String> imageToBase64(File imageFile) async {
    try {
      List<int> imageBytes = await imageFile.readAsBytes();
      String base64Image = base64Encode(imageBytes);
      return 'data:image/jpeg;base64,$base64Image';
    } catch (e) {
      throw 'Erreur conversion image: $e';
    }
  }

  static Widget base64ToImage(String base64String) {
    try {
      return Image.memory(
        base64Decode(base64String.split(',').last),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Icon(Icons.error, color: Colors.red);
        },
      );
    } catch (e) {
      return Icon(Icons.broken_image, color: Colors.red);
    }
  }

  static Widget buildBase64Image(String base64String, {double? width, double? height}) {
    return Container(
      width: width,
      height: height,
      child: base64ToImage(base64String),
    );
  }

  // Vérifier si une string est en base64
  static bool isBase64(String imageString) {
    return imageString.startsWith('data:image');
  }
}