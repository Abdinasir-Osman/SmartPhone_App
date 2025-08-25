import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../colors.dart';

class AppLoadingWidget extends StatelessWidget {
  final double size;
  const AppLoadingWidget({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: size + 32,
        height: size + 32,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: LoadingAnimationWidget.discreteCircle(
          color: Colors.white,
          secondRingColor: AppColors.dark,
          size: size,
        ),
      ),
    );
  }
}

void showAppLoadingDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => const Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: AppLoadingWidget(size: 64),
    ),
  );
}
