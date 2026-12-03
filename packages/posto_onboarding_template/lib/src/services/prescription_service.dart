import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/prescription_visit.dart';

class PrescriptionService {
  static final PrescriptionService _instance = PrescriptionService._internal();
  factory PrescriptionService() => _instance;
  PrescriptionService._internal();

  static const String _visitsKey = 'prescription_visits';
  static const int _maxImageDimension = 1024;
  static const int _jpegQuality = 85;

  List<PatientVisit> _visits = [];
  bool _loaded = false;
  final Completer<void> _loadCompleter = Completer<void>();

  SupabaseClient get _supabase => Supabase.instance.client;

  Future<void> _initLoad() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_visitsKey) ?? [];
      _visits =
          raw
              .map((e) {
                try {
                  return PatientVisit.fromJson(
                    jsonDecode(e) as Map<String, dynamic>,
                  );
                } catch (_) {
                  return null;
                }
              })
              .whereType<PatientVisit>()
              .toList();
    } catch (_) {
      _visits = [];
    }
    if (!_loadCompleter.isCompleted) {
      _loadCompleter.complete();
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = _visits.map((v) => jsonEncode(v.toJson())).toList();
    await prefs.setStringList(_visitsKey, raw);
  }

  Future<Uint8List?> resizeImageBytes(Uint8List bytes) async {
    final image = img.decodeImage(bytes);
    if (image == null) return null;

    final resized = _resizeToFit(image, _maxImageDimension);
    final encoded = img.encodeJpg(resized, quality: _jpegQuality);
    return Uint8List.fromList(encoded);
  }

  img.Image _resizeToFit(img.Image image, int maxDimension) {
    if (image.width <= maxDimension && image.height <= maxDimension) {
      return image;
    }
    final scale = maxDimension / (image.width > image.height
        ? image.width
        : image.height);
    final newWidth = (image.width * scale).round();
    final newHeight = (image.height * scale).round();
    return img.copyResize(image, width: newWidth, height: newHeight);
  }

  Future<List<PatientVisit>> getVisits() async {
    await _initLoad();
    return List.unmodifiable(_visits);
  }

  Future<List<PatientVisit>> fetchFromSupabase(
      String organizationId) async {
    try {
      final response = await _supabase
          .from('patient_visits')
          .select()
          .eq('organization_id', organizationId)
          .order('visit_date', ascending: false);

      final visits =
          (response as List<dynamic>).map((e) {
            final map = e as Map<String, dynamic>;
            return PatientVisit(
              id: map['id'] as String,
              supabaseId: map['id'] as String?,
              patientName: map['patient_name'] as String? ?? '',
              patientPhone: map['patient_phone'] as String? ?? '',
              organizationId: map['organization_id'] as String? ?? '',
              imageBase64: map['image_base64'] as String?,
              imageUrl: map['image_url'] as String?,
              visitDate: map['visit_date'] != null
                  ? DateTime.parse(map['visit_date'] as String)
                  : DateTime.now(),
              synced: true,
            );
          }).toList();

      await _initLoad();
      _visits = visits;
      await _persist();
      return visits;
    } catch (_) {
      return await getVisitsForOrganization(organizationId);
    }
  }

  Future<List<PatientVisit>> searchFromSupabase({
    required String organizationId,
    String? patientName,
    String? patientPhone,
  }) async {
    try {
      final response = await _supabase
          .from('patient_visits')
          .select()
          .eq('organization_id', organizationId)
          .order('visit_date', ascending: false);

      final allVisits = (response as List<dynamic>).map((e) {
        final map = e as Map<String, dynamic>;
        return PatientVisit(
          id: map['id'] as String,
          supabaseId: map['id'] as String?,
          patientName: map['patient_name'] as String? ?? '',
          patientPhone: map['patient_phone'] as String? ?? '',
          organizationId: map['organization_id'] as String? ?? '',
          imageBase64: map['image_base64'] as String?,
          imageUrl: map['image_url'] as String?,
          visitDate: map['visit_date'] != null
              ? DateTime.parse(map['visit_date'] as String)
              : DateTime.now(),
          synced: true,
        );
      }).toList();

      return allVisits.where((visit) {
        final nameMatch =
            patientName == null ||
            patientName.isEmpty ||
            visit.patientName.toLowerCase().contains(
              patientName.toLowerCase(),
            );
        final phoneMatch =
            patientPhone == null ||
            patientPhone.isEmpty ||
            visit.patientPhone.contains(patientPhone);
        return nameMatch && phoneMatch;
      }).toList();
    } catch (_) {
      return await searchVisits(
        organizationId: organizationId,
        patientName: patientName,
        patientPhone: patientPhone,
      );
    }
  }

  Future<List<PatientVisit>> getVisitsForOrganization(
      String organizationId) async {
    final visits = await getVisits();
    return visits
        .where((v) => v.organizationId == organizationId)
        .toList()
      ..sort((a, b) => b.visitDate.compareTo(a.visitDate));
  }

  Future<List<PatientVisit>> searchVisits({
    required String organizationId,
    String? patientName,
    String? patientPhone,
  }) async {
    final visits = await getVisitsForOrganization(organizationId);
    return visits.where((visit) {
      final nameMatch =
          patientName == null ||
          patientName.isEmpty ||
          visit.patientName.toLowerCase().contains(
            patientName.toLowerCase(),
          );
      final phoneMatch =
          patientPhone == null ||
          patientPhone.isEmpty ||
          visit.patientPhone.contains(patientPhone);
      return nameMatch && phoneMatch;
    }).toList();
  }

  Future<PatientVisit?> getVisitById(String id) async {
    await _initLoad();
    try {
      return _visits.firstWhere((v) => v.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<String> createVisit({
    required String patientName,
    required String patientPhone,
    required String organizationId,
    required XFile imageFile,
  }) async {
    await _initLoad();

    final rawBytes = await imageFile.readAsBytes();
    final resizedBytes = await resizeImageBytes(rawBytes);
    final finalBytes = resizedBytes ?? rawBytes;

    String? imageBase64;
    if (kIsWeb) {
      imageBase64 = base64UrlEncode(finalBytes);
    }

    final visit = PatientVisit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientName: patientName.trim(),
      patientPhone: patientPhone.trim(),
      organizationId: organizationId,
      imageBase64: imageBase64,
      visitDate: DateTime.now(),
      synced: false,
    );

    _visits.insert(0, visit);
    await _persist();

    await _syncToSupabase(visit, finalBytes);

    return visit.id;
  }

  Future<void> _syncToSupabase(
      PatientVisit visit, Uint8List imageBytes) async {
    try {
      final imageBase64 = base64UrlEncode(imageBytes);
      final response = await _supabase
          .from('patient_visits')
          .insert({
            'organization_id': visit.organizationId,
            'patient_name': visit.patientName,
            'patient_phone': visit.patientPhone,
            'image_base64': imageBase64,
            'visit_date': visit.visitDate.toIso8601String(),
          })
          .select()
          .single();

      final supabaseId = response['id'] as String;
      await _initLoad();
      final index = _visits.indexWhere((v) => v.id == visit.id);
      if (index != -1) {
        _visits[index] = visit.copyWith(
          supabaseId: supabaseId,
          imageBase64: imageBase64,
          synced: true,
        );
        await _persist();
      }
    } catch (_) {
      // Supabase sync failed — visit remains locally with synced=false
    }
  }

  Future<bool> deleteVisit(String id) async {
    await _initLoad();
    final index = _visits.indexWhere((v) => v.id == id);
    if (index == -1) return false;
    final visit = _visits[index];

    if (visit.supabaseId != null) {
      try {
        final sbId = visit.supabaseId!;
        await _supabase
            .from('patient_visits')
            .delete()
            .eq('id', sbId);
      } catch (_) {}
    }

    _visits.removeAt(index);
    await _persist();
    return true;
  }

  bool imageExists(String? imageBase64) {
    return imageBase64 != null && imageBase64.isNotEmpty;
  }
}
