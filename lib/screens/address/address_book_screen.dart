import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:convert';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  static const Color primaryColor = Color(0xFF2874F0);
  static const Color navyColor = Color(0xFF172B4D);

  List<Map<String, dynamic>> addresses = [];

  @override
  void initState() {
    super.initState();
    loadAddresses();
  }

  Future<void> loadAddresses() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('shopeasy_addresses');

    if (saved != null) {
      final List data = jsonDecode(saved);
      setState(() {
        addresses = data.map((e) => Map<String, dynamic>.from(e)).toList();
      });
    }
  }

  Future<void> saveAddresses() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('shopeasy_addresses', jsonEncode(addresses));
  }

  void openAddressForm({int? index}) {
    final oldAddress = index != null ? addresses[index] : null;

    final name = TextEditingController(text: oldAddress?['name'] ?? '');
    final phone = TextEditingController(text: oldAddress?['phone'] ?? '');
    final pincode = TextEditingController(text: oldAddress?['pincode'] ?? '');
    final house = TextEditingController(text: oldAddress?['house'] ?? '');
    final city = TextEditingController(text: oldAddress?['city'] ?? '');
    final state = TextEditingController(text: oldAddress?['state'] ?? '');
    final landmark = TextEditingController(text: oldAddress?['landmark'] ?? '');

    String type = oldAddress?['type'] ?? 'Home';
    bool isDefault = oldAddress?['isDefault'] ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            index == null ? 'Add New Address' : 'Edit Address',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: navyColor,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'CONTACT DETAILS',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    field('Full Name', name),
                    field(
                      'Mobile Number',
                      phone,
                      keyboard: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'ADDRESS DETAILS',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    field('Pincode', pincode, keyboard: TextInputType.number),
                    field('House No., Building, Street', house),
                    field('City / District', city),
                    field('State', state),
                    field('Landmark (Optional)', landmark),
                    const SizedBox(height: 12),
                    const Text(
                      'SAVE ADDRESS AS',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        typeOption('Home', type, Icons.home_outlined, (value) {
                          setSheetState(() => type = value);
                        }),
                        const SizedBox(width: 12),
                        typeOption('Work', type, Icons.work_outline, (value) {
                          setSheetState(() => type = value);
                        }),
                      ],
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: primaryColor,
                      title: const Text(
                        'Make this my default address',
                        style: TextStyle(fontSize: 13),
                      ),
                      value: isDefault,
                      onChanged: (value) {
                        setSheetState(() {
                          isDefault = value ?? false;
                        });
                      },
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () async {
                          if (name.text.trim().isEmpty ||
                              phone.text.trim().length != 10 ||
                              pincode.text.trim().length != 6 ||
                              house.text.trim().isEmpty ||
                              city.text.trim().isEmpty ||
                              state.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please enter valid address details',
                                ),
                              ),
                            );
                            return;
                          }

                          final newAddress = {
                            'name': name.text.trim(),
                            'phone': phone.text.trim(),
                            'pincode': pincode.text.trim(),
                            'house': house.text.trim(),
                            'city': city.text.trim(),
                            'state': state.text.trim(),
                            'landmark': landmark.text.trim(),
                            'type': type,
                            'isDefault': isDefault,
                          };

                          setState(() {
                            if (isDefault) {
                              for (var item in addresses) {
                                item['isDefault'] = false;
                              }
                            }

                            if (index != null) {
                              addresses[index] = newAddress;
                            } else {
                              addresses.add(newAddress);
                            }

                            if (addresses.length == 1) {
                              addresses[0]['isDefault'] = true;
                            }
                          });

                          await saveAddresses();

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                        child: const Text(
                          'SAVE ADDRESS',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget field(
    String label,
    TextEditingController controller, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: const Color(0xFFFAFBFD),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE0E4EA)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: primaryColor),
          ),
        ),
      ),
    );
  }

  Widget typeOption(
    String value,
    String selected,
    IconData icon,
    Function(String) onTap,
  ) {
    final active = value == selected;

    return Expanded(
      child: InkWell(
        onTap: () => onTap(value),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFEAF1FF) : Colors.white,
            border: Border.all(
              color: active ? primaryColor : Colors.grey.shade300,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: active ? primaryColor : Colors.grey),
              const SizedBox(width: 7),
              Text(
                value,
                style: TextStyle(
                  color: active ? primaryColor : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> deleteAddress(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Address?'),
        content: const Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        addresses.removeAt(index);
        if (addresses.isNotEmpty &&
            !addresses.any((e) => e['isDefault'] == true)) {
          addresses[0]['isDefault'] = true;
        }
      });
      await saveAddresses();
    }
  }

  Future<void> makeDefault(int index) async {
    setState(() {
      for (int i = 0; i < addresses.length; i++) {
        addresses[i]['isDefault'] = i == index;
      }
    });
    await saveAddresses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: navyColor),
        ),
        title: const Text(
          'My Addresses',
          style: TextStyle(
            color: navyColor,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Text(
              '${addresses.length} Saved Addresses',
              style: const TextStyle(
                color: navyColor,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: addresses.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 110,
                          width: 110,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEAF1FF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.location_on_outlined,
                            size: 55,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'No addresses saved yet!',
                          style: TextStyle(
                            color: navyColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Add your delivery address',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: addresses.length,
                    itemBuilder: (context, index) {
                      final address = addresses[index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE7EAF0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEAF1FF),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        address['type'] == 'Home'
                                            ? Icons.home_outlined
                                            : Icons.work_outline,
                                        size: 15,
                                        color: primaryColor,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        address['type'],
                                        style: const TextStyle(
                                          color: primaryColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                if (address['isDefault'] == true)
                                  const Text(
                                    'DEFAULT',
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      openAddressForm(index: index);
                                    } else if (value == 'delete') {
                                      deleteAddress(index);
                                    } else if (value == 'default') {
                                      makeDefault(index);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete'),
                                    ),
                                    if (address['isDefault'] != true)
                                      const PopupMenuItem(
                                        value: 'default',
                                        child: Text('Set as Default'),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              address['name'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: navyColor,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              address['phone'],
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${address['house']}, ${address['landmark'].isEmpty ? '' : '${address['landmark']}, '}${address['city']}, ${address['state']} - ${address['pincode']}',
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.6,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: SafeArea(
          child: SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => openAddressForm(),
              icon: const Icon(Icons.add),
              label: const Text(
                'ADD NEW ADDRESS',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
