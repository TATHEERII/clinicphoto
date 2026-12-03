import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/camera_capture_page.dart';
import '../widgets/patient_info_dialog.dart';

class PrescriptionCameraButton extends StatelessWidget {
  const PrescriptionCameraButton({super.key});

  Future<void> _onCapturePressed(BuildContext context) async {
    final orgId = AuthService().currentOrganizationId;
    if (orgId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No organization selected')),
      );
      return;
    }

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const PatientInfoDialog(),
    );

    if (result == null || !context.mounted) return;

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CameraCapturePage(
          patientName: result['patientName']!,
          patientPhone: result['patientPhone']!,
          organizationId: orgId,
        ),
      ),
    );

    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Prescription saved successfully'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        icon: const Icon(Icons.camera_alt, size: 20),
        label: const Text('Capture Prescription'),
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: () => _onCapturePressed(context),
      ),
    );
  }
}
