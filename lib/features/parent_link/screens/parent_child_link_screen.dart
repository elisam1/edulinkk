import 'package:flutter/material.dart';
import '../../../data/models/parent_link_model.dart';
import '../../../data/repositories/parent_link_repository.dart';

class ParentChildLinkScreen extends StatefulWidget {
  final String userId;
  final String userRole;
  final String userName;
  final String userEmail;
  final String userPhone;

  const ParentChildLinkScreen({
    super.key,
    required this.userId,
    required this.userRole,
    required this.userName,
    required this.userEmail,
    required this.userPhone,
  });

  @override
  State<ParentChildLinkScreen> createState() => _ParentChildLinkScreenState();
}

class _ParentChildLinkScreenState extends State<ParentChildLinkScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ParentLinkRepository _repository = ParentLinkRepository();

  List<ParentStudentLinkModel> _links = [];
  List<ParentStudentLinkModel> _pendingRequests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: widget.userRole == 'admin' ? 3 : 2,
      vsync: this,
    );
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      if (widget.userRole == 'parent') {
        _links = await _repository.getParentLinks(widget.userId);
      } else if (widget.userRole == 'admin') {
        _links = await _repository.getAllLinks();
        _pendingRequests = await _repository.getPendingRequests();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.userRole == 'admin' ? 'Parent-Child Links' : 'My Children'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            const Tab(text: 'Linked'),
            const Tab(text: 'Pending'),
            if (widget.userRole == 'admin') const Tab(text: 'All'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildLinkedList(),
                _buildPendingList(),
                if (widget.userRole == 'admin') _buildAllList(),
              ],
            ),
      floatingActionButton: widget.userRole == 'parent'
          ? FloatingActionButton.extended(
              onPressed: () => _showLinkChildDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Link Child'),
            )
          : null,
    );
  }

  Widget _buildLinkedList() {
    final linkedChildren =
        _links.where((l) => l.status == LinkStatus.approved).toList();

    if (linkedChildren.isEmpty) {
      return _buildEmptyState(
        icon: Icons.family_restroom,
        title: 'No Linked Children',
        subtitle: widget.userRole == 'parent'
            ? 'Tap the button below to link your child'
            : 'No parent-child links have been approved yet',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: linkedChildren.length,
        itemBuilder: (context, index) {
          final link = linkedChildren[index];
          return _LinkedChildCard(
            link: link,
            userRole: widget.userRole,
            onRemove: () => _removeLink(link.id),
          );
        },
      ),
    );
  }

  Widget _buildPendingList() {
    final pendingLinks = widget.userRole == 'admin'
        ? _pendingRequests
        : _links.where((l) => l.status == LinkStatus.pending).toList();

    if (pendingLinks.isEmpty) {
      return _buildEmptyState(
        icon: Icons.pending_actions,
        title: 'No Pending Requests',
        subtitle: 'All link requests have been processed',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: pendingLinks.length,
        itemBuilder: (context, index) {
          final link = pendingLinks[index];
          return _PendingRequestCard(
            link: link,
            userRole: widget.userRole,
            onApprove: () => _approveLink(link.id),
            onReject: () => _showRejectDialog(context, link),
            onCancel: () => _removeLink(link.id),
          );
        },
      ),
    );
  }

  Widget _buildAllList() {
    if (_links.isEmpty) {
      return _buildEmptyState(
        icon: Icons.link_off,
        title: 'No Links',
        subtitle: 'No parent-child links exist yet',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _links.length,
        itemBuilder: (context, index) {
          final link = _links[index];
          return _AllLinksCard(
            link: link,
            onApprove: link.isPending ? () => _approveLink(link.id) : null,
            onReject:
                link.isPending ? () => _showRejectDialog(context, link) : null,
            onRemove: () => _removeLink(link.id),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showLinkChildDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _LinkChildSheet(
        parentId: widget.userId,
        parentName: widget.userName,
        parentEmail: widget.userEmail,
        parentPhone: widget.userPhone,
        repository: _repository,
        onSuccess: _loadData,
      ),
    );
  }

  Future<void> _approveLink(String linkId) async {
    try {
      await _repository.approveLink(
        linkId: linkId,
        approvedBy: widget.userId,
      );
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Link approved successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _showRejectDialog(BuildContext context, ParentStudentLinkModel link) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reject Link Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
                'Reject link between ${link.parentName} and ${link.studentName}?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                hintText: 'Enter reason for rejection...',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await _rejectLink(link.id, reasonController.text);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  Future<void> _rejectLink(String linkId, String? reason) async {
    try {
      await _repository.rejectLink(
        linkId: linkId,
        rejectedBy: widget.userId,
        reason: reason,
      );
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Link request rejected')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _removeLink(String linkId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Link'),
        content: const Text(
            'Are you sure you want to remove this link? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _repository.removeLink(linkId);
        await _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Link removed successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }
}

// Linked Child Card
class _LinkedChildCard extends StatelessWidget {
  final ParentStudentLinkModel link;
  final String userRole;
  final VoidCallback onRemove;

  const _LinkedChildCard({
    required this.link,
    required this.userRole,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
              child: Text(
                link.studentName.isNotEmpty
                    ? link.studentName[0].toUpperCase()
                    : '?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    link.studentName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (link.studentClass != null)
                    Text(
                      link.studentClass!,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      link.relationship.displayName,
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'remove') {
                  onRemove();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'view',
                  child: Row(
                    children: [
                      Icon(Icons.visibility),
                      SizedBox(width: 8),
                      Text('View Details'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'remove',
                  child: Row(
                    children: [
                      Icon(Icons.link_off, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Remove Link', style: TextStyle(color: Colors.red)),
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

// Pending Request Card
class _PendingRequestCard extends StatelessWidget {
  final ParentStudentLinkModel link;
  final String userRole;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onCancel;

  const _PendingRequestCard({
    required this.link,
    required this.userRole,
    this.onApprove,
    this.onReject,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = userRole == 'admin';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.pending,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isAdmin) ...[
                        Text(
                          link.parentName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'wants to link with',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                      Text(
                        link.studentName,
                        style: TextStyle(
                          fontWeight:
                              isAdmin ? FontWeight.w500 : FontWeight.w600,
                          fontSize: isAdmin ? 14 : 16,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Pending',
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (isAdmin)
              Row(
                children: [
                  Icon(Icons.email, size: 16, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    link.parentEmail,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.phone, size: 16, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    link.parentPhone,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (isAdmin) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onApprove,
                      child: const Text('Approve'),
                    ),
                  ),
                ] else ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onCancel,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                      child: const Text('Cancel Request'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// All Links Card (for admin)
class _AllLinksCard extends StatelessWidget {
  final ParentStudentLinkModel link;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback onRemove;

  const _AllLinksCard({
    required this.link,
    this.onApprove,
    this.onReject,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(link.status).withValues(alpha: 0.1),
          child: Icon(
            _getStatusIcon(link.status),
            color: _getStatusColor(link.status),
          ),
        ),
        title: Text('${link.parentName} → ${link.studentName}'),
        subtitle: Text(
          '${link.relationship.displayName} • ${link.status.displayName}',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'approve':
                onApprove?.call();
                break;
              case 'reject':
                onReject?.call();
                break;
              case 'remove':
                onRemove();
                break;
            }
          },
          itemBuilder: (context) => [
            if (link.isPending) ...[
              const PopupMenuItem(
                value: 'approve',
                child: Text('Approve'),
              ),
              const PopupMenuItem(
                value: 'reject',
                child: Text('Reject'),
              ),
            ],
            const PopupMenuItem(
              value: 'remove',
              child: Text('Remove', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(LinkStatus status) {
    switch (status) {
      case LinkStatus.pending:
        return Colors.orange;
      case LinkStatus.approved:
        return Colors.green;
      case LinkStatus.rejected:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(LinkStatus status) {
    switch (status) {
      case LinkStatus.pending:
        return Icons.pending;
      case LinkStatus.approved:
        return Icons.check_circle;
      case LinkStatus.rejected:
        return Icons.cancel;
    }
  }
}

// Link Child Sheet
class _LinkChildSheet extends StatefulWidget {
  final String parentId;
  final String parentName;
  final String parentEmail;
  final String parentPhone;
  final ParentLinkRepository repository;
  final VoidCallback onSuccess;

  const _LinkChildSheet({
    required this.parentId,
    required this.parentName,
    required this.parentEmail,
    required this.parentPhone,
    required this.repository,
    required this.onSuccess,
  });

  @override
  State<_LinkChildSheet> createState() => _LinkChildSheetState();
}

class _LinkChildSheetState extends State<_LinkChildSheet> {
  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();
  final _notesController = TextEditingController();

  StudentInfoModel? _selectedStudent;
  RelationshipType _relationship = RelationshipType.father;
  List<StudentInfoModel> _searchResults = [];
  bool _isSearching = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _searchController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _searchStudents(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    try {
      final results = await widget.repository.searchStudents(query);
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      setState(() => _isSearching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Link Child',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Search Student
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Search Student',
                  hintText: 'Enter name or admission number',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: _isSearching
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : null,
                ),
                onChanged: (value) => _searchStudents(value),
              ),

              // Search Results
              if (_searchResults.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final student = _searchResults[index];
                      return ListTile(
                        leading: CircleAvatar(
                          child: Text(student.initials),
                        ),
                        title: Text(student.name),
                        subtitle:
                            Text(student.className ?? student.email ?? ''),
                        onTap: () {
                          setState(() {
                            _selectedStudent = student;
                            _searchResults = [];
                            _searchController.text = student.name;
                          });
                        },
                      );
                    },
                  ),
                ),
              ],

              // Selected Student
              if (_selectedStudent != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: theme.colorScheme.primary,
                        child: Text(
                          _selectedStudent!.initials,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedStudent!.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            if (_selectedStudent!.className != null)
                              Text(
                                _selectedStudent!.className!,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 13,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _selectedStudent = null;
                            _searchController.clear();
                          });
                        },
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Relationship
              Text(
                'Relationship',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: RelationshipType.values.map((type) {
                  final isSelected = _relationship == type;
                  return ChoiceChip(
                    label: Text(type.displayName),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _relationship = type);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Notes
              TextField(
                controller: _notesController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Any additional information...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton(
                onPressed: _selectedStudent == null || _isSubmitting
                    ? null
                    : _submitRequest,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Send Link Request'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitRequest() async {
    if (_selectedStudent == null) return;

    setState(() => _isSubmitting = true);

    try {
      // Check if link already exists
      final exists = await widget.repository.linkExists(
        widget.parentId,
        _selectedStudent!.id,
      );

      if (exists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('A link request already exists for this student'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        setState(() => _isSubmitting = false);
        return;
      }

      await widget.repository.requestLink(
        parentId: widget.parentId,
        parentName: widget.parentName,
        parentEmail: widget.parentEmail,
        parentPhone: widget.parentPhone,
        studentId: _selectedStudent!.id,
        studentName: _selectedStudent!.name,
        studentClass: _selectedStudent!.className,
        relationship: _relationship,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      widget.onSuccess();
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Link request sent successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }

    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }
}
