// app_bar.dart
import 'package:flutter/material.dart';
import '../colors.dart';

class XaliyeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool showBack;
  const XaliyeAppBar({super.key, this.title, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.dark,
      foregroundColor: AppColors.light,
      elevation: 0,
      leading: showBack
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            )
          : null,
      title: title == null
          ? RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'Xaliye ',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      fontFamily: 'Segoe',
                    ),
                  ),
                  TextSpan(
                    text: 'Phones',
                    style: TextStyle(
                      color: AppColors.light,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      fontFamily: 'Segoe',
                    ),
                  ),
                ],
              ),
            )
          : Text(
              title!,
              style: const TextStyle(
                color: AppColors.light,
                fontWeight: FontWeight.bold,
                fontFamily: 'Segoe',
              ),
            ),
      centerTitle: false,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
