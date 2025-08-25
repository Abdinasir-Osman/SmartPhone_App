import 'package:flutter/material.dart';
import '../models/phone.dart';
import 'phone_card_without_buttons.dart';

class UserLikeYou extends StatelessWidget {
  final List<Phone> phones;

  const UserLikeYou({
    super.key,
    required this.phones,
  });

  @override
  Widget build(BuildContext context) {
    if (phones.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Users like you also bought',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.0,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: phones.length,
          itemBuilder: (context, index) {
            return PhoneCardWithoutButtons(phone: phones[index]);
          },
        ),
      ],
    );
  }
}
