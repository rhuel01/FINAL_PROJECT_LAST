import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/utils/image_helper.dart';

// 1. This is a simple StatelessWidget
class ProductCard extends StatelessWidget {
  
  // 2. We'll require the data we need to display
  final String productName;
  final double price;
  final String imageUrl;
  final VoidCallback onTap; // 1. ADD THIS LINE
  final String productId; // 1. ADD THIS (for wishlist)
  final bool isWishlisted; // 2. ADD THIS (wishlist state)
  final VoidCallback? onWishlistToggle; // 3. ADD THIS (wishlist callback)

  // 3. The constructor takes this data
  const ProductCard({
    super.key,
    required this.productName,
    required this.price,
    required this.imageUrl,
    required this.onTap, // 2. ADD THIS TO THE CONSTRUCTOR
    required this.productId, // 4. ADD THIS
    this.isWishlisted = false, // 5. ADD THIS (default false)
    this.onWishlistToggle, // 6. ADD THIS (optional callback)
  });

  // Helper method to build product image with placeholder
  Widget _buildProductImage(String imageUrl) {
    // Debug: Print image URL to help troubleshoot
    print('ProductCard: Loading image from URL: $imageUrl');
    
    // Check if URL is empty or invalid
    if (imageUrl.isEmpty || imageUrl.trim().isEmpty) {
      print('ProductCard: Image URL is empty');
      return Container(
        color: Colors.grey[200],
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_outlined, size: 50, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              'No Image',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }
    
    // Check if URL starts with http or https
    final trimmedUrl = imageUrl.trim();
    if (!trimmedUrl.startsWith('http://') && !trimmedUrl.startsWith('https://')) {
      print('ProductCard: Image URL does not start with http: $trimmedUrl');
      return Container(
        color: Colors.grey[200],
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_outlined, size: 50, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              'Invalid URL',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    // Try to load the image from URL with better error handling
    // Use ImageHelper to resize URL if possible (reduces download size)
    final urlToLoad = ImageHelper.getStandardizedProductImageUrl(trimmedUrl);
    print('ProductCard: Original URL: $trimmedUrl');
    print('ProductCard: Processed URL: $urlToLoad');
    
    return Container(
      color: Colors.grey[50], // Light background for better image display
      child: Image.network(
        urlToLoad,
        fit: BoxFit.contain, // Changed to contain to prevent image overflow
        width: double.infinity,
        height: double.infinity,
        // Reduce cache size for mobile devices (saves memory)
        cacheWidth: 300, // Reduced from 400 for better mobile performance
        cacheHeight: 300,
        // Add headers to help with some image services
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        },
        // Add timeout to prevent hanging on slow connections
        loadingBuilder: (context, child, loadingProgress) {
          // Show loading indicator with timeout handling
          if (loadingProgress == null) return child;
          
          // If loading takes too long, show a message
          return Container(
            color: Colors.grey[100],
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Loading image...',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        // Show a nice placeholder when image fails to load
        errorBuilder: (context, error, stackTrace) {
          print('ProductCard: ========== IMAGE LOAD ERROR ==========');
          print('ProductCard: Error: $error');
          print('ProductCard: Error Type: ${error.runtimeType}');
          print('ProductCard: Failed URL: $urlToLoad');
          print('ProductCard: Original URL: $trimmedUrl');
          print('ProductCard: Stack Trace: $stackTrace');
          print('ProductCard: =========================================');
          
          // Check error type for better user feedback
          final errorString = error.toString().toLowerCase();
          bool isNetworkError = errorString.contains('network') || 
                              errorString.contains('socket') ||
                              errorString.contains('timeout') ||
                              errorString.contains('failed host lookup');
          bool isPermissionError = errorString.contains('403') || 
                                  errorString.contains('forbidden');
          bool isNotFoundError = errorString.contains('404') || 
                                errorString.contains('not found');
          
          return Container(
            color: Colors.grey[200],
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isNetworkError ? Icons.wifi_off :
                  isPermissionError ? Icons.lock_outline :
                  isNotFoundError ? Icons.broken_image :
                  Icons.image_not_supported_outlined,
                  size: 50, 
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 8),
                Text(
                  isNetworkError ? 'Network Error' :
                  isPermissionError ? 'Access Denied' :
                  isNotFoundError ? 'Image Not Found' :
                  'Image Not Available',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap to retry',
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          );
        },
        // Retry on error
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) return child;
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. The Card will get its style from our new 'cardTheme' (Module 19)
    return InkWell(
      onTap: onTap,
      child: Card(
        // 2. The theme's 'clipBehavior' will handle the clipping
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 3. This Expanded makes the image take up most of the space
                Expanded(
                  flex: 2, // Give the image 2 "parts" of the space (reduced from 3)
                  child: _buildProductImage(imageUrl),
                ),

            // 4. This Expanded holds the text
            Expanded(
              flex: 2, // Give the text 2 "parts" of the space (balanced with image)
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Space between name and price
                  children: [
                    // Product Name
                    Expanded(
                      child: Text(
                        productName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          height: 1.3, // Better line spacing
                        ),
                        maxLines: 2, // Allow two lines for the name
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    
                    const SizedBox(height: 8), // Fixed spacing between name and price

                    // Average rating
                    StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('products')
                          .doc(productId)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const SizedBox.shrink();
                        }
                        final data = snapshot.data!.data() as Map<String, dynamic>?;
                        final avgRating = (data?['averageRating'] ?? 0.0) as double;
                        final reviewCount = (data?['reviewCount'] ?? 0) as int;
                        
                        if (reviewCount == 0) {
                          return const SizedBox.shrink();
                        }
                        
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4.0),
                          child: Row(
                            children: [
                              ...List.generate(5, (index) {
                                return Icon(
                                  index < avgRating.round()
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: Colors.amber,
                                  size: 12,
                                );
                              }),
                              const SizedBox(width: 4),
                              Text(
                                avgRating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    // Price
                    Text(
                      '₱${price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    // Stock (if available)
                    StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('products')
                          .doc(productId)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const SizedBox.shrink();
                        }
                        final data = snapshot.data!.data() as Map<String, dynamic>?;
                        final stock = (data?['stock'] ?? 0) as int;
                        
                        if (stock == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              'Out of Stock',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.red[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }
                        
                        return Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            'Stock: $stock',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
            ),
            // 7. Heart button for wishlist (top-right corner)
            if (onWishlistToggle != null)
              Positioned(
                top: 4,
                right: 4,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      onWishlistToggle?.call();
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(6.0),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        isWishlisted ? Icons.favorite : Icons.favorite_border,
                        color: isWishlisted ? Colors.red : Colors.grey[600],
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}



