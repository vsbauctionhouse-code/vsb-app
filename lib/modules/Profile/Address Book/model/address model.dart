class AddressResponse {
  int? code;
  String? message;
  List<Address>? data;

  AddressResponse({
    this.code,
    this.message,
    this.data,
  });

  AddressResponse.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    message = json['message'];
    data = json['data'] != null
        ? List<Address>.from(
      json['data'].map((x) => Address.fromJson(x)),
    )
        : [];
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'message': message,
      'data': data?.map((e) => e.toJson()).toList(),
    };
  }
}

class Address {
  String? id;
  String? addressLine1;
  String? addressLine2;
  String? locality;
  String? pincode;
  String? addressType;
  bool? isPrimary;
  bool? isActive;

  List<double>? coordinates;

  Address({
    this.id,
    this.addressLine1,
    this.addressLine2,
    this.locality,
    this.pincode,
    this.addressType,
    this.isPrimary,
    this.isActive,
    this.coordinates,
  });

  Address.fromJson(Map<String, dynamic> json) {
    id = json['_id'];
    addressLine1 = json['addressLine1'];
    addressLine2 = json['addressLine2'];
    locality = json['locality'];
    pincode = json['pincode'];
    addressType = json['addressType'];
    isPrimary = json['isPrimary'];
    isActive = json['isActive'];
    coordinates = json['coordinates'] != null
        ? List<double>.from(json['coordinates'])
        : null;
  }


  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'locality': locality,
      'pincode': pincode,
      'addressType': addressType,
      'isPrimary': isPrimary,
      'isActive': isActive,
      'coordinates': coordinates,
    };
  }
}