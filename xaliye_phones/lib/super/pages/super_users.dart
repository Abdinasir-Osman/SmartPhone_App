import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'dart:ui';
import '../../colors.dart';
import '../../admin/services/admin_service.dart';

class SuperUsers extends StatefulWidget {
  const SuperUsers({super.key});

  @override
  State<SuperUsers> createState() => _SuperUsersState();
}

class _SuperUsersState extends State<SuperUsers> {
  List<Map<String, dynamic>> users = [];
  bool isLoading = true;
  String? superAdminToken;
  String searchQuery = '';
  String selectedRole = 'All Users';
  String selectedStatus = 'All Status';

  @override
  void initState() {
    super.initState();
    _loadSuperAdminToken();
  }

  Future<void> _loadSuperAdminToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('super_admin_token') ??
        prefs.getString('superadmin_token');
    setState(() {
      superAdminToken = token;
    });
    if (token != null) {
      _loadUsers();
    }
  }

  Future<void> _loadUsers() async {
    if (superAdminToken == null) return;

    setState(() {
      isLoading = true;
    });

    try {
      print(
          'DEBUG: Loading users with token: ${superAdminToken!.substring(0, 20)}...');
      final usersList = await AdminService.getAllUsers(superAdminToken!);
      print('DEBUG: Loaded ${usersList.length} users');

      print('DEBUG: Received users data: $usersList');
      setState(() {
        users = usersList;
        isLoading = false;
      });
    } catch (e) {
      print('DEBUG: Error loading users: $e');
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load users: $e')),
      );
    }
  }

  Future<void> _toggleUserStatus(Map<String, dynamic> user) async {
    try {
      // Show reason dialog if deactivating
      if (user['status'] == 'active') {
        final reason = await _showReasonDialog();
        if (reason == null) return; // User cancelled

        // Call API to deactivate with reason
        await AdminService.toggleUserStatus(
            superAdminToken!, user['id'], reason);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ User deactivated successfully')),
        );
      } else {
        // Call API to activate
        await AdminService.toggleUserStatus(superAdminToken!, user['id']);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ User activated successfully')),
        );
      }

      _loadUsers(); // Refresh the list
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Failed to update user status')),
      );
    }
  }

  Future<String?> _showReasonDialog() async {
    String reason = '';
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Deactivate User'),
          content: TextField(
            decoration: InputDecoration(
              labelText: 'Reason for deactivation',
              hintText: 'Enter reason...',
            ),
            onChanged: (value) => reason = value,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(reason),
              child: Text('Deactivate'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteUser(Map<String, dynamic> user) async {
    // Check if user has orders first
    if ((user['orders_count'] ?? 0) > 0) {
      _showUserHasOrdersDialog(user);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.delete_forever, color: Colors.red),
              SizedBox(width: 8),
              Text('Delete User'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to delete ${user['full_name']}?',
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                'This action cannot be undone.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Role: ${user['role'] ?? 'User'}',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text('Delete Permanently'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        // Show loading dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              content: Row(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 20),
                  Text('Deleting user...'),
                ],
              ),
            );
          },
        );

        // Call API to delete user with orders check
        await AdminService.deleteUserWithOrders(superAdminToken!, user['id']);

        // Close loading dialog
        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ User deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );

        _loadUsers(); // Refresh the list
      } catch (e) {
        // Close loading dialog
        Navigator.of(context).pop();

        String errorMessage = e.toString();

        // Check if it's a foreign key constraint error
        if (errorMessage.contains('existing orders') ||
            errorMessage.contains('foreign key constraint')) {
          // Show special dialog for users with orders
          _showUserHasOrdersDialog(user);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ $errorMessage'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _showUserHasOrdersDialog(Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.orange),
              SizedBox(width: 8),
              Text('Cannot Delete User'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cannot delete ${user['full_name']} because they have existing orders.',
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'User Details:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text('• Role: ${user['role'] ?? 'User'}'),
                    Text('• Orders: ${user['orders_count'] ?? 0}'),
                    Text('• Status: ${user['status'] ?? 'Unknown'}'),
                  ],
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Options:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                '1. Deactivate User (Recommended)\n'
                '   • Prevents new orders\n'
                '   • Preserves order history\n'
                '   • Can be reactivated later\n\n'
                '2. Force Delete (Dangerous)\n'
                '   • Deletes user and all orders\n'
                '   • Cannot be undone\n'
                '   • Use only if absolutely necessary',
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _toggleUserStatus(user); // Deactivate instead
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              child: Text('Deactivate User'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _forceDeleteUser(user);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text('Force Delete'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _forceDeleteUser(Map<String, dynamic> user) async {
    // Show confirmation dialog for force delete
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.red),
              SizedBox(width: 8),
              Text('Force Delete User'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you absolutely sure you want to force delete ${user['full_name']}?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text(
                'This will:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                '• Delete the user permanently\n'
                '• Delete all ${user['orders_count'] ?? 0} orders\n'
                '• Cannot be undone\n'
                '• May affect system data',
                style: TextStyle(fontSize: 14, color: Colors.red),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text('Force Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        // Show loading dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              content: Row(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 20),
                  Text('Force deleting user and orders...'),
                ],
              ),
            );
          },
        );

        await AdminService.forceDeleteUser(superAdminToken!, user['id']);

        // Close loading dialog
        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ User and orders deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );

        _loadUsers(); // Refresh the list
      } catch (e) {
        // Close loading dialog
        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Failed to force delete user: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getFullImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';

    // If it's already a full URL (starts with http), return as is
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }

    // If it's a relative path, add the base URL
    if (imagePath.startsWith('/')) {
      return 'http://10.0.2.2:8000$imagePath';
    }

    return imagePath;
  }

  Future<void> _exportCSV() async {
    try {
      // Filter out superadmin users and format data
      final filteredUsers = users
          .where((user) => user['role'] != 'superadmin')
          .map((user) => {
                ...user,
                'created_at': user['created_at'] != null
                    ? DateTime.parse(user['created_at']).toLocal().toString()
                    : 'N/A',
              })
          .toList();

      // Convert to CSV
      final csvContent = _convertToCSV(filteredUsers);

      // Generate filename with current date
      final now = DateTime.now();
      final filename =
          'users-${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}.csv';

      // Download CSV
      await _downloadCSV(csvContent, filename);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ CSV exported successfully: $filename'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('DEBUG: Export CSV error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Failed to export CSV: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _convertToCSV(List<Map<String, dynamic>> data) {
    if (data.isEmpty) return '';

    final keys = data[0].keys.toList();
    final header = keys.join(',');

    final values = data
        .map((row) => keys.map((key) {
              final value = row[key];
              if (value == null) return '""';
              return '"${value.toString().replaceAll('"', '""')}"';
            }).join(','))
        .join('\n');

    return '$header\n$values';
  }

  Future<void> _downloadCSV(String csvContent, String filename) async {
    try {
      // Show loading dialog with blur effect
      showDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.transparent,
        builder: (BuildContext context) {
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
            child: Container(
              color: Colors.black.withOpacity(0.3),
              child: AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                content: Row(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(width: 20),
                    Text('Saving CSV file...'),
                  ],
                ),
              ),
            ),
          );
        },
      );

      // Try to save to downloads directory first
      Directory? downloadsDir;
      try {
        downloadsDir = Directory('/storage/emulated/0/Download');
        if (!await downloadsDir.exists()) {
          downloadsDir = null;
        }
      } catch (e) {
        downloadsDir = null;
      }

      // Fallback to app documents directory if downloads not accessible
      final directory =
          downloadsDir ?? await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$filename');

      await file.writeAsString(csvContent);

      // Close loading dialog
      Navigator.of(context).pop();

      // Show success dialog with blur effect
      showDialog(
        context: context,
        barrierColor: Colors.transparent,
        builder: (BuildContext context) {
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
            child: Container(
              color: Colors.black.withOpacity(0.3),
              child: AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 24),
                    SizedBox(width: 8),
                    Text('Success!'),
                  ],
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CSV file saved successfully!'),
                    SizedBox(height: 8),
                    Text(
                      'File: $filename',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Location: ${directory.path}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('OK'),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (e) {
      // Close loading dialog if open
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      print('DEBUG: Download CSV error: $e');

      // Show error dialog with blur effect
      showDialog(
        context: context,
        barrierColor: Colors.transparent,
        builder: (BuildContext context) {
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
            child: Container(
              color: Colors.black.withOpacity(0.3),
              child: AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: Row(
                  children: [
                    Icon(Icons.error, color: Colors.red, size: 24),
                    SizedBox(width: 8),
                    Text('Error'),
                  ],
                ),
                content: Text('Failed to save CSV file: $e'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('OK'),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
  }

  List<Map<String, dynamic>> get filteredUsers {
    print('DEBUG: Filtering users. Total users: ${users.length}');
    print('DEBUG: Users data: $users');
    return users.where((user) {
      // Filter out Super Admin users completely
      if (user['role'] == 'Super Admin' || user['role'] == 'superadmin') {
        return false;
      }

      // Case-insensitive search
      final searchLower = searchQuery.toLowerCase();
      final nameLower = (user['full_name'] ?? '').toString().toLowerCase();
      final emailLower = (user['email'] ?? '').toString().toLowerCase();

      final matchesSearch = searchQuery.isEmpty ||
          nameLower.contains(searchLower) ||
          emailLower.contains(searchLower);

      // Role filtering - Remove Super Admin from options
      bool matchesRole;
      switch (selectedRole) {
        case 'All Users':
          matchesRole = true;
          break;
        case 'Admin':
          matchesRole = user['role'] == 'Admin' || user['role'] == 'admin';
          break;
        case 'User':
          matchesRole = user['role'] == 'User' || user['role'] == 'user';
          break;
        default:
          matchesRole = true;
      }

      // Status filtering
      bool matchesStatus;
      switch (selectedStatus) {
        case 'All Status':
          matchesStatus = true;
          break;
        case 'active':
          matchesStatus = user['status'] == 'active';
          break;
        case 'inactive':
          matchesStatus = user['status'] == 'inactive';
          break;
        default:
          matchesStatus = true;
      }

      return matchesSearch && matchesRole && matchesStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFECE5D8), // softIvory
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.dark,
        title: Text('Manage Users'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadUsers,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadUsers,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF321B15),
                      Color(0xFF321B15).withOpacity(0.8)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, Super Admin',
                      style: TextStyle(
                        color: Color(0xFFECE5D8),
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'Manage all users in the system',
                      style: TextStyle(
                        color: Color(0xFFECE5D8),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // Control Bar
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF321B15).withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Search Bar
                    TextField(
                      decoration: InputDecoration(
                        labelText: 'Search by name or email',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          searchQuery = value;
                        });
                      },
                    ),

                    SizedBox(height: 16),

                    // Filters Row
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: selectedRole,
                            decoration: InputDecoration(
                              labelText: 'Role',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            items: ['All Users', 'Admin', 'User']
                                .map((role) => DropdownMenuItem(
                                    value: role, child: Text(role)))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedRole = value!;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: selectedStatus,
                            decoration: InputDecoration(
                              labelText: 'Status',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            items: ['All Status', 'active', 'inactive']
                                .map((status) => DropdownMenuItem(
                                    value: status, child: Text(status)))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedStatus = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 16),

                    // Export Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _exportCSV(),
                        icon: Icon(Icons.download),
                        label: Text('Export CSV'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF321B15), // Coffee color
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // Users Cards
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF321B15).withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: isLoading
                    ? Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : filteredUsers.isEmpty
                        ? Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(
                              child: Text(
                                'No users found',
                                style:
                                    TextStyle(fontSize: 16, color: Colors.grey),
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: filteredUsers.length,
                            itemBuilder: (context, index) {
                              final user = filteredUsers[index];
                              // Debug info removed for cleaner output
                              return Container(
                                margin: EdgeInsets.only(bottom: 12),
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      spreadRadius: 2,
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        // Profile Image
                                        CircleAvatar(
                                          radius: 25,
                                          backgroundColor: Colors.grey[300],
                                          backgroundImage: user[
                                                          'profile_image'] !=
                                                      null &&
                                                  user['profile_image']
                                                      .toString()
                                                      .isNotEmpty &&
                                                  user['profile_image']
                                                          .toString() !=
                                                      'null'
                                              ? NetworkImage(_getFullImageUrl(
                                                  user['profile_image']))
                                              : null,
                                          child:
                                              user['profile_image'] == null ||
                                                      user['profile_image']
                                                          .toString()
                                                          .isEmpty ||
                                                      user['profile_image']
                                                              .toString() ==
                                                          'null'
                                                  ? Icon(
                                                      Icons.person,
                                                      size: 30,
                                                      color: Colors.grey[600],
                                                    )
                                                  : null,
                                        ),

                                        SizedBox(width: 16),

                                        // User Details
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                user['full_name'] ??
                                                    user['name'] ??
                                                    'No Name',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.dark,
                                                ),
                                              ),
                                              SizedBox(height: 4),
                                              Text(
                                                user['email'] ?? 'No email',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                              SizedBox(height: 4),
                                              Text(
                                                'Role: ${user['role'] ?? 'User'}',
                                                style: TextStyle(
                                                  color: AppColors.primary,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              // Order counter removed from user cards in Manage Users
                                            ],
                                          ),
                                        ),

                                        // Status Badge
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: (user['status'] == 'active'
                                                    ? Colors.green
                                                    : Colors.red)
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            (user['status'] ?? 'unknown')
                                                .toUpperCase(),
                                            style: TextStyle(
                                              color: user['status'] == 'active'
                                                  ? Colors.green
                                                  : Colors.red,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    // Action Buttons
                                    SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () =>
                                                _toggleUserStatus(user),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  user['status'] == 'active'
                                                      ? Colors.red
                                                      : Colors.green,
                                              foregroundColor: Colors.white,
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 12, vertical: 8),
                                            ),
                                            child: Text(
                                              user['status'] == 'active'
                                                  ? 'Deactivate'
                                                  : 'Activate',
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: (user['orders_count'] ??
                                                        0) >
                                                    0
                                                ? () =>
                                                    _showUserHasOrdersDialog(
                                                        user)
                                                : () => _deleteUser(user),
                                            icon: Icon(Icons.delete, size: 16),
                                            label: Text(
                                                (user['orders_count'] ?? 0) > 0
                                                    ? 'Cannot Delete'
                                                    : 'Delete',
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  (user['orders_count'] ?? 0) >
                                                          0
                                                      ? Colors.grey[400]
                                                      : Colors.red[700],
                                              foregroundColor: Colors.white,
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 12, vertical: 8),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    // Show warning if user has orders
                                    if ((user['orders_count'] ?? 0) > 0)
                                      Container(
                                        margin: EdgeInsets.only(top: 8),
                                        padding: EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color:
                                                Colors.orange.withOpacity(0.3),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.warning,
                                              color: Colors.orange,
                                              size: 16,
                                            ),
                                            SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                'User has ${user['orders_count']} order(s). Deactivate instead of delete.',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.orange[800],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
