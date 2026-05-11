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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Icon(Icons.apple, size: 30),
        centerTitle: true,
        actions: [_buildCartButton(context)],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: GestureDetector(
                onTap: () {
                  // Show search delegate or screen
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'ابحث عن منتجك المفضل...',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      SizedBox(width: 10),
                      Icon(
                        CupertinoIcons.search,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Categories
            _buildCategories(),

            const Padding(
              padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Text(
                'اكتشف الجديد',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -1,
                ),
              ),
            ),

            // Featured Section (Improved)
            SizedBox(
              height: 240,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                reverse: true,
                children: const [
                  FeaturedCard(
                    title: 'iPhone 15 Pro',
                    subtitle: 'تيتانيوم. قوة. جمال.',
                    imageUrl:
                        'https://images.unsplash.com/photo-1696446701796-da61225697cc?w=800',
                  ),
                  FeaturedCard(
                    title: 'iPad Pro',
                    subtitle: 'أرق وأقوى من أي وقت مضى.',
                    imageUrl:
                        'https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?w=800',
                  ),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(20, 30, 20, 15),
              child: Text(
                'كل المنتجات',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),

            // Products Grid
            StreamBuilder<List<ProductModel>>(
              stream: _firestoreService.getProducts(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'حدث خطأ في تحميل البيانات: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CupertinoActivityIndicator());
                }
                final products = snapshot.data ?? [];
                if (products.isEmpty) return _buildDummyGrid();

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                  ),
                  itemCount: products.length,
                  itemBuilder:
                      (context, index) => ProductCard(product: products[index]),
                );
              },
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildCartButton(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          onPressed:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              ),
          icon: const Icon(CupertinoIcons.bag),
        ),
        Positioned(
          right: 8,
          top: 8,
          child: Consumer<CartProvider>(
            builder: (context, cart, child) {
              if (cart.itemCount == 0) return const SizedBox.shrink();
              return Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.red,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${cart.itemCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    final categories = ['الكل', 'iPhone', 'iPad', 'Mac', 'Watch', 'AirPods'];
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        reverse: true,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final isSelected = index == 0;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 5),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.black : AppColors.white,
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: AppColors.divider.withOpacity(0.5)),
            ),
            child: Center(
              child: Text(
                categories[index],
                style: TextStyle(
                  color: isSelected ? AppColors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Fallback to dummy data if Firestore is empty to ensure UI looks good
  Widget _buildDummyGrid() {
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

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
      ),
      itemCount: dummyProducts.length,
      itemBuilder: (context, index) {
        return ProductCard(product: dummyProducts[index]);
      },
    );
  }
}
