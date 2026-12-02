import 'package:flutter/material.dart';
import '../../../../core/services/user_session_manager.dart';
import '../../../../core/theme/app_colors.dart';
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
    return Scaffold(
      backgroundColor: AppColors.iceBackground,
      extendBody: true,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeScreen(
            onSelectMainTab: _onSelectTab,
            onOpenAssistant: _openAssistant,
          ),
          MedicalDossierScreen(
            showBottomNav: false,
            onOpenAssistant: _openAssistant,
          ),
          PrescriptionsScreen(
            showBottomNav: false,
            onOpenAssistant: _openAssistant,
          ),
          ProfileScreen(
            showBottomNav: false,
            onOpenAssistant: _openAssistant,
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
