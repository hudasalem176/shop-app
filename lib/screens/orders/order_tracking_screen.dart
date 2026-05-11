import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تتبع الطلب'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Order ID Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withOpacity(0.1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    orderId,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary),
                  ),
                  const Text(
                    'رقم الطلب',
                    style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            
            const Text(
              'حالة الطلب',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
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
              subtitle: 'طلبك في الطريق إليك مع شركة الشحن',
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
            
            // Map/Delivery Info Placeholder
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('أحمد محمد', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('مندوب التوصيل', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                        ],
                      ),
                      SizedBox(width: 15),
                      CircleAvatar(
                        radius: 25,
                        backgroundColor: AppColors.lightGray,
                        child: Icon(CupertinoIcons.person_fill, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const Divider(height: 30),
                  Row(
                    children: [
                      _buildActionBtn(CupertinoIcons.chat_bubble_fill, 'محادثة'),
                      const SizedBox(width: 15),
                      _buildActionBtn(CupertinoIcons.phone_fill, 'اتصال'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(time, style: TextStyle(color: isCompleted ? AppColors.textSecondary : Colors.grey[300])),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isCompleted ? AppColors.textPrimary : Colors.grey[400],
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: isCompleted ? AppColors.textSecondary : Colors.grey[300],
                fontSize: 13,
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
            color: isCurrent ? AppColors.primary : (isCompleted ? AppColors.primary : Colors.transparent),
            border: Border.all(
              color: isCompleted ? AppColors.primary : (Colors.grey[300]!),
              width: 2,
            ),
          ),
          child: isCompleted && !isCurrent
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : null,
        ),
      ],
    );
  }

  Widget _buildStatusLine(bool isCompleted) {
    return Container(
      margin: const EdgeInsets.only(right: 11, top: 5, bottom: 5),
      width: 2,
      height: 40,
      color: isCompleted ? AppColors.primary : Colors.grey[200],
    );
  }

  Widget _buildActionBtn(IconData icon, String label) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: () {},
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          side: BorderSide(color: Colors.grey[200]!),
        ),
      ),
    );
  }
}
