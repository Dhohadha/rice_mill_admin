import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';

class UserDetailsScreen extends StatefulWidget {
  final dynamic user;
  const UserDetailsScreen({super.key, required this.user});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  late dynamic _user;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
  }

  Future<void> _refreshUserDetails() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/api/users/${_user['email']}'),
      );
      if (response.statusCode == 200) {
        setState(() {
          _user = json.decode(response.body);
        });
      }
    } catch (e) {
      // Ignored
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addDevice(
    String deviceId,
    int capacitorCount,
    String deviceType, {
    String deviceName = '',
  }) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/api/users/${_user['email']}/devices'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'deviceId': deviceId,
          if (deviceName.isNotEmpty) 'deviceName': deviceName,
          'capacitorCount': capacitorCount,
          'deviceType': deviceType,
        }),
      );
      if (response.statusCode == 200) {
        setState(() {
          _user = json.decode(response.body)['user'];
        });
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Device added successfully')));
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: ${response.body}')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _removeDevice(String deviceId) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.delete(
        Uri.parse('${ApiService.baseUrl}/api/users/${_user['email']}/devices/$deviceId'),
      );
      if (response.statusCode == 200) {
        setState(() {
          _user = json.decode(response.body)['user'];
        });
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Device removed')));
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: ${response.body}')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _shareAccess(String email) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/api/users/${_user['email']}/share'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'sharedEmail': email}),
      );
      if (response.statusCode == 200) {
        setState(() {
          _user = json.decode(response.body)['owner'];
        });
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Access shared successfully')));
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: ${response.body}')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }  
  Future<void> _deleteUser() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.delete(
        Uri.parse('${ApiService.baseUrl}/api/users/${_user['email']}'),
      );
      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User deleted successfully')));
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: ${response.body}')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateUser(Map<String, dynamic> updates) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/api/users/${_user['email']}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(updates),
      );
      if (response.statusCode == 200) {
        setState(() {
          _user = json.decode(response.body)['user'];
        });
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User updated successfully')));
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Update failed: ${response.body}')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error updating user: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete ${_user['name']}? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteUser();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showRemoveDeviceConfirmation(String deviceId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Device'),
        content: Text('Are you sure you want to remove device $deviceId from this user?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _removeDevice(deviceId);
            },
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }  
  void _showAddDeviceDialog() {
    final TextEditingController controller = TextEditingController();
    final TextEditingController nameController = TextEditingController();
    int capCount = 10;
    String devType = 'EMS';
    List<dynamic> catalog = [];
    bool catalogLoaded = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          if (!catalogLoaded) {
            catalogLoaded = true;
            http
                .get(Uri.parse('${ApiService.baseUrl}/api/users/devices/catalog'))
                .then((res) {
              if (res.statusCode == 200 && context.mounted) {
                setDialogState(() {
                  catalog = json.decode(res.body) as List<dynamic>;
                });
              }
            }).catchError((_) {});
          }

          return AlertDialog(
            backgroundColor: Colors.white,
            title: const Text('Add / Assign Device', style: TextStyle(color: Colors.black)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (catalog.isNotEmpty) ...[
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select Existing Device (by Name)',
                        border: OutlineInputBorder(),
                      ),
                      items: catalog.map((d) {
                        final id = d['deviceId']?.toString() ?? '';
                        final dName = d['deviceName']?.toString() ?? 'Rice Mill';
                        return DropdownMenuItem<String>(
                          value: id,
                          child: Text('$dName ($id)', overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (selectedId) {
                        if (selectedId == null) return;
                        final match = catalog.firstWhere(
                          (d) => d['deviceId'] == selectedId,
                          orElse: () => null,
                        );
                        setDialogState(() {
                          controller.text = selectedId;
                          if (match != null) {
                            final dName = match['deviceName']?.toString() ?? '';
                            if (dName.isNotEmpty && dName != 'Rice Mill') {
                              nameController.text = dName;
                            }
                            final t = match['deviceType']?.toString() ?? 'EMS';
                            if (['EMS', 'APFC', 'MS'].contains(t)) devType = t;
                            final c = (match['capacitorCount'] as num?)?.toInt();
                            if (c != null && c >= 1 && c <= 12) capCount = c;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: controller,
                    style: const TextStyle(color: Colors.black),
                    decoration: const InputDecoration(
                      labelText: 'Device ID or Existing Device Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: Colors.black),
                    decoration: const InputDecoration(
                      labelText: 'Device Name (Optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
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
                    const SizedBox(height: 15),
                    DropdownButtonFormField<int>(
                      initialValue: capCount,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Number of Capacitors (1 - 12)',
                        border: OutlineInputBorder(),
                      ),
                      items: List.generate(12, (index) => index + 1).map((val) {
                        return DropdownMenuItem<int>(
                          value: val,
                          child: Text('$val Capacitors (${val == 10 ? "Default" : "Custom"})'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => capCount = val);
                      },
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
              TextButton(
                onPressed: () {
                  if (controller.text.trim().isNotEmpty || nameController.text.trim().isNotEmpty) {
                    Navigator.pop(context);
                    _addDevice(
                      controller.text.trim(),
                      capCount,
                      devType,
                      deviceName: nameController.text.trim(),
                    );
                  }
                },
                child: const Text('Add', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _updateDeviceDetails({
    required String oldDeviceId,
    required String newDeviceId,
    required String deviceName,
    required int capacitorCount,
    required bool isActive,
    required String deviceType,
  }) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/api/users/${_user['email']}/devices/$oldDeviceId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'newDeviceId': newDeviceId.trim(),
          'deviceName': deviceName.trim(),
          'capacitorCount': capacitorCount,
          'isActive': isActive,
          'deviceType': deviceType,
        }),
      );
      if (response.statusCode == 200) {
        setState(() {
          _user = json.decode(response.body)['user'];
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Device details updated successfully')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update device: ${response.body}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating device: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showEditDeviceDialog(dynamic deviceConfig) {
    final String oldDeviceId = deviceConfig['deviceId'] ?? '';
    final TextEditingController idController = TextEditingController(text: oldDeviceId);
    final TextEditingController nameController = TextEditingController(text: deviceConfig['deviceName'] ?? 'Rice Mill');
    int count = deviceConfig['capacitorCount'] ?? 10;
    bool activeStatus = deviceConfig['isActive'] ?? true;
    String devType = deviceConfig['deviceType'] ?? 'EMS';
    if (devType != 'EMS' && devType != 'APFC' && devType != 'MS') {
      devType = 'EMS';
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Edit Device ($oldDeviceId)'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: idController,
                  decoration: const InputDecoration(
                    labelText: 'Device ID (MAC Address / Unique Identifier)',
                    prefixIcon: Icon(Icons.developer_board),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Device / Mill Name',
                    prefixIcon: Icon(Icons.factory_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                DropdownButtonFormField<String>(
                  initialValue: devType,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Device Type (EMS / APFC / MS)',
                    prefixIcon: Icon(Icons.category_outlined),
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
                  const SizedBox(height: 15),
                  DropdownButtonFormField<int>(
                    initialValue: count,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Number of Capacitors (1 - 12)',
                      prefixIcon: Icon(Icons.electric_bolt),
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    ),
                    items: List.generate(12, (index) => index + 1).map((val) {
                      return DropdownMenuItem<int>(
                        value: val,
                        child: Text(
                          '$val Capacitors (${val == 10 ? "Default" : "Custom"})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => count = val);
                    },
                  ),
                ],
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Device Active Status', style: TextStyle(fontWeight: FontWeight.bold)),
                    Switch(
                      value: activeStatus,
                      activeThumbColor: Colors.teal,
                      onChanged: (val) => setDialogState(() => activeStatus = val),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                if (idController.text.trim().isNotEmpty) {
                  Navigator.pop(context);
                  _updateDeviceDetails(
                    oldDeviceId: oldDeviceId,
                    newDeviceId: idController.text.trim(),
                    deviceName: nameController.text.trim(),
                    capacitorCount: count,
                    isActive: activeStatus,
                    deviceType: devType,
                  );
                }
              },
              child: const Text('Save Details', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceCard(String deviceId) {
    final deviceConfigs = _user['deviceConfigs'] as List<dynamic>? ?? [];
    dynamic deviceCfg = {
      'deviceId': deviceId,
      'deviceName': 'Rice Mill',
      'capacitorCount': 10,
      'isActive': true,
      'deviceType': 'EMS',
    };

    for (final cfg in deviceConfigs) {
      if (cfg['deviceId'] == deviceId) {
        deviceCfg = cfg;
        break;
      }
    }

    final String devName = deviceCfg['deviceName'] ?? 'Rice Mill';
    final int capCount = deviceCfg['capacitorCount'] ?? 10;
    final bool isActive = deviceCfg['isActive'] ?? true;
    final String devType = deviceCfg['deviceType'] ?? 'EMS';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Icon(
          Icons.developer_board,
          color: isActive ? Colors.teal : Colors.grey,
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                deviceId,
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: devType == 'APFC'
                    ? Colors.purple.shade50
                    : (devType == 'MS' ? Colors.teal.shade50 : Colors.blue.shade50),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: devType == 'APFC'
                      ? Colors.purple.shade200
                      : (devType == 'MS' ? Colors.teal.shade200 : Colors.blue.shade200),
                ),
              ),
              child: Text(
                devType,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: devType == 'APFC'
                      ? Colors.purple.shade800
                      : (devType == 'MS' ? Colors.teal.shade800 : Colors.blue.shade800),
                ),
              ),
            ),
          ],
        ),
        subtitle: Text(
          devType == 'MS'
              ? '$devName • Monitoring System${isActive ? "" : " • INACTIVE"}'
              : '$devName • $capCount Capacitors${isActive ? "" : " • INACTIVE"}',
          style: TextStyle(
            fontSize: 12,
            color: isActive ? Colors.teal[800] : Colors.red[400],
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.teal),
              onPressed: () => _showEditDeviceDialog(deviceCfg),
              tooltip: 'Edit Device Details',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => _showRemoveDeviceConfirmation(deviceId),
              tooltip: 'Remove Device',
            ),
          ],
        ),
      ),
    );
  }

  void _showShareAccessDialog() {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Share Access', style: TextStyle(color: Colors.black)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.black),
          decoration: const InputDecoration(
            hintText: 'Enter Gmail Address',
            hintStyle: TextStyle(color: Colors.black54),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.white54))),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                Navigator.pop(context);
                _shareAccess(controller.text);
              }
            },
            child: const Text('Share', style: TextStyle(color: Colors.teal)),
          ),
        ],
      ),
    );
  }

  void _showEditUserDialog() {
    final nameController = TextEditingController(text: _user['name']);
    final emailController = TextEditingController(text: _user['email']);
    final phoneController = TextEditingController(text: _user['phone'] ?? '');
    final millController = TextEditingController(text: _user['millName'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit User Information'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
              TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Phone')),
              TextField(controller: millController, decoration: const InputDecoration(labelText: 'Mill Name')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final origName = _user['name'] ?? '';
              final origEmail = _user['email'] ?? '';
              final origPhone = _user['phone'] ?? '';
              final origMill = _user['millName'] ?? '';

              final hasChanges = nameController.text.trim() != origName.toString().trim() ||
                  emailController.text.trim() != origEmail.toString().trim() ||
                  phoneController.text.trim() != origPhone.toString().trim() ||
                  millController.text.trim() != origMill.toString().trim();

              if (!hasChanges) {
                Navigator.pop(context);
                return;
              }

              showDialog(
                context: context,
                builder: (confirmContext) => AlertDialog(
                  title: const Text('Confirm Changes'),
                  content: const Text('Are you sure you want to update this user\'s details?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(confirmContext),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(confirmContext); // close confirm dialog
                        Navigator.pop(context); // close edit dialog
                        _updateUser({
                          'name': nameController.text.trim(),
                          'newEmail': emailController.text.trim(),
                          'phone': phoneController.text.trim(),
                          'millName': millController.text.trim(),
                        });
                      },
                      child: const Text('Save', style: TextStyle(color: Colors.teal)),
                    ),
                  ],
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final devices = _user['assignedDevices'] as List<dynamic>? ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Details'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _showDeleteConfirmation(),
          ),
        ],
      ),
      body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileCard(),
                  const SizedBox(height: 20),
                  if (_user['isSharedUser'] == true)
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: Colors.orange),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'This is a shared account. Access managed by: ${_user['mainUserEmail']}',
                              style: const TextStyle(color: Colors.orange, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Assigned Devices',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: Colors.teal),
                        onPressed: _showAddDeviceDialog,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  devices.isEmpty
                      ? const Text('No devices assigned.', style: TextStyle(color: Colors.grey))
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: devices.length,
                          itemBuilder: (context, index) {
                            return _buildDeviceCard(devices[index]);
                          },
                        ),
                  const Text(
                    'Shared Access',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: _showShareAccessDialog,
                    icon: const Icon(Icons.share, color: Colors.white),
                    label: const Text('Share Devices with Another User', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildSharedWithList(),
                  const SizedBox(height: 50),
                ],
              ),
            ),
            if (_isLoading)
              const Center(child: CircularProgressIndicator(color: Colors.teal)),
          ],
        ),
      );
  }

  Widget _buildSharedWithList() {
    final subUsers = _user['subUsers'] as List<dynamic>? ?? [];
    if (subUsers.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Users with Access',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
        ),
        const SizedBox(height: 10),
        ...subUsers.map((subUser) {
          final email = subUser['email'] ?? 'N/A';
          final name = subUser['name'] ?? 'Pending Registration';
          final isRevoked = subUser['accessRevoked'] == true;

          return GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UserDetailsScreen(user: subUser),
                ),
              );
              _refreshUserDetails();
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: isRevoked ? Colors.red.withValues(alpha: 0.05) : Colors.grey.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: isRevoked ? Border.all(color: Colors.red.withValues(alpha: 0.2)) : null,
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: isRevoked ? Colors.red.shade100 : Colors.teal.shade50,
                    child: Icon(
                      isRevoked ? Icons.block : Icons.person_outline, 
                      size: 18, 
                      color: isRevoked ? Colors.red : Colors.teal
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isRevoked ? Colors.red : Colors.black87,
                          ),
                        ),
                        Text(
                          email,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        if (isRevoked)
                          const Text(
                            'ACCESS REVOKED',
                            style: TextStyle(fontSize: 10, color: Colors.red, fontWeight: FontWeight.bold),
                          ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.teal,
                  child: Icon(Icons.person, size: 40, color: Colors.white),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _user['name'] ?? 'N/A',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                      Row(
                        children: [
                          Text(
                            _user['role'] ?? 'User',
                            style: const TextStyle(color: Colors.teal),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20, color: Colors.teal),
                            onPressed: _showEditUserDialog,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(Icons.email, color: Colors.black54, size: 16),
                const SizedBox(width: 10),
                Text(_user['email'] ?? 'N/A', style: const TextStyle(color: Colors.black87)),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(Icons.phone, color: Colors.black54, size: 16),
                const SizedBox(width: 10),
                Text(_user['phone'] ?? 'N/A', style: const TextStyle(color: Colors.black87)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
