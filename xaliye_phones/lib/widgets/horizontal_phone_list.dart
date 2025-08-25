import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/phone.dart';
import '../pages/phone_details_page.dart';
import 'phone_card_without_buttons.dart';

class HorizontalPhoneList extends StatefulWidget {
  final String title;
  final List<Phone> phones;

  const HorizontalPhoneList({
    super.key,
    required this.title,
    required this.phones,
  });

  @override
  State<HorizontalPhoneList> createState() => _HorizontalPhoneListState();
}

class _HorizontalPhoneListState extends State<HorizontalPhoneList>
    with TickerProviderStateMixin {
  late AnimationController _slideController;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    // Auto-start animation when widget is created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playSlideAnimation();
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  void _playSlideAnimation() {
    _slideController.repeat();
  }

  void _resetAndPlayAnimation() {
    _slideController.reset();
    _slideController.forward();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.phones.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.lightImpact();
              _resetAndPlayAnimation();
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.transparent,
              ),
              child: Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 220, // Increased height for better spacing
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: widget.phones.take(6).length, // Show all phones
            itemBuilder: (context, index) {
              final phone = widget.phones[index];
              final anim = CurvedAnimation(
                parent: _slideController,
                curve: Interval(index * 0.1, 1.0, curve: Curves.easeOutCubic),
              );
              return AnimatedBuilder(
                animation: anim,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(30 * (1 - anim.value), 0),
                    child: Opacity(
                      opacity: anim.value,
                      child: Container(
                        width: 160, // Reduced width for better spacing
                        margin: const EdgeInsets.only(right: 16),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              HapticFeedback.lightImpact();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PhoneDetailsPage(
                                    phone: phone,
                                    onLoginStateChanged: null,
                                  ),
                                ),
                              );
                            },
                            child: PhoneCardWithoutButtons(phone: phone),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
