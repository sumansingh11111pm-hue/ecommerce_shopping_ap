import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/address_model.dart';

class AddressProvider extends ChangeNotifier {
  static const String _addressesKey = 'shopeasy_saved_addresses';
  static const String _defaultAddressKey = 'shopeasy_default_address';

  List<AddressModel> _addresses = [];
  int _defaultAddressIndex = -1;
  bool _isLoaded = false;

  List<AddressModel> get addresses =>
      List.unmodifiable(_addresses);

  bool get isLoaded => _isLoaded;

  int get defaultAddressIndex => _defaultAddressIndex;

  AddressModel? get defaultAddress {
    if (_defaultAddressIndex < 0 ||
        _defaultAddressIndex >= _addresses.length) {
      return null;
    }

    return _addresses[_defaultAddressIndex];
  }

  bool isDefaultAddress(int index) {
    return index == _defaultAddressIndex;
  }

  Future<void> loadAddresses() async {
    if (_isLoaded) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedData = prefs.getString(_addressesKey);

      if (savedData != null && savedData.isNotEmpty) {
        final List<dynamic> decodedData = jsonDecode(savedData);

        _addresses = decodedData.map((item) {
          final map = Map<String, dynamic>.from(item as Map);

          return AddressModel(
            fullName: map['fullName'] as String? ?? '',
            phone: map['phone'] as String? ?? '',
            addressLine: map['addressLine'] as String? ?? '',
            city: map['city'] as String? ?? '',
            state: map['state'] as String? ?? '',
            postalCode: map['postalCode'] as String? ?? '',
          );
        }).toList();
      }

      _defaultAddressIndex =
          prefs.getInt(_defaultAddressKey) ?? -1;

      if (_addresses.isNotEmpty &&
          (_defaultAddressIndex < 0 ||
              _defaultAddressIndex >= _addresses.length)) {
        _defaultAddressIndex = 0;
      }

      if (_addresses.isEmpty) {
        _defaultAddressIndex = -1;
      }
    } catch (e) {
      debugPrint('Error loading addresses: $e');
      _addresses = [];
      _defaultAddressIndex = -1;
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> _saveAddresses() async {
    final prefs = await SharedPreferences.getInstance();

    final encodedData = jsonEncode(
      _addresses.map((address) {
        return {
          'fullName': address.fullName,
          'phone': address.phone,
          'addressLine': address.addressLine,
          'city': address.city,
          'state': address.state,
          'postalCode': address.postalCode,
        };
      }).toList(),
    );

    await prefs.setString(_addressesKey, encodedData);
    await prefs.setInt(
      _defaultAddressKey,
      _defaultAddressIndex,
    );
  }

  Future<void> addAddress(AddressModel address) async {
    _addresses.add(address);

    // Pehla address automatically default hoga.
    if (_addresses.length == 1) {
      _defaultAddressIndex = 0;
    }

    await _saveAddresses();
    notifyListeners();
  }

  Future<void> updateAddress(
      int index,
      AddressModel address,
      ) async {
    if (index < 0 || index >= _addresses.length) {
      throw RangeError.index(index, _addresses);
    }

    _addresses[index] = address;

    await _saveAddresses();
    notifyListeners();
  }

  Future<void> deleteAddress(int index) async {
    if (index < 0 || index >= _addresses.length) {
      throw RangeError.index(index, _addresses);
    }

    _addresses.removeAt(index);

    if (_addresses.isEmpty) {
      _defaultAddressIndex = -1;
    } else if (_defaultAddressIndex == index) {
      // Default address delete hone par pehla address select hoga.
      _defaultAddressIndex = 0;
    } else if (_defaultAddressIndex > index) {
      _defaultAddressIndex--;
    }

    await _saveAddresses();
    notifyListeners();
  }

  Future<void> setDefaultAddress(int index) async {
    if (index < 0 || index >= _addresses.length) {
      throw RangeError.index(index, _addresses);
    }

    _defaultAddressIndex = index;

    await _saveAddresses();
    notifyListeners();
  }
}