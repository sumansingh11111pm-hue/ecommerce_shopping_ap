class AddressModel {
  final String fullName;
  final String phone;
  final String addressLine;
  final String city;
  final String state;
  final String postalCode;

  const AddressModel({
    required this.fullName,
    required this.phone,
    required this.addressLine,
    required this.city,
    required this.state,
    required this.postalCode,
  });

  String get formattedAddress =>
      '$addressLine, $city, $state - $postalCode';
}