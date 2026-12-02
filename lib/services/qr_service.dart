import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class QRService extends GetxService {
  late BarcodeScanner barcodeScanner;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    barcodeScanner = BarcodeScanner(formats: [BarcodeFormat.qrCode]);
  }

  Future<bool> _checkPermissions() async {
    try {
      final cameraStatus = await Permission.camera.status;

      if (!cameraStatus.isGranted) {
        final result = await Permission.camera.request();
        if (!result.isGranted) {
          Get.snackbar(
            'Permission requise',
            'La permission caméra est nécessaire pour scanner les QR codes',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
          return false;
        }
      }

      return true;
    } catch (e) {
      Get.snackbar('Erreur', 'Erreur de permission: $e');
      return false;
    }
  }

  Future<String?> scanFromCamera() async {
    if (!await _checkPermissions()) return null;

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        Get.snackbar('Erreur', 'Aucune caméra disponible');
        return null;
      }

      final firstCamera = cameras.first;
      final controller = CameraController(
        firstCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await controller.initialize();

      String? scannedResult;

      await Get.dialog(
        Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 400,
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                    child: CameraPreview(controller),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Get.back(),
                          child: Text('Annuler'),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            try {
                              final image = await controller.takePicture();
                              final result = await _processImage(File(image.path));
                              scannedResult = result;
                              Get.back();
                            } catch (e) {
                              Get.snackbar('Erreur', 'Erreur lors de la capture: $e');
                            }
                          },
                          child: Text('Capturer'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        barrierDismissible: false,
      );

      await controller.dispose();
      return scannedResult;
    } catch (e) {
      Get.snackbar('Erreur', 'Impossible d\'accéder à la caméra: $e');
      return null;
    }
  }

  Future<String?> scanFromGallery() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );

      if (pickedFile != null) {
        return await _processImage(File(pickedFile.path));
      }
      return null;
    } catch (e) {
      Get.snackbar('Erreur', 'Impossible de lire l\'image: $e');
      return null;
    }
  }

  Future<String?> _processImage(File image) async {
    try {
      final inputImage = InputImage.fromFile(image);
      final barcodes = await barcodeScanner.processImage(inputImage);

      if (barcodes.isNotEmpty) {
        for (final barcode in barcodes) {
          if (barcode.displayValue != null) {
            return barcode.displayValue!;
          }
        }
      }

      Get.snackbar(
        'Aucun QR code',
        'Aucun QR code détecté dans l\'image',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return null;
    } catch (e) {
      Get.snackbar('Erreur', 'Erreur lors du scan: $e');
      return null;
    }
  }

  @override
  void onClose() {
    barcodeScanner.close();
    super.onClose();
  }
}