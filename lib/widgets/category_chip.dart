import 'package:flutter/material.dart';
import '../models/product.dart';

class CategoryChip extends StatelessWidget {
  final Category category;
  final bool isDark;

  const CategoryChip({
    super.key,
    required this.category,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: category.gradient,
              boxShadow: [
                BoxShadow(
                  color: category.gradient.colors[0].withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Center(
              child: Text(
                category.icon,
                style: const TextStyle(fontSize: 32),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            category.name,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            '${category.productCount} items',
            style: TextStyle(
              fontSize: 11,
              color: isDark 
                  ? Colors.white.withOpacity(0.5)
                  : Colors.black45,
            ),
          ),
        ],
      ),
    );
  }
}