import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../colors.dart';
import '../../admin/services/admin_service.dart';
import 'package:intl/intl.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  String? superAdminToken;
  String selectedAdmin = '';
  String selectedAction = '';
  DateTime? startDate;
  DateTime? endDate;
  List<Map<String, dynamic>> admins = [];
  List<Map<String, dynamic>> reportData = [];
  bool isLoading = false;
  String? error;
  bool exportMenuOpen = false;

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
      _loadAdmins();
    }
  }

  Future<void> _loadAdmins() async {
    if (superAdminToken == null) return;

    try {
      final usersList = await AdminService.getAllUsers(superAdminToken!);
      final adminUsers = usersList
          .where((user) => user['role'] == 'Admin' || user['role'] == 'admin')
          .toList();

      setState(() {
        admins = adminUsers;
      });
    } catch (e) {
      print('DEBUG: Error loading admins: $e');
      setState(() {
        admins = [];
      });
    }
  }

  Future<void> _fetchReport() async {
    // Validation: at least one date must be filled
    if (startDate == null && endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill at least Start Date or End Date.')),
      );
      return;
    }

    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      // Prepare parameters
      Map<String, dynamic> params = {};

      if (selectedAdmin.isNotEmpty) {
        params['admin_id'] = selectedAdmin;
      }

      if (selectedAction.isNotEmpty) {
        params['action'] = selectedAction;
      }

      if (startDate != null) {
        params['start_date'] = startDate!.toIso8601String();
      }

      if (endDate != null) {
        final end = DateTime(
            endDate!.year, endDate!.month, endDate!.day, 23, 59, 59, 999);
        params['end_date'] = end.toIso8601String();
      }

      // Call API to get report data
      final response =
          await AdminService.getReportData(superAdminToken!, params);

      setState(() {
        reportData = response;
        isLoading = false;
      });

      if (response.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No data found for the selected filter.')),
        );
      }
    } catch (e) {
      print('DEBUG: Error fetching report: $e');
      setState(() {
        error = 'Failed to fetch report data';
        reportData = [];
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch report data')),
      );
    }
  }

  Future<void> _handleExport(String type) async {
    setState(() {
      exportMenuOpen = false;
    });

    try {
      // Prepare parameters
      Map<String, dynamic> params = {};

      if (selectedAdmin.isNotEmpty) {
        params['admin_id'] = selectedAdmin;
      }

      if (selectedAction.isNotEmpty) {
        params['action'] = selectedAction;
      }

      if (startDate != null) {
        params['start_date'] = startDate!.toIso8601String();
      }

      if (endDate != null) {
        final end = DateTime(
            endDate!.year, endDate!.month, endDate!.day, 23, 59, 59, 999);
        params['end_date'] = end.toIso8601String();
      }

      // Call API to export report
      await AdminService.exportReport(superAdminToken!, type, params);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Report exported successfully as $type'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('DEBUG: Error exporting report: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Failed to export report'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate
          ? (startDate ?? DateTime.now())
          : (endDate ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.dark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          startDate = picked;
        } else {
          endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text('Admin Reports'),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchReport,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filter Form Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.dark.withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Admin Filter
                    Text(
                      'Admin',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedAdmin.isEmpty ? null : selectedAdmin,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.primary),
                        ),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      hint: Text('All'),
                      items: [
                        DropdownMenuItem<String>(
                          value: '',
                          child: Text('All'),
                        ),
                        ...admins.map((admin) => DropdownMenuItem<String>(
                              value: admin['id'].toString(),
                              child: Text(admin['full_name'] ??
                                  admin['name'] ??
                                  'Unknown'),
                            )),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedAdmin = value ?? '';
                        });
                      },
                    ),
                    SizedBox(height: 20),

                    // Action Filter
                    Text(
                      'Action',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedAction.isEmpty ? null : selectedAction,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.primary),
                        ),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      hint: Text('All'),
                      items: [
                        DropdownMenuItem<String>(
                          value: '',
                          child: Text('All'),
                        ),
                        DropdownMenuItem<String>(
                          value: 'approved',
                          child: Text('Approved'),
                        ),
                        DropdownMenuItem<String>(
                          value: 'rejected',
                          child: Text('Rejected'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedAction = value ?? '';
                        });
                      },
                    ),
                    SizedBox(height: 20),

                    // Start Date
                    Text(
                      'Start Date',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    InkWell(
                      onTap: () => _selectDate(context, true),
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey.shade50,
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today,
                                color: Colors.grey.shade600, size: 20),
                            SizedBox(width: 12),
                            Text(
                              startDate != null
                                  ? DateFormat('MM/dd/yyyy').format(startDate!)
                                  : 'mm/dd/yyyy',
                              style: TextStyle(
                                color: startDate != null
                                    ? AppColors.dark
                                    : Colors.grey.shade500,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    // End Date
                    Text(
                      'End Date',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    InkWell(
                      onTap: () => _selectDate(context, false),
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey.shade50,
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today,
                                color: Colors.grey.shade600, size: 20),
                            SizedBox(width: 12),
                            Text(
                              endDate != null
                                  ? DateFormat('MM/dd/yyyy').format(endDate!)
                                  : 'mm/dd/yyyy',
                              style: TextStyle(
                                color: endDate != null
                                    ? AppColors.dark
                                    : Colors.grey.shade500,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 24),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _fetchReport,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 2,
                            ),
                            child: Text(
                              'Apply Filter',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: PopupMenuButton<String>(
                            onSelected: _handleExport,
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'pdf',
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Icon(Icons.picture_as_pdf,
                                          color: Colors.white, size: 16),
                                    ),
                                    SizedBox(width: 12),
                                    Text('Download PDF'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'csv',
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: AppColors.dark,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Icon(Icons.table_chart,
                                          color: Colors.white, size: 16),
                                    ),
                                    SizedBox(width: 12),
                                    Text('Download CSV'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'image',
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color:
                                            Color(0xFF4A2C20), // Coffee color
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Icon(Icons.image,
                                          color: Colors.white, size: 16),
                                    ),
                                    SizedBox(width: 12),
                                    Text('Download Image'),
                                  ],
                                ),
                              ),
                            ],
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 16),
                              decoration: BoxDecoration(
                                color: AppColors.dark,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.dark),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.download,
                                      color: Colors.white, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'Export',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),

              // Results Container
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.dark.withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: isLoading
                    ? SizedBox(
                        height: 200,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                  color: AppColors.primary),
                              SizedBox(height: 16),
                              Text('Loading...'),
                            ],
                          ),
                        ),
                      )
                    : error != null
                        ? SizedBox(
                            height: 200,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.error,
                                      size: 48, color: Colors.red),
                                  SizedBox(height: 16),
                                  Text(
                                    error!,
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : reportData.isEmpty
                            ? SizedBox(
                                height: 200,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.description,
                                          size: 48, color: Colors.grey),
                                      SizedBox(height: 16),
                                      Text(
                                        'No data found.',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Container(
                                  decoration: BoxDecoration(
                                    border:
                                        Border.all(color: Colors.grey.shade300),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    children: [
                                      // Table Header
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 12),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade50,
                                          border: Border(
                                            bottom: BorderSide(
                                                color: Colors.grey.shade300),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: 120,
                                              child: Text(
                                                'Admin Name',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.dark,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 12),
                                            SizedBox(
                                              width: 80,
                                              child: Text(
                                                'Order ID',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.dark,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 12),
                                            SizedBox(
                                              width: 120,
                                              child: Text(
                                                'Model Name',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.dark,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 12),
                                            SizedBox(
                                              width: 90,
                                              child: Text(
                                                'Status',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.dark,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 12),
                                            SizedBox(
                                              width: 120,
                                              child: Text(
                                                'Reason',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.dark,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 12),
                                            SizedBox(
                                              width: 120,
                                              child: Text(
                                                'Date/Time',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.dark,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Table Rows
                                      ...reportData
                                          .map((row) => Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                    vertical: 12),
                                                decoration: BoxDecoration(
                                                  border: Border(
                                                    bottom: BorderSide(
                                                        color: Colors
                                                            .grey.shade200),
                                                  ),
                                                ),
                                                child: Row(
                                                  children: [
                                                    SizedBox(
                                                      width: 120,
                                                      child: Text(
                                                        row['admin_name'] ??
                                                            '-',
                                                        style: TextStyle(
                                                          color: AppColors.dark,
                                                          fontSize: 15,
                                                        ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                    SizedBox(width: 12),
                                                    SizedBox(
                                                      width: 80,
                                                      child: Text(
                                                        row['order_id']
                                                                ?.toString() ??
                                                            '-',
                                                        style: TextStyle(
                                                          color: AppColors.dark,
                                                          fontSize: 15,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 12),
                                                    SizedBox(
                                                      width: 120,
                                                      child: Text(
                                                        row['model_name'] ??
                                                            '-',
                                                        style: TextStyle(
                                                          color: AppColors.dark,
                                                          fontSize: 15,
                                                        ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                    SizedBox(width: 12),
                                                    SizedBox(
                                                      width: 90,
                                                      child: Container(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                horizontal: 6,
                                                                vertical: 3),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: (row['status']
                                                                      ?.toString()
                                                                      .toLowerCase() ==
                                                                  'approved'
                                                              ? Colors.green
                                                                  .shade100
                                                              : Colors.red
                                                                  .shade100),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                        child: Text(
                                                          (row['status'] ?? '-')
                                                              .toString()
                                                              .toUpperCase(),
                                                          style: TextStyle(
                                                            color: (row['status']
                                                                        ?.toString()
                                                                        .toLowerCase() ==
                                                                    'approved'
                                                                ? Colors.green
                                                                    .shade700
                                                                : Colors.red
                                                                    .shade700),
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                          textAlign:
                                                              TextAlign.center,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 12),
                                                    SizedBox(
                                                      width: 120,
                                                      child: Text(
                                                        row['reason'] ?? '-',
                                                        style: TextStyle(
                                                          color: AppColors.dark,
                                                          fontSize: 15,
                                                        ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                    SizedBox(width: 12),
                                                    SizedBox(
                                                      width: 120,
                                                      child: Text(
                                                        row['admin_action_time'] !=
                                                                null
                                                            ? DateFormat(
                                                                    'yyyy-MM-dd HH:mm')
                                                                .format(DateTime
                                                                    .parse(row[
                                                                        'admin_action_time']))
                                                            : '-',
                                                        style: TextStyle(
                                                          color: AppColors.dark,
                                                          fontSize: 15,
                                                        ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ))
                                          ,
                                    ],
                                  ),
                                ),
                              ),
              ),
              SizedBox(height: 24),

              // Footer
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Designed by: Xaliye Phones',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
