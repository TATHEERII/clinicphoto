import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/prescription_service.dart';
import '../services/web_image_picker.dart';
import '../widgets/custom_button.dart';

class CameraCapturePage extends StatefulWidget {
  final String patientName;
  final String patientPhone;
  final String organizationId;

  const CameraCapturePage({
    super.key,
    required this.patientName,
    required this.patientPhone,
    required this.organizationId,
  });

  @override
  State<CameraCapturePage> createState() => _CameraCapturePageState();
}

class _CameraCapturePageState extends State<CameraCapturePage> {
  XFile? _imageFile;
  Uint8List? _imageBytes;
  bool _isSaving = false;
  final _picker = ImagePicker();
  final _service = PrescriptionService();

  Future<void> _captureImage(ImageSource source) async {
    setState(() {
      _imageFile = null;
      _imageBytes = null;
    });
    try {
      XFile? picked;
      Uint8List? bytes;
      if (kIsWeb) {
        if (source == ImageSource.camera) {
          bytes = await capturePhotoFromWebCamera();
        } else {
          bytes = await pickImageBytesForWeb(capture: false);
        }
        if (bytes != null) {
          picked = XFile.fromData(
            bytes,
            name: 'prescription.jpg',
            mimeType: 'image/jpeg',
          );
        }
      } else {
        picked = await _pickImage(source);
        if (picked != null) {
          bytes = await picked.readAsBytes();
        }
      }
      if (picked != null && mounted) {
        final selected = picked;
        final fileBytes = bytes ?? await selected.readAsBytes();
        if (!mounted) return;
        setState(() {
          _imageFile = selected;
          _imageBytes = fileBytes;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            source == ImageSource.camera
                ? 'Failed to open camera: $e'
                : 'Failed to open library: $e',
          ),
        ),
      );
    }
  }

  Future<XFile?> _pickImage(ImageSource source) async {
    return await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1600,
      maxHeight: 1600,
    );
  }

  Future<void> _savePrescription() async {
    if (_imageFile == null) return;
    setState(() => _isSaving = true);
    try {
      await _service.createVisit(
        patientName: widget.patientName,
        patientPhone: widget.patientPhone,
        organizationId: widget.organizationId,
        imageFile: _imageFile!,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save prescription: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildImagePreview() {
    if (kIsWeb) {
      if (_imageBytes == null) return const SizedBox.shrink();
      return InteractiveViewer(child: Image.memory(_imageBytes!));
    }
    if (_imageFile == null) return const SizedBox.shrink();
    return InteractiveViewer(child: Image.file(File(_imageFile!.path)));
  }

  @override
  void initState() {
    super.initState();
  }

  Widget _buildSourcePicker() {
    final primary = Theme.of(context).primaryColor;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long, size: 56),
            const SizedBox(height: 8),
            const Text(
              'Add prescription image',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take Photo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _captureImage(ImageSource.camera),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose from Library'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primary,
                  side: BorderSide(color: primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _captureImage(ImageSource.gallery),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Capture Prescription'),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        leading: _imageFile == null
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(false),
              )
            : null,
      ),
      body: _imageFile == null
          ? _buildSourcePicker()
          : Column(
              children: [
                Expanded(child: _buildImagePreview()),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomButton(
                        text: 'Save Prescription',
                        isLoading: _isSaving,
                        onPressed: _isSaving ? null : _savePrescription,
                      ),
                      const SizedBox(height: 12),
                      CustomButton(
                        text: 'Choose Different',
                        isSecondary: true,
                        onPressed: _isSaving
                            ? null
                            : () => setState(() {
                                  _imageFile = null;
                                  _imageBytes = null;
                                }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
