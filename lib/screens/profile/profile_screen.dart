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
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // User Profile Header
            _buildSection([
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                leading: const Icon(CupertinoIcons.chevron_left, color: AppColors.textSecondary, size: 18),
                title: Text(
                  user?.displayName ?? 'اسم المستخدم',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  textAlign: TextAlign.right,
                ),
                subtitle: Text(
                  user?.email ?? 'البريد الإلكتروني',
                  style: const TextStyle(color: AppColors.textSecondary),
                  textAlign: TextAlign.right,
                ),
                trailing: CircleAvatar(
                  radius: 35,
                  backgroundColor: AppColors.lightGray,
                  child: Text(
                    (user?.displayName != null && user!.displayName!.isNotEmpty)
                        ? user.displayName![0].toUpperCase()
                        : 'U',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                ),
              ),
            ]),

            const SizedBox(height: 30),

            // Settings Sections
            _buildSectionTitle('الحساب والخصوصية'),
            _buildSection([
              _buildSettingsTile(CupertinoIcons.person, 'المعلومات الشخصية', Colors.blue),
              _buildDivider(),
              _buildSettingsTile(CupertinoIcons.lock_shield, 'الأمان وكلمة المرور', Colors.green),
              _buildDivider(),
              _buildSettingsTile(CupertinoIcons.location, 'عناوين الشحن', Colors.red),
            ]),

            const SizedBox(height: 30),

            _buildSectionTitle('عام'),
            _buildSection([
              _buildSettingsTile(CupertinoIcons.bell, 'التنبيهات', Colors.orange),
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
              _buildSettingsTile(CupertinoIcons.info_circle, 'عن التطبيق', Colors.grey),
            ]),

            const SizedBox(height: 40),

            // Sign Out Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _handleLogout(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.red,
                    side: const BorderSide(color: AppColors.red, width: 1),
                    elevation: 0,
                  ),
                  child: const Text('تسجيل الخروج', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 25, 10),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
        ),
      ),
    );
  }

  Widget _buildSection(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, Color iconBg) {
    return ListTile(
      dense: true,
      onTap: () {},
      leading: const Icon(CupertinoIcons.chevron_left, size: 14, color: AppColors.textSecondary),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        textAlign: TextAlign.right,
      ),
      trailing: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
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
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }
}
