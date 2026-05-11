import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../core/theme/colors.dart';
import '../../services/order_service.dart';
import '../../models/order_model.dart';
import '../orders/order_tracking_screen.dart';
import 'package:intl/intl.dart'; // Add intl for date formatting

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderService = OrderService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('طلباتي'),
        centerTitle: true,
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: orderService.getUserOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyOrders();
          }

          final orders = snapshot.data!;
          final activeOrders = orders.where((o) => o.status != 'تم التوصيل').toList();
          final previousOrders = orders.where((o) => o.status == 'تم التوصيل').toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (activeOrders.isNotEmpty) ...[
                const Text(
                  'طلبات نشطة',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 15),
                ...activeOrders.map((order) => _buildOrderItem(
                      context,
                      id: order.id,
                      date: DateFormat('d MMMM yyyy', 'ar').format(order.date),
                      status: order.status,
                      price: '${order.totalAmount} ر.س',
                      statusColor: AppColors.primary,
                    )),
              ],
              if (previousOrders.isNotEmpty) ...[
                const SizedBox(height: 30),
                const Text(
                  'الطلبات السابقة',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 15),
                ...previousOrders.map((order) => _buildOrderItem(
                      context,
                      id: order.id,
                      date: DateFormat('d MMMM yyyy', 'ar').format(order.date),
                      status: order.status,
                      price: '${order.totalAmount} ر.س',
                      statusColor: Colors.green,
                    )),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyOrders() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(CupertinoIcons.square_list, size: 80, color: Colors.grey.withOpacity(0.3)),
          const SizedBox(height: 20),
          const Text(
            'لا توجد طلبات بعد',
            style: TextStyle(fontSize: 20, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(
    BuildContext context, {
    required String id,
    required String date,
    required String status,
    required String price,
    required Color statusColor,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => OrderTrackingScreen(orderId: id)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Product Icon / Thumb
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(CupertinoIcons.cube_box, color: AppColors.textSecondary, size: 24),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        id,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        date,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 15),
              child: Divider(height: 1, color: AppColors.lightGray),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  price,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        status,
                        style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      const SizedBox(width: 6),
                      Icon(CupertinoIcons.circle_fill, size: 8, color: statusColor),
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
}
