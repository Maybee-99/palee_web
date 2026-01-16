import 'package:flutter/material.dart';
import 'package:web_palee/auth/login_page.dart';
import 'package:web_palee/utils/responsive_helper.dart';

/// Navigation bar widget for the home page
class AppNavigationBar extends StatelessWidget {
  final bool isScrolled;
  final VoidCallback onHomePressed;
  final VoidCallback onCoursesPressed;
  final VoidCallback onAchievementsPressed;
  final VoidCallback onAboutPressed;
  final VoidCallback onContactPressed;
  final VoidCallback onLoginPressed;
  final VoidCallback onMenuPressed;

  const AppNavigationBar({
    super.key,
    required this.isScrolled,
    required this.onHomePressed,
    required this.onCoursesPressed,
    required this.onAchievementsPressed,
    required this.onAboutPressed,
    required this.onContactPressed,
    required this.onLoginPressed,
    required this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.school, color: Colors.white, size: 40),
          onPressed: onHomePressed,
        ),
        Expanded(
          child: Text(
            'ສູນປາລີບຳລຸງນັກຮຽນເກັ່ງ',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: ResponsiveHelper.getResponsiveFontSize(
                context,
                mobile: 14,
                tablet: 16,
                desktop: 18,
              ),
            ),
          ),
        ),
        if (isMobile)
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: onMenuPressed,
          )
        else ...[
          _buildNavButton(context, 'ໜ້າຫຼັກ', onHomePressed),
          _buildNavButton(context, 'ຫຼັກສູດ', onCoursesPressed),
          _buildNavButton(context, 'ຜົນງານ', onAchievementsPressed),
          _buildNavButton(context, 'ກ່ຽວກັບພວກເຮົາ', onAboutPressed),
          _buildNavButton(context, 'ຕິດຕໍ່', onContactPressed),
          const SizedBox(width: 16),
          _buildLoginButton(context),
          const SizedBox(width: 16),
        ],
      ],
    );
  }

  Widget _buildNavButton(
    BuildContext context,
    String text,
    VoidCallback onPressed,
  ) {
    return TextButton(
      onPressed: onPressed,
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: ResponsiveHelper.getResponsiveFontSize(
            context,
            mobile: 12,
            tablet: 14,
            desktop: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildLoginButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (c) => const LoginPage()),
        );
      },
      style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
      child: Text(
        'ເຂົ້າສູ່ລະບົບ',
        style: TextStyle(
          color: Colors.black,
          fontSize: ResponsiveHelper.getResponsiveFontSize(
            context,
            mobile: 14,
            tablet: 15,
            desktop: 16,
          ),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// Show mobile menu bottom sheet
  static void showMobileMenu(
    BuildContext context, {
    required VoidCallback onHomePressed,
    required VoidCallback onCoursesPressed,
    required VoidCallback onAchievementsPressed,
    required VoidCallback onAboutPressed,
    required VoidCallback onContactPressed,
    required VoidCallback onLoginPressed,
  }) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 6,
              width: 40,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 16),
            Divider(color: Colors.grey.shade400),
            _buildMobileNavItem(context, 'ໜ້າຫຼັກ', onHomePressed),
            _buildMobileNavItem(context, 'ຫຼັກສູດ', onCoursesPressed),
            _buildMobileNavItem(context, 'ຜົນງານ', onAchievementsPressed),
            _buildMobileNavItem(context, 'ກ່ຽວກັບພວກເຮົາ', onAboutPressed),
            _buildMobileNavItem(context, 'ຕິດຕໍ່', onContactPressed),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  onLoginPressed();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                ),
                child: const Text('ເຂົ້າສູ່ລະບົບ'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildMobileNavItem(
    BuildContext context,
    String text,
    VoidCallback onPressed,
  ) {
    return ListTile(
      title: Text(text),
      onTap: () {
        Navigator.pop(context);
        onPressed();
      },
    );
  }
}
