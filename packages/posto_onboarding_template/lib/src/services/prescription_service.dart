import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/prescription_visit.dart';
import '../data/sync/sync_service.dart';
import 'connectivity_service.dart';

class PrescriptionService {
  static final PrescriptionService _instance = PrescriptionService._internal();
  factory PrescriptionService() => _instance;
  PrescriptionService._internal();

  static const String _visitsKey = 'prescription_visits';
  static const String _imgKeyPrefix = 'visit_img_';
  static const int _maxImageDimension = 1024;
  static const int _jpegQuality = 85;

  List<PatientVisit> _visits = [];
  bool _loaded = false;
  bool _backgroundSyncEnabled = false;
  Timer? _retryTimer;
  final Completer<void> _loadCompleter = Completer<void>();
  // In-memory cache of decoded image bytes keyed by visit id / supabase id.
  final Map<String, Uint8List> _imageCache = {};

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

  /// Persists ONLY lightweight metadata. Image bytes are stored separately
  /// (see [_saveLocalImage]) so a large image can never make the whole visit
  /// list fail to save — this is what previously caused offline records to
  /// disappear after a restart (localStorage quota overflow).
  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = _visits.map((v) {
      final json = v.toJson();
      json['image_base64'] = null;
      return jsonEncode(json);
    }).toList();
    try {
      await prefs.setStringList(_visitsKey, raw);
    } catch (e) {
      debugPrint('Failed to persist patient visits: $e');
    }
  }

  static String _imgKey(String id) => '$_imgKeyPrefix$id';

  Future<void> _saveLocalImage(String id, Uint8List bytes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_imgKey(id), base64UrlEncode(bytes));
    } catch (e) {
      debugPrint('Failed to cache image locally: $e');
    }
  }

  Future<Uint8List?> _getLocalImage(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final s = prefs.getString(_imgKey(id));
      if (s == null || s.isEmpty) return null;
      return base64Url.decode(s);
    } catch (_) {
      return null;
    }
  }

  Future<void> _deleteLocalImage(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_imgKey(id));
    } catch (_) {}
  }

  /// Resolves the image bytes for a visit from the in-memory/server copy or
  /// the local per-record cache. Returns null when no image is available.
  ///
  /// The local cache is keyed by the visit's local id and, once synced, also
  /// by its Supabase id. This keeps images viewable offline even after the
  /// record has been synced (when the in-memory `imageBase64` is dropped from
  /// the persisted metadata and the visit id switches to the Supabase id).
  Future<Uint8List?> loadVisitImageBytes(PatientVisit visit) async {
    final cacheKey = visit.supabaseId ?? visit.id;
    final cached = _imageCache[cacheKey] ?? _imageCache[visit.id];
    if (cached != null && cached.isNotEmpty) return cached;

    if (visit.imageBase64 != null && visit.imageBase64!.isNotEmpty) {
      try {
        final bytes = visit.getImageBytes();
        if (bytes != null && bytes.isNotEmpty) {
          _imageCache[visit.id] = bytes;
          if (cacheKey != visit.id) _imageCache[cacheKey] = bytes;
          return bytes;
        }
      } catch (_) {}
    }
    final local = await _getLocalImage(visit.id);
    if (local != null && local.isNotEmpty) {
      _imageCache[visit.id] = local;
      if (cacheKey != visit.id) _imageCache[cacheKey] = local;
      return local;
    }
    final supabaseId = visit.supabaseId;
    if (supabaseId != null && supabaseId.isNotEmpty && supabaseId != visit.id) {
      final remote = await _getLocalImage(supabaseId);
      if (remote != null && remote.isNotEmpty) {
        _imageCache[supabaseId] = remote;
        _imageCache[visit.id] = remote;
        return remote;
      }
    }
    // Fallback: fetch image from Supabase on demand and cache locally.
    if (supabaseId != null && supabaseId.isNotEmpty && ConnectivityService().isOnline) {
      try {
        final row = await _supabase
            .from('patient_visits')
            .select('image_base64')
            .eq('id', supabaseId)
            .maybeSingle();
        final b64 = row?['image_base64'] as String?;
        if (b64 != null && b64.isNotEmpty) {
          final bytes = base64Url.decode(b64);
          if (bytes.isNotEmpty) {
            await _saveLocalImage(supabaseId, bytes);
            if (supabaseId != visit.id) await _saveLocalImage(visit.id, bytes);
            _imageCache[supabaseId] = bytes;
            _imageCache[visit.id] = bytes;
            return bytes;
          }
        }
      } catch (_) {}
    }
    return null;
  }

  /// Starts background synchronization. Safe to call multiple times.
  ///
  /// - Retries any locally-created/edited visits that have not yet reached
  ///   Supabase as soon as connectivity returns.
  /// - Also runs a periodic retry as a safety net in case a connectivity
  ///   event is missed (the browser can report "online" while still offline).
  void enableBackgroundSync() {
    if (_backgroundSyncEnabled) return;
    _backgroundSyncEnabled = true;

    // React to connectivity changes immediately.
    ConnectivityService().addListener(_onConnectivityChanged);

    // Periodic safety-net retry every 20 seconds.
    _retryTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      retryPendingVisits();
    });

    // Kick off an initial retry shortly after launch.
    Future.delayed(const Duration(seconds: 3), retryPendingVisits);
  }

  void _onConnectivityChanged() {
    if (ConnectivityService().isOnline) {
      retryPendingVisits();
    }
  }

  /// Stops the background sync engine (timers + connectivity listener).
  void disposeBackgroundSync() {
    _retryTimer?.cancel();
    _retryTimer = null;
    ConnectivityService().removeListener(_onConnectivityChanged);
    _backgroundSyncEnabled = false;
  }

  /// Pushes every locally-stored visit that has not been synced yet.
  /// Returns the number of visits that are now synced.
  Future<int> retryPendingVisits() async {
    await _initLoad();
    if (!ConnectivityService().isOnline) return 0;

    final pending = _visits.where((v) => !v.synced).toList();
    var syncedCount = 0;
    for (final visit in pending) {
      final bytes = await loadVisitImageBytes(visit);
      final ok = await _syncToSupabase(visit, bytes);
      if (ok) syncedCount++;
    }
    return syncedCount;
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
          .select('id,patient_name,patient_phone,organization_id,visit_date')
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

      // Merge: never discard local visits that have not been synced yet
      // (created/edited while offline). Server rows win for synced records.
      final unsyncedLocals = _visits.where((v) => !v.synced).toList();
      final merged = <String, PatientVisit>{};
      for (final v in visits) {
        merged[v.supabaseId ?? v.id] = v;
      }
      for (final v in unsyncedLocals) {
        merged[v.supabaseId ?? v.id] = v;
      }
      _visits = merged.values.toList()
        ..sort((a, b) => b.visitDate.compareTo(a.visitDate));
      await _persist();
      return _visits;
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
          .select('id,patient_name,patient_phone,organization_id,visit_date')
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

    final visit = PatientVisit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientName: patientName.trim(),
      patientPhone: patientPhone.trim(),
      organizationId: organizationId,
      imageBase64: null,
      visitDate: DateTime.now(),
      synced: false,
    );

    _visits.insert(0, visit);
    // Cache the image separately so the (tiny) metadata list always persists.
    await _saveLocalImage(visit.id, finalBytes);
    await _persist();

    // Try an immediate push when online; otherwise the background sync
    // engine will flush it automatically once connectivity returns.
    if (ConnectivityService().isOnline) {
      await _syncToSupabase(visit, finalBytes);
    }

    return visit.id;
  }

  Future<bool> _syncToSupabase(
      PatientVisit visit, Uint8List? imageBytes) async {
    try {
      String? imageBase64;
      if (imageBytes != null && imageBytes.isNotEmpty) {
        imageBase64 = base64UrlEncode(imageBytes);
      } else if (visit.imageBase64 != null && visit.imageBase64!.isNotEmpty) {
        imageBase64 = visit.imageBase64;
      }

      final payload = <String, dynamic>{
        'organization_id': visit.organizationId,
        'patient_name': visit.patientName,
        'patient_phone': visit.patientPhone,
        'image_base64': imageBase64,
        'visit_date': visit.visitDate.toIso8601String(),
      };

      await _initLoad();
      final index = _visits.indexWhere((v) => v.id == visit.id);

      // Already has a server id -> update in place (do NOT duplicate).
      if (visit.supabaseId != null) {
        await _supabase
            .from('patient_visits')
            .update(payload)
            .eq('id', visit.supabaseId!);
        if (index != -1) {
          _visits[index] = visit.copyWith(
            imageBase64: imageBase64,
            synced: true,
          );
          // Keep a local copy keyed by the Supabase id so the image stays
          // viewable offline after the metadata's image_base64 is dropped.
          if (imageBase64 != null && imageBase64.isNotEmpty) {
            await _saveLocalImage(
              visit.supabaseId!,
              base64Url.decode(imageBase64),
            );
          }
          await _persist();
        }
        return true;
      }

      // New local visit -> insert and capture the generated server id.
      final response = await _supabase
          .from('patient_visits')
          .insert(payload)
          .select('id,patient_name,patient_phone,organization_id,visit_date')
          .single();

      final supabaseId = response['id'] as String;
      if (index != -1) {
        _visits[index] = visit.copyWith(
          supabaseId: supabaseId,
          imageBase64: imageBase64,
          synced: true,
        );
        // Cache the image under the Supabase id for offline viewing.
        if (imageBase64 != null && imageBase64.isNotEmpty) {
          await _saveLocalImage(
            supabaseId,
            base64Url.decode(imageBase64),
          );
        }
        await _persist();
      }
      return true;
    } catch (_) {
      // Offline or error — visit stays local with synced=false and will be
      // retried automatically by the background sync engine.
      return false;
    }
  }

  Future<bool> deleteVisit(String id) async {
    await _initLoad();
    final index = _visits.indexWhere((v) => v.id == id);
    if (index == -1) return false;
    final visit = _visits[index];

    if (visit.supabaseId != null) {
      if (ConnectivityService().isOnline) {
        try {
          final sbId = visit.supabaseId!;
          await _supabase.from('patient_visits').delete().eq('id', sbId);
        } catch (_) {
          // Remote delete failed unexpectedly — queue it so it is retried.
          await SyncService().queueForSync(
            targetTable: 'patient_visits',
            operation: SyncOperation.delete,
            data: {'id': visit.supabaseId},
          );
        }
      } else {
        // Offline: queue the delete so it replays when back online.
        await SyncService().queueForSync(
          targetTable: 'patient_visits',
          operation: SyncOperation.delete,
          data: {'id': visit.supabaseId},
        );
      }
    }

    _visits.removeAt(index);
    await _deleteLocalImage(id);
    await _persist();
    return true;
  }

  /// Updates an existing visit locally and marks it for background sync.
  /// The change is pushed to Supabase immediately when online, otherwise it
  /// is synced automatically once connectivity returns.
  Future<bool> updateVisit(PatientVisit updated) async {
    await _initLoad();
    final index = _visits.indexWhere((v) => v.id == updated.id);
    if (index == -1) return false;

    final marked = updated.copyWith(synced: false);
    _visits[index] = marked;
    await _persist();

    if (ConnectivityService().isOnline) {
      final bytes = await loadVisitImageBytes(marked);
      await _syncToSupabase(marked, bytes);
    }
    return true;
  }

  bool imageExists(String? imageBase64) {
    return imageBase64 != null && imageBase64.isNotEmpty;
  }
}
