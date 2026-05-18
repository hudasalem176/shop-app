import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/colors.dart';
import '../../services/order_service.dart';
import '../../models/order_model.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final orderService = OrderService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('تتبع الطلب'),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<OrderModel?>(
        stream: orderService.getOrderStream(orderId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CupertinoActivityIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'حدث خطأ ما: ${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.red),
              ),
            );
          }
          
          final order = snapshot.data;
          if (order == null) {
            return const Center(
              child: Text(
                'لم يتم العثور على الطلب',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            );
          }

          final isRejected = order.status == 'تم الرفض' || order.status == 'مرفوض';
          final formattedTime = DateFormat('hh:mm a', 'ar').format(order.date);
          final formattedDate = DateFormat('d MMMM yyyy', 'ar').format(order.date);

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Order ID Card
                _buildOrderIdCard(order.id, formattedDate, order.totalAmount),
                const SizedBox(height: 30),
                
                if (isRejected) ...[
                  _buildRejectedCard(order.status),
                ] else ...[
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
                    time: formattedTime,
                    isCompleted: true,
                    isCurrent: order.status == 'تم الاستلام',
                  ),
                  _buildStatusLine(true),
                  _buildStatusItem(
                    title: 'قيد التجهيز',
                    subtitle: 'يتم تجهيز منتجاتك بكل حب',
                    time: (order.status == 'قيد التجهيز' || order.status == 'تم القبول' || order.status == 'مقبول' || order.status == 'تم الشحن' || order.status == 'تم التوصيل') ? formattedTime : '--:--',
                    isCompleted: order.status == 'قيد التجهيز' || order.status == 'تم القبول' || order.status == 'مقبول' || order.status == 'تم الشحن' || order.status == 'تم التوصيل',
                    isCurrent: order.status == 'قيد التجهيز' || order.status == 'تم القبول' || order.status == 'مقبول',
                  ),
                  _buildStatusLine(order.status == 'تم الشحن' || order.status == 'تم التوصيل'),
                  _buildStatusItem(
                    title: 'تم الشحن',
                    subtitle: 'طلبك في الطريق إليك مع المندوب',
                    time: (order.status == 'تم الشحن' || order.status == 'تم التوصيل') ? formattedTime : '--:--',
                    isCompleted: order.status == 'تم الشحن' || order.status == 'تم التوصيل',
                    isCurrent: order.status == 'تم الشحن',
                  ),
                  _buildStatusLine(order.status == 'تم التوصيل'),
                  _buildStatusItem(
                    title: 'تم التوصيل',
                    subtitle: 'نتمنى أن تنال المنتجات إعجابك',
                    time: order.status == 'تم التوصيل' ? formattedTime : '--:--',
                    isCompleted: order.status == 'تم التوصيل',
                    isCurrent: order.status == 'تم التوصيل',
                  ),
                ],

                const SizedBox(height: 40),
                
                // Delivery Info Card (only show if not rejected)
                if (!isRejected) ...[
                  _buildDeliveryCard(),
                  const SizedBox(height: 30),
                ],
                
                // Items Summary Card
                _buildItemsSummaryCard(order),
                const SizedBox(height: 50),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderIdCard(String id, String dateStr, double totalAmount) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '#${id.substring(0, 8).toUpperCase()}',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.primaryBlue),
              ),
              const Text(
                'رقم الطلب',
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppColors.lightGray),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$totalAmount ر.س',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.black),
              ),
              Text(
                dateStr,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRejectedCard(String status) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.red,
              shape: BoxShape.circle,
            ),
            child: const Icon(CupertinoIcons.xmark, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 16),
          const Text(
            'تم رفض هذا الطلب',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.red),
          ),
          const SizedBox(height: 8),
          const Text(
            'نعتذر منك، لم نتمكن من قبول وتجهيز طلبك في الوقت الحالي. يمكنك التواصل مع الدعم الفني للاستفسار.',
            style: TextStyle(fontSize: 14, color: AppColors.textPrimary, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildItemsSummaryCard(OrderModel order) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Text(
            'ملخص المنتجات',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppColors.lightGray),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: order.items.length,
            separatorBuilder: (context, index) => const Divider(height: 20, color: AppColors.lightGray),
            itemBuilder: (context, index) {
              final item = order.items[index];
              return Row(
                children: [
                  Text(
                    '${item.price * item.quantity} ر.س',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primaryBlue),
                  ),
                  const Spacer(),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          item.productName,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                          textAlign: TextAlign.right,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'الكمية: ${item.quantity} × ${item.price} ر.س',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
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
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 25, offset: const Offset(0, 10)),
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
          width: 70,
          child: Text(
            time,
            style: TextStyle(
              color: isCompleted ? AppColors.textSecondary : AppColors.textTertiary,
              fontSize: 12,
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
