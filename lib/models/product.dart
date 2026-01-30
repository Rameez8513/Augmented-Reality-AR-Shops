import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class Product {
  final int id;
  final String title;
  final String description;
  final double price;
  final double? originalPrice;
  final String image;
  final String model3D;
  final String category;
  final double rating;
  final int reviews;
  final List<Color> colors;
  final bool isFeatured;
  final bool isNew;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.originalPrice,
    required this.image,
    required this.model3D,
    required this.category,
    this.rating = 4.5,
    this.reviews = 0,
    this.colors = const [],
    this.isFeatured = false,
    this.isNew = false,
  });

  double get discount {
    if (originalPrice != null && originalPrice! > price) {
      return ((originalPrice! - price) / originalPrice! * 100);
    }
    return 0;
  }
}

class Category {
  final int id;
  final String name;
  final String icon;
  final LinearGradient gradient;
  final int productCount;

  Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.gradient,
    this.productCount = 0,
  });
}

// ==================== CATEGORIES ====================
final List<Category> categories = [
  Category(
    id: 1,
    name: 'Furniture',
    icon: '🪑',
    gradient: AppColors.accentGradient,
    productCount: 5,
  ),
  Category(
    id: 2,
    name: 'Electronics',
    icon: '📱',
    gradient: AppColors.cyanGradient,
    productCount: 5,
  ),
  Category(
    id: 3,
    name: 'Lighting',
    icon: '💡',
    gradient: AppColors.orangeGradient,
    productCount: 3,
  ),
  Category(
    id: 4,
    name: 'Decor',
    icon: '🏺',
    gradient: AppColors.pinkGradient,
    productCount: 3,
  ),
  Category(
    id: 5,
    name: 'Kitchen',
    icon: '🍳',
    gradient: AppColors.greenGradient,
    productCount: 2,
  ),
  Category(
    id: 6,
    name: 'Sports',
    icon: '⚽',
    gradient: const LinearGradient(
      colors: [AppColors.accentOrange, AppColors.accentRed],
    ),
    productCount: 2,
  ),
];

// ==================== ALL PRODUCTS ====================
final List<Product> products = [
  // ===== FURNITURE =====
  Product(
    id: 1,
    title: 'Modern Ergonomic Chair',
    description: 'Premium ergonomic office chair with lumbar support, adjustable armrests, and breathable mesh back.',
    price: 299.99,
    originalPrice: 399.99,
    image: 'assets/images/furniture_chair.png',
    model3D: 'assets/models/furniture_chair.glb',
    category: 'Furniture',
    rating: 4.8,
    reviews: 234,
    colors: [Colors.grey, Colors.black, Colors.blue],
    isFeatured: true,
    isNew: true,
  ),
  Product(
    id: 2,
    title: 'Classic Wooden Bed',
    description: 'Elegant king-size wooden bed frame with premium oak finish. Includes headboard and footboard.',
    price: 899.99,
    originalPrice: 1199.99,
    image: 'assets/images/furniture_bed.png',
    model3D: 'assets/models/furniture_bed.glb',
    category: 'Furniture',
    rating: 4.9,
    reviews: 156,
    colors: [Colors.brown, const Color(0xFF8B4513)],
    isFeatured: true,
  ),
  Product(
    id: 3,
    title: 'Modern Closet System',
    description: 'Modular closet system with customizable shelves, drawers, and hanging space.',
    price: 1299.99,
    originalPrice: 1599.99,
    image: 'assets/images/furniture_closet.png',
    model3D: 'assets/models/furniture_closet.glb',
    category: 'Furniture',
    rating: 4.7,
    reviews: 67,
    colors: [Colors.white, Colors.grey],
  ),
  Product(
    id: 4,
    title: 'Luxury Leather Sofa',
    description: 'Premium 3-seater leather sofa with memory foam cushions and solid wood frame.',
    price: 1599.99,
    originalPrice: 1999.99,
    image: 'assets/images/furniture_sofa.png',
    model3D: 'assets/models/furniture_sofa.glb',
    category: 'Furniture',
    rating: 4.8,
    reviews: 189,
    colors: [Colors.brown, Colors.black, Colors.grey],
    isNew: true,
  ),
  Product(
    id: 5,
    title: 'Dining Table Set',
    description: 'Elegant 6-seater dining table with tempered glass top and stainless steel legs.',
    price: 799.99,
    image: 'assets/images/furniture_table.png',
    model3D: 'assets/models/furniture_table.glb',
    category: 'Furniture',
    rating: 4.6,
    reviews: 98,
    colors: [Colors.white, Colors.black],
  ),

  // ===== ELECTRONICS =====
  Product(
    id: 6,
    title: 'MacBook Pro 16"',
    description: 'Apple M3 Pro chip, 18GB RAM, 512GB SSD, Liquid Retina XDR display.',
    price: 2499.99,
    image: 'assets/images/electronics_laptop.png',
    model3D: 'assets/models/electronics_laptop.glb',
    category: 'Electronics',
    rating: 4.9,
    reviews: 456,
    colors: [Colors.grey, const Color(0xFFC0C0C0)],
    isFeatured: true,
    isNew: true,
  ),
  Product(
    id: 7,
    title: 'iPhone 15 Pro Max',
    description: 'A17 Pro chip, 256GB, Titanium design, 48MP camera system.',
    price: 1199.99,
    image: 'assets/images/electronics_phone.png',
    model3D: 'assets/models/electronics_phone.glb',
    category: 'Electronics',
    rating: 4.8,
    reviews: 892,
    colors: [Colors.black, Colors.white, Colors.blue],
    isNew: true,
  ),
  Product(
    id: 8,
    title: 'Sony WH-1000XM5',
    description: 'Industry-leading noise cancellation, 30-hour battery, premium sound quality.',
    price: 349.99,
    originalPrice: 399.99,
    image: 'assets/images/electronics_headphones.png',
    model3D: 'assets/models/electronics_headphones.glb',
    category: 'Electronics',
    rating: 4.7,
    reviews: 345,
    colors: [Colors.black, const Color(0xFFC0C0C0)],
  ),
  Product(
    id: 9,
    title: 'HomePod Mini',
    description: 'Compact smart speaker with amazing sound and Siri voice assistant.',
    price: 99.99,
    image: 'assets/images/electronics_speaker.png',
    model3D: 'assets/models/electronics_speaker.glb',
    category: 'Electronics',
    rating: 4.5,
    reviews: 234,
    colors: [Colors.white, Colors.black, Colors.orange],
  ),
  Product(
    id: 10,
    title: 'Samsung 65" OLED TV',
    description: '4K OLED display with Quantum Dot technology and smart TV features.',
    price: 1999.99,
    originalPrice: 2499.99,
    image: 'assets/images/electronics_tv.png',
    model3D: 'assets/models/electronics_tv.glb',
    category: 'Electronics',
    rating: 4.8,
    reviews: 178,
    colors: [Colors.black],
  ),

  // ===== LIGHTING =====
  Product(
    id: 11,
    title: 'Smart LED Lamp',
    description: 'WiFi-enabled smart lamp with 16 million colors and voice control.',
    price: 79.99,
    image: 'assets/images/lighting_lamp.png',
    model3D: 'assets/models/lighting_lamp.glb',
    category: 'Lighting',
    rating: 4.6,
    reviews: 89,
    colors: [Colors.white, Colors.black],
    isNew: true,
  ),
  Product(
    id: 12,
    title: 'Crystal Chandelier',
    description: 'Elegant crystal chandelier with 12 LED bulbs and dimming capability.',
    price: 499.99,
    originalPrice: 699.99,
    image: 'assets/images/lighting_chandelier.png',
    model3D: 'assets/models/lighting_chandelier.glb',
    category: 'Lighting',
    rating: 4.8,
    reviews: 56,
    colors: [const Color(0xFFFFD700), const Color(0xFFC0C0C0)],
    isFeatured: true,
  ),
  Product(
    id: 13,
    title: 'Modern Floor Lamp',
    description: 'Minimalist floor lamp with adjustable brightness and color temperature.',
    price: 149.99,
    image: 'assets/images/lighting_floorlamp.png',
    model3D: 'assets/models/lighting_floorlamp.glb',
    category: 'Lighting',
    rating: 4.5,
    reviews: 78,
    colors: [Colors.white, Colors.black, const Color(0xFFFFD700)],
  ),

  // ===== DECOR =====
  Product(
    id: 14,
    title: 'Designer Bookshelf',
    description: 'Contemporary floating bookshelf with unique geometric design.',
    price: 249.99,
    image: 'assets/images/decor_shelf.png',
    model3D: 'assets/models/decor_shelf.glb',
    category: 'Decor',
    rating: 4.5,
    reviews: 45,
    colors: [Colors.brown, Colors.white, Colors.black],
    isFeatured: true,
  ),
  Product(
    id: 15,
    title: 'Ceramic Vase Set',
    description: 'Set of 3 handcrafted ceramic vases with minimalist design.',
    price: 89.99,
    image: 'assets/images/decor_vase.png',
    model3D: 'assets/models/decor_vase.glb',
    category: 'Decor',
    rating: 4.4,
    reviews: 34,
    colors: [Colors.white, Colors.grey, Colors.black],
    isNew: true,
  ),
  Product(
    id: 16,
    title: 'Wall Mirror',
    description: 'Large round wall mirror with gold frame, perfect for any room.',
    price: 199.99,
    image: 'assets/images/decor_mirror.png',
    model3D: 'assets/models/decor_mirror.glb',
    category: 'Decor',
    rating: 4.6,
    reviews: 67,
    colors: [const Color(0xFFFFD700), const Color(0xFFC0C0C0)],
  ),

  // ===== KITCHEN =====
  Product(
    id: 17,
    title: 'Professional Blender',
    description: 'High-power 1200W blender with 10 speed settings and pulse function.',
    price: 199.99,
    originalPrice: 249.99,
    image: 'assets/images/kitchen_blender.png',
    model3D: 'assets/models/kitchen_blender.glb',
    category: 'Kitchen',
    rating: 4.7,
    reviews: 123,
    colors: [Colors.red, Colors.black, const Color(0xFFC0C0C0)],
    isNew: true,
  ),
  Product(
    id: 18,
    title: 'Espresso Machine',
    description: 'Professional espresso machine with milk frother and 15 bar pressure.',
    price: 599.99,
    originalPrice: 799.99,
    image: 'assets/images/kitchen_coffeemachine.png',
    model3D: 'assets/models/kitchen_coffeemachine.glb',
    category: 'Kitchen',
    rating: 4.8,
    reviews: 234,
    colors: [const Color(0xFFC0C0C0), Colors.black],
    isFeatured: true,
  ),

  // ===== SPORTS =====
  Product(
    id: 19,
    title: 'Mountain Bike',
    description: '27.5" full suspension mountain bike with 21-speed gears.',
    price: 899.99,
    originalPrice: 1199.99,
    image: 'assets/images/sports_bike.png',
    model3D: 'assets/models/sports_bike.glb',
    category: 'Sports',
    rating: 4.7,
    reviews: 89,
    colors: [Colors.red, Colors.blue, Colors.black],
    isNew: true,
  ),
  Product(
    id: 20,
    title: 'Smart Treadmill',
    description: 'Foldable treadmill with 12 programs, heart rate monitor, and Bluetooth.',
    price: 1299.99,
    originalPrice: 1599.99,
    image: 'assets/images/sports_treadmill.png',
    model3D: 'assets/models/sports_treadmill.glb',
    category: 'Sports',
    rating: 4.6,
    reviews: 156,
    colors: [Colors.black, Colors.grey],
    isFeatured: true,
  ),
];

// Helper function to get products by category
List<Product> getProductsByCategory(String categoryName) {
  if (categoryName == 'All') return products;
  return products.where((p) => p.category == categoryName).toList();
}

// Helper function to get featured products
List<Product> getFeaturedProducts() {
  return products.where((p) => p.isFeatured).toList();
}

// Helper function to get new products
List<Product> getNewProducts() {
  return products.where((p) => p.isNew).toList();
}