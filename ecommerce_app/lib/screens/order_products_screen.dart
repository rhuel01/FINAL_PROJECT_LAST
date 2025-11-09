import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_app/screens/product_detail_screen.dart';

class OrderProductsScreen extends StatefulWidget {
  final String orderId;
  final Map<String, dynamic> orderData;

  const OrderProductsScreen({
    super.key,
    required this.orderId,
    required this.orderData,
  });

  @override
  State<OrderProductsScreen> createState() => _OrderProductsScreenState();
}

class _OrderProductsScreenState extends State<OrderProductsScreen> {
  @override
  Widget build(BuildContext context) {
    final String status = widget.orderData['status'] ?? 'Unknown';
    final bool isCompleted = status == 'Completed'; // Only allow reviews for completed orders
    final List<dynamic> items = widget.orderData['items'] ?? [];
    final Timestamp? timestamp = widget.orderData['createdAt'];
    final String formattedDate = timestamp != null
        ? '${timestamp.toDate().day}/${timestamp.toDate().month}/${timestamp.toDate().year}'
        : 'Date not available';

    return Scaffold(
      backgroundColor: Colors.transparent, // Make scaffold background transparent
      appBar: AppBar(
        title: const Text('Order Products'),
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
          Column(
        children: [
          // Order Summary Card
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Order ID: ${widget.orderId.substring(0, 8)}...',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Chip(
                        label: Text(
                          status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        backgroundColor: status == 'Pending'
                            ? Colors.orange
                            : status == 'Processing'
                                ? Colors.blue
                                : status == 'Shipped'
                                    ? Colors.deepPurple
                                    : status == 'Delivered'
                                        ? Colors.green
                                        : status == 'Completed'
                                            ? Colors.teal
                                            : Colors.red,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Date: $formattedDate',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total: ₱${(widget.orderData['totalPrice'] as double).toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Products List
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Text('No products in this order.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index] as Map<String, dynamic>;
                      // Try both 'id' and 'productId' fields for compatibility
                      final productId = (item['id'] ?? item['productId'] ?? '') as String;
                      final productName = item['name'] as String? ?? 'Unknown Product';
                      final price = (item['price'] as num?)?.toDouble() ?? 0.0;
                      final quantity = (item['quantity'] as num?)?.toInt() ?? 0;
                      final itemTotal = price * quantity;
                      
                      // Debug: Print product ID to help troubleshoot
                      print('Order product - ID: $productId, Name: $productName');

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          productName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Quantity: $quantity',
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Price: ₱${price.toStringAsFixed(2)} each',
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '₱${itemTotal.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colors.deepPurple,
                                    ),
                                  ),
                                ],
                              ),
                              if (isCompleted) ...[
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.star_outline, size: 18),
                                    label: const Text('Write a Review'),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      textStyle: const TextStyle(fontSize: 14),
                                    ),
                                    onPressed: () {
                                      // Navigate to product detail screen for review
                                      _navigateToProductForReview(productId);
                                    },
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToProductForReview(String productId) async {
    if (productId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product ID is missing'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      // Show loading indicator
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      // First, try to fetch product by document ID
      DocumentSnapshot? productDoc = await FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .get();

      // If not found by ID, show helpful error message
      if (!productDoc.exists) {
        print('Product not found by ID: $productId');
        
        // Close loading dialog
        if (mounted) {
          Navigator.of(context).pop();
        }
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Product not found. The product may have been removed from the catalog. '
                'Please contact support if you need assistance.',
              ),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: 'OK',
                textColor: Colors.white,
                onPressed: () {},
              ),
            ),
          );
        }
        return;
      }

      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      if (productDoc.exists && productDoc.data() != null) {
        final productData = productDoc.data() as Map<String, dynamic>;
        
        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ProductDetailScreen(
                productData: productData,
                productId: productId,
              ),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Product data is missing. The product may have been removed. '
                'Please contact support if you need assistance.',
              ),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    } catch (e) {
      // Close loading dialog if still open
      if (mounted) {
        try {
          Navigator.of(context).pop();
        } catch (_) {
          // Dialog might already be closed
        }
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading product: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
      print('Error navigating to product: $e');
      print('Product ID: $productId');
    }
  }
}

