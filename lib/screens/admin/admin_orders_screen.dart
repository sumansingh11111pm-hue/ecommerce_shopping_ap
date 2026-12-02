import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';

const Color adminPrimaryColor = Color(0xFF635BFF);
const Color adminBackgroundColor = Color(0xFFF6F7FB);

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String _filter = 'All';

  static const List<String> _orderStatuses = [
    'Order Placed',
    'Confirmed',
    'Packed',
    'Shipped',
    'Out for Delivery',
    'Delivered',
    'Cancelled',
  ];

  static const List<String> _returnStatuses = [
    'Return Approved',
    'Return Rejected',
    'Return Picked Up',
    'Return Completed',
  ];

  static const List<String> _refundStatuses = [
    'Not Started',
    'Refund Processing',
    'Refund Completed',
    'Refund Failed',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<OrderProvider>().loadOrders();
      }
    });
  }

  List<OrderModel> _filteredOrders(List<OrderModel> orders) {
    if (_filter == 'All') return orders;

    if (_filter == 'Return Requests') {
      return orders
          .where((order) => order.returnStatus != 'Not Requested')
          .toList();
    }

    return orders.where((order) => order.status == _filter).toList();
  }

  Future<void> _changeOrderStatus(
      BuildContext context,
      OrderModel order,
      String status,
      ) async {
    final provider = context.read<OrderProvider>();

    if (status == 'Cancelled' &&
        !OrderProvider.cancellableStatuses.contains(order.status)) {
      _message(context, 'Is order ko ab cancel nahi kiya ja sakta.');
      return;
    }

    if (order.status == 'Cancelled' && status != 'Cancelled') {
      _message(context, 'Cancelled order ka status change nahi kar sakte.');
      return;
    }

    await provider.updateOrderStatus(order.id, status);

    if (!context.mounted) return;

    final updatedOrder = provider.findOrder(order.id);
    _message(
      context,
      updatedOrder?.status == status
          ? 'Order status updated: $status'
          : 'Status save nahi hua. Dobara try karein.',
    );
  }

  Future<void> _changeReturnStatus(
      BuildContext context,
      OrderModel order,
      String status,
      ) async {
    final provider = context.read<OrderProvider>();
    final success = await provider.updateReturnStatus(order.id, status);

    if (!context.mounted) return;

    _message(
      context,
      success
          ? 'Return status updated: $status'
          : 'Return status update nahi hua. Allowed status sequence check karein.',
    );
  }

  Future<void> _changeRefundStatus(
      BuildContext context,
      OrderModel order,
      String status,
      ) async {
    final provider = context.read<OrderProvider>();
    final success = await provider.updateRefundStatus(order.id, status);

    if (!context.mounted) return;

    _message(
      context,
      success
          ? 'Refund status updated: $status'
          : 'Refund status update nahi hua. Pehle return approve karein aur required steps complete karein.',
    );
  }

  void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Color _statusColor(String status) {
    if (status == 'Delivered' ||
        status == 'Return Completed' ||
        status == 'Refund Completed') {
      return Colors.green;
    }

    if (status == 'Cancelled' ||
        status == 'Return Rejected' ||
        status == 'Refund Failed') {
      return Colors.red;
    }

    if (status.contains('Return') || status.contains('Refund')) {
      return Colors.deepOrange;
    }

    return adminPrimaryColor;
  }

  Widget _statusChip(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: adminBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Admin Order Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: adminPrimaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, child) {
          final orders = _filteredOrders(provider.orders);

          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: Row(
                  children: [
                    'All',
                    'Order Placed',
                    'Confirmed',
                    'Packed',
                    'Shipped',
                    'Out for Delivery',
                    'Delivered',
                    'Cancelled',
                    'Return Requests',
                  ].map((filter) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(filter),
                        selected: _filter == filter,
                        selectedColor: adminPrimaryColor.withValues(alpha: 0.15),
                        onSelected: (_) {
                          setState(() => _filter = filter);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Orders found: ${orders.length}',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: orders.isEmpty
                    ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 64,
                        color: adminPrimaryColor,
                      ),
                      SizedBox(height: 12),
                      Text('No orders found'),
                    ],
                  ),
                )
                    : RefreshIndicator(
                  onRefresh: provider.loadOrders,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      return _adminOrderCard(context, orders[index]);
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _adminOrderCard(BuildContext context, OrderModel order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ExpansionTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFEDEBFF),
          child: Icon(Icons.shopping_bag_outlined, color: adminPrimaryColor),
        ),
        title: Text(
          'Order #${order.id}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '${order.customerName} • ₹${order.total.toStringAsFixed(2)}',
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          const Divider(),
          _infoRow('Customer', order.customerName),
          _infoRow('Phone', order.phone),
          _infoRow('Address', order.address),
          _infoRow('Payment', order.paymentMethod),
          _infoRow('Items', '${order.itemCount}'),
          _infoRow(
            'Order Date',
            '${order.createdAt.day.toString().padLeft(2, '0')}/'
                '${order.createdAt.month.toString().padLeft(2, '0')}/'
                '${order.createdAt.year}',
          ),
          _sectionTitle('Current Order Status'),
          Align(
            alignment: Alignment.centerLeft,
            child: _statusChip(order.status),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _orderStatuses.contains(order.status)
                ? order.status
                : 'Order Placed',
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Update Order Status',
              border: OutlineInputBorder(),
            ),
            items: _orderStatuses.map((status) {
              return DropdownMenuItem(
                value: status,
                child: Text(status),
              );
            }).toList(),
            onChanged: (status) {
              if (status != null) {
                _changeOrderStatus(context, order, status);
              }
            },
          ),
          _sectionTitle('Return Request'),
          _infoRow('Reason', order.returnReason ?? 'No return requested'),
          _statusChip(order.returnStatus),
          if (order.returnStatus == 'Return Requested') ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _changeReturnStatus(
                      context,
                      order,
                      'Return Rejected',
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _changeReturnStatus(
                      context,
                      order,
                      'Return Approved',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: adminPrimaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Approve'),
                  ),
                ),
              ],
            ),
          ],
          if (order.returnStatus != 'Not Requested') ...[
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _returnStatuses.contains(order.returnStatus)
                  ? order.returnStatus
                  : null,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Update Return Status',
                border: OutlineInputBorder(),
              ),
              hint: const Text('Select return status'),
              items: _returnStatuses.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(status),
                );
              }).toList(),
              onChanged: (status) {
                if (status != null) {
                  _changeReturnStatus(context, order, status);
                }
              },
            ),
            _sectionTitle('Refund Management'),
            _statusChip(order.refundStatus),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _refundStatuses.contains(order.refundStatus)
                  ? order.refundStatus
                  : 'Not Started',
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Update Refund Status',
                border: OutlineInputBorder(),
              ),
              items: _refundStatuses.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(status),
                );
              }).toList(),
              onChanged: (status) {
                if (status != null) {
                  _changeRefundStatus(context, order, status);
                }
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Refund status update karna payment refund transfer karne '
                  'ke barabar nahi hai. Actual refund payment provider se '
                  'process karna hoga.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}