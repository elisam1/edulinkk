import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/assignment_model.dart';
import '../bloc/assignment_bloc.dart';
import '../bloc/assignment_event.dart';
import '../bloc/assignment_state.dart';

class AssignmentsScreen extends StatefulWidget {
  final String userId;
  final String userRole;
  final String? classId;
  final String? className;

  const AssignmentsScreen({
    super.key,
    required this.userId,
    required this.userRole,
    this.classId,
    this.className,
  });

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: widget.userRole == 'teacher' ? 3 : 2,
      vsync: this,
    );
    _loadAssignments();
  }

  void _loadAssignments() {
    if (widget.userRole == 'teacher') {
      context.read<AssignmentBloc>().add(LoadAssignments(
            teacherId: widget.userId,
          ));
    } else if (widget.userRole == 'student') {
      context.read<AssignmentBloc>().add(LoadAssignments(
            studentId: widget.userId,
            classIds: widget.classId != null ? [widget.classId!] : null,
          ));
    } else if (widget.classId != null) {
      context.read<AssignmentBloc>().add(LoadAssignments(
            classId: widget.classId,
          ));
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.className != null
            ? '${widget.className} Assignments'
            : 'Assignments'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            const Tab(text: 'Active'),
            const Tab(text: 'Completed'),
            if (widget.userRole == 'teacher') const Tab(text: 'Drafts'),
          ],
        ),
      ),
      body: BlocConsumer<AssignmentBloc, AssignmentState>(
        listener: (context, state) {
          if (state.status == AssignmentBlocStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Action completed successfully'),
                backgroundColor: Colors.green,
              ),
            );
          }
          if (state.status == AssignmentBlocStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: theme.colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status == AssignmentBlocStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildAssignmentList(state.publishedAssignments),
              _buildAssignmentList(state.closedAssignments),
              if (widget.userRole == 'teacher')
                _buildAssignmentList(state.draftAssignments),
            ],
          );
        },
      ),
      floatingActionButton: widget.userRole == 'teacher'
          ? FloatingActionButton.extended(
              onPressed: () => _showCreateAssignmentDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('New Assignment'),
            )
          : null,
    );
  }

  Widget _buildAssignmentList(List<AssignmentModel> assignments) {
    if (assignments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No assignments found',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadAssignments(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: assignments.length,
        itemBuilder: (context, index) {
          final assignment = assignments[index];
          return _AssignmentCard(
            assignment: assignment,
            userRole: widget.userRole,
            onTap: () => _showAssignmentDetails(context, assignment),
          );
        },
      ),
    );
  }

  void _showCreateAssignmentDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _CreateAssignmentSheet(
        teacherId: widget.userId,
        classId: widget.classId,
      ),
    );
  }

  void _showAssignmentDetails(
      BuildContext context, AssignmentModel assignment) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _AssignmentDetailsPage(
          assignment: assignment,
          userId: widget.userId,
          userRole: widget.userRole,
        ),
      ),
    );
  }
}

// Assignment Card Widget
class _AssignmentCard extends StatelessWidget {
  final AssignmentModel assignment;
  final String userRole;
  final VoidCallback onTap;

  const _AssignmentCard({
    required this.assignment,
    required this.userRole,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.assignment,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          assignment.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${assignment.subjectName} • ${assignment.className}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(assignment),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: assignment.isOverdue ? Colors.red : Colors.grey[500],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Due: ${assignment.dueDateFormatted}',
                    style: TextStyle(
                      color:
                          assignment.isOverdue ? Colors.red : Colors.grey[600],
                      fontSize: 13,
                      fontWeight: assignment.isOverdue
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.star_outline,
                    size: 16,
                    color: Colors.grey[500],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${assignment.totalPoints} pts',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              if (userRole == 'teacher') ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 16,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${assignment.submissionCount} submitted • ${assignment.gradedCount} graded',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(AssignmentModel assignment) {
    Color color;
    String text;

    if (assignment.isOverdue) {
      color = Colors.red;
      text = 'Overdue';
    } else {
      switch (assignment.status) {
        case AssignmentStatus.draft:
          color = Colors.grey;
          text = 'Draft';
          break;
        case AssignmentStatus.published:
          color = Colors.green;
          text = 'Active';
          break;
        case AssignmentStatus.closed:
          color = Colors.blue;
          text = 'Closed';
          break;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// Create Assignment Sheet
class _CreateAssignmentSheet extends StatefulWidget {
  final String teacherId;
  final String? classId;

  const _CreateAssignmentSheet({
    required this.teacherId,
    this.classId,
  });

  @override
  State<_CreateAssignmentSheet> createState() => _CreateAssignmentSheetState();
}

class _CreateAssignmentSheetState extends State<_CreateAssignmentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _pointsController = TextEditingController(text: '100');

  DateTime? _dueDate;
  bool _allowLateSubmission = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _pointsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                      'Create Assignment',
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

              // Title
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  hintText: 'Enter assignment title',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'Enter assignment instructions...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Due Date
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: Text(_dueDate != null
                    ? 'Due: ${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                    : 'Set due date'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _selectDueDate,
              ),
              const SizedBox(height: 16),

              // Points
              TextFormField(
                controller: _pointsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Total Points',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter total points';
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Allow Late Submission
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Allow late submissions'),
                value: _allowLateSubmission,
                onChanged: (value) {
                  setState(() => _allowLateSubmission = value);
                },
              ),
              const SizedBox(height: 24),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => _saveAssignment(asDraft: true),
                      child: const Text('Save Draft'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => _saveAssignment(asDraft: false),
                      child: _isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Publish'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 23, minute: 59),
      );

      if (time != null && mounted) {
        setState(() {
          _dueDate = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      } else {
        setState(() {
          _dueDate = DateTime(date.year, date.month, date.day, 23, 59);
        });
      }
    }
  }

  void _saveAssignment({required bool asDraft}) {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final assignment = AssignmentModel(
      id: '',
      title: _titleController.text,
      description: _descriptionController.text.isEmpty
          ? null
          : _descriptionController.text,
      classId: widget.classId ?? '',
      className: '',
      subjectId: '',
      subjectName: '',
      teacherId: widget.teacherId,
      teacherName: '',
      status: asDraft ? AssignmentStatus.draft : AssignmentStatus.published,
      dueDate: _dueDate,
      totalPoints: int.parse(_pointsController.text),
      allowLateSubmission: _allowLateSubmission,
      createdAt: DateTime.now(),
    );

    context
        .read<AssignmentBloc>()
        .add(CreateAssignment(assignment: assignment));
    Navigator.of(context).pop();
  }
}

// Assignment Details Page
class _AssignmentDetailsPage extends StatefulWidget {
  final AssignmentModel assignment;
  final String userId;
  final String userRole;

  const _AssignmentDetailsPage({
    required this.assignment,
    required this.userId,
    required this.userRole,
  });

  @override
  State<_AssignmentDetailsPage> createState() => _AssignmentDetailsPageState();
}

class _AssignmentDetailsPageState extends State<_AssignmentDetailsPage> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    if (widget.userRole == 'teacher') {
      context.read<AssignmentBloc>().add(
            LoadSubmissions(assignmentId: widget.assignment.id),
          );
      context.read<AssignmentBloc>().add(
            LoadAssignmentStats(assignmentId: widget.assignment.id),
          );
    } else if (widget.userRole == 'student') {
      context.read<AssignmentBloc>().add(
            LoadStudentSubmission(
              assignmentId: widget.assignment.id,
              studentId: widget.userId,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assignment Details'),
        actions: [
          if (widget.userRole == 'teacher')
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'publish':
                    context.read<AssignmentBloc>().add(
                          PublishAssignment(assignmentId: widget.assignment.id),
                        );
                    break;
                  case 'close':
                    context.read<AssignmentBloc>().add(
                          CloseAssignment(assignmentId: widget.assignment.id),
                        );
                    break;
                  case 'delete':
                    _confirmDelete(context);
                    break;
                }
              },
              itemBuilder: (context) => [
                if (widget.assignment.status == AssignmentStatus.draft)
                  const PopupMenuItem(
                    value: 'publish',
                    child: Text('Publish'),
                  ),
                if (widget.assignment.status == AssignmentStatus.published)
                  const PopupMenuItem(
                    value: 'close',
                    child: Text('Close'),
                  ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
        ],
      ),
      body: BlocBuilder<AssignmentBloc, AssignmentState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Assignment Info Card
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.assignment.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${widget.assignment.subjectName} • ${widget.assignment.className}',
                          style: TextStyle(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (widget.assignment.description != null) ...[
                          Text(
                            widget.assignment.description!,
                            style: const TextStyle(fontSize: 15),
                          ),
                          const SizedBox(height: 16),
                        ],
                        _buildInfoRow(
                          Icons.calendar_today,
                          'Due Date',
                          widget.assignment.dueDateFormatted,
                          isOverdue: widget.assignment.isOverdue,
                        ),
                        _buildInfoRow(
                          Icons.star_outline,
                          'Total Points',
                          '${widget.assignment.totalPoints}',
                        ),
                        _buildInfoRow(
                          Icons.access_time,
                          'Late Submissions',
                          widget.assignment.allowLateSubmission
                              ? 'Allowed'
                              : 'Not Allowed',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Teacher View - Submissions
                if (widget.userRole == 'teacher') ...[
                  if (state.stats != null) _buildStatsCard(state.stats!),
                  const SizedBox(height: 16),
                  const Text(
                    'Submissions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (state.submissions.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          'No submissions yet',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    )
                  else
                    ...state.submissions.map(
                      (submission) => _SubmissionCard(
                        submission: submission,
                        totalPoints: widget.assignment.totalPoints,
                        onGrade: () => _showGradeDialog(context, submission),
                      ),
                    ),
                ],

                // Student View - Submit
                if (widget.userRole == 'student') ...[
                  if (state.currentSubmission != null)
                    _buildSubmissionStatus(state.currentSubmission!)
                  else if (widget.assignment.status ==
                      AssignmentStatus.published)
                    _buildSubmitSection(context),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    bool isOverdue = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: isOverdue ? Colors.red : Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: isOverdue ? Colors.red : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(Map<String, dynamic> stats) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _buildStatItem(
              'Submitted',
              '${stats['total_submissions']}',
              Colors.blue,
            ),
            _buildStatItem(
              'Graded',
              '${stats['graded_count']}',
              Colors.green,
            ),
            _buildStatItem(
              'Pending',
              '${stats['pending_count']}',
              Colors.orange,
            ),
            if (stats['average_score'] != null)
              _buildStatItem(
                'Average',
                (stats['average_score'] as double).toStringAsFixed(1),
                Colors.purple,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmissionStatus(SubmissionModel submission) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  submission.status == SubmissionStatus.graded
                      ? Icons.check_circle
                      : Icons.schedule,
                  color: submission.status == SubmissionStatus.graded
                      ? Colors.green
                      : Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  'Your Submission - ${submission.status.displayName}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Submitted: ${submission.submittedDateFormatted}'),
            if (submission.isLate)
              const Text(
                'Late Submission',
                style: TextStyle(color: Colors.red),
              ),
            if (submission.pointsEarned != null) ...[
              const SizedBox(height: 8),
              Text(
                'Grade: ${submission.pointsEarned}/${widget.assignment.totalPoints}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            if (submission.feedback != null) ...[
              const SizedBox(height: 12),
              const Text(
                'Feedback:',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Text(submission.feedback!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitSection(BuildContext context) {
    final contentController = TextEditingController();

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Submit Your Work',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: contentController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Enter your answer or notes...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                context.read<AssignmentBloc>().add(SubmitAssignment(
                      assignmentId: widget.assignment.id,
                      studentId: widget.userId,
                      studentName: 'Student',
                      content: contentController.text,
                    ));
              },
              icon: const Icon(Icons.send),
              label: const Text('Submit'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showGradeDialog(BuildContext context, SubmissionModel submission) {
    final pointsController = TextEditingController(
      text: submission.pointsEarned?.toString() ?? '',
    );
    final feedbackController = TextEditingController(
      text: submission.feedback ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Grade - ${submission.studentName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pointsController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Points (out of ${widget.assignment.totalPoints})',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: feedbackController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Feedback',
                hintText: 'Enter feedback for student...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final points = int.tryParse(pointsController.text);
              if (points != null &&
                  points >= 0 &&
                  points <= widget.assignment.totalPoints) {
                context.read<AssignmentBloc>().add(GradeSubmission(
                      submissionId: submission.id,
                      pointsEarned: points,
                      feedback: feedbackController.text.isEmpty
                          ? null
                          : feedbackController.text,
                      gradedBy: widget.userId,
                    ));
                Navigator.of(dialogContext).pop();
              }
            },
            child: const Text('Save Grade'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Assignment'),
        content: const Text(
          'Are you sure you want to delete this assignment? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AssignmentBloc>().add(
                    DeleteAssignment(assignmentId: widget.assignment.id),
                  );
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// Submission Card
class _SubmissionCard extends StatelessWidget {
  final SubmissionModel submission;
  final int totalPoints;
  final VoidCallback onGrade;

  const _SubmissionCard({
    required this.submission,
    required this.totalPoints,
    required this.onGrade,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              _getStatusColor(submission.status).withValues(alpha: 0.1),
          child: Text(
            submission.studentName.substring(0, 1).toUpperCase(),
            style: TextStyle(
              color: _getStatusColor(submission.status),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(submission.studentName),
        subtitle: Row(
          children: [
            Text(submission.submittedDateFormatted),
            if (submission.isLate) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'Late',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ],
        ),
        trailing: submission.status == SubmissionStatus.graded
            ? Text(
                '${submission.pointsEarned}/$totalPoints',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              )
            : TextButton(
                onPressed: onGrade,
                child: const Text('Grade'),
              ),
        onTap: onGrade,
      ),
    );
  }

  Color _getStatusColor(SubmissionStatus status) {
    switch (status) {
      case SubmissionStatus.notSubmitted:
        return Colors.grey;
      case SubmissionStatus.submitted:
        return Colors.blue;
      case SubmissionStatus.late:
        return Colors.orange;
      case SubmissionStatus.graded:
        return Colors.green;
      case SubmissionStatus.returned:
        return Colors.purple;
    }
  }
}
