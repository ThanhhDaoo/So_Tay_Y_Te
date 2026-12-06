import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout_tokens.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';

/// Mô hình dữ liệu cho Banner Quảng cáo / Ưu đãi Thương mại trên Trang chủ.
/// Có thể dễ dàng đồng bộ từ CMS / Supabase / Remote Config trong tương lai.
class HomePromoBannerItem {
  final String id;
  final String badge;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final IconData icon;
  final List<Color> gradientColors;
  final bool isSponsored;
  final String? backgroundAsset;
  final String detailDescription;
  final String? partnerHighlight;

  const HomePromoBannerItem({
    required this.id,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.icon,
    required this.gradientColors,
    this.isSponsored = false,
    this.backgroundAsset,
    required this.detailDescription,
    this.partnerHighlight,
  });
}

/// Mô hình dữ liệu cho Sản phẩm / Thiết bị Y tế thương mại gợi ý cho người cao tuổi.
class HomePartnerProductItem {
  final String id;
  final String category;
  final String name;
  final String benefit;
  final String priceLabel;
  final String? oldPriceLabel;
  final String ratingLabel;
  final String? discountBadge;
  final String partnerName;
  final IconData icon;
  final Color accentColor;
  final Color pastelBg;
  final String usageGuide;
  final bool isSponsored;

  const HomePartnerProductItem({
    required this.id,
    required this.category,
    required this.name,
    required this.benefit,
    required this.priceLabel,
    this.oldPriceLabel,
    this.ratingLabel = '4.9 ★ • Phổ biến',
    this.discountBadge,
    required this.partnerName,
    required this.icon,
    required this.accentColor,
    required this.pastelBg,
    required this.usageGuide,
    this.isSponsored = true,
  });
}

/// Mô hình dữ liệu cho Cẩm nang sống khỏe hàng ngày dành cho người cao tuổi.
class HomeHealthTipItem {
  final String id;
  final String tag;
  final String title;
  final String summary;
  final String readTime;
  final IconData icon;
  final Color accentColor;
  final Color pastelBg;
  final List<String> bulletPoints;

  const HomeHealthTipItem({
    required this.id,
    required this.tag,
    required this.title,
    required this.summary,
    required this.readTime,
    required this.icon,
    required this.accentColor,
    required this.pastelBg,
    required this.bulletPoints,
  });
}

/// Khối Banner Tư Vấn, Ưu đãi & Quảng cáo Đối tác Y tế kiểu Long Châu
/// (trượt ngang, ảnh bác sĩ/dược sĩ bên phải, nút pill bên trái, chấm tròn nằm trong banner).
class HomePromoCarouselSection extends StatefulWidget {
  final VoidCallback onOpenPaywall;
  final VoidCallback onOpenPrescriptions;
  final VoidCallback onOpenDoctors;
  final VoidCallback? onOpenAssistant;

  const HomePromoCarouselSection({
    super.key,
    required this.onOpenPaywall,
    required this.onOpenPrescriptions,
    required this.onOpenDoctors,
    this.onOpenAssistant,
  });

  @override
  State<HomePromoCarouselSection> createState() =>
      _HomePromoCarouselSectionState();
}

class _HomePromoCarouselSectionState extends State<HomePromoCarouselSection> {
  final PageController _pageController = PageController(viewportFraction: 1.0);
  int _currentIndex = 0;
  Timer? _autoPlayTimer;

  static const List<HomePromoBannerItem> _banners = [
    HomePromoBannerItem(
      id: 'promo_pharmacist_consult',
      badge: 'TRỰC TUYẾN 24/7',
      title: 'BẠN ĐANG CẦN TƯ VẤN?',
      subtitle: 'Dược sĩ & Bác sĩ đối tác luôn sẵn sàng tư vấn miễn phí 24/7',
      ctaLabel: 'Gọi điện cho Dược sĩ',
      icon: Icons.phone_in_talk_rounded,
      gradientColors: [Color(0xFF1447A6), Color(0xFF6B8CE8)],
      isSponsored: true,
      backgroundAsset: 'assets/images/img_banner_pharmacist.jpg',
      partnerHighlight: 'Kênh Tư vấn Dược sĩ Đối tác 24/7',
      detailDescription:
          'Kết nối trực tiếp với đội ngũ Dược sĩ hoặc Bác sĩ của bạn để được giải đáp liều dùng thuốc, tương tác thuốc và chỉ số huyết áp.',
    ),
    HomePromoBannerItem(
      id: 'promo_vault_pro',
      badge: 'GÓI HỘI VIÊN PRO',
      title: 'GÓI GIA ĐÌNH AN TÂM',
      subtitle: 'Sao lưu bệnh án đám mây & chăm sóc cả nhà không giới hạn',
      ctaLabel: 'Khám phá Vault Pro',
      icon: Icons.workspace_premium_rounded,
      gradientColors: [AppColors.heroBlueDeep, AppColors.heroBlueEnd],
      isSponsored: false,
      backgroundAsset: 'assets/images/img_banner_family_pro.jpg',
      detailDescription:
          'Bảo vệ toàn bộ hồ sơ khám bệnh, đơn thuốc và kết quả xét nghiệm của ông bà, cha mẹ trên nhiều thiết bị.',
    ),
    HomePromoBannerItem(
      id: 'promo_pharmacy_partner',
      badge: 'QUẢNG CÁO • ĐỐI TÁC',
      title: 'GIAO THUỐC TẬN NHÀ 2H',
      subtitle: 'Miễn phí vận chuyển đơn định kỳ cho người trên 50 tuổi',
      ctaLabel: 'Đặt đơn thuốc ngay',
      icon: Icons.local_shipping_outlined,
      gradientColors: [Color(0xFF0B5D56), Color(0xFF14B8A6)],
      isSponsored: true,
      backgroundAsset: 'assets/images/img_banner_pharmacy_delivery.jpg',
      partnerHighlight: 'Kênh Nhà thuốc Liên kết • Giảm 10% đơn mãn tính',
      detailDescription:
          'Kết nối trực tiếp với nhà thuốc đạt chuẩn GPP để đặt lại đơn thuốc huyết áp, tiểu đường định kỳ và nhận thuốc ngay tại nhà.',
    ),
    HomePromoBannerItem(
      id: 'promo_cardio_checkup',
      badge: 'ƯU ĐÃI -20%',
      title: 'TẦM SOÁT TIM MẠCH',
      subtitle: 'Giảm 20% gói xét nghiệm đường huyết, mỡ máu & điện tim',
      ctaLabel: 'Xem gói tầm soát',
      icon: Icons.favorite_rounded,
      gradientColors: [Color(0xFF9A3E08), Color(0xFFE11D48)],
      isSponsored: true,
      backgroundAsset: 'assets/images/img_banner_heart_checkup.jpg',
      partnerHighlight: 'Phòng khám & Bệnh viện Đối tác',
      detailDescription:
          'Gói khám định kỳ 6 tháng dành riêng cho người trung niên và cao tuổi, có kết quả lưu trực tiếp vào Sổ Tay Y Tế.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_currentIndex + 1) % _banners.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _handleBannerTap(HomePromoBannerItem item) {
    if (item.id == 'promo_vault_pro') {
      widget.onOpenPaywall();
      return;
    }

    if (item.id == 'promo_pharmacist_consult') {
      _showPromoDetailSheet(
        context,
        item: item,
        primaryActionLabel: 'Liên hệ Bác sĩ của tôi',
        onPrimaryAction: () {
          Navigator.pop(context);
          widget.onOpenDoctors();
        },
        secondaryActionLabel: widget.onOpenAssistant != null
            ? 'Hỏi Trợ lý Y tế AI ngay'
            : null,
        onSecondaryAction: widget.onOpenAssistant != null
            ? () {
                Navigator.pop(context);
                widget.onOpenAssistant!();
              }
            : null,
      );
      return;
    }

    _showPromoDetailSheet(
      context,
      item: item,
      onPrimaryAction: () {
        Navigator.pop(context);
        if (item.id == 'promo_pharmacy_partner') {
          widget.onOpenPrescriptions();
        } else {
          widget.onOpenDoctors();
        }
      },
      primaryActionLabel: item.id == 'promo_pharmacy_partner'
          ? 'Xem đơn thuốc của tôi'
          : 'Xem Bác sĩ của tôi',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 184,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppColors.heroOverlapShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: _banners.length,
              onPageChanged: (idx) => setState(() => _currentIndex = idx),
              itemBuilder: (context, index) {
                return _PromoBannerCard(
                  item: _banners[index],
                  onTap: () => _handleBannerTap(_banners[index]),
                );
              },
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 9,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(_banners.length, (i) {
                        final isActive = i == _currentIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: isActive ? 16 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoBannerCard extends StatelessWidget {
  final HomePromoBannerItem item;
  final VoidCallback onTap;

  const _PromoBannerCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto = item.backgroundAsset != null;
    final isLiveConsult = item.id == 'promo_pharmacist_consult';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: item.gradientColors,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasPhoto) ...[
            Image.asset(
              item.backgroundAsset!,
              fit: BoxFit.cover,
              alignment: isLiveConsult
                  ? const Alignment(0.72, -0.25)
                  : const Alignment(0.8, 0.0),
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: const [0.0, 0.56, 0.86],
                  colors: [
                    item.gradientColors.first.withValues(alpha: 0.90),
                    item.gradientColors.first.withValues(alpha: 0.58),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ],
          // Ánh sáng trang trí mềm ở góc trên trái
          Positioned(
            left: -26,
            top: -26,
            child: IgnorePointer(
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.09),
                ),
              ),
            ),
          ),

          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 122, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isLiveConsult) ...[
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFF4ADE80),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                          ],
                          Flexible(
                            child: Text(
                              item.badge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.2,
                        height: 1.18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.94),
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.9),
                          width: 1.3,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(item.icon, size: 15, color: Colors.white),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              item.ctaLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Khối Sản phẩm & Thiết bị Y tế khuyên dùng (sẵn sàng gắn thương mại / đối tác).
class HomeCommercialShowcaseSection extends StatelessWidget {
  final VoidCallback onOpenNutrition;

  const HomeCommercialShowcaseSection({
    super.key,
    required this.onOpenNutrition,
  });

  static const List<HomePartnerProductItem> _products = [
    HomePartnerProductItem(
      id: 'prod_bp_monitor',
      category: 'THIẾT BỊ Y TẾ',
      name: 'Máy đo huyết áp bắp tay tự động',
      benefit: 'Màn hình số lớn, cảnh báo nhịp tim bất thường cho người lớn tuổi.',
      priceLabel: '1.290.000đ',
      oldPriceLabel: '1.490.000đ',
      ratingLabel: '4.9 ★ • Khuyên dùng',
      discountBadge: '-13%',
      partnerName: 'Đối tác Thiết bị Y tế Chính hãng',
      icon: Icons.monitor_heart_outlined,
      accentColor: AppColors.heroBlueStart,
      pastelBg: AppColors.tonalBlueBg,
      usageGuide:
          'Ngồi nghỉ 5 phút trước khi đo, quấn vòng bít ngang tim và quét kết quả trực tiếp vào Sổ Tay Y Tế.',
    ),
    HomePartnerProductItem(
      id: 'prod_glucometer',
      category: 'TIỂU ĐƯỜNG',
      name: 'Máy đo đường huyết tại nhà',
      benefit: 'Lấy máu nhẹ nhàng, trả kết quả nhanh trong 5 giây.',
      priceLabel: '750.000đ',
      oldPriceLabel: '890.000đ',
      ratingLabel: '4.8 ★ • Chính hãng',
      discountBadge: '-15%',
      partnerName: 'Đối tác Thiết bị Chăm sóc Gia đình',
      icon: Icons.bloodtype_outlined,
      accentColor: AppColors.coralAccent,
      pastelBg: AppColors.tonalCoralBg,
      usageGuide:
          'Đo lúc đói buổi sáng và sau ăn 2 giờ để bác sĩ đánh giá đường huyết chính xác.',
    ),
    HomePartnerProductItem(
      id: 'prod_milk',
      category: 'DINH DƯỠNG',
      name: 'Sữa dinh dưỡng ít đường cho người tiểu đường',
      benefit: 'Bổ sung canxi, đạm dễ tiêu, hỗ trợ ổn định đường huyết.',
      priceLabel: '420.000đ',
      oldPriceLabel: '465.000đ',
      ratingLabel: '4.9 ★ • 50+ tuổi',
      discountBadge: 'ƯU ĐÃI',
      partnerName: 'Gian hàng Dinh dưỡng Người cao tuổi',
      icon: Icons.local_drink_outlined,
      accentColor: AppColors.tealAccent,
      pastelBg: AppColors.tonalTealBg,
      usageGuide:
          'Dùng 1 ly vào bữa phụ sáng hoặc chiều; hỏi thêm bác sĩ nếu có bệnh thận mãn.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClinicalSectionHeaderRow(
          title: 'Sản phẩm & Thiết bị gợi ý',
          actionLabel: 'Dinh dưỡng',
          onActionTap: onOpenNutrition,
        ),
        const SizedBox(height: 4),
        const Text(
          'Thông tin tham khảo & đối tác y tế chính hãng cho gia đình',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            color: AppColors.iceTextSlate,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 250,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: _products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final p = _products[index];
              return _PartnerProductCard(
                item: p,
                onTap: () => _showProductDetailSheet(
                  context,
                  item: p,
                  onOpenNutrition: onOpenNutrition,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PartnerProductCard extends StatelessWidget {
  final HomePartnerProductItem item;
  final VoidCallback onTap;

  const _PartnerProductCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 226,
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Phần đầu storefront pastel nổi bật
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      item.pastelBg,
                      item.pastelBg.withValues(alpha: 0.45),
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: AppColors.softCardShadow,
                      ),
                      alignment: Alignment.center,
                      child: Icon(item.icon, size: 25, color: item.accentColor),
                    ),
                    const Spacer(),
                    if (item.discountBadge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: item.accentColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          item.discountBadge!,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.ratingLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: item.accentColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.iceTextNavy,
                          height: 1.28,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Text(
                          item.benefit,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w400,
                            color: AppColors.iceTextSlate,
                            height: 1.32,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            item.priceLabel,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: item.accentColor,
                            ),
                          ),
                          if (item.oldPriceLabel != null) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                item.oldPriceLabel!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.iceTextSlate,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Khối Cẩm nang sống khỏe hàng ngày dành cho người lớn tuổi (chữ to, dễ đọc).
class HomeDailyHealthTipsSection extends StatelessWidget {
  const HomeDailyHealthTipsSection({super.key});

  static const List<HomeHealthTipItem> _tips = [
    HomeHealthTipItem(
      id: 'tip_bp',
      tag: 'HUYẾT ÁP',
      title: 'Cách đo huyết áp đúng giờ giúp bác sĩ chỉnh thuốc chuẩn',
      summary:
          'Đo 2 lần/ngày lúc sáng mới dậy và tối trước ngủ, ngồi nghỉ 5 phút trước khi đo.',
      readTime: '2 phút đọc',
      icon: Icons.favorite_outline_rounded,
      accentColor: AppColors.coralAccent,
      pastelBg: AppColors.tonalCoralBg,
      bulletPoints: [
        'Không uống cà phê, trà đặc hoặc hút thuốc trước khi đo 30 phút.',
        'Ngồi tựa lưng thoải mái, hai chân chạm sàn, đặt tay ngang mức tim.',
        'Nếu chỉ số trên 140/90 mmHg lặp lại nhiều ngày, hãy mở mục Bác sĩ của tôi để liên hệ tư vấn.',
      ],
    ),
    HomeHealthTipItem(
      id: 'tip_water',
      tag: 'SINH HOẠT',
      title: 'Uống nước ấm từng ngụm nhỏ để tránh tụt huyết áp tư thế',
      summary:
          'Buổi sáng thức dậy nên nằm thêm 1–2 phút rồi mới ngồi dậy từ từ, uống 1 cốc nước ấm.',
      readTime: '2 phút đọc',
      icon: Icons.water_drop_outlined,
      accentColor: AppColors.heroBlueStart,
      pastelBg: AppColors.tonalBlueBg,
      bulletPoints: [
        'Người cao tuổi dễ bị chóng mặt nếu bật dậy quá nhanh sau khi nằm.',
        'Chia nhỏ lượng nước uống đều trong ngày, hạn chế uống quá nhiều trước giờ ngủ đêm.',
        'Nếu bác sĩ dặn hạn chế nước (do suy tim/suy thận), hãy tuân thủ đúng mức bác sĩ chỉ định.',
      ],
    ),
    HomeHealthTipItem(
      id: 'tip_ice',
      tag: 'AN TOÀN CẤP CỨU',
      title: 'Luôn cập nhật Nhóm máu, CCCD, BHYT & Dị ứng trên Thẻ Cấp Cứu',
      summary:
          'Khi đi khám hoặc cấp cứu, nhân viên y tế chỉ cần xem 1 thẻ là nắm đủ thông tin sinh tồn.',
      readTime: '1 phút đọc',
      icon: Icons.medical_information_outlined,
      accentColor: AppColors.tealAccent,
      pastelBg: AppColors.tonalTealBg,
      bulletPoints: [
        'Điền đủ số CCCD và thẻ BHYT để người thân làm thủ tục nhập viện nhanh chóng.',
        'Ghi rõ các thuốc từng bị dị ứng (như Penicillin, Aspirin...) để tránh sốc phản vệ.',
        'Kiểm tra số điện thoại người thân khẩn cấp (ICE) luôn chính xác.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ClinicalSectionHeaderRow(
          title: 'Cẩm nang sống khỏe mỗi ngày',
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < _tips.length; i++) ...[
          _HealthTipCard(
            item: _tips[i],
            onTap: () => _showHealthTipSheet(context, _tips[i]),
          ),
          if (i < _tips.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _HealthTipCard extends StatelessWidget {
  final HomeHealthTipItem item;
  final VoidCallback onTap;

  const _HealthTipCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: item.pastelBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Icon(item.icon, size: 24, color: item.accentColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: item.pastelBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              item.tag,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: item.accentColor,
                              ),
                            ),
                          ),
                          Text(
                            item.readTime,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.iceTextSlate,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.iceTextNavy,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.iceTextSlate,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _showPromoDetailSheet(
  BuildContext context, {
  required HomePromoBannerItem item,
  required VoidCallback onPrimaryAction,
  required String primaryActionLabel,
  String? secondaryActionLabel,
  VoidCallback? onSecondaryAction,
}) {
  final bottomPad = MediaQuery.paddingOf(context).bottom;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        16,
        AppLayoutTokens.screenPadding,
        bottomPad + 20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tonalBlueBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.badge,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.heroBlueStart,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.iceTextNavy,
            ),
          ),
          if (item.partnerHighlight != null) ...[
            const SizedBox(height: 6),
            Text(
              item.partnerHighlight!,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppColors.tealAccent,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            item.detailDescription,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: AppColors.iceTextSlate,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: onPrimaryAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.heroBlueStart,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                primaryActionLabel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          if (secondaryActionLabel != null && onSecondaryAction != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: onSecondaryAction,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.heroBlueStart,
                  side: const BorderSide(
                    color: AppColors.heroBlueStart,
                    width: 1.2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  secondaryActionLabel,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

void _showProductDetailSheet(
  BuildContext context, {
  required HomePartnerProductItem item,
  required VoidCallback onOpenNutrition,
}) {
  final bottomPad = MediaQuery.paddingOf(context).bottom;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        16,
        AppLayoutTokens.screenPadding,
        bottomPad + 20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: item.pastelBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${item.category} • ĐỐI TÁC',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: item.accentColor,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.iceTextNavy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${item.priceLabel} • ${item.partnerName}',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: item.accentColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            item.benefit,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.iceTextNavy,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.iceBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Hướng dẫn cho người cao tuổi: ${item.usageGuide}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.iceTextSlate,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                onOpenNutrition();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.heroBlueStart,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Xem thêm Dinh dưỡng & TPCN',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

void _showHealthTipSheet(BuildContext context, HomeHealthTipItem item) {
  final bottomPad = MediaQuery.paddingOf(context).bottom;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        16,
        AppLayoutTokens.screenPadding,
        bottomPad + 20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: item.pastelBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.tag,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: item.accentColor,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.iceTextNavy,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          for (final point in item.bulletPoints) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.iceBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '• $point',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.iceTextNavy,
                  height: 1.45,
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.heroBlueStart,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Đã hiểu',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
