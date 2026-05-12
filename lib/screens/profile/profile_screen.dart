import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../core/theme/colors.dart';
import '../../services/firebase_auth_service.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuthService _authService = FirebaseAuthService();

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 25),
            // User Profile Header
            _buildProfileHeader(user),

            const SizedBox(height: 35),

            // Settings Sections
            _buildSectionTitle('الحساب والخصوصية'),
            _buildSection([
              _buildSettingsTile(CupertinoIcons.person, 'المعلومات الشخصية', AppColors.primaryBlue),
              _buildDivider(),
              _buildSettingsTile(CupertinoIcons.lock_shield, 'الأمان وكلمة المرور', AppColors.green),
              _buildDivider(),
              _buildSettingsTile(CupertinoIcons.location, 'عناوين الشحن', AppColors.red),
            ]),

            const SizedBox(height: 30),

            _buildSectionTitle('عام'),
            _buildSection([
              _buildSettingsTile(CupertinoIcons.bell, 'التنبيهات', AppColors.orange),
              _buildDivider(),
              _buildSettingsTile(CupertinoIcons.creditcard, 'طرق الدفع', Colors.indigo),
              _buildDivider(),
              _buildSettingsTile(CupertinoIcons.globe, 'اللغة', Colors.teal),
            ]),

            const SizedBox(height: 30),

            _buildSectionTitle('الدعم'),
            _buildSection([
              _buildSettingsTile(CupertinoIcons.question_circle, 'مركز المساعدة', Colors.purple),
              _buildDivider(),
              _buildSettingsTile(CupertinoIcons.info_circle, 'عن التطبيق', AppColors.secondaryGray),
            ]),

            const SizedBox(height: 40),

            // Sign Out Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _handleLogout(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    side: const BorderSide(color: AppColors.red, width: 1),
                  ),
                  child: const Text('تسجيل الخروج', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(dynamic user) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  user?.displayName ?? 'مستخدم آبل',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: -0.5),
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? 'لا يوجد بريد إلكتروني',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.divider.withOpacity(0.5)),
            ),
            child: Center(
              child: Text(
                (user?.displayName != null && user!.displayName!.isNotEmpty)
                    ? user.displayName![0].toUpperCase()
                    : 'U',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 25, 12),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.5),
        ),
      ),
    );
  }

  Widget _buildSection(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, Color iconBg) {
    return ListTile(
      onTap: () {},
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      leading: const Icon(CupertinoIcons.chevron_left, size: 16, color: AppColors.textTertiary),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        textAlign: TextAlign.right,
      ),
      trailing: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconBg.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconBg, size: 20),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, indent: 20, endIndent: 50, color: AppColors.lightGray);
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من رغبتك في تسجيل الخروج؟'),
        actions: [
          CupertinoDialogAction(child: const Text('إلغاء'), onPressed: () => Navigator.pop(context, false)),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('خروج'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _authService.signOut();
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }
}
