import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // 1. Import the intl package
import 'package:ecommerce_app/screens/order_products_screen.dart'; // 2. Import order products screen

class OrderCard extends StatelessWidget {
  // 2. We'll pass in the entire order data map
  final Map<String, dynamic> orderData;
  final String orderId; // 3. Add order ID to navigate to order products

  const OrderCard({
    super.key, 
    required this.orderData,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    
    // 3. Safely get the timestamp
    final Timestamp? timestamp = orderData['createdAt'];
    final String formattedDate;

    if (timestamp != null) {
      // 4. Use DateFormat to make it readable
      //    (e.g., "11/06/2025 - 10:51 AM")
      formattedDate = DateFormat('MM/dd/yyyy - hh:mm a')
          .format(timestamp.toDate());
    } else {
      formattedDate = 'Date not available';
    }

    final String status = orderData['status'] ?? 'Unknown';
    
    // 5. Use a Card for a nice UI
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      child: InkWell(
        onTap: () {
          // Navigate to order products screen
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => OrderProductsScreen(
                orderId: orderId,
                orderData: orderData,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          // 6. Use a ListTile for clean, structured content
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 7. Title: Total Price
                        Text(
                          'Total: ₱${(orderData['totalPrice'] as double).toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // 8. Subtitle: Item count and Status
                        Text(
                          'Items: ${orderData['itemCount']} | Status: $status',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // 9. View Products button
                  ElevatedButton.icon(
                    icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                    label: const Text('View Products'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => OrderProductsScreen(
                            orderId: orderId,
                            orderData: orderData,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // 10. Date
              Text(
                formattedDate,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

