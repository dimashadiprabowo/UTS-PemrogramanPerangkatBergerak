import 'package:flutter/material.dart';

class MySearchbar extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final Function(String)? onSubmitted;
  final VoidCallback? onSearchPressed;
  final String hintText;

  const MySearchbar({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onSubmitted,
    this.onSearchPressed,
    this.hintText = "Cari...",
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: controller,
        autofocus: true,
        decoration: InputDecoration(
          hintText: hintText,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          hintStyle: const TextStyle(color: Colors.grey),
          suffixIcon: IconButton(
            icon: const Icon(Icons.search, color: Colors.grey),
            onPressed: onSearchPressed
          ),
        ),
        style: const TextStyle(color: Colors.black),
        onChanged: onChanged,
        onSubmitted: onSubmitted,
      ),
    );
  }
}
