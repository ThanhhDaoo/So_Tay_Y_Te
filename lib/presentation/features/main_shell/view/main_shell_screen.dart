import 'package:flutter/material.dart';
import '../../../../core/services/user_session_manager.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../assistant/view/medical_assistant_sheet.dart';
import '../../home/view/home_screen.dart';
import '../../medical_dossier/view/medical_dossier_screen.dart';
import '../../prescriptions/view/prescriptions_screen.dart';
import '../../profile/view/profile_screen.dart';

/// Màn hình khung chính chuẩn người lớn tuổi (45-70 tuổi):
/// Thanh điều hướng dưới chữ to, icon lớn và nút Trợ lý Y tế bo góc 12px, viền 1.5px nổi bật.
class MainShellScreen extends StatefulWidget {
  final int initialIndex;

  const MainShellScreen({super.key, this.initialIndex = 0});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, 3);
    AppSessionNotifier.instance.initFromSession();
  }

  void _onSelectTab(int index) {
    if (index < 0 || index > 3) return;
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openAssistant() {
    MedicalAssistantSheet.show(
      context,
      onSwitchMainTab: _onSelectTab,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final assistantBottomOffset =
        _selectedIndex == 1 ? bottomPadding + 152 : bottomPadding + 88;

    return Scaffold(
      backgroundColor: AppColors.iceBackground,
      extendBody: true,
      body: Stack(
        children: [
          IndexedStack(
            index: _selectedIndex,
            children: [
              HomeScreen(onSelectMainTab: _onSelectTab),
              const MedicalDossierScreen(showBottomNav: false),
              const PrescriptionsScreen(showBottomNav: false),
              const ProfileScreen(showBottomNav: false),
            ],
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            right: AppLayoutTokens.screenPadding,
            bottom: assistantBottomOffset,
            child: _FloatingAssistantButton(onTap: _openAssistant),
          ),
        ],
      ),
      bottomNavigationBar: SeniorBottomNavBar(
        selectedIndex: _selectedIndex,
        onSelectTab: _onSelectTab,
      ),
    );
  }
}

class _FloatingAssistantButton extends StatelessWidget {
  final VoidCallback onTap;

  const _FloatingAssistantButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Trợ lý Y tế',
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.support_agent_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Trợ lý Y tế',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
