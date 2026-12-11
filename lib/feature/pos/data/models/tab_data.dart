import 'package:flutter/material.dart';
import '../../../discounts/data/models/discount_model.dart';

class TabData {
  final List<Map<String, dynamic>> cartItems;
  final TextEditingController searchController;
  final String searchQuery;
  final DiscountModel? appliedDiscount;
  final double discountAmount;

  TabData({
    List<Map<String, dynamic>>? cartItems,
    TextEditingController? searchController,
    this.searchQuery = '',
    this.appliedDiscount,
    this.discountAmount = 0.0,
  }) : cartItems = cartItems ?? [],
       searchController = searchController ?? TextEditingController();

  TabData copyWith({
    List<Map<String, dynamic>>? cartItems,
    TextEditingController? searchController,
    String? searchQuery,
    DiscountModel? appliedDiscount,
    double? discountAmount,
    bool clearDiscount = false,
  }) {
    return TabData(
      cartItems: cartItems ?? this.cartItems,
      searchController: searchController ?? this.searchController,
      searchQuery: searchQuery ?? this.searchQuery,
      appliedDiscount: clearDiscount
          ? null
          : (appliedDiscount ?? this.appliedDiscount),
      discountAmount: clearDiscount
          ? 0.0
          : (discountAmount ?? this.discountAmount),
    );
  }
}
