import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WorkOrdersScreen extends StatefulWidget {
  const WorkOrdersScreen({super.key});

  @override
  State<WorkOrdersScreen> createState() => _WorkOrdersScreenState();
}

class _WorkOrdersScreenState extends State<WorkOrdersScreen> {
  List<Map<String, dynamic>> workOrders = [];
  bool isLoading = true;
  String searchQuery = '';
  final FocusNode _searchFocusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();

  bool get isAdmin {
    final user = FirebaseAuth.instance.currentUser;
    return user?.email?.contains('admin') ?? false;
  }

  @override
  void initState() {
    super.initState();
    _loadWorkOrders();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadWorkOrders() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('work_orders')
          .orderBy('createdAt', descending: true)
          .get();

      if (snapshot.docs.isNotEmpty) {
        setState(() {
          workOrders = snapshot.docs
              .map((doc) {
                final data = doc.data();
                data['id'] = doc.id; // keep Firestore document ID
                return data;
              })
              .where(
                (workOrder) =>
                    workOrder['facilityName'] != null &&
                    workOrder['facilityName'].toString().trim() != '' &&
                    workOrder['facilityName'].toString() !=
                        'Untitled Work Order',
              )
              .toList();
          isLoading = false;
        });
      } else {
        setState(() {
          workOrders = [];
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading work orders: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredWorkOrders = workOrders.where((workOrder) {
      final facilityName =
          workOrder['facilityName']?.toString().toLowerCase() ?? '';
      final reportProblem =
          workOrder['reportProblem']?.toString().toLowerCase() ?? '';
      final staffName = workOrder['staffName']?.toString().toLowerCase() ?? '';
      return facilityName.contains(searchQuery.toLowerCase()) ||
          reportProblem.contains(searchQuery.toLowerCase()) ||
          staffName.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Work Orders'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadWorkOrders,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    focusNode: _searchFocusNode,
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search work orders...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: filteredWorkOrders.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: filteredWorkOrders.length,
                          itemBuilder: (context, index) {
                            return _buildWorkOrderCard(
                              filteredWorkOrders[index],
                              index,
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.work_outline, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No Work Orders Found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Work orders will appear here once created',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkOrderCard(Map<String, dynamic> workOrder, int index) {
    return GestureDetector(
      onTap: () {
        if (isAdmin) {
          _showActivityLogsModal(workOrder['id']); // pass docId
          // } else {
          //   ScaffoldMessenger.of(
          //     context,
          //   ).showSnackBar(const SnackBar(content: Text('')));
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(workOrder['status'] ?? 'pending'),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      workOrder['status']?.toUpperCase() ?? 'PENDING',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '#${index + 1}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                workOrder['facilityName'] ?? 'Untitled Work Order',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                workOrder['reportProblem'] ?? 'No description available',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Staff Assigned: ',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    workOrder['staffName'] ?? 'Unassigned',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                  const Spacer(),
                  Text(
                    _formatDate(workOrder['createdAt']),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'working':
        return Colors.blue;
      case 'complete':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'No date';
    try {
      final date = (timestamp as Timestamp).toDate();
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Invalid date';
    }
  }

  void _showActivityLogsModal(String docId) async {
    final docSnapshot = await FirebaseFirestore.instance
        .collection('work_orders')
        .doc(docId)
        .get();

    if (!docSnapshot.exists) return;

    final data = docSnapshot.data()!;
    final logs = data['activityLogs'];

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Activity Logs',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Handle array or map
              if (logs == null || (logs is List && logs.isEmpty))
                const Text(
                  'No activity logs found.',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                )
              else if (logs is List)
                Column(
                  children: logs.map<Widget>((log) {
                    return _buildActivityLogItem(
                      "${log['addedBy']}: ${log['notes']} (status: ${log['status']})",
                      log['timestamp'],
                      Icons.history,
                      Colors.blue,
                    );
                  }).toList(),
                )
              else if (logs is Map)
                Column(
                  children: logs.entries.map<Widget>((entry) {
                    final log = entry.value as Map<String, dynamic>;
                    return _buildActivityLogItem(
                      "${log['addedBy']}: ${log['notes']} (status: ${log['status']})",
                      log['timestamp'],
                      Icons.history,
                      Colors.blue,
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivityLogItem(
    String title,
    dynamic date,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  date != null ? _formatDate(date) : 'No date',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
