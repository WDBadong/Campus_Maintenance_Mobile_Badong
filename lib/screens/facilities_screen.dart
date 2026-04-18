import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FacilitiesScreen extends StatefulWidget {
  const FacilitiesScreen({super.key});

  @override
  State<FacilitiesScreen> createState() => _FacilitiesScreenState();
}

class _FacilitiesScreenState extends State<FacilitiesScreen> {
  List<Map<String, dynamic>> facilities = [];
  bool isLoading = true;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadFacilities();
  }

  Future<void> _loadFacilities() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('facilities')
          .orderBy('name')
          .get();

      if (snapshot.docs.isNotEmpty) {
        setState(() {
          facilities = snapshot.docs.map((doc) => doc.data()).toList();
          isLoading = false;
        });
      } else {
        setState(() {
          facilities = [];
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading facilities: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredFacilities = facilities.where((facility) {
      final name = facility['name']?.toString().toLowerCase() ?? '';
      final equipment = facility['equipment']?.toString().toLowerCase() ?? '';
      final manager = facility['manager']?.toString().toLowerCase() ?? '';
      return name.contains(searchQuery.toLowerCase()) ||
          equipment.contains(searchQuery.toLowerCase()) ||
          manager.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Facilities'),
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Search bar always visible
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search facilities...',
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
                // Facilities list or empty state
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadFacilities,
                    child: filteredFacilities.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: filteredFacilities.length,
                            itemBuilder: (context, index) {
                              final facility = filteredFacilities[index];
                              return _buildFacilityCard(facility, index);
                            },
                          ),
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
          Icon(Icons.business, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No Facilities Found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Facilities will appear here once added',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildFacilityCard(Map<String, dynamic> facility, int index) {
    return Card(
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
                    color: _getStatusColor(facility['status']),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _formatStatus(facility['status']),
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
              facility['name'] ?? 'Untitled Facility',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              facility['equipment'] ?? 'No equipment available',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  /// Map Firestore values to colors
  Color _getStatusColor(String? status) {
    final normalized = status?.toLowerCase() ?? '';
    switch (normalized) {
      case 'good':
        return Colors.green;
      case 'maintenance_required':
        return Colors.orange;
      case 'needs_attention':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// Map Firestore values to display labels
  String _formatStatus(String? status) {
    final normalized = status?.toLowerCase() ?? '';
    switch (normalized) {
      case 'good':
        return 'GOOD';
      case 'maintenance_required':
        return 'MAINTENANCE REQUIRED';
      case 'needs_attention':
        return 'NEEDS ATTENTION';
      default:
        return 'UNKNOWN';
    }
  }
}
