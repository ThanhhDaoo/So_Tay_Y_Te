import 'package:flutter/material.dart';

/// Hệ thống khoảng cách chuẩn 8pt Grid System (8px, 16px, 24px, 32px)
/// tối ưu cho người lớn tuổi (45-70 tuổi) trên cả màn hình nhỏ 360px - 375px.
class AppLayoutTokens {
  AppLayoutTokens._();

  /// Lề hai bên màn hình cố định 16px.
  static const double screenPadding = 16.0;

  /// Khoảng cách giữa các cụm chức năng / Section (24px = 3 * 8pt).
  static const double sectionGap = 24.0;

  /// Khoảng cách giữa tiêu đề SectionHeader và nội dung bên dưới (16px = 2 * 8pt).
  static const double sectionHeaderGap = 16.0;

  /// Padding cố định bên trong mỗi Card (16px).
  static const double cardPadding = 16.0;

  /// Padding cho thẻ định danh / Hero Card (20px).
  static const double heroCardPadding = 20.0;

  /// Khoảng cách cố định giữa các Card (16px = 2 * 8pt).
  static const double cardGap = 16.0;

  /// Khoảng cách giữa các phần tử bên trong Card (16px = 2 * 8pt).
  static const double itemGap = 16.0;

  /// Chiều cao nút chuẩn dễ bấm (52px, trong khoảng 48px - 56px).
  static const double minButtonHeight = 52.0;

  /// Kích thước icon trực quan (24px).
  static const double seniorIconSize = 24.0;

  /// Khoảng cách chuẩn giữa các ô nhập liệu trong Form (16px = 2 * 8pt).
  static const double formFieldGap = 16.0;

  /// Bán kính bo góc thống nhất cho Card (16px).
  static const double cardRadius = 16.0;

  /// Bán kính bo góc thống nhất cho Button / Input (12px).
  static const double innerRadius = 12.0;

  static const EdgeInsets horizontalScreenPadding = EdgeInsets.symmetric(
    horizontal: screenPadding,
  );
}
