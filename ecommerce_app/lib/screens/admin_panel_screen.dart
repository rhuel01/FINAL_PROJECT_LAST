import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/screens/admin_order_screen.dart'; // 1. ADD THIS (Module 12)
import 'package:ecommerce_app/screens/admin_chat_list_screen.dart'; // 1. ADD THIS (Module 18)
import 'package:ecommerce_app/screens/admin_analytics_screen.dart'; // 1. ADD THIS (Analytics)
import 'package:ecommerce_app/utils/image_helper.dart'; // 1. ADD THIS (Image Helper)

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  // 1. A key to validate our Form
  final _formKey = GlobalKey<FormState>();

  // 2. Controllers for each text field
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController(); // For the image link
  final _stockController = TextEditingController(); // For stock quantity

  // 3. A variable to show a loading spinner
  bool _isLoading = false;

  // 3.5. A variable to show/hide the add product form
  bool _showAddProductForm = false;

  // 4. An instance of Firestore to save data
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 5. Category list and selected category
  final List<String> _categories = [
    'Basic School Supplies',
    'Writing Supplies',
    'Paper & Notebooks',
    'Organizational Supplies',
    'Math & Science Supplies',
    'Art Supplies',
  ];
  String? _selectedCategory;

  // 5.5. Initialize state - reset form visibility when screen is shown
  @override
  void initState() {
    super.initState();
    _showAddProductForm = false; // Always hide form when screen is initialized
  }

  // 5.6. Reset form visibility when screen becomes visible again
  // This will be called when navigating back to this screen
  void _resetFormVisibility() {
    if (mounted && _showAddProductForm) {
      setState(() {
        _showAddProductForm = false;
      });
    }
  }

  // 5. Clean up the controllers
  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    _stockController.dispose();
    super.dispose();
  }
  
  // The upload logic will go here next...

  Future<void> _uploadProduct() async {
    // 1. First, check if all form fields are valid
    if (!_formKey.currentState!.validate()) {
      return; // If not, do nothing
    }

    // 2. Show the loading spinner
    setState(() {
      _isLoading = true;
    });

    try {
      // 3. Get the text from our URL controller
      String imageUrl = _imageUrlController.text.trim();

      // 4. Validate category is selected
      if (_selectedCategory == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a category')),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // 5. Standardize the image URL (resize if supported)
      final standardizedImageUrl = ImageHelper.getStandardizedProductImageUrl(imageUrl);

      // 6. Parse stock quantity
      final stock = int.tryParse(_stockController.text.trim()) ?? 0;
      if (stock < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stock cannot be negative')),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // 7. Add the data to a new 'products' collection
      await _firestore.collection('products').add({
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        // 8. Try to parse the price text as a number
        'price': double.tryParse(_priceController.text.trim()) ?? 0.0,
        'imageUrl': standardizedImageUrl, // 9. Save the standardized URL
        'category': _selectedCategory, // 10. Save the category
        'stock': stock, // 11. Save the stock quantity
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 7. If successful, show a confirmation message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product uploaded successfully!')),
      );
      
      // 10. Clear all the text fields and reset category
      _formKey.currentState!.reset();
      _nameController.clear();
      _descriptionController.clear();
      _priceController.clear();
      _imageUrlController.clear();
      _stockController.clear();
      setState(() {
        _selectedCategory = null;
        _showAddProductForm = false; // Hide form after successful upload
      });

    } catch (e) {
      // 9. If something went wrong, show an error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload product: $e')),
      );
    } finally {
      // 10. ALWAYS hide the loading spinner
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Make scaffold background transparent
      appBar: AppBar(
        // 1. Let's change the title to be more general
        title: const Text('Admin Panel'),
      ),
      // 1. Lets the user scroll if the keyboard covers the fields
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
          SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // All 4 buttons in a horizontal row
              Row(
                children: [
                  // 1. Manage All Orders Button
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.list_alt),
                      label: const Text('Manage All Orders'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 14),
                      ),
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const AdminOrderScreen(),
                          ),
                        );
                        // Reset form visibility when returning from another screen
                        _resetFormVisibility();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 2. View User Chats Button
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const Text('View User Chats'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 14),
                      ),
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const AdminChatListScreen(),
                          ),
                        );
                        // Reset form visibility when returning from another screen
                        _resetFormVisibility();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 3. View Analytics Button
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.analytics),
                      label: const Text('View Analytics'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 14),
                      ),
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const AdminAnalyticsScreen(),
                          ),
                        );
                        // Reset form visibility when returning from another screen
                        _resetFormVisibility();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 4. Add New Product Button
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Add New Product'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 14),
                      ),
                      onPressed: () {
                        setState(() {
                          _showAddProductForm = !_showAddProductForm;
                        });
                      },
                    ),
                  ),
                ],
              ),
              
              // Show the form when "Add New Product" button is clicked
              if (_showAddProductForm) ...[
                const SizedBox(height: 20),
                const Divider(height: 1, thickness: 1),
                const SizedBox(height: 20),
                // 2. The Form widget that holds our fields
                Form(
                  key: _formKey, // 3. Link the form to our key
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 4. The "Image URL" text field
                      TextFormField(
                        controller: _imageUrlController,
                        decoration: const InputDecoration(
                          labelText: 'Image URL',
                          hintText: 'https://images.unsplash.com/photo-...',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.url,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter an image URL';
                          }
                          if (!value.startsWith('http')) {
                            return 'Please enter a valid URL (e.g., http://...)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // 5. The "Product Name" text field
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Product Name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value!.isEmpty ? 'Please enter a name' : null,
                      ),
                      const SizedBox(height: 16),

                      // 6. The "Description" text field
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3, // Makes the field taller
                        validator: (value) =>
                            value!.isEmpty ? 'Please enter a description' : null,
                      ),
                      const SizedBox(height: 16),
                      
                      // 7. The "Price" text field
                      TextFormField(
                        controller: _priceController,
                        decoration: const InputDecoration(
                          labelText: 'Price',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number, // Shows number keyboard
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a price';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // 7.5. The "Stock" text field
                      TextFormField(
                        controller: _stockController,
                        decoration: const InputDecoration(
                          labelText: 'Stock Quantity',
                          hintText: 'Enter number of items in stock',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number, // Shows number keyboard
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter stock quantity';
                          }
                          final stock = int.tryParse(value);
                          if (stock == null || stock < 0) {
                            return 'Please enter a valid positive number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // 8. The "Category" dropdown
                      DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                        items: _categories.map((String category) {
                          return DropdownMenuItem<String>(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedCategory = newValue;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select a category';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      
                      // 8. The "Upload" Button
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange[700],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        // 9. If loading, disable the button
                        onPressed: _isLoading ? null : _uploadProduct,
                        // 10. If loading, show spinner, else show text
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Upload Product'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
          ),
        ],
      ),
    );
  }
}



