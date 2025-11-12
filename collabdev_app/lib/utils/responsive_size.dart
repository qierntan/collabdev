import 'package:flutter/material.dart';

class ResponsiveSize {
  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;
  static late double defaultSize;
  static late Orientation orientation;

  void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;
    orientation = _mediaQueryData.orientation;

    // Adjust default size for better scaling
    defaultSize = orientation == Orientation.landscape
        ? screenHeight * 0.024
        : screenWidth * 0.024;
  }

  // Get proportional height according to screen size
  static double getProportionateScreenHeight(double inputHeight) {
    double screenHeight = _mediaQueryData.size.height;
    // Using a more standard base height and scaling factor
    return (inputHeight / 800.0) * screenHeight * 0.9; // Reduced scaling
  }

  // Get proportional width according to screen size
  static double getProportionateScreenWidth(double inputWidth) {
    double screenWidth = _mediaQueryData.size.width;
    // Using a more standard base width and scaling factor
    return (inputWidth / 360.0) * screenWidth * 0.9; // Reduced scaling
  }

  // Helper method for minimum tap target size
  static double get minTapSize => 48.0; // Minimum size for tappable elements
}
