//
//
// import 'dart:io';
// import '../wishlist/wishlist_screen.dart';
// import '../../providers/wishlist_provider.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../admin/admin_orders_screen.dart';
// import 'addresses_screen.dart';
// import '../auth/auth_widgets.dart';
// import '../auth/login_screen.dart';
// import '../cart/cart_screen.dart';
// import '../../providers/auth_provider.dart';
// import '../../providers/cart_provider.dart';
// import '../../providers/profile_provider.dart';
// import '../orders/orders_screen.dart';
// import 'edit_profile_screen.dart';
//
// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});
//
//   static const Color primaryColor = Color(0xFF635BFF);
//
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen> {
//   // Local (app band karne ke baad bhi yaad rehne wali) values.
//   static const _kImage = 'profile_image_path';
//   static const _kName = 'profile_name';
//   static const _kEmail = 'profile_email';
//
//   final _picker = ImagePicker();
//
//   String? _imagePath;
//   String? _nameOverride;
//   String? _emailOverride;
//
//   // TODO: Inhe apne Orders / Wishlist provider se connect kar do.
//   final int _totalOrders = 12;
//   final int _wishlistCount = 5;
//   final String _totalSpent = '₹2,680';
//   final String _rating = '4.5';
//
//   @override
//   void initState() {
//     super.initState();
//     _loadSaved();
//   }
//
//   // ------------------------------------------------------------ Storage
//
//   Future<void> _loadSaved() async {
//     final prefs = await SharedPreferences.getInstance();
//     final path = prefs.getString(_kImage);
//     final hasFile = path != null && File(path).existsSync();
//     if (!mounted) return;
//     setState(() {
//       _imagePath = hasFile ? path : null;
//       _nameOverride = prefs.getString(_kName);
//       _emailOverride = prefs.getString(_kEmail);
//     });
//   }
//
//   Future<void> _pickImage(ImageSource source,
//       [void Function(void Function())? refreshSheet]) async {
//     try {
//       final picked = await _picker.pickImage(
//         source: source,
//         maxWidth: 900,
//         imageQuality: 85,
//       );
//       if (picked == null) return;
//
//       // Temp file delete ho sakti hai, isliye app ki permanent folder mein copy.
//       final dir = await getApplicationDocumentsDirectory();
//       final saved = await File(picked.path).copy(
//           '${dir.path}/profile_${DateTime.now().millisecondsSinceEpoch}.jpg');
//
//       final prefs = await SharedPreferences.getInstance();
//       final old = prefs.getString(_kImage);
//       await prefs.setString(_kImage, saved.path);
//       if (old != null && old != saved.path) {
//         try {
//           await File(old).delete();
//         } catch (_) {}
//       }
//
//       if (!mounted) return;
//       setState(() => _imagePath = saved.path);
//       refreshSheet?.call(() {});
//       _snack('Profile photo updated');
//     } catch (e) {
//       _snack('Photo update failed: $e', error: true);
//     }
//   }
//
//   Future<void> _removeImage(
//       [void Function(void Function())? refreshSheet]) async {
//     final prefs = await SharedPreferences.getInstance();
//     final old = prefs.getString(_kImage);
//     await prefs.remove(_kImage);
//     if (old != null) {
//       try {
//         await File(old).delete();
//       } catch (_) {}
//     }
//     if (!mounted) return;
//     setState(() => _imagePath = null);
//     refreshSheet?.call(() {});
//   }
//
//   Future<void> _saveNameEmail(String name, String email) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_kName, name);
//     await prefs.setString(_kEmail, email);
//     if (!mounted) return;
//     setState(() {
//       _nameOverride = name;
//       _emailOverride = email;
//     });
//   }
//
//   Future<void> _clearNameEmailOverride() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(_kName);
//     await prefs.remove(_kEmail);
//     if (!mounted) return;
//     setState(() {
//       _nameOverride = null;
//       _emailOverride = null;
//     });
//   }
//
//   // ------------------------------------------------------------- Helpers
//
//   void _snack(String msg, {bool error = false}) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context)
//       ..hideCurrentSnackBar()
//       ..showSnackBar(SnackBar(
//         content: Text(msg),
//         backgroundColor: error ? Colors.red : null,
//       ));
//   }
//
//   void _push(Widget screen) =>
//       Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
//
//   void _showPhotoOptions([void Function(void Function())? refreshSheet]) {
//     showModalBottomSheet(
//       context: context,
//       shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
//       builder: (sheetContext) => SafeArea(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const SizedBox(height: 8),
//             ListTile(
//               leading: const Icon(Icons.photo_library_outlined,
//                   color: ShopColors.blue),
//               title: const Text('Choose from gallery'),
//               onTap: () {
//                 Navigator.pop(sheetContext);
//                 _pickImage(ImageSource.gallery, refreshSheet);
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.photo_camera_outlined,
//                   color: ShopColors.blue),
//               title: const Text('Take a photo'),
//               onTap: () {
//                 Navigator.pop(sheetContext);
//                 _pickImage(ImageSource.camera, refreshSheet);
//               },
//             ),
//             if (_imagePath != null)
//               ListTile(
//                 leading: const Icon(Icons.delete_outline, color: Colors.red),
//                 title: const Text('Remove photo',
//                     style: TextStyle(color: Colors.red)),
//                 onTap: () {
//                   Navigator.pop(sheetContext);
//                   _removeImage(refreshSheet);
//                 },
//               ),
//             const SizedBox(height: 8),
//           ],
//         ),
//       ),
//     );
//   }
//
//   /// Name + email + photo ek saath edit karne wali sheet.
//   void _showEditSheet(String currentName, String currentEmail) {
//     final nameCtrl = TextEditingController(text: currentName);
//     final emailCtrl = TextEditingController(text: currentEmail);
//     final formKey = GlobalKey<FormState>();
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
//       builder: (sheetContext) {
//         return StatefulBuilder(builder: (context, setSheet) {
//           return Padding(
//             padding: EdgeInsets.fromLTRB(
//                 20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
//             child: Form(
//               key: formKey,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Text('Edit Profile',
//                       style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.w800,
//                           color: ShopColors.navy)),
//                   const SizedBox(height: 16),
//                   GestureDetector(
//                     onTap: () => _showPhotoOptions(setSheet),
//                     child: Stack(
//                       children: [
//                         _avatar(radius: 46),
//                         Positioned(
//                           right: 0,
//                           bottom: 0,
//                           child: _cameraBadge(size: 28),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 18),
//                   TextFormField(
//                     controller: nameCtrl,
//                     textCapitalization: TextCapitalization.words,
//                     decoration: _fieldDecoration('Full name', Icons.person),
//                     validator: (v) => (v == null || v.trim().isEmpty)
//                         ? 'Name likho'
//                         : null,
//                   ),
//                   const SizedBox(height: 12),
//                   TextFormField(
//                     controller: emailCtrl,
//                     keyboardType: TextInputType.emailAddress,
//                     decoration: _fieldDecoration('Email', Icons.email),
//                     validator: (v) {
//                       final value = v?.trim() ?? '';
//                       if (value.isEmpty) return 'Email likho';
//                       final ok =
//                       RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
//                       return ok ? null : 'Sahi email likho';
//                     },
//                   ),
//                   const SizedBox(height: 18),
//                   SizedBox(
//                     width: double.infinity,
//                     height: 48,
//                     child: ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: ShopColors.blue,
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(14)),
//                       ),
//                       onPressed: () async {
//                         if (!formKey.currentState!.validate()) return;
//                         await _saveNameEmail(
//                             nameCtrl.text.trim(), emailCtrl.text.trim());
//                         if (sheetContext.mounted) Navigator.pop(sheetContext);
//                         _snack('Profile updated');
//                       },
//                       child: const Text('Save',
//                           style: TextStyle(
//                               fontSize: 16, fontWeight: FontWeight.w700)),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         });
//       },
//     ).whenComplete(() {
//       nameCtrl.dispose();
//       emailCtrl.dispose();
//     });
//   }
//
//   InputDecoration _fieldDecoration(String label, IconData icon) {
//     return InputDecoration(
//       labelText: label,
//       prefixIcon: Icon(icon, color: ShopColors.blue),
//       filled: true,
//       fillColor: const Color(0xFFF4F7FC),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(14),
//         borderSide: BorderSide.none,
//       ),
//     );
//   }
//
//   Future<void> _openMyProfile() async {
//     final profile = context.read<ProfileProvider>();
//     final beforeName = profile.name;
//     final beforeEmail = profile.email;
//
//     await Navigator.push(
//         context, MaterialPageRoute(builder: (_) => const EditProfileScreen()));
//
//     if (!mounted) return;
//     // Agar EditProfileScreen se name/email badla to local override hata do,
//     // taaki naya (provider wala) value dikhe.
//     final after = context.read<ProfileProvider>();
//     if (after.name != beforeName || after.email != beforeEmail) {
//       await _clearNameEmailOverride();
//     }
//   }
//
//   // --------------------------------------------------------------- Build
//
//   @override
//   Widget build(BuildContext context) {
//     final profile = context.watch<ProfileProvider>();
//     final name = (_nameOverride?.isNotEmpty ?? false)
//         ? _nameOverride!
//         : profile.name;
//     final email = (_emailOverride?.isNotEmpty ?? false)
//         ? _emailOverride!
//         : profile.email;
//
//     return Scaffold(
//       backgroundColor: ShopColors.bg,
//       bottomNavigationBar: _buildBottomNav(),
//       body: SafeArea(
//         child: ListView(
//           padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
//           children: [
//             _buildTopBar(),
//             const SizedBox(height: 14),
//             _buildHeaderWithStats(name, email),
//             const SizedBox(height: 18),
//             _buildMenuCard(),
//             const SizedBox(height: 14),
//             _buildLogout(),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // -------------------------------------------------------------- Top bar
//
//   Widget _buildTopBar() {
//     return Row(
//       children: [
//         const GradientBag(size: 40),
//         const SizedBox(width: 6),
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             RichText(
//               text: const TextSpan(
//                 style: TextStyle(
//                     fontSize: 28,
//                     fontWeight: FontWeight.w800,
//                     letterSpacing: -0.5),
//                 children: [
//                   TextSpan(
//                       text: 'Shop',
//                       style: TextStyle(color: ShopColors.brandBlue)),
//                   TextSpan(
//                       text: 'Easy',
//                       style: TextStyle(color: ShopColors.orange)),
//                 ],
//               ),
//             ),
//             const Text('Shop Smart  Live Better',
//                 style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w700,
//                     color: ShopColors.navy)),
//           ],
//         ),
//         const Spacer(),
//         IconButton(
//           tooltip: 'Notifications',
//           onPressed: () => _snack('No new notifications'),
//           icon: Stack(
//             clipBehavior: Clip.none,
//             children: [
//               const Icon(Icons.notifications_none_rounded,
//                   size: 30, color: ShopColors.navy),
//               Positioned(
//                 right: 2,
//                 top: 0,
//                 child: Container(
//                   width: 9,
//                   height: 9,
//                   decoration: const BoxDecoration(
//                       color: Color(0xFFFF3B30), shape: BoxShape.circle),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         IconButton(
//           tooltip: 'Settings',
//           onPressed: () => _snack('Settings jaldi aa rahi hai'),
//           icon: const Icon(Icons.settings_outlined,
//               size: 30, color: ShopColors.navy),
//         ),
//       ],
//     );
//   }
//
//   // ------------------------------------------------- Header + stats card
//
//   Widget _buildHeaderWithStats(String name, String email) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 84),
//       child: Stack(
//         clipBehavior: Clip.none,
//         children: [
//           // Blue card
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.fromLTRB(18, 22, 18, 44),
//             decoration: BoxDecoration(
//               gradient: const LinearGradient(
//                 colors: [Color(0xFF3B8EF5), Color(0xFF2F80ED)],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               borderRadius: BorderRadius.circular(24),
//             ),
//             child: Row(
//               children: [
//                 GestureDetector(
//                   onTap: _showPhotoOptions,
//                   child: Stack(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.all(4),
//                         decoration: const BoxDecoration(
//                             color: Colors.white, shape: BoxShape.circle),
//                         child: _avatar(radius: 46),
//                       ),
//                       Positioned(
//                         right: 0,
//                         bottom: 0,
//                         child: _cameraBadge(size: 34),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(width: 18),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Flexible(
//                             child: Text(
//                               name,
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                               style: const TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 24,
//                                 fontWeight: FontWeight.w800,
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 6),
//                           InkWell(
//                             onTap: () => _showEditSheet(name, email),
//                             borderRadius: BorderRadius.circular(20),
//                             child: const Padding(
//                               padding: EdgeInsets.all(4),
//                               child: Icon(Icons.edit_outlined,
//                                   color: Colors.white, size: 20),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         email,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                             color: Colors.white, fontSize: 16),
//                       ),
//                       const SizedBox(height: 10),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 12, vertical: 6),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withValues(alpha: 0.22),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: const Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Icon(Icons.workspace_premium_rounded,
//                                 color: Color(0xFFFFC83D), size: 20),
//                             SizedBox(width: 6),
//                             Text('Premium Member',
//                                 style: TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.w600)),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//
//           // Stats card (blue card ke neeche overlap)
//           Positioned(
//             left: 0,
//             right: 0,
//             bottom: -84,
//             child: Container(
//               height: 108,
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(22),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withValues(alpha: 0.05),
//                     blurRadius: 14,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Row(
//                 children: [
//                   _stat(Icons.inventory_2_rounded, const Color(0xFF2F80ED),
//                       '$_totalOrders', 'Total Orders'),
//                   _statDivider(),
//                   _stat(Icons.favorite_border_rounded,
//                       const Color(0xFFFF4D7D), '$_wishlistCount', 'Wishlist'),
//                   _statDivider(),
//                   _stat(Icons.account_balance_wallet_rounded,
//                       const Color(0xFF2EC27E), _totalSpent, 'Total Spent'),
//                   _statDivider(),
//                   _stat(Icons.star_rounded, const Color(0xFFFFB300), _rating,
//                       'Rating'),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _stat(IconData icon, Color color, String value, String label) {
//     return Expanded(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(icon, color: color, size: 32),
//           const SizedBox(height: 6),
//           FittedBox(
//             fit: BoxFit.scaleDown,
//             child: Text(value,
//                 style: const TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.w800,
//                     color: ShopColors.navy)),
//           ),
//           const SizedBox(height: 2),
//           FittedBox(
//             fit: BoxFit.scaleDown,
//             child: Text(label,
//                 style: const TextStyle(
//                     fontSize: 13.5, color: ShopColors.greyText)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _statDivider() => Container(
//     width: 1,
//     height: 60,
//     color: ShopColors.border,
//   );
//
//   Widget _avatar({required double radius}) {
//     final path = _imagePath;
//     final hasImage = path != null && File(path).existsSync();
//     return CircleAvatar(
//       radius: radius,
//       backgroundColor: const Color(0xFFEAF2FF),
//       backgroundImage: hasImage ? FileImage(File(path)) : null,
//       child: hasImage
//           ? null
//           : Icon(Icons.person, size: radius, color: ShopColors.blue),
//     );
//   }
//
//   Widget _cameraBadge({required double size}) {
//     return Container(
//       width: size,
//       height: size,
//       decoration: BoxDecoration(
//         color: ShopColors.blue,
//         shape: BoxShape.circle,
//         border: Border.all(color: Colors.white, width: 2.5),
//       ),
//       child: Icon(Icons.photo_camera_rounded,
//           color: Colors.white, size: size * 0.5),
//     );
//   }
//
//   // ------------------------------------------------------------ Menu card
//
//   Widget _buildMenuCard() {
//     final items = <_MenuItem>[
//       _MenuItem(
//         icon: Icons.person_rounded,
//         color: const Color(0xFF2F80ED),
//         bg: const Color(0xFFE8F1FF),
//         title: 'My Profile',
//         subtitle: 'View and edit your profile',
//         onTap: _openMyProfile,
//       ),
//       _MenuItem(
//         icon: Icons.inventory_2_rounded,
//         color: const Color(0xFF6C4AE0),
//         bg: const Color(0xFFEDE8FF),
//         title: 'My Orders',
//         subtitle: 'Track, return & view orders',
//         onTap: () => _push(const OrdersScreen()),
//       ),
//       _MenuItem(
//         icon: Icons.favorite_rounded,
//         color: const Color(0xFFFF4D7D),
//         bg: const Color(0xFFFFE8EF),
//         title: 'Wishlist',
//         subtitle: 'Your saved items',
//         onTap: () =>
//             _snack('Wishlist screen ko abhi connect karna baaki hai.'),
//       ),
//       _MenuItem(
//         icon: Icons.location_on_rounded,
//         color: const Color(0xFF7B4DD6),
//         bg: const Color(0xFFEFE8FB),
//         title: 'Address Book',
//         subtitle: 'Manage your delivery addresses',
//         onTap: () => _push(const AddressesScreen()),
//       ),
//       _MenuItem(
//         icon: Icons.credit_card_rounded,
//         color: const Color(0xFF14B8C4),
//         bg: const Color(0xFFE0F7F8),
//         title: 'Payment Methods',
//         subtitle: 'Cards, UPI & more',
//         onTap: () => _snack('Payment Methods jaldi aa raha hai'),
//       ),
//       _MenuItem(
//         icon: Icons.star_rounded,
//         color: const Color(0xFFFFB300),
//         bg: const Color(0xFFFFF3DB),
//         title: 'My Reviews',
//         subtitle: 'Your product reviews',
//         onTap: () => _snack('My Reviews jaldi aa raha hai'),
//       ),
//       _MenuItem(
//         icon: Icons.headset_mic_rounded,
//         color: const Color(0xFF2F80ED),
//         bg: const Color(0xFFE8F1FF),
//         title: 'Help & Support',
//         subtitle: 'Get help & contact us',
//         onTap: () => _snack('Help & Support jaldi aa raha hai'),
//       ),
//       // Purane code wala option, hata nahi hai.
//       _MenuItem(
//         icon: Icons.admin_panel_settings_rounded,
//         color: ProfileScreen.primaryColor,
//         bg: const Color(0xFFEDEBFF),
//         title: 'Admin Orders',
//         subtitle: 'Manage orders, returns and refunds',
//         onTap: () => _push(const AdminOrdersScreen()),
//       ),
//       _MenuItem(
//         icon: Icons.settings_rounded,
//         color: const Color(0xFF4A5568),
//         bg: const Color(0xFFEEF0F4),
//         title: 'Settings',
//         subtitle: 'App preferences & more',
//         onTap: () => _snack('Settings jaldi aa rahi hai'),
//       ),
//     ];
//
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(22),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.04),
//             blurRadius: 12,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           for (int i = 0; i < items.length; i++) ...[
//             _menuTile(items[i]),
//             if (i != items.length - 1)
//               const Divider(
//                 height: 1,
//                 thickness: 1,
//                 indent: 84,
//                 endIndent: 16,
//                 color: ShopColors.border,
//               ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   Widget _menuTile(_MenuItem item) {
//     return InkWell(
//       onTap: item.onTap,
//       borderRadius: BorderRadius.circular(22),
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         child: Row(
//           children: [
//             Container(
//               width: 52,
//               height: 52,
//               decoration: BoxDecoration(
//                 color: item.bg,
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: Icon(item.icon, color: item.color, size: 28),
//             ),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(item.title,
//                       style: const TextStyle(
//                           fontSize: 17,
//                           fontWeight: FontWeight.w600,
//                           color: ShopColors.navy)),
//                   const SizedBox(height: 2),
//                   Text(item.subtitle,
//                       style: const TextStyle(
//                           fontSize: 14, color: ShopColors.greyText)),
//                 ],
//               ),
//             ),
//             const Icon(Icons.chevron_right_rounded,
//                 color: ShopColors.greyText, size: 28),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // --------------------------------------------------------------- Logout
//
//   Widget _buildLogout() {
//     return InkWell(
//       onTap: _confirmLogout,
//       borderRadius: BorderRadius.circular(18),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         decoration: BoxDecoration(
//           color: const Color(0xFFFFEBEE),
//           borderRadius: BorderRadius.circular(18),
//           border: Border.all(color: const Color(0xFFF8BBD0)),
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 48,
//               height: 48,
//               decoration: BoxDecoration(
//                 color: const Color(0xFFFFD9DF),
//                 borderRadius: BorderRadius.circular(14),
//               ),
//               child: const Icon(Icons.logout_rounded,
//                   color: Color(0xFFE5173F), size: 26),
//             ),
//             const SizedBox(width: 16),
//             const Expanded(
//               child: Text('Logout',
//                   style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFFE5173F))),
//             ),
//             const Icon(Icons.chevron_right_rounded,
//                 color: Color(0xFFE5173F), size: 28),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Future<void> _confirmLogout() async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Logout'),
//         content: const Text('Are you sure you want to logout?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext, false),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(dialogContext, true),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               foregroundColor: Colors.white,
//             ),
//             child: const Text('Logout'),
//           ),
//         ],
//       ),
//     );
//
//     if (confirmed != true || !mounted) return;
//
//     try {
//       await context.read<AuthProvider>().logout();
//
//       if (!mounted) return;
//
//       Navigator.of(context).pushAndRemoveUntil(
//         MaterialPageRoute(builder: (_) => const LoginScreen()),
//             (route) => false,
//       );
//     } catch (e) {
//       _snack('Logout failed: $e', error: true);
//     }
//   }
//
//   // ------------------------------------------------------------ Bottom nav
//
//   Widget _buildBottomNav() {
//     return Container(
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         border: Border(top: BorderSide(color: ShopColors.border)),
//       ),
//       child: BottomNavigationBar(
//         currentIndex: 4,
//         type: BottomNavigationBarType.fixed,
//         backgroundColor: Colors.white,
//         elevation: 0,
//         selectedItemColor: ShopColors.blue,
//         unselectedItemColor: ShopColors.greyText,
//         selectedFontSize: 14,
//         unselectedFontSize: 14,
//         selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
//         onTap: (i) {
//           switch (i) {
//             case 0:
//             case 1:
//               Navigator.of(context).popUntil((r) => r.isFirst);
//               break;
//             case 2:
//               _snack('Wishlist screen ko abhi connect karna baaki hai.');
//               break;
//             case 3:
//               _push(const CartScreen());
//               break;
//           }
//         },
//         items: [
//           const BottomNavigationBarItem(
//               icon: Icon(Icons.home_outlined, size: 30), label: 'Home'),
//           const BottomNavigationBarItem(
//               icon: Icon(Icons.grid_view_rounded, size: 28),
//               label: 'Category'),
//           const BottomNavigationBarItem(
//               icon: Icon(Icons.favorite_border_rounded, size: 28),
//               label: 'Wishlist'),
//           BottomNavigationBarItem(
//             icon: Consumer<CartProvider>(
//               builder: (context, cart, child) => Stack(
//                 clipBehavior: Clip.none,
//                 children: [
//                   const Icon(Icons.shopping_cart_outlined, size: 28),
//                   if (cart.itemCount > 0)
//                     Positioned(
//                       right: -8,
//                       top: -6,
//                       child: Container(
//                         padding: const EdgeInsets.all(3),
//                         constraints:
//                         const BoxConstraints(minWidth: 18, minHeight: 18),
//                         decoration: const BoxDecoration(
//                             color: Color(0xFFFF3B30), shape: BoxShape.circle),
//                         child: Text(
//                           cart.itemCount > 99 ? '99+' : '${cart.itemCount}',
//                           textAlign: TextAlign.center,
//                           style: const TextStyle(
//                               color: Colors.white,
//                               fontSize: 10,
//                               fontWeight: FontWeight.bold),
//                         ),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//             label: 'Cart',
//           ),
//           const BottomNavigationBarItem(
//               icon: Icon(Icons.person_rounded, size: 30), label: 'Profile'),
//         ],
//       ),
//     );
//   }
// }
//
// class _MenuItem {
//   final IconData icon;
//   final Color color;
//   final Color bg;
//   final String title;
//   final String subtitle;
//   final VoidCallback onTap;
//
//   const _MenuItem({
//     required this.icon,
//     required this.color,
//     required this.bg,
//     required this.title,
//     required this.subtitle,
//     required this.onTap,
//   });
// }

import 'dart:io';

import 'package:ecommerce_shopping_app/screens/profile/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../admin/admin_orders_screen.dart';
import 'addresses_screen.dart';
import '../auth/auth_widgets.dart';
import '../auth/login_screen.dart';
import '../cart/cart_screen.dart';
import '../wishlist/wishlist_screen.dart'; // ✅ NEW
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/wishlist_provider.dart'; // ✅ NEW
import '../orders/orders_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const Color primaryColor = Color(0xFF635BFF);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Local (app band karne ke baad bhi yaad rehne wali) values.
  static const _kImage = 'profile_image_path';
  static const _kName = 'profile_name';
  static const _kEmail = 'profile_email';

  final _picker = ImagePicker();

  String? _imagePath;
  String? _nameOverride;
  String? _emailOverride;

  // TODO: Inhe apne Orders provider se connect kar do.
  // (Wishlist count ab WishlistProvider se aata hai.)
  final int _totalOrders = 12;
  final String _totalSpent = '₹2,680';
  final String _rating = '4.5';

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  // ------------------------------------------------------------ Storage

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString(_kImage);
    final hasFile = path != null && File(path).existsSync();
    if (!mounted) return;
    setState(() {
      _imagePath = hasFile ? path : null;
      _nameOverride = prefs.getString(_kName);
      _emailOverride = prefs.getString(_kEmail);
    });
  }

  Future<void> _pickImage(ImageSource source,
      [void Function(void Function())? refreshSheet]) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 900,
        imageQuality: 85,
      );
      if (picked == null) return;

      // Temp file delete ho sakti hai, isliye app ki permanent folder mein copy.
      final dir = await getApplicationDocumentsDirectory();
      final saved = await File(picked.path).copy(
          '${dir.path}/profile_${DateTime.now().millisecondsSinceEpoch}.jpg');

      final prefs = await SharedPreferences.getInstance();
      final old = prefs.getString(_kImage);
      await prefs.setString(_kImage, saved.path);
      if (old != null && old != saved.path) {
        try {
          await File(old).delete();
        } catch (_) {}
      }

      if (!mounted) return;
      setState(() => _imagePath = saved.path);
      refreshSheet?.call(() {});
      _snack('Profile photo updated');
    } catch (e) {
      _snack('Photo update failed: $e', error: true);
    }
  }

  Future<void> _removeImage(
      [void Function(void Function())? refreshSheet]) async {
    final prefs = await SharedPreferences.getInstance();
    final old = prefs.getString(_kImage);
    await prefs.remove(_kImage);
    if (old != null) {
      try {
        await File(old).delete();
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() => _imagePath = null);
    refreshSheet?.call(() {});
  }

  Future<void> _saveNameEmail(String name, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kName, name);
    await prefs.setString(_kEmail, email);
    if (!mounted) return;
    setState(() {
      _nameOverride = name;
      _emailOverride = email;
    });
  }

  Future<void> _clearNameEmailOverride() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kName);
    await prefs.remove(_kEmail);
    if (!mounted) return;
    setState(() {
      _nameOverride = null;
      _emailOverride = null;
    });
  }

  // ------------------------------------------------------------- Helpers

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: error ? Colors.red : null,
      ));
  }

  void _push(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  void _showPhotoOptions([void Function(void Function())? refreshSheet]) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: ShopColors.blue),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.gallery, refreshSheet);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined,
                  color: ShopColors.blue),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.camera, refreshSheet);
              },
            ),
            if (_imagePath != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Remove photo',
                    style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _removeImage(refreshSheet);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  /// Name + email + photo ek saath edit karne wali sheet.
  void _showEditSheet(String currentName, String currentEmail) {
    final nameCtrl = TextEditingController(text: currentName);
    final emailCtrl = TextEditingController(text: currentEmail);
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) {
        return StatefulBuilder(builder: (context, setSheet) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
                20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Edit Profile',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: ShopColors.navy)),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => _showPhotoOptions(setSheet),
                    child: Stack(
                      children: [
                        _avatar(radius: 46),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: _cameraBadge(size: 28),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: _fieldDecoration('Full name', Icons.person),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name likho'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _fieldDecoration('Email', Icons.email),
                    validator: (v) {
                      final value = v?.trim() ?? '';
                      if (value.isEmpty) return 'Email likho';
                      final ok =
                      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
                      return ok ? null : 'Sahi email likho';
                    },
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ShopColors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        await _saveNameEmail(
                            nameCtrl.text.trim(), emailCtrl.text.trim());
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                        _snack('Profile updated');
                      },
                      child: const Text('Save',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          );
        });
      },
    ).whenComplete(() {
      nameCtrl.dispose();
      emailCtrl.dispose();
    });
  }

  InputDecoration _fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: ShopColors.blue),
      filled: true,
      fillColor: const Color(0xFFF4F7FC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Future<void> _openMyProfile() async {
    final profile = context.read<ProfileProvider>();
    final beforeName = profile.name;
    final beforeEmail = profile.email;

    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => const EditProfileScreen()));

    if (!mounted) return;
    // Agar EditProfileScreen se name/email badla to local override hata do,
    // taaki naya (provider wala) value dikhe.
    final after = context.read<ProfileProvider>();
    if (after.name != beforeName || after.email != beforeEmail) {
      await _clearNameEmailOverride();
    }
  }

  // --------------------------------------------------------------- Build

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final name = (_nameOverride?.isNotEmpty ?? false)
        ? _nameOverride!
        : profile.name;
    final email = (_emailOverride?.isNotEmpty ?? false)
        ? _emailOverride!
        : profile.email;

    return Scaffold(
      backgroundColor: ShopColors.bg,
      bottomNavigationBar: _buildBottomNav(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          children: [
            _buildTopBar(),
            const SizedBox(height: 14),
            _buildHeaderWithStats(name, email),
            const SizedBox(height: 18),
            _buildMenuCard(),
            const SizedBox(height: 14),
            _buildLogout(),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------- Top bar

  Widget _buildTopBar() {
    return Row(
      children: [
        const GradientBag(size: 40),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: const TextSpan(
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5),
                children: [
                  TextSpan(
                      text: 'Shop',
                      style: TextStyle(color: ShopColors.brandBlue)),
                  TextSpan(
                      text: 'Easy',
                      style: TextStyle(color: ShopColors.orange)),
                ],
              ),
            ),
            const Text('Shop Smart  Live Better',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: ShopColors.navy)),
          ],
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => _snack('No new notifications'),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_none_rounded,
                  size: 30, color: ShopColors.navy),
              Positioned(
                right: 2,
                top: 0,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                      color: Color(0xFFFF3B30), shape: BoxShape.circle),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => _push(const SettingsScreen()),
          icon: const Icon(
            Icons.settings_outlined,
            size: 30,
            color: ShopColors.navy,
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------- Header + stats card

  Widget _buildHeaderWithStats(String name, String email) {
    // ✅ Asli wishlist count
    final wishlistCount = context.watch<WishlistProvider>().count;

    return Padding(
      padding: const EdgeInsets.only(bottom: 84),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Blue card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 44),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3B8EF5), Color(0xFF2F80ED)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _showPhotoOptions,
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                            color: Colors.white, shape: BoxShape.circle),
                        child: _avatar(radius: 46),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: _cameraBadge(size: 34),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () => _showEditSheet(name, email),
                            borderRadius: BorderRadius.circular(20),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(Icons.edit_outlined,
                                  color: Colors.white, size: 20),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 16),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.workspace_premium_rounded,
                                color: Color(0xFFFFC83D), size: 20),
                            SizedBox(width: 6),
                            Text('Premium Member',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Stats card (blue card ke neeche overlap)
          Positioned(
            left: 0,
            right: 0,
            bottom: -84,
            child: Container(
              height: 108,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  _stat(Icons.inventory_2_rounded, const Color(0xFF2F80ED),
                      '$_totalOrders', 'Total Orders'),
                  _statDivider(),
                  // ✅ Tap karne par Wishlist screen khulegi
                  _stat(
                    Icons.favorite_border_rounded,
                    const Color(0xFFFF4D7D),
                    '$wishlistCount',
                    'Wishlist',
                    onTap: () => _push(const WishlistScreen()),
                  ),
                  _statDivider(),
                  _stat(Icons.account_balance_wallet_rounded,
                      const Color(0xFF2EC27E), _totalSpent, 'Total Spent'),
                  _statDivider(),
                  _stat(Icons.star_rounded, const Color(0xFFFFB300), _rating,
                      'Rating'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, Color color, String value, String label,
      {VoidCallback? onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: ShopColors.navy)),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 13.5, color: ShopColors.greyText)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statDivider() => Container(
    width: 1,
    height: 60,
    color: ShopColors.border,
  );

  Widget _avatar({required double radius}) {
    final path = _imagePath;
    final hasImage = path != null && File(path).existsSync();
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFEAF2FF),
      backgroundImage: hasImage ? FileImage(File(path)) : null,
      child: hasImage
          ? null
          : Icon(Icons.person, size: radius, color: ShopColors.blue),
    );
  }

  Widget _cameraBadge({required double size}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ShopColors.blue,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.5),
      ),
      child: Icon(Icons.photo_camera_rounded,
          color: Colors.white, size: size * 0.5),
    );
  }

  // ------------------------------------------------------------ Menu card

  Widget _buildMenuCard() {
    final items = <_MenuItem>[
      _MenuItem(
        icon: Icons.person_rounded,
        color: const Color(0xFF2F80ED),
        bg: const Color(0xFFE8F1FF),
        title: 'My Profile',
        subtitle: 'View and edit your profile',
        onTap: _openMyProfile,
      ),
      _MenuItem(
        icon: Icons.inventory_2_rounded,
        color: const Color(0xFF6C4AE0),
        bg: const Color(0xFFEDE8FF),
        title: 'My Orders',
        subtitle: 'Track, return & view orders',
        onTap: () => _push(const OrdersScreen()),
      ),
      // ✅ Wishlist ab connected hai
      _MenuItem(
        icon: Icons.favorite_rounded,
        color: const Color(0xFFFF4D7D),
        bg: const Color(0xFFFFE8EF),
        title: 'Wishlist',
        subtitle: 'Your saved items',
        onTap: () => _push(const WishlistScreen()),
      ),
      _MenuItem(
        icon: Icons.location_on_rounded,
        color: const Color(0xFF7B4DD6),
        bg: const Color(0xFFEFE8FB),
        title: 'Address Book',
        subtitle: 'Manage your delivery addresses',
        onTap: () => _push(const AddressesScreen()),
      ),
      _MenuItem(
        icon: Icons.credit_card_rounded,
        color: const Color(0xFF14B8C4),
        bg: const Color(0xFFE0F7F8),
        title: 'Payment Methods',
        subtitle: 'Cards, UPI & more',
        onTap: () => _snack('Payment Methods jaldi aa raha hai'),
      ),
      _MenuItem(
        icon: Icons.star_rounded,
        color: const Color(0xFFFFB300),
        bg: const Color(0xFFFFF3DB),
        title: 'My Reviews',
        subtitle: 'Your product reviews',
        onTap: () => _snack('My Reviews jaldi aa raha hai'),
      ),
      _MenuItem(
        icon: Icons.headset_mic_rounded,
        color: const Color(0xFF2F80ED),
        bg: const Color(0xFFE8F1FF),
        title: 'Help & Support',
        subtitle: 'Get help & contact us',
        onTap: () => _snack('Help & Support jaldi aa raha hai'),
      ),
      // Purane code wala option, hata nahi hai.
      _MenuItem(
        icon: Icons.admin_panel_settings_rounded,
        color: ProfileScreen.primaryColor,
        bg: const Color(0xFFEDEBFF),
        title: 'Admin Orders',
        subtitle: 'Manage orders, returns and refunds',
        onTap: () => _push(const AdminOrdersScreen()),
      ),
      _MenuItem(
        icon: Icons.settings_rounded,
        color: const Color(0xFF4A5568),
        bg: const Color(0xFFEEF0F4),
        title: 'Settings',
        subtitle: 'App preferences & more',
        onTap: () => _push(const SettingsScreen()),
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _menuTile(items[i]),
            if (i != items.length - 1)
              const Divider(
                height: 1,
                thickness: 1,
                indent: 84,
                endIndent: 16,
                color: ShopColors.border,
              ),
          ],
        ],
      ),
    );
  }

  Widget _menuTile(_MenuItem item) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: item.bg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(item.icon, color: item.color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: ShopColors.navy)),
                  const SizedBox(height: 2),
                  Text(item.subtitle,
                      style: const TextStyle(
                          fontSize: 14, color: ShopColors.greyText)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: ShopColors.greyText, size: 28),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------- Logout

  Widget _buildLogout() {
    return InkWell(
      onTap: _confirmLogout,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF8BBD0)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFFFD9DF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.logout_rounded,
                  color: Color(0xFFE5173F), size: 26),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Text('Logout',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFE5173F))),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: Color(0xFFE5173F), size: 28),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await context.read<AuthProvider>().logout();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
      );
    } catch (e) {
      _snack('Logout failed: $e', error: true);
    }
  }

  // ------------------------------------------------------------ Bottom nav

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: ShopColors.border)),
      ),
      child: BottomNavigationBar(
        currentIndex: 4,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 0,
        selectedItemColor: ShopColors.blue,
        unselectedItemColor: ShopColors.greyText,
        selectedFontSize: 14,
        unselectedFontSize: 14,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        onTap: (i) {
          switch (i) {
            case 0:
            case 1:
              Navigator.of(context).popUntil((r) => r.isFirst);
              break;
            case 2:
              _push(const WishlistScreen()); // ✅ Wishlist connected
              break;
            case 3:
              _push(const CartScreen());
              break;
          }
        },
        items: [
          const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined, size: 30), label: 'Home'),
          const BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_rounded, size: 28),
              label: 'Category'),
          // ✅ Wishlist icon par count badge
          BottomNavigationBarItem(
            icon: Consumer<WishlistProvider>(
              builder: (context, wishlist, child) => Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.favorite_border_rounded, size: 28),
                  if (wishlist.count > 0)
                    Positioned(
                      right: -8,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        constraints:
                        const BoxConstraints(minWidth: 18, minHeight: 18),
                        decoration: const BoxDecoration(
                            color: Color(0xFFFF3B30), shape: BoxShape.circle),
                        child: Text(
                          wishlist.count > 99 ? '99+' : '${wishlist.count}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            label: 'Wishlist',
          ),
          BottomNavigationBarItem(
            icon: Consumer<CartProvider>(
              builder: (context, cart, child) => Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.shopping_cart_outlined, size: 28),
                  if (cart.itemCount > 0)
                    Positioned(
                      right: -8,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        constraints:
                        const BoxConstraints(minWidth: 18, minHeight: 18),
                        decoration: const BoxDecoration(
                            color: Color(0xFFFF3B30), shape: BoxShape.circle),
                        child: Text(
                          cart.itemCount > 99 ? '99+' : '${cart.itemCount}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded, size: 30), label: 'Profile'),
        ],
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final Color color;
  final Color bg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.color,
    required this.bg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}