import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_app/widgets/product_card.dart';
import 'package:ecommerce_app/screens/product_detail_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  Future<void> _removeFromWishlist(BuildContext context, String productId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('wishlists')
          .doc(user.uid)
          .update({
        'productIds': FieldValue.arrayRemove([productId]),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Removed from wishlist'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.transparent, // Make scaffold background transparent
      appBar: AppBar(
        title: const Text('My Wishlist'),
      ),
      body: Stack(
        children: [
          // Background image layer
          Positioned.fill(
            child: Opacity(
              opacity: 0.4, // Make it subtle so content is readable
              child: Image.asset(
                'assets/images/BG.png',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback if image doesn't exist
                  return Container(
                    color: Colors.blue[50], // Light blue fallback
                  );
                },
              ),
            ),
          ),
          // Content layer
          user == null
          ? const Center(
              child: Text('Please log in to view your wishlist.'),
            )
          : StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('wishlists')
                  .doc(user.uid)
                  .snapshots(),
              builder: (context, wishlistSnapshot) {
                if (wishlistSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (wishlistSnapshot.hasError) {
                  return Center(child: Text('Error: ${wishlistSnapshot.error}'));
                }

                final wishlistData = wishlistSnapshot.data?.data() as Map<String, dynamic>?;
                final productIds = wishlistData?['productIds'] as List<dynamic>? ?? [];

                if (productIds.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'Your wishlist is empty',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Tap the heart icon on products to add them',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                // Fetch products that are in the wishlist
                return StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('products')
                      .where(FieldPath.documentId, whereIn: productIds.take(10).toList())
                      .snapshots(),
                  builder: (context, productsSnapshot) {
                    if (productsSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (productsSnapshot.hasError) {
                      return Center(child: Text('Error: ${productsSnapshot.error}'));
                    }

                    final products = productsSnapshot.data?.docs ?? [];

                    if (products.isEmpty) {
                      return const Center(
                        child: Text('No products found in wishlist.'),
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.all(10.0),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.7,
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final productDoc = products[index];
                        final productData = productDoc.data() as Map<String, dynamic>;
                        final productId = productDoc.id;

                        return ProductCard(
                          productId: productId,
                          productName: productData['name'],
                          price: productData['price'],
                          imageUrl: productData['imageUrl'],
                          isWishlisted: true,
                          onWishlistToggle: () => _removeFromWishlist(context, productId),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ProductDetailScreen(
                                  productData: productData,
                                  productId: productId,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}

