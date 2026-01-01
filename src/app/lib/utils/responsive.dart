import 'package:flutter/material.dart';

/// Responsive Design Utilities
/// 
/// Provides breakpoints and utilities for responsive design across all screen sizes.
/// Supports phones (small, medium, large), tablets (small, large), and foldables.
class ResponsiveBreakpoints {
  // Phone breakpoints
  static const double phoneSmallWidth = 320;    // Small phones (iPhone SE)
  static const double phoneMediumWidth = 375;   // Standard phones (iPhone 12)
  static const double phoneLargeWidth = 412;    // Large phones (Pixel 6)
  static const double phoneXLWidth = 480;       // Extra large phones

  // Tablet breakpoints
  static const double tabletSmallWidth = 600;   // Small tablets (iPad Mini)
  static const double tabletMediumWidth = 768;  // Medium tablets (iPad)
  static const double tabletLargeWidth = 1024;  // Large tablets (iPad Pro)

  // Foldable breakpoints
  static const double foldableWidth = 1440;     // Foldable devices

  // Height breakpoints
  static const double shortHeight = 600;        // Short screens
  static const double normalHeight = 800;       // Normal screens
  static const double tallHeight = 1000;        // Tall screens

  /// Get device type
  static DeviceType getDeviceType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width < tabletSmallWidth) {
      return DeviceType.phone;
    } else if (width < tabletLargeWidth) {
      return DeviceType.tabletSmall;
    } else if (width < foldableWidth) {
      return DeviceType.tabletLarge;
    } else {
      return DeviceType.foldable;
    }
  }

  /// Get phone size category
  static PhoneSize getPhoneSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width < phoneMediumWidth) {
      return PhoneSize.small;
    } else if (width < phoneLargeWidth) {
      return PhoneSize.medium;
    } else if (width < phoneXLWidth) {
      return PhoneSize.large;
    } else {
      return PhoneSize.xl;
    }
  }

  /// Check if device is in portrait orientation
  static bool isPortrait(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.portrait;
  }

  /// Check if device is in landscape orientation
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Check if screen is small (phone)
  static bool isSmallScreen(BuildContext context) {
    return MediaQuery.of(context).size.width < tabletSmallWidth;
  }

  /// Check if screen is medium (small tablet)
  static bool isMediumScreen(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= tabletSmallWidth && width < tabletLargeWidth;
  }

  /// Check if screen is large (large tablet or foldable)
  static bool isLargeScreen(BuildContext context) {
    return MediaQuery.of(context).size.width >= tabletLargeWidth;
  }

  /// Get responsive padding
  static EdgeInsets getResponsivePadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width < phoneMediumWidth) {
      return const EdgeInsets.all(12);
    } else if (width < tabletSmallWidth) {
      return const EdgeInsets.all(16);
    } else if (width < tabletLargeWidth) {
      return const EdgeInsets.all(24);
    } else {
      return const EdgeInsets.all(32);
    }
  }

  /// Get responsive font size
  static double getResponsiveFontSize(
    BuildContext context, {
    required double phoneSmall,
    required double phoneMedium,
    required double tabletSmall,
    required double tabletLarge,
  }) {
    final width = MediaQuery.of(context).size.width;
    
    if (width < phoneMediumWidth) {
      return phoneSmall;
    } else if (width < tabletSmallWidth) {
      return phoneMedium;
    } else if (width < tabletLargeWidth) {
      return tabletSmall;
    } else {
      return tabletLarge;
    }
  }

  /// Get responsive grid columns
  static int getGridColumns(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width < phoneMediumWidth) {
      return 1;
    } else if (width < tabletSmallWidth) {
      return 2;
    } else if (width < tabletLargeWidth) {
      return 3;
    } else {
      return 4;
    }
  }

  /// Get responsive width for content
  static double getResponsiveWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width < tabletSmallWidth) {
      return width - 32; // 16px padding on each side
    } else if (width < tabletLargeWidth) {
      return width * 0.9;
    } else {
      return 1200; // Max content width
    }
  }

  /// Get responsive spacing
  static double getResponsiveSpacing(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width < phoneMediumWidth) {
      return 8;
    } else if (width < tabletSmallWidth) {
      return 12;
    } else if (width < tabletLargeWidth) {
      return 16;
    } else {
      return 24;
    }
  }

  /// Get responsive icon size
  static double getResponsiveIconSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width < phoneMediumWidth) {
      return 20;
    } else if (width < tabletSmallWidth) {
      return 24;
    } else if (width < tabletLargeWidth) {
      return 28;
    } else {
      return 32;
    }
  }

  /// Get responsive button height
  static double getResponsiveButtonHeight(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width < phoneMediumWidth) {
      return 44;
    } else if (width < tabletSmallWidth) {
      return 48;
    } else {
      return 56;
    }
  }

  /// Get responsive card elevation
  static double getResponsiveElevation(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width < tabletSmallWidth) {
      return 2;
    } else if (width < tabletLargeWidth) {
      return 4;
    } else {
      return 8;
    }
  }

  /// Get responsive border radius
  static double getResponsiveBorderRadius(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width < phoneMediumWidth) {
      return 8;
    } else if (width < tabletSmallWidth) {
      return 12;
    } else {
      return 16;
    }
  }

  /// Get responsive container height
  static double getResponsiveContainerHeight(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    
    if (height < shortHeight) {
      return height * 0.4;
    } else if (height < normalHeight) {
      return height * 0.5;
    } else {
      return height * 0.6;
    }
  }

  /// Get responsive list item height
  static double getResponsiveListItemHeight(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width < phoneMediumWidth) {
      return 56;
    } else if (width < tabletSmallWidth) {
      return 64;
    } else {
      return 72;
    }
  }

  /// Check if device has notch
  static bool hasNotch(BuildContext context) {
    return MediaQuery.of(context).viewPadding.top > 24;
  }

  /// Get safe area padding
  static EdgeInsets getSafeAreaPadding(BuildContext context) {
    return MediaQuery.of(context).viewPadding;
  }

  /// Get device pixel ratio
  static double getDevicePixelRatio(BuildContext context) {
    return MediaQuery.of(context).devicePixelRatio;
  }

  /// Check if device is in landscape mode with small height
  static bool isLandscapeSmallHeight(BuildContext context) {
    return isLandscape(context) && 
           MediaQuery.of(context).size.height < 500;
  }

  /// Get responsive text scale factor
  static double getTextScaleFactor(BuildContext context) {
    return MediaQuery.of(context).textScaleFactor;
  }

  /// Get responsive max lines for text
  static int getResponsiveMaxLines(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width < phoneMediumWidth) {
      return 2;
    } else if (width < tabletSmallWidth) {
      return 3;
    } else {
      return 4;
    }
  }
}

/// Device type enum
enum DeviceType {
  phone,
  tabletSmall,
  tabletLarge,
  foldable,
}

/// Phone size category
enum PhoneSize {
  small,      // < 375px
  medium,     // 375-412px
  large,      // 412-480px
  xl,         // >= 480px
}

/// Responsive widget extension
extension ResponsiveContext on BuildContext {
  bool get isPhone => ResponsiveBreakpoints.isSmallScreen(this);
  bool get isTablet => ResponsiveBreakpoints.isMediumScreen(this) || 
                       ResponsiveBreakpoints.isLargeScreen(this);
  bool get isLandscape => ResponsiveBreakpoints.isLandscape(this);
  bool get isPortrait => ResponsiveBreakpoints.isPortrait(this);
  
  double get responsiveWidth => ResponsiveBreakpoints.getResponsiveWidth(this);
  double get responsivePadding => 
    ResponsiveBreakpoints.getResponsivePadding(this).left;
  double get responsiveSpacing => 
    ResponsiveBreakpoints.getResponsiveSpacing(this);
  double get responsiveIconSize => 
    ResponsiveBreakpoints.getResponsiveIconSize(this);
  double get responsiveButtonHeight => 
    ResponsiveBreakpoints.getResponsiveButtonHeight(this);
  double get responsiveBorderRadius => 
    ResponsiveBreakpoints.getResponsiveBorderRadius(this);
  
  int get gridColumns => ResponsiveBreakpoints.getGridColumns(this);
  DeviceType get deviceType => ResponsiveBreakpoints.getDeviceType(this);
}
