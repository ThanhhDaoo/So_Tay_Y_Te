import 'package:flutter/material.dart';

/// Hệ thống khoảng cách Modern Healthcare (8pt Grid + tăng khoảng thở cho Card):
/// - Padding bên trong Card: 20px (Hero Card: 24px)
/// - Khoảng cách giữa các Card: 16px
/// - Khoảng cách giữa các Section: 24px
class AppLayoutTokens {
  AppLayoutTokens._();

  /// Lề hai bên màn hình cố định 16px.
  static const double screenPadding = 16.0;

  /// Khoảng cách giữa các cụm chức năng / Section (24px).
  static const double sectionGap = 24.0;

  /// Khoảng cách giữa tiêu đề SectionHeader và nội dung bên dưới (16px).
  static const double sectionHeaderGap = 16.0;

  /// Padding thoáng bên trong mỗi Card (20px).
  static const double cardPadding = 20.0;

  /// Padding rộng cho thẻ định danh / Hero Card (24px).
  static const double heroCardPadding = 24.0;

  /// Khoảng cách cố định giữa các Card (16px).
  static const double cardGap = 16.0;

  /// Khoảng cách giữa các phần tử bên trong Card (16px).
  static const double itemGap = 16.0;

  /// Chiều cao nút chuẩn dễ bấm (52px).
  static const double minButtonHeight = 52.0;

  /// Kích thước icon trực quan (24px).
  static const double seniorIconSize = 24.0;

  /// Kích thước khung nền Pastel cho Icon chức năng (46px, trong khoảng 44-48px).
  static const double pastelIconBoxSize = 46.0;

  /// Khoảng cách chuẩn giữa các ô nhập liệu trong Form (16px).
  static const double formFieldGap = 16.0;

  /// Bán kính bo góc thống nhất cho Card (16px).
  static const double cardRadius = 16.0;

  /// Bán kính bo góc thống nhất cho Button / Input (12px).
  static const double innerRadius = 12.0;

  static const EdgeInsets horizontalScreenPadding = EdgeInsets.symmetric(
    horizontal: screenPadding,
  );
}
