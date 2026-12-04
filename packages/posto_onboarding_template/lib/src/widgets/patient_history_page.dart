import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../models/prescription_visit.dart';
import '../services/auth_service.dart';
import '../services/prescription_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class PatientHistoryPage extends StatefulWidget {
  const PatientHistoryPage({super.key});

  @override
  State<PatientHistoryPage> createState() => _PatientHistoryPageState();
}

class _PatientHistoryPageState extends State<PatientHistoryPage> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _searchController = TextEditingController();
  final _service = PrescriptionService();
  final _authService = AuthService();
  List<PatientVisit> _visits = [];
  String _query = '';
  bool _isLoading = false;
  bool _isSearching = false;
  bool _useSupabase = true;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<PatientVisit> get _filteredVisits {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _visits;
    return _visits.where((visit) {
      return visit.patientName.toLowerCase().contains(q) ||
          visit.patientPhone.contains(q);
    }).toList();
  }

  Future<void> _search() async {
    final orgId = _authService.currentOrganizationId;
    if (orgId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No organization selected')),
      );
      return;
    }
    setState(() {
      _isSearching = true;
      _visits = [];
    });
    try {
      if (_useSupabase) {
        final results = await _service.searchFromSupabase(
          organizationId: orgId,
          patientName: _nameController.text.trim(),
          patientPhone: _phoneController.text.trim(),
        );
        if (!mounted) return;
        setState(() => _visits = results);
      } else {
        final results = await _service.searchVisits(
          organizationId: orgId,
          patientName: _nameController.text.trim(),
          patientPhone: _phoneController.text.trim(),
        );
        if (!mounted) return;
        setState(() => _visits = results);
      }
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _loadAll() async {
    final orgId = _authService.currentOrganizationId;
    if (orgId == null) return;
    setState(() => _isLoading = true);
    try {
      if (_useSupabase) {
        final visits = await _service.fetchFromSupabase(orgId);
        if (!mounted) return;
        setState(() => _visits = visits);
      } else {
        final visits = await _service.getVisitsForOrganization(orgId);
        if (!mounted) return;
        setState(() => _visits = visits);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Widget _buildImageWidget(PatientVisit visit,
      {double width = 56, double height = 56, BoxFit fit = BoxFit.cover}) {
    return FutureBuilder<Uint8List?>(
      future: _service.loadVisitImageBytes(visit),
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null || bytes.isEmpty) {
          return const CircleAvatar(
            child: Icon(Icons.description, color: Colors.white),
          );
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(bytes, width: width, height: height, fit: fit),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient History'),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          Switch(
            value: _useSupabase,
            onChanged: (val) {
              setState(() => _useSupabase = val);
              _loadAll();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                CustomTextField(
                  controller: _nameController,
                  label: 'Patient Name',
                  hint: 'Search by patient name',
                  prefixIcon: Icons.person,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  hint: 'Search by phone number',
                  prefixIcon: Icons.phone,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Search',
                        isLoading: _isSearching,
                        onPressed: _isSearching ? null : _search,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        text: 'All Visits',
                        isSecondary: true,
                        isLoading: _isLoading,
                        onPressed: _isLoading ? null : () {
                          _nameController.clear();
                          _phoneController.clear();
                          _loadAll();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search saved prescriptions',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.4),
              ),
            ),
          ),
          Expanded(
            child: _filteredVisits.isEmpty
                ? Center(
                    child: Text(
                      _query.isEmpty ? 'No visits found' : 'No matches found',
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredVisits.length,
                    itemBuilder: (context, index) {
                      final visit = _filteredVisits[index];
                      return _buildVisitCard(visit, theme);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitCard(PatientVisit visit, ThemeData theme) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: _buildImageWidget(visit),
        title: Text(
          visit.patientName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(visit.patientPhone),
            const SizedBox(height: 4),
            Text(
              '${_formatDate(visit.visitDate)}  •  ${visit.visitDate.hour.toString().padLeft(2, '0')}:${visit.visitDate.minute.toString().padLeft(2, '0')}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            if (!visit.synced)
              Text(
                'Pending sync',
                style: TextStyle(fontSize: 11, color: Colors.orange.shade600),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.visibility, color: Colors.blue),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => _PrescriptionImageView(visit: visit),
              ),
            );
          },
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class _PrescriptionImageView extends StatelessWidget {
  final PatientVisit visit;
  const _PrescriptionImageView({required this.visit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(visit.patientName),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  visit.patientName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(visit.patientPhone),
                const SizedBox(height: 4),
                Text(
                  '${visit.visitDate.year}-${visit.visitDate.month.toString().padLeft(2, '0')}-${visit.visitDate.day.toString().padLeft(2, '0')}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                if (!visit.synced)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Pending sync',
                      style: TextStyle(
                        color: Colors.orange.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: FutureBuilder<Uint8List?>(
                future: PrescriptionService().loadVisitImageBytes(visit),
                builder: (context, snapshot) {
                  final bytes = snapshot.data;
                  if (bytes != null && bytes.isNotEmpty) {
                    return InteractiveViewer(child: Image.memory(bytes));
                  }
                  return const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.image_not_supported,
                          size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('Image not available'),
                    ],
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
