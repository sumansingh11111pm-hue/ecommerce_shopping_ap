import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_widgets.dart';
import '../cart/cart_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';
import '../wishlist/wishlist_screen.dart'; // ✅ NEW
import 'banner_images.dart';
import 'product_details_screen.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart'; // ✅ NEW

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _categoriesKey = GlobalKey();
  final _dealsKey = GlobalKey();
  final _pageController = PageController();

  int _bannerIndex = 0;
  int _navIndex = 0;

  final int _notificationCount = 3;

  Timer? _bannerTimer;

  final Map<String, String> _categoryImageCache = {};

  @override
  void initState() {
    super.initState();

    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_bannerIndex + 1) % bannerImageBytes.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<ProductProvider>();

      if (provider.products.isEmpty && !provider.isLoading) {
        provider.loadData();
      }
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _openOrders() =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const OrdersScreen()));

  void _openCart() =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const CartScreen()));

  // ✅ NEW
  void _openWishlist() =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const WishlistScreen()));

  void _openProfile() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const ProfileScreen()),
  );

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShopColors.bg,
      appBar: _buildAppBar(),
      bottomNavigationBar: _buildBottomNav(),
      body: Consumer<ProductProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.products.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.products.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 48),
                    const SizedBox(height: 12),
                    Text(provider.errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: provider.retry,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final visibleProducts = provider.filteredProducts;

          return RefreshIndicator(
            onRefresh: provider.refreshProducts,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Search
                SliverToBoxAdapter(child: _buildSearch(provider)),

                // Banner
                SliverToBoxAdapter(child: _buildBanner()),

                // Quick actions
                SliverToBoxAdapter(child: _buildQuickActions(provider)),

                // Top Categories
                SliverToBoxAdapter(
                  child: Padding(
                    key: _categoriesKey,
                    padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
                    child: const Text('Top Categories', style: _sectionStyle),
                  ),
                ),
                SliverToBoxAdapter(child: _buildCategories(provider)),

                // Top Deals heading
                SliverToBoxAdapter(
                  child: Padding(
                    key: _dealsKey,
                    padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Top Deals (${visibleProducts.length})',
                            style: _sectionStyle,
                          ),
                        ),
                        GestureDetector(
                          onTap: provider.resetFilters,
                          child: const Text(
                            'See All',
                            style: TextStyle(
                              color: ShopColors.blue,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Products
                if (visibleProducts.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: Text('No products found.')),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        return ProductCard(product: visibleProducts[index]);
                      }, childCount: visibleProducts.length),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.68,
                          ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  static const _sectionStyle = TextStyle(
    fontSize: 23,
    fontWeight: FontWeight.w800,
    color: ShopColors.navy,
  );

  // ---------------------------------------------------------------- AppBar

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: ShopColors.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: 16,
      title: Row(
        children: [
          const GradientBag(size: 38),
          const SizedBox(width: 4),
          RichText(
            text: const TextSpan(
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
              children: [
                TextSpan(
                  text: 'Shop',
                  style: TextStyle(color: ShopColors.brandBlue),
                ),
                TextSpan(
                  text: 'Easy',
                  style: TextStyle(color: ShopColors.orange),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // Notifications
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => _snack('No new notifications'),
          icon: _badgeIcon(
            Icons.notifications_none_rounded,
            _notificationCount,
          ),
        ),
        // ✅ Wishlist with live count
        Consumer<WishlistProvider>(
          builder: (context, wishlist, child) => IconButton(
            tooltip: 'My Wishlist',
            onPressed: _openWishlist,
            icon: _badgeIcon(Icons.favorite_border_rounded, wishlist.count),
          ),
        ),
        // Cart with live count
        Consumer<CartProvider>(
          builder: (context, cart, child) => IconButton(
            tooltip: 'My Cart',
            onPressed: _openCart,
            icon: _badgeIcon(Icons.shopping_cart_outlined, cart.itemCount),
          ),
        ),
        const SizedBox(width: 6),
      ],
    );
  }

  Widget _badgeIcon(IconData icon, int count) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon, size: 30, color: ShopColors.navy),
        if (count > 0)
          Positioned(
            right: -6,
            top: -6,
            child: Container(
              padding: const EdgeInsets.all(3),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              decoration: const BoxDecoration(
                color: Color(0xFFFF3B30),
                shape: BoxShape.circle,
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------- Search

  Widget _buildSearch(ProductProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      child: TextField(
        onChanged: provider.searchProducts,
        style: const TextStyle(color: ShopColors.navy, fontSize: 16),
        decoration: InputDecoration(
          hintText: 'Search for products...',
          hintStyle: const TextStyle(color: ShopColors.greyText, fontSize: 17),
          prefixIcon: const Icon(
            Icons.search,
            color: ShopColors.navy,
            size: 28,
          ),
          suffixIcon: PopupMenuButton<ProductSort>(
            tooltip: 'Sort products',
            icon: const Icon(Icons.tune, color: ShopColors.greyText),
            initialValue: provider.sortOption,
            onSelected: provider.changeSort,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: ProductSort.recommended,
                child: Text('Recommended'),
              ),
              PopupMenuItem(
                value: ProductSort.priceLowToHigh,
                child: Text('Price: Low to High'),
              ),
              PopupMenuItem(
                value: ProductSort.priceHighToLow,
                child: Text('Price: High to Low'),
              ),
              PopupMenuItem(
                value: ProductSort.rating,
                child: Text('Top Rated'),
              ),
            ],
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: ShopColors.border, width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: ShopColors.blue, width: 1.5),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- Banner

  Widget _buildBanner() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: AspectRatio(
            aspectRatio: 4.6,
            child: PageView.builder(
              controller: _pageController,
              itemCount: bannerImageBytes.length,
              onPageChanged: (i) => setState(() => _bannerIndex = i),
              itemBuilder: (context, i) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => _scrollTo(_dealsKey),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.memory(
                        bannerImageBytes[i],
                        fit: BoxFit.cover,
                        width: double.infinity,
                        gaplessPlayback: true,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFEAF2FF),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.image_not_supported_outlined,
                            color: ShopColors.greyText,
                            size: 36,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(bannerImageBytes.length, (i) {
            final active = i == _bannerIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 22 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: active ? ShopColors.blue : const Color(0xFFC9D6EE),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }

  // --------------------------------------------------------- Quick actions

  Widget _buildQuickActions(ProductProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuickAction(
            label: 'All Categories',
            iconColor: Colors.white,
            iconBg: ShopColors.blue,
            icon: Icons.star_rounded,
            onTap: () => _scrollTo(_categoriesKey),
          ),
          _QuickAction(
            label: 'Deals',
            iconColor: Colors.white,
            iconBg: const Color(0xFFFF9800),
            icon: Icons.percent_rounded,
            onTap: () => _scrollTo(_dealsKey),
          ),
          _QuickAction(
            label: 'Offer Zone',
            iconColor: const Color(0xFFFFA726),
            iconBg: const Color(0xFFFFF3E0),
            icon: Icons.sell_rounded,
            onTap: () => _scrollTo(_dealsKey),
          ),
          _QuickAction(
            label: 'My Orders',
            iconColor: Colors.white,
            iconBg: const Color(0xFF5B3FD6),
            icon: Icons.card_giftcard_rounded,
            onTap: _openOrders,
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ Categories

  Widget _buildCategories(ProductProvider provider) {
    return SizedBox(
      height: 118,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: provider.categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final category = provider.categories[index];
          final selected = category == provider.selectedCategory;
          final isAll = category.toLowerCase() == 'all';
          final imageUrl = isAll ? null : _categoryImage(provider, category);

          return GestureDetector(
            onTap: () => provider.selectCategory(category),
            child: SizedBox(
              width: 82,
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? ShopColors.blue : ShopColors.border,
                        width: selected ? 2.5 : 1.2,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: imageUrl == null
                          ? _categoryIconBox(category)
                          : Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              width: 76,
                              height: 76,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return const Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                );
                              },
                              errorBuilder: (_, __, ___) =>
                                  _categoryIconBox(category),
                            ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatCategory(category),
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.15,
                      color: selected ? ShopColors.blue : ShopColors.navy,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Fallback: sirf "All" ke liye ya image load fail hone par.
  Widget _categoryIconBox(String category) {
    return Container(
      color: const Color(0xFFEAF2FF),
      alignment: Alignment.center,
      child: Icon(_categoryIcon(category), size: 38, color: ShopColors.blue),
    );
  }

  String _norm(String s) =>
      s.toLowerCase().replaceAll('-', ' ').replaceAll('_', ' ').trim();

  /// Category ke pehle product ki original thumbnail.
  /// Null mile to icon fallback dikhta hai.
  String? _categoryImage(ProductProvider provider, String category) {
    final target = _norm(category);

    final cached = _categoryImageCache[target];
    if (cached != null) return cached;

    for (final p in provider.products) {
      String? productCategory;
      try {
        productCategory = (p as dynamic).category as String?;
      } catch (_) {
        productCategory = null;
      }
      if (productCategory == null) continue;

      if (_norm(productCategory) == target && p.thumbnail.isNotEmpty) {
        _categoryImageCache[target] = p.thumbnail;
        return p.thumbnail;
      }
    }
    return null;
  }

  IconData _categoryIcon(String c) {
    final v = c.toLowerCase();
    if (v == 'all') return Icons.apps_rounded;
    if (v.contains('laptop')) return Icons.laptop_mac;
    if (v.contains('smartphone') || v.contains('mobile')) {
      return Icons.smartphone;
    }
    if (v.contains('tablet')) return Icons.tablet_mac;
    if (v.contains('watch')) return Icons.watch;
    if (v.contains('shoe') || v.contains('sneaker')) {
      return Icons.directions_walk;
    }
    if (v.contains('shirt') || v.contains('top') || v.contains('dress')) {
      return Icons.checkroom;
    }
    if (v.contains('bag')) return Icons.work_outline;
    if (v.contains('jewel')) return Icons.diamond_outlined;
    if (v.contains('sunglass')) return Icons.wb_sunny_outlined;
    if (v.contains('beauty') || v.contains('skin')) return Icons.brush;
    if (v.contains('fragrance')) return Icons.spa_outlined;
    if (v.contains('furniture')) return Icons.chair_outlined;
    if (v.contains('kitchen')) return Icons.blender_outlined;
    if (v.contains('home') || v.contains('decor')) return Icons.home_outlined;
    if (v.contains('grocer')) return Icons.shopping_basket_outlined;
    if (v.contains('sport')) return Icons.sports_soccer;
    if (v.contains('motorcycle')) return Icons.two_wheeler;
    if (v.contains('vehicle') || v.contains('car')) {
      return Icons.directions_car_outlined;
    }
    if (v.contains('light')) return Icons.lightbulb_outline;
    return Icons.category_outlined;
  }

  String _formatCategory(String value) {
    return value
        .split('-')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  // ------------------------------------------------------------ Bottom nav

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: ShopColors.border)),
      ),
      child: BottomNavigationBar(
        currentIndex: _navIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 0,
        selectedItemColor: ShopColors.blue,
        unselectedItemColor: ShopColors.greyText,
        selectedFontSize: 14,
        unselectedFontSize: 14,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        onTap: (i) {
          // ✅ Index 3 = Wishlist, Index 4 = Profile (navigate karte hain,
          // tab selected nahi hota)
          if (i == 3) {
            _openWishlist();
            return;
          }
          if (i == 4) {
            _openProfile();
            return;
          }
          setState(() => _navIndex = i);
          if (i == 1) _scrollTo(_categoriesKey);
          if (i == 2) _scrollTo(_dealsKey);
        },
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded, size: 30),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_rounded, size: 28),
            label: 'Categories',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.discount_outlined, size: 28),
            label: 'Offers',
          ),
          // ✅ NEW: Wishlist tab with count badge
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
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF3B30),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          wishlist.count > 99 ? '99+' : '${wishlist.count}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            label: 'Wishlist',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded, size: 30),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback onTap;

  const _QuickAction({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 84,
        child: Column(
          children: [
            Container(
              width: 80,
              height: 62,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5FC),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: ShopColors.border),
              ),
              child: Center(
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 26),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ShopColors.navy,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  void _open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProductDetailsScreen(product: product),
      ),
    );
  }

  // ✅ NEW: Heart dabane par wishlist me add/remove + SnackBar (VIEW action)
  void _toggleWishlist(BuildContext context) {
    final wishlist = context.read<WishlistProvider>();
    final wasFavorite = wishlist.isFavorite(product.id);

    wishlist.toggleFavorite(product);

    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            wasFavorite ? 'Removed from wishlist' : 'Added to wishlist',
          ),
          action: wasFavorite
              ? SnackBarAction(
                  label: 'UNDO',
                  onPressed: () => wishlist.addFavorite(product),
                )
              : SnackBarAction(
                  label: 'VIEW',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const WishlistScreen()),
                  ),
                ),
        ),
      );
  }

  Widget _stars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        IconData icon;
        if (rating >= i + 1) {
          icon = Icons.star_rounded;
        } else if (rating >= i + 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(icon, color: const Color(0xFFFFB300), size: 16);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double rating = product.rating;
    final double price = product.price;

    return GestureDetector(
      onTap: () => _open(context),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ShopColors.border, width: 1.2),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Center(
                    child: Image.network(
                      product.thumbnail,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.image_not_supported_outlined,
                        size: 45,
                        color: ShopColors.greyText,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: ShopColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _stars(rating),
                    const SizedBox(width: 4),
                    Text(
                      '(${rating.toStringAsFixed(1)})',
                      style: const TextStyle(
                        color: ShopColors.greyText,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: ShopColors.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 21,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 38,
                  child: OutlinedButton.icon(
                    // TODO: yaha CartProvider ka add-to-cart method laga sakte ho.
                    // Abhi ye product details screen kholta hai.
                    onPressed: () => _open(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ShopColors.blue,
                      side: const BorderSide(
                        color: ShopColors.blue,
                        width: 1.4,
                      ),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.shopping_cart_outlined, size: 20),
                    label: const Text(
                      'Add to Cart',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // ✅ NEW: Top-right heart button (sirf is card ke liye rebuild hota hai)
            Positioned(
              top: 0,
              right: 0,
              child: Consumer<WishlistProvider>(
                builder: (context, wishlist, child) {
                  final isFav = wishlist.isFavorite(product.id);
                  return GestureDetector(
                    onTap: () => _toggleWishlist(context),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.10),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, anim) =>
                            ScaleTransition(scale: anim, child: child),
                        child: Icon(
                          isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          key: ValueKey(isFav),
                          size: 20,
                          color: isFav
                              ? const Color(0xFFE5173F)
                              : ShopColors.greyText,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
