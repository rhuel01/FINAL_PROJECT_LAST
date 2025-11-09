import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminAnalyticsScreen extends StatelessWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Make scaffold background transparent
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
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
          StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('status', isEqualTo: 'Completed')
            .snapshots(),
        builder: (context, ordersSnapshot) {
          if (ordersSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (ordersSnapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
                    const SizedBox(height: 16),
                    Text(
                      'Error Loading Analytics',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${ordersSnapshot.error}',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      onPressed: () {
                        // Force rebuild
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const AdminAnalyticsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }

          final completedOrders = ordersSnapshot.data?.docs ?? [];
          
          // Calculate total revenue
          double totalRevenue = 0;
          int totalOrders = completedOrders.length;
          int totalItemsSold = 0;
          
          for (var order in completedOrders) {
            final data = order.data() as Map<String, dynamic>;
            final total = (data['totalPrice'] ?? 0.0) as double;
            totalRevenue += total;
            
            final items = data['items'] as List<dynamic>? ?? [];
            for (var item in items) {
              final itemData = item as Map<String, dynamic>;
              totalItemsSold += (itemData['quantity'] ?? 0) as int;
            }
          }

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('products')
                .snapshots(),
            builder: (context, productsSnapshot) {
              if (productsSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (productsSnapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
                        const SizedBox(height: 16),
                        Text(
                          'Error Loading Products',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.red[700],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${productsSnapshot.error}',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final products = productsSnapshot.data?.docs ?? [];
              
              // Calculate most popular products
              Map<String, int> productSalesCount = {};
              Map<String, String> productNames = {};
              
              for (var product in products) {
                productNames[product.id] = (product.data() as Map<String, dynamic>)['name'] ?? 'Unknown';
                productSalesCount[product.id] = 0;
              }
              
              for (var order in completedOrders) {
                final data = order.data() as Map<String, dynamic>;
                final items = data['items'] as List<dynamic>? ?? [];
                for (var item in items) {
                  final itemData = item as Map<String, dynamic>;
                  final productId = itemData['productId'] as String?;
                  final quantity = (itemData['quantity'] ?? 0) as int;
                  if (productId != null && productSalesCount.containsKey(productId)) {
                    productSalesCount[productId] = (productSalesCount[productId] ?? 0) + quantity;
                  }
                }
              }
              
              // Sort products by sales count
              final sortedProducts = productSalesCount.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value));
              
              final topProducts = sortedProducts.take(5).toList();

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary Cards
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Total Revenue',
                            value: '₱${totalRevenue.toStringAsFixed(2)}',
                            icon: Icons.attach_money,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Total Orders',
                            value: '$totalOrders',
                            icon: Icons.receipt_long,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Items Sold',
                            value: '$totalItemsSold',
                            icon: Icons.shopping_bag,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Total Products',
                            value: '${products.length}',
                            icon: Icons.inventory,
                            color: Colors.purple,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    // Top Products Section
                    Text(
                      'Top 5 Best Selling Products',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (topProducts.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text('No sales data available yet.'),
                        ),
                      )
                    else
                      ...topProducts.asMap().entries.map((entry) {
                        final index = entry.key;
                        final productEntry = entry.value;
                        final productName = productNames[productEntry.key] ?? 'Unknown';
                        final salesCount = productEntry.value;
                        
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getRankColor(index),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(productName),
                            subtitle: Text('$salesCount ${salesCount == 1 ? 'item' : 'items'} sold'),
                            trailing: Icon(
                              Icons.trending_up,
                              color: _getRankColor(index),
                            ),
                          ),
                        );
                      }),
                      
                    const SizedBox(height: 24),
                    
                    // Recent Orders Section
                    Text(
                      'Recent Completed Orders',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (completedOrders.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text('No completed orders yet.'),
                        ),
                      )
                    else
                      ...completedOrders.take(5).map((order) {
                        final data = order.data() as Map<String, dynamic>;
                        final total = (data['totalPrice'] ?? 0.0) as double;
                        final createdAt = data['createdAt'] as Timestamp?;
                        final orderId = order.id;
                        
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(Icons.check_circle, color: Colors.green),
                            title: Text('Order #${orderId.substring(0, 8)}'),
                            subtitle: createdAt != null
                                ? Text('${createdAt.toDate().toString().split('.')[0]}')
                                : null,
                            trailing: Text(
                              '₱${total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              );
            },
          );
        },
      ),
        ],
      ),
    );
  }

  Color _getRankColor(int index) {
    switch (index) {
      case 0:
        return Colors.amber; // Gold for #1
      case 1:
        return Colors.grey[400]!; // Silver for #2
      case 2:
        return Colors.brown[300]!; // Bronze for #3
      default:
        return Colors.blue;
    }
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                Icon(icon, color: color, size: 24),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

