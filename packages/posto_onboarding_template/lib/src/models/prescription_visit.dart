import 'dart:typed_data';

class PatientVisit {
  final String id;
  final String? supabaseId;
  final String patientName;
  final String patientPhone;
  final String organizationId;
  final String? imageBase64;
  final String? imageUrl;
  final DateTime visitDate;
  final bool synced;

  PatientVisit({
    required this.id,
    this.supabaseId,
    required this.patientName,
    required this.patientPhone,
    required this.organizationId,
    this.imageBase64,
    this.imageUrl,
    required this.visitDate,
    this.synced = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'supabase_id': supabaseId,
      'patient_name': patientName,
      'patient_phone': patientPhone,
      'organization_id': organizationId,
      'image_base64': imageBase64,
      'image_url': imageUrl,
      'visit_date': visitDate.toIso8601String(),
      'synced': synced,
    };
  }

  factory PatientVisit.fromJson(Map<String, dynamic> json) {
    return PatientVisit(
      id: json['id'] as String,
      supabaseId: json['supabase_id'] as String?,
      patientName: json['patient_name'] as String,
      patientPhone: json['patient_phone'] as String,
      organizationId: json['organization_id'] as String? ?? '',
      imageBase64: json['image_base64'] as String?,
      imageUrl: json['image_url'] as String?,
      visitDate: DateTime.parse(json['visit_date'] as String),
      synced: json['synced'] as bool? ?? false,
    );
  }

  PatientVisit copyWith({
    String? id,
    String? supabaseId,
    String? patientName,
    String? patientPhone,
    String? organizationId,
    String? imageBase64,
    String? imageUrl,
    DateTime? visitDate,
    bool? synced,
  }) {
    return PatientVisit(
      id: id ?? this.id,
      supabaseId: supabaseId ?? this.supabaseId,
      patientName: patientName ?? this.patientName,
      patientPhone: patientPhone ?? this.patientPhone,
      organizationId: organizationId ?? this.organizationId,
      imageBase64: imageBase64 ?? this.imageBase64,
      imageUrl: imageUrl ?? this.imageUrl,
      visitDate: visitDate ?? this.visitDate,
      synced: synced ?? this.synced,
    );
  }

  Uint8List? getImageBytes() {
    if (imageBase64 != null && imageBase64!.isNotEmpty) {
      try {
        return _base64Decode(imageBase64!);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  static Uint8List _base64Decode(String input) {
    final base64Url = input.replaceAll('-', '+').replaceAll('_', '/');
    final paddingNeeded = base64Url.length % 4;
    final padded =
        paddingNeeded == 0 ? base64Url : base64Url + '=' * (4 - paddingNeeded);
    return Uint8List.fromList(_base64ToBytes(padded));
  }

  static List<int> _base64ToBytes(String input) {
    const base64Chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
    final bytes = <int>[];
    var i = 0;
    while (i < input.length) {
      final c1 = base64Chars.indexOf(input[i++]);
      final c2 = base64Chars.indexOf(input[i++]);
      final c3 = base64Chars.indexOf(input[i++]);
      final c4 = base64Chars.indexOf(input[i++]);
      bytes.add((c1 << 2) | (c2 >> 4));
      if (c3 != 64) {
        bytes.add(((c2 & 15) << 4) | (c3 >> 2));
        if (c4 != 64) {
          bytes.add(((c3 & 3) << 6) | c4);
        }
      }
    }
    return bytes;
  }
}
