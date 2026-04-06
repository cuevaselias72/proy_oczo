import 'package:flutter/material.dart';

class ValueListener {
  static final ValueNotifier<bool> isDarkMode = ValueNotifier(false);
  static final ValueNotifier<bool> refreshList = ValueNotifier(false);
  static final ValueNotifier<int> cartItems = ValueNotifier(0);
}