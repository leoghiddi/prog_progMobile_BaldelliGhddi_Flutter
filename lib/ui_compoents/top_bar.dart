import 'package:flutter/material.dart';

class Topbar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color? backgroundColor;
  final Color? textColor;


  const Topbar({
    super.key,
    required this.title,
    this.backgroundColor,
    this.textColor,

  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: kToolbarHeight,
        color: const Color(0xFFBD1212),
        child: const Padding(
          padding: EdgeInsets.only(left: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Goodgames',
              style: TextStyle(
                color: Color(0xFFFFFAF0),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}