import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../core/theme/colors.dart';
import '../../widgets/featured_card.dart';
import '../../widgets/product_card.dart';
import '../../models/product_model.dart';
import '../../services/firestore_service.dart';
import '../../providers/cart_provider.dart';
import '../cart/cart_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  String _selectedCategory = 'الكل';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildSearchSection(),
                _buildCategories(),
                _buildFeaturedSection(),
                _buildSectionHeader('كل المنتجات'),
              ],
            ),
          ),
          _buildProductsGrid(),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      floating: true,
      pinned: false,
      snap: true,
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      title: const Icon(Icons.apple, size: 28, color: AppColors.black),
      centerTitle: true,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: _buildCartButton(context),
        ),
      ],
    );
  }

  Widget _buildSearchSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
      child: GestureDetector(
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'ماذا تبحث عنه اليوم؟',
                style: TextStyle(color: AppColors.textTertiary, fontSize: 15),
              ),
              SizedBox(width: 12),
              Icon(
                CupertinoIcons.search,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    final categories = ['الكل', 'iPhone', 'iPad', 'Mac', 'Watch', 'AirPods'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: SizedBox(
        height: 44,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          reverse: true,
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            final isSelected = _selectedCategory == category;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = category),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 6),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.black : AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow:
                      isSelected
                          ? null
                          : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 10,
                            ),
                          ],
                ),
                child: Center(
                  child: Text(
                    category,
                    style: TextStyle(
                      color:
                          isSelected
                              ? AppColors.white
                              : AppColors.textSecondary,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFeaturedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _buildSectionHeader('اكتشف الجديد'),
        SizedBox(
          height: 220,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            reverse: true,
            children: const [
              FeaturedCard(
                title: 'iPhone 15 Pro',
                subtitle: 'تيتانيوم. قوة. جمال.',
                imageUrl: 'assets/1.jpg',
              ),
              FeaturedCard(
                title: 'iPad Pro',
                subtitle: 'أرق وأقوى من أي وقت مضى.',
                imageUrl: 'assets/2.jpg',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 24, 15),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.displayMedium?.copyWith(fontSize: 26),
      ),
    );
  }

  Widget _buildProductsGrid() {
    return StreamBuilder<List<ProductModel>>(
      stream: _firestoreService.getProducts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(50.0),
                child: CupertinoActivityIndicator(),
              ),
            ),
          );
        }

        var products = snapshot.data ?? [];
        if (_selectedCategory != 'الكل') {
          products =
              products
                  .where((p) => p.category.contains(_selectedCategory))
                  .toList();
        }

        if (products.isEmpty)
          return SliverToBoxAdapter(child: _buildDummyGrid());

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.72,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => ProductCard(product: products[index]),
              childCount: products.length,
            ),
          ),
        );
      },
    );
  }

  Widget _buildCartButton(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return GestureDetector(
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(shape: BoxShape.circle),
                child: const Icon(
                  CupertinoIcons.bag,
                  color: AppColors.black,
                  size: 24,
                ),
              ),
              if (cart.itemCount > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '${cart.itemCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDummyGrid() {
    // Keeping dummy data as fallback but with improved layout
    final dummyProducts = [
      ProductModel(
        id: '1',
        name: 'iPad Pro M4',
        description: '',
        price: 4500,
        imageUrl:
            'https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?w=600',
        category: '',
      ),
      ProductModel(
        id: '2',
        name: 'AirPods Max',
        description: '',
        price: 2200,
        imageUrl:
            'https://images.unsplash.com/photo-1546435770-a3e426bf472b?w=600',
        category: '',
      ),
      ProductModel(
        id: '3',
        name: 'MacBook Pro',
        description: '',
        price: 8900,
        imageUrl:
            'https://images.unsplash.com/photo-1517336714460-4c988c1c40a1?w=600',
        category: '',
      ),
      ProductModel(
        id: '4',
        name: 'Apple TV 4K',
        description: '',
        price: 700,
        imageUrl:
            'https://images.unsplash.com/photo-1585241936939-be4099591252?w=600',
        category: '',
      ),
    ];

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.72,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => ProductCard(product: dummyProducts[index]),
          childCount: dummyProducts.length,
        ),
      ),
    );
  }
}
