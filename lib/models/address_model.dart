class AddressModel {
  final String id;
  final String fullName;
  final String phone;
  final String street;
  final String city;
  final String postalCode;
  final String? additionalInfo;

  AddressModel({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.street,
    required this.city,
    required this.postalCode,
    this.additionalInfo,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'phone': phone,
      'street': street,
      'city': city,
      'postalCode': postalCode,
      'additionalInfo': additionalInfo,
    };
  }

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      id: map['id'] as String,
      fullName: map['fullName'] as String,
      phone: map['phone'] as String,
      street: map['street'] as String,
      city: map['city'] as String,
      postalCode: map['postalCode'] as String,
      additionalInfo: map['additionalInfo'] as String?,
    );
  }

  String get fullAddress => '$street, $city $postalCode';
}


