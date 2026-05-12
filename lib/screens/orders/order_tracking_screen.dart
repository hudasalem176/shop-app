import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('تتبع الطلب'),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Order ID Card
            _buildOrderIdCard(),
            const SizedBox(height: 40),
            
            const Padding(
              padding: EdgeInsets.only(right: 5),
              child: Text(
                'حالة الطلب',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5),
              ),
            ),
            const SizedBox(height: 30),

            // Status Stepper
            _buildStatusItem(
              title: 'تم استلام الطلب',
              subtitle: 'نحن نراجع طلبك الآن',
              time: '١٠:٣٠ ص',
              isCompleted: true,
              isCurrent: false,
            ),
            _buildStatusLine(true),
            _buildStatusItem(
              title: 'قيد التجهيز',
              subtitle: 'يتم تجهيز منتجاتك بكل حب',
              time: '١١:١٥ ص',
              isCompleted: true,
              isCurrent: true,
            ),
            _buildStatusLine(false),
            _buildStatusItem(
              title: 'تم الشحن',
              subtitle: 'طلبك في الطريق إليك',
              time: '--:--',
              isCompleted: false,
              isCurrent: false,
            ),
            _buildStatusLine(false),
            _buildStatusItem(
              title: 'تم التوصيل',
              subtitle: 'نتمنى أن تنال المنتجات إعجابك',
              time: '--:--',
              isCompleted: false,
              isCurrent: false,
            ),

            const SizedBox(height: 50),
            
            // Delivery Info Card
            _buildDeliveryCard(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderIdCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '#${orderId.substring(0, 12).toUpperCase()}',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.primaryBlue),
          ),
          const Text(
            'رقم الطلب',
            style: TextStyle(fontSize: 16, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 25, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('أحمد محمد', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                  Text('مندوب التوصيل', style: TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w500)),
                ],
              ),
              const SizedBox(width: 16),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(CupertinoIcons.person_fill, color: AppColors.secondaryGray, size: 28),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(height: 1, color: AppColors.lightGray),
          ),
          Row(
            children: [
              _buildActionBtn(CupertinoIcons.chat_bubble_fill, 'محادثة'),
              const SizedBox(width: 15),
              _buildActionBtn(CupertinoIcons.phone_fill, 'اتصال'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem({
    required String title,
    required String subtitle,
    required String time,
    required bool isCompleted,
    required bool isCurrent,
  }) {
    final activeColor = AppColors.primaryBlue;
    final inactiveColor = AppColors.divider;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 60,
          child: Text(
            time,
            style: TextStyle(
              color: isCompleted ? AppColors.textSecondary : AppColors.textTertiary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: isCompleted ? AppColors.textPrimary : AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: isCompleted ? AppColors.textSecondary : AppColors.textTertiary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(width: 20),
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCurrent ? activeColor : (isCompleted ? activeColor : Colors.transparent),
            border: Border.all(
              color: isCompleted ? activeColor : inactiveColor,
              width: 2,
            ),
          ),
          child: isCompleted && !isCurrent
              ? const Icon(Icons.check, size: 14, color: Colors.white)
              : (isCurrent ? Center(child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle))) : null),
        ),
      ],
    );
  }

  Widget _buildStatusLine(bool isCompleted) {
    return Container(
      margin: const EdgeInsets.only(right: 11, top: 4, bottom: 4),
      width: 2,
      height: 35,
      decoration: BoxDecoration(
        color: isCompleted ? AppColors.primaryBlue : AppColors.divider,
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }

  Widget _buildActionBtn(IconData icon, String label) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: () {},
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          side: const BorderSide(color: AppColors.divider),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
