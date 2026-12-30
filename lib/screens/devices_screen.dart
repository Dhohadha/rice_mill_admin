import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  List<dynamic> _devices = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchDevices();
  }

  Future<void> _fetchDevices() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/api/users/devices/catalog'),
      );
      if (response.statusCode == 200 && mounted) {
        setState(() {
          _devices = json.decode(response.body) as List<dynamic>;
          _isLoading = false;
        });
        return;
      }
    } catch (_) {}
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateDevice({
    required String oldDeviceId,
    required String newDeviceId,
    required String deviceName,
    required String deviceType,
    required int capacitorCount,
    required bool isActive,
  }) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/api/users/devices/${Uri.encodeComponent(oldDeviceId)}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'newDeviceId': newDeviceId.trim(),
          'deviceName': deviceName.trim(),
          'deviceType': deviceType,
          'capacitorCount': capacitorCount,
          'isActive': isActive,
        }),
      );
      if (mounted) {
        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Device updated successfully')),
          );
          await _fetchDevices();
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: ${response.body}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  void _showEditDeviceDialog(Map<String, dynamic> device) {
    final String oldId = device['deviceId']?.toString() ?? '';
    final idController = TextEditingController(text: oldId);
    final nameController = TextEditingController(text: device['deviceName']?.toString() ?? 'Rice Mill');
    String devType = (device['deviceType']?.toString() ?? 'EMS').toUpperCase();
    if (!['EMS', 'APFC', 'MS'].contains(devType)) devType = 'EMS';
    int capCount = ((device['capacitorCount'] as num?)?.toInt() ?? 10).clamp(1, 12);
    bool isActive = device['isActive'] != false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          title: const Text('Edit Device Settings', style: TextStyle(color: Colors.black)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  style: const TextStyle(color: Colors.black),
                  decoration: const InputDecoration(
                    labelText: 'Device Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: idController,
                  style: const TextStyle(color: Colors.black),
                  decoration: const InputDecoration(
                    labelText: 'Device ID',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: devType,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Device Type (EMS / APFC / MS)',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'EMS', child: Text('EMS (Energy Management System)')),
                    DropdownMenuItem(value: 'APFC', child: Text('APFC (Automatic Power Factor Controller)')),
                    DropdownMenuItem(value: 'MS', child: Text('MS (Monitoring System)')),
                  ],
                  onChanged: (val) {
                    if (val != null) setDialogState(() => devType = val);
                  },
                ),
                if (devType != 'MS') ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: capCount,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Capacitor Count (1 - 12)',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(12, (i) => i + 1).map((v) {
                      return DropdownMenuItem<int>(value: v, child: Text('$v Capacitors'));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => capCount = val);
                    },
                  ),
                ],
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Device Active', style: TextStyle(fontSize: 14)),
                  value: isActive,
                  activeThumbColor: Colors.teal,
                  onChanged: (val) => setDialogState(() => isActive = val),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                if (idController.text.trim().isEmpty) return;
                Navigator.pop(context);
                _updateDevice(
                  oldDeviceId: oldId,
                  newDeviceId: idController.text.trim(),
                  deviceName: nameController.text.trim().isEmpty ? 'Rice Mill' : nameController.text.trim(),
                  deviceType: devType,
                  capacitorCount: capCount,
                  isActive: isActive,
                );
              },
              child: const Text('Save', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _devices.where((d) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      final name = (d['deviceName'] ?? '').toString().toLowerCase();
      final id = (d['deviceId'] ?? '').toString().toLowerCase();
      final type = (d['deviceType'] ?? '').toString().toLowerCase();
      return name.contains(q) || id.contains(q) || type.contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Devices (${filtered.length})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchDevices,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by device name, ID, or type...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              onChanged: (v) => setState(() => _searchQuery = v.trim()),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.teal))
                : filtered.isEmpty
                    ? const Center(child: Text('No devices found.'))
                    : RefreshIndicator(
                        onRefresh: _fetchDevices,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final d = Map<String, dynamic>.from(filtered[index] as Map);
                            final name = d['deviceName']?.toString() ?? 'Rice Mill';
                            final id = d['deviceId']?.toString() ?? '';
                            final type = (d['deviceType']?.toString() ?? 'EMS').toUpperCase();
                            final caps = (d['capacitorCount'] as num?)?.toInt() ?? 10;
                            final active = d['isActive'] != false;
                            final assigned = (d['assignedUsers'] as List<dynamic>? ?? []);

                            return Card(
                              color: Colors.white,
                              elevation: 1,
                              margin: const EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(color: Colors.grey.shade200),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            name,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.teal.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            type,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.teal.shade800,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: (active ? Colors.green : Colors.red).withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            active ? 'Active' : 'Inactive',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: active ? Colors.green.shade800 : Colors.red.shade800,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined, size: 20, color: Colors.teal),
                                          tooltip: 'Edit Device',
                                          onPressed: () => _showEditDeviceDialog(d),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'ID: $id${type != 'MS' ? '  •  $caps Capacitors' : ''}',
                                      style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                                    ),
                                    if (assigned.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: assigned.map((u) {
                                          final email = u['email']?.toString() ?? '';
                                          final isShared = u['isSharedUser'] == true;
                                          return Chip(
                                            label: Text(
                                              isShared ? '$email (Shared)' : email,
                                              style: const TextStyle(fontSize: 11),
                                            ),
                                            backgroundColor: Colors.grey.shade100,
                                            visualDensity: VisualDensity.compact,
                                            padding: EdgeInsets.zero,
                                          );
                                        }).toList(),
                                      ),
                                    ] else
                                      Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          'Unassigned',
                                          style: TextStyle(fontSize: 11.5, color: Colors.orange.shade800),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
