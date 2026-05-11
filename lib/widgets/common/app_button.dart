import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  final String   label;
  final VoidCallback? onPressed;
  final bool     isLoading;
  final bool     outlined;
  final Color?   backgroundColor;
  final IconData? icon;
  final double   height;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading   = false,
    this.outlined    = false,
    this.backgroundColor,
    this.icon,
    this.height      = 50,
  });

  @override
  Widget build(BuildContext context) {
    final content = isLoading
        ? const SizedBox(
            width: 22, height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5, color: Colors.white),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );

    if (outlined) {
      return SizedBox(
        height: height,
        width:  double.infinity,
        child: OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          child:     content,
        ),
      );
    }

    return SizedBox(
      height: height,
      width:  double.infinity,
      child: ElevatedButton(
        style: backgroundColor != null
            ? ElevatedButton.styleFrom(backgroundColor: backgroundColor)
            : null,
        onPressed: isLoading ? null : onPressed,
        child:     content,
      ),
    );
  }
}
