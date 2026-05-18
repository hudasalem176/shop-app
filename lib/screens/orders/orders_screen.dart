import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../core/theme/colors.dart';
import '../../services/order_service.dart';
import '../../models/order_model.dart';
import '../orders/order_tracking_screen.dart';
import 'package:intl/intl.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderService = OrderService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('طلباتي'),
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: orderService.getUserOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CupertinoActivityIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'حدث خطأ: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.red, fontSize: 16),
                ),
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyOrders();
          }

          final orders = snapshot.data!;
          final activeOrders = orders.where((o) => o.status != 'تم التوصيل' && o.status != 'تم الرفض' && o.status != 'مرفوض').toList();
          final previousOrders = orders.where((o) => o.status == 'تم التوصيل' || o.status == 'تم الرفض' || o.status == 'مرفوض').toList();

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            physics: const BouncingScrollPhysics(),
            children: [
              if (activeOrders.isNotEmpty) ...[
                _buildSectionHeader('طلبات نشطة'),
                ...activeOrders.map((order) => _buildOrderItem(
                      context,
                      order: order,
                      statusColor: _getStatusColor(order.status),
                    )),
              ],
              if (previousOrders.isNotEmpty) ...[
                const SizedBox(height: 15),
                _buildSectionHeader('الطلبات السابقة'),
                ...previousOrders.map((order) => _buildOrderItem(
                      context,
                      order: order,
                      statusColor: _getStatusColor(order.status),
                    )),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 5, 18),
      child: Text(
        title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5),
        textAlign: TextAlign.right,
      ),
    );
  }

  Widget _buildEmptyOrders() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 30),
              ],
            ),
            child: const Icon(CupertinoIcons.square_list, size: 70, color: AppColors.textTertiary),
          ),
          const SizedBox(height: 25),
          const Text(
            'لا توجد طلبات بعد',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          const Text(
            'ستظهر طلباتك هنا بمجرد إتمامها',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(
    BuildContext context, {
    required OrderModel order,
    required Color statusColor,
  }) {
    final dateStr = DateFormat('d MMMM yyyy', 'ar').format(order.date);
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => OrderTrackingScreen(orderId: order.id)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(CupertinoIcons.cube_box, color: AppColors.black, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'طلب #${order.id.substring(0, 8).toUpperCase()}',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateStr,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Divider(height: 1, color: AppColors.lightGray),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.totalAmount} ر.س',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.primaryBlue),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        order.status,
                        style: TextStyle(color: statusColor, fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      const SizedBox(width: 8),
                      Icon(CupertinoIcons.circle_fill, size: 7, color: statusColor),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'تم التوصيل':
        return AppColors.green;
      case 'تم الرفض':
      case 'مرفوض':
        return AppColors.red;
      case 'تم الشحن':
        return AppColors.info;
      case 'تم القبول':
      case 'مقبول':
        return AppColors.primaryBlue;
      case 'قيد التجهيز':
      default:
        return AppColors.orange;
    }
  }
}
