import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/payment_screen.dart'; // 1. Import PaymentScreen (Module 16)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 2. Changed to StatefulWidget to track selected items
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // Track which item is currently selected/hovered
  String? _selectedItemId;

  @override
  Widget build(BuildContext context) {
    // 3. Check if user is admin
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // Safety check: Prevent admins from accessing cart
      return FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          
          if (snapshot.hasData && snapshot.data!.exists) {
            final userData = snapshot.data!.data() as Map<String, dynamic>;
            final role = userData['role'] ?? 'user';
            
            if (role == 'admin') {
              return Scaffold(
                appBar: AppBar(
                  title: const Text('Your Cart'),
                ),
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.block,
                          size: 64,
                          color: Colors.orange[700],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Admins cannot purchase products',
                          style: Theme.of(context).textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please use the Admin Panel to manage products.',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
          }
          
          // Continue with normal cart screen for non-admin users
          return _buildCartScreen(context);
        },
      );
    }
    
    // If not logged in, show normal cart (will be empty anyway)
    return _buildCartScreen(context);
  }

  Widget _buildCartScreen(BuildContext context) {
    // 3. We listen: true, so the list and total update
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: Colors.transparent, // Make scaffold background transparent
      appBar: AppBar(
        title: const Text('Your Cart'),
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
          // 2. The ListView is the same
          Expanded(
            // 3. If cart is empty, show a message
            child: cart.items.isEmpty
                ? const Center(child: Text('Your cart is empty.'))
                : ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final cartItem = cart.items[index];
                      final isSelected = _selectedItemId == cartItem.id;
                      
                      // 4. A ListTile with hover/selection effect
                      return InkWell(
                        onTap: () {
                          // Toggle selection when item is clicked
                          setState(() {
                            _selectedItemId = isSelected ? null : cartItem.id;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? Colors.blue[50] 
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: isSelected
                                ? Border.all(
                                    color: Colors.blue[300]!,
                                    width: 2,
                                  )
                                : null,
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Colors.blue.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isSelected 
                                  ? Colors.blue[300] 
                                  : Colors.blue,
                              // Show a mini-image (or first letter)
                              child: Text(
                                cartItem.name[0],
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: isSelected 
                                      ? FontWeight.bold 
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            title: Text(
                              cartItem.name,
                              style: TextStyle(
                                fontWeight: isSelected 
                                    ? FontWeight.bold 
                                    : FontWeight.normal,
                                color: isSelected 
                                    ? Colors.blue[900] 
                                    : null,
                              ),
                            ),
                            subtitle: Row(
                              children: [
                                const Text('Qty: '),
                                // Decrease button (-)
                                IconButton(
                                  icon: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey[200],
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isSelected 
                                            ? Colors.blue[300]! 
                                            : Colors.grey[400]!,
                                        width: 1,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.remove,
                                      size: 18,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  onPressed: () {
                                    cart.decreaseQuantity(cartItem.id);
                                  },
                                ),
                                // Quantity display
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(
                                    '${cartItem.quantity}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected 
                                          ? Colors.blue[900] 
                                          : Colors.black87,
                                    ),
                                  ),
                                ),
                                // Increase button (+)
                                StreamBuilder<DocumentSnapshot>(
                                  stream: FirebaseFirestore.instance
                                      .collection('products')
                                      .doc(cartItem.id)
                                      .snapshots(),
                                  builder: (context, productSnapshot) {
                                    final productStock = (productSnapshot.data?.data() as Map<String, dynamic>?)?['stock'] ?? 0;
                                    final canIncrease = cartItem.quantity < productStock;
                                    
                                    return IconButton(
                                      icon: Container(
                                        decoration: BoxDecoration(
                                          color: canIncrease 
                                              ? Colors.blue[50] 
                                              : Colors.grey[200],
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: canIncrease
                                                ? (isSelected 
                                                    ? Colors.blue[300]! 
                                                    : Colors.blue[300]!)
                                                : Colors.grey[400]!,
                                            width: 1,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.add,
                                          size: 18,
                                          color: canIncrease
                                              ? (isSelected 
                                                  ? Colors.blue[900] 
                                                  : Colors.blue[700])
                                              : Colors.grey[600],
                                        ),
                                      ),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 32,
                                        minHeight: 32,
                                      ),
                                      onPressed: canIncrease ? () async {
                                        final success = await cart.increaseQuantity(
                                          cartItem.id,
                                          availableStock: productStock,
                                        );
                                        if (!success && context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text('Only $productStock items available in stock'),
                                              backgroundColor: Colors.orange,
                                            ),
                                          );
                                        }
                                      } : null,
                                    );
                                  },
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // 5. Total for this item
                                Text(
                                  '₱${(cartItem.price * cartItem.quantity).toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: isSelected 
                                        ? FontWeight.bold 
                                        : FontWeight.normal,
                                    color: isSelected 
                                        ? Colors.blue[900] 
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // 6. Remove button
                                IconButton(
                                  icon: Icon(
                                    Icons.delete,
                                    color: isSelected 
                                        ? Colors.red[700] 
                                        : Colors.red,
                                  ),
                                  onPressed: () {
                                    // 7. Call the removeItem function
                                    cart.removeItem(cartItem.id);
                                    // Clear selection if the removed item was selected
                                    if (_selectedItemId == cartItem.id) {
                                      setState(() {
                                        _selectedItemId = null;
                                      });
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          
          // 3. --- THIS IS THE NEW PRICE BREAKDOWN CARD (Module 15) ---
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column( // 4. Use a Column for multiple rows
                children: [
                  
                  // 5. ROW 1: Subtotal
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Subtotal:',
                        style: TextStyle(fontSize: 16),
                      ),
                      Text(
                        '₱${cart.subtotal.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),

                  // 6. ROW 2: VAT
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'VAT (12%):',
                        style: TextStyle(fontSize: 16),
                      ),
                      Text(
                        '₱${cart.vat.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  
                  const Divider(height: 20, thickness: 1),

                  // 7. ROW 3: Total
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total:',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '₱${cart.totalPriceWithVat.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // --- END OF NEW CARD ---
          
          // 6. --- THIS IS THE MODIFIED BUTTON (Module 16) ---
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              // 7. Disable if cart is empty, otherwise navigate
              onPressed: cart.items.isEmpty ? null : () {
                // 8. Navigate to our new PaymentScreen
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => PaymentScreen(
                      // 9. Pass the final VAT-inclusive total
                      totalAmount: cart.totalPriceWithVat,
                    ),
                  ),
                );
              },
              // 10. No more spinner!
              child: const Text('Proceed to Payment'),
            ),
          ),
        ],
          ),
        ],
      ),
    );
  }
}



