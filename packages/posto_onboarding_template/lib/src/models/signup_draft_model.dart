class SignupDraft {
  final String orgName;
  final String fullName;
  final String phone;
  final String phoneDialCode;
  final String email;
  final String language;
  final String businessType;
  final bool isSoloOperator;
  final bool termsAccepted;

  const SignupDraft({
    this.orgName = '',
    this.fullName = '',
    this.phone = '',
    this.phoneDialCode = '+92',
    this.email = '',
    this.language = '',
    this.businessType = '',
    this.isSoloOperator = false,
    this.termsAccepted = false,
  });

  factory SignupDraft.fromMap(Map<String, dynamic> map) {
    return SignupDraft(
      orgName: map['orgName'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      phoneDialCode: map['phoneDialCode'] as String? ?? '+92',
      email: map['email'] as String? ?? '',
      language: map['language'] as String? ?? '',
      businessType: map['businessType'] as String? ?? '',
      isSoloOperator: map['isSoloOperator'] as bool? ?? false,
      termsAccepted: map['termsAccepted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orgName': orgName,
      'fullName': fullName,
      'phone': phone,
      'phoneDialCode': phoneDialCode,
      'email': email,
      'language': language,
      'businessType': businessType,
      'isSoloOperator': isSoloOperator,
      'termsAccepted': termsAccepted,
    };
  }

  SignupDraft copyWith({
    String? orgName,
    String? fullName,
    String? phone,
    String? phoneDialCode,
    String? email,
    String? language,
    String? businessType,
    bool? isSoloOperator,
    bool? termsAccepted,
  }) {
    return SignupDraft(
      orgName: orgName ?? this.orgName,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      phoneDialCode: phoneDialCode ?? this.phoneDialCode,
      email: email ?? this.email,
      language: language ?? this.language,
      businessType: businessType ?? this.businessType,
      isSoloOperator: isSoloOperator ?? this.isSoloOperator,
      termsAccepted: termsAccepted ?? this.termsAccepted,
    );
  }
}
