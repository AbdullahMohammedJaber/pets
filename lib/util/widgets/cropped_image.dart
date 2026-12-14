import 'package:flutter/material.dart';

/// An image laid out the way Figma crops a fill: the image box is
/// [widthFactor] × [heightFactor] of this widget and offset by [left] / [top]
/// (all fractions of this widget's size), clipped to the widget's bounds.
class CroppedImage extends StatelessWidget {
  final String asset;
  final double width;
  final double height;
  final double widthFactor;
  final double heightFactor;
  final double left;
  final double top;

  const CroppedImage({
    super.key,
    required this.asset,
    required this.width,
    required this.height,
    this.widthFactor = 1,
    this.heightFactor = 1,
    this.left = 0,
    this.top = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: left * width,
              top: top * height,
              width: widthFactor * width,
              height: heightFactor * height,
              child: Image.asset(asset, fit: BoxFit.fill),
            ),
          ],
        ),
      ),
    );
  }
}
