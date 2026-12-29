import '../shop_info.dart';

// The contact details and the bank account. The admin can change them.
class ShopDetails {
  final String phone;
  final String email;
  final String address;
  final String hours;
  final double latitude; // place of the shop on the map
  final double longitude;

  // Bank account that customers send money to. Empty until the admin adds it.
  final String bankName;
  final String bankTitle; // name of the owner of the account
  final String bankNumber;

  // If nothing was saved yet, the details of shop_info.dart are used
  const ShopDetails({
    this.phone = ShopInfo.phone,
    this.email = ShopInfo.email,
    this.address = ShopInfo.address,
    this.hours = ShopInfo.hours,
    this.latitude = ShopInfo.latitude,
    this.longitude = ShopInfo.longitude,
    this.bankName = '',
    this.bankTitle = '',
    this.bankNumber = '',
  });

  factory ShopDetails.fromMap(Map<String, dynamic> map) {
    return ShopDetails(
      phone: map['phone'],
      email: map['email'],
      address: map['address'],
      hours: map['hours'],
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      bankName: map['bankName'] ?? '',
      bankTitle: map['bankTitle'] ?? '',
      bankNumber: map['bankNumber'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'phone': phone,
      'email': email,
      'address': address,
      'hours': hours,
      'latitude': latitude,
      'longitude': longitude,
      'bankName': bankName,
      'bankTitle': bankTitle,
      'bankNumber': bankNumber,
    };
  }
}
