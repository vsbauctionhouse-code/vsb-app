class AddressResponse {
  int? code;
  String? message;
  AddressData? data;

  AddressResponse({
    this.code,
    this.message,
    this.data,
  });

  AddressResponse.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    message = json['message'];
    data = json['data'] != null
        ? AddressData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'message': message,
      'data': data?.toJson(),
    };
  }
}

class AddressData {
  Address? billingAddress;
  List<Address>? addresses;

  AddressData({
    this.billingAddress,
    this.addresses,
  });

  AddressData.fromJson(Map<String, dynamic> json) {
    billingAddress = json['billingAddress'] != null
        ? Address.fromJson(json['billingAddress'])
        : null;

    addresses = json['addresses'] != null
        ? List<Address>.from(
      json['addresses'].map((x) => Address.fromJson(x)),
    )
        : [];
  }

  Map<String, dynamic> toJson() {
    return {
      'billingAddress': billingAddress?.toJson(),
      'addresses': addresses?.map((e) => e.toJson()).toList(),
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
  String? addressFor;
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
    this.addressFor,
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
    addressFor = json['addressFor'];
    isPrimary = json['isPrimary'];
    isActive = json['isActive'];

    coordinates = json['coordinates'] != null
        ? List<double>.from(
      json['coordinates'].map((x) => (x as num).toDouble()),
    )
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
      'addressFor': addressFor,
      'isPrimary': isPrimary,
      'isActive': isActive,
      'coordinates': coordinates,
    };
  }
}