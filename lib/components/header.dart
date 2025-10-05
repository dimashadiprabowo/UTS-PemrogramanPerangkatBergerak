import 'package:flutter/material.dart';

class MyHeader extends StatelessWidget {
  final String title;
  final void Function()? onTapLeft;

  const MyHeader({
    Key? key,
    required this.title,
    required this.onTapLeft,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.deepPurple,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_outlined,
              color: Colors.white,
            ),
            onPressed: onTapLeft,
          ),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          InkWell(
            onTap: () {
            },
            child: CircleAvatar(
              backgroundImage: AssetImage("assets/image/profile.png"),
            ),
          ),
        ],
      ),
    );

  }
}