import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/theme.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../auth/domain/auth_model.dart';
import '../domain/case_model.dart';
import 'cases_provider.dart';
import '../../../core/services/providers.dart';

class CasesScreen extends ConsumerStatefulWidget {
  const CasesScreen({super.key});

  @override
  ConsumerState<CasesScreen> createState() => _CasesScreenState();
}

class _CasesScreenState extends ConsumerState<CasesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _getStatusColor(CaseStatus status) {
    switch (status) {
      case CaseStatus.open:
        return AppColors.openStatus;
      case CaseStatus.underInvestigation:
        return AppColors.investigationStatus;
      case CaseStatus.closed:
        return AppColors.closedStatus;
    }
  }

  Color _getPriorityColor(CasePriority priority) {
    switch (priority) {
      case CasePriority.high:
        return AppColors.highPriority;
      case CasePriority.medium:
        return AppColors.mediumPriority;
      case CasePriority.low:
        return AppColors.lowPriority;
    }
  }

  void _deleteCase(CaseModel caseModel) async {
    final authState = ref.read(authProvider);
    if (authState.user?.role != UserRole.admin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Access Denied: Only Admins can delete cases from the database.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.darkCard,
          title: const Text(
            'Confirm Deletion',
            style: TextStyle(color: AppColors.textWhite),
          ),
          content: Text(
            'Are you sure you want to delete case ${caseModel.caseId} permanently?',
            style: const TextStyle(color: AppColors.textLight),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textLight),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              child: const Text('Delete Permanently'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      final repo = ref.read(casesRepositoryProvider);
      await repo.deleteCase(caseModel.caseId);
      ref.invalidate(rawCasesStreamProvider); // Refresh
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Case ${caseModel.caseId} successfully deleted.'),
            backgroundColor: AppColors.closedStatus,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredCases = ref.watch(filteredCasesProvider);
    final filterState = ref.watch(casesFilterProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final textColor = isDark ? AppColors.textWhite : AppColors.darkBlueText;
    final subColor = isDark ? AppColors.textLight : AppColors.textDark;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 800;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top header bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cases Database',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Search, Filter, and Document Incidents',
                      style: TextStyle(color: subColor, fontSize: 14),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    context.push('/cases/new');
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Create New Case'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Search Bar & Filter buttons
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: TextStyle(color: textColor),
                    onChanged: (val) {
                      ref
                          .read(casesFilterProvider.notifier)
                          .setSearchQuery(val);
                    },
                    decoration: InputDecoration(
                      hintText:
                          'Search cases by ID, title, victim, suspect or location...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.textLight,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear,
                                color: AppColors.textLight,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                ref
                                    .read(casesFilterProvider.notifier)
                                    .setSearchQuery('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Sort Menu
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.sort,
                    color: isDark
                        ? AppColors.primaryTeal
                        : AppColors.primaryTealDark,
                  ),
                  tooltip: 'Sort list',
                  onSelected: (val) {
                    ref.read(casesFilterProvider.notifier).setSortBy(val);
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'date_desc',
                      child: Text('Date Filed (Newest)'),
                    ),
                    const PopupMenuItem(
                      value: 'date_asc',
                      child: Text('Date Filed (Oldest)'),
                    ),
                    const PopupMenuItem(
                      value: 'priority_desc',
                      child: Text('Priority (High to Low)'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Filter Badges
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  const Text(
                    'STATUS: ',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textLight,
                    ),
                  ),
                  for (final status in CaseStatus.values) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 6.0),
                      child: FilterChip(
                        label: Text(
                          status.displayName,
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: filterState.selectedStatuses.contains(status),
                        onSelected: (_) {
                          ref
                              .read(casesFilterProvider.notifier)
                              .toggleStatus(status);
                        },
                        selectedColor: _getStatusColor(status).withOpacity(0.2),
                        checkmarkColor: _getStatusColor(status),
                        labelStyle: TextStyle(
                          color: filterState.selectedStatuses.contains(status)
                              ? _getStatusColor(status)
                              : textColor,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 16),
                  const Text(
                    'PRIORITY: ',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textLight,
                    ),
                  ),
                  for (final priority in CasePriority.values) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 6.0),
                      child: FilterChip(
                        label: Text(
                          priority.displayName,
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: filterState.selectedPriorities.contains(
                          priority,
                        ),
                        onSelected: (_) {
                          ref
                              .read(casesFilterProvider.notifier)
                              .togglePriority(priority);
                        },
                        selectedColor: _getPriorityColor(
                          priority,
                        ).withOpacity(0.2),
                        checkmarkColor: _getPriorityColor(priority),
                        labelStyle: TextStyle(
                          color:
                              filterState.selectedPriorities.contains(priority)
                              ? _getPriorityColor(priority)
                              : textColor,
                        ),
                      ),
                    ),
                  ],
                  if (filterState.selectedStatuses.isNotEmpty ||
                      filterState.selectedPriorities.isNotEmpty) ...[
                    const SizedBox(width: 16),
                    TextButton(
                      onPressed: () {
                        ref.read(casesFilterProvider.notifier).resetFilters();
                      },
                      child: const Text(
                        'Reset All',
                        style: TextStyle(fontSize: 12, color: Colors.redAccent),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Cases Display Grid/List
            Expanded(
              child: filteredCases.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.folder_off_outlined,
                            color: subColor,
                            size: 64,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No cases matched the search criteria',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Try clearing filters or search strings.',
                            style: TextStyle(color: subColor, fontSize: 13),
                          ),
                        ],
                      ),
                    )
                  : isDesktop
                  ? _buildDesktopTable(
                      filteredCases,
                      context,
                      cardBg,
                      textColor,
                      borderColor,
                    )
                  : _buildMobileList(
                      filteredCases,
                      context,
                      cardBg,
                      textColor,
                      subColor,
                      borderColor,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopTable(
    List<CaseModel> cases,
    BuildContext context,
    Color cardBg,
    Color textColor,
    Color borderColor,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkCardSecondary
                : const Color(0xFFF1F5F9),
          ),
          columns: const [
            DataColumn(
              label: Text(
                'CASE ID',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            DataColumn(
              label: Text(
                'CASE TITLE',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            DataColumn(
              label: Text(
                'CRIME TYPE',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            DataColumn(
              label: Text(
                'PRIORITY',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            DataColumn(
              label: Text(
                'STATUS',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            DataColumn(
              label: Text(
                'DATE LOGGED',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            DataColumn(
              label: Text(
                'ACTIONS',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
          rows: cases.map((c) {
            return DataRow(
              cells: [
                DataCell(
                  InkWell(
                    onTap: () {
                      ref.read(selectedCaseIdProvider.notifier).state =
                          c.caseId;
                      context.push('/cases/${c.caseId}');
                    },
                    child: Text(
                      c.caseId,
                      style: const TextStyle(
                        color: AppColors.primaryTeal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                DataCell(Text(c.crimeType)),
                DataCell(_buildPriorityBadge(c.priority)),
                DataCell(_buildStatusBadge(c.status)),
                DataCell(Text(DateFormat('dd MMM yyyy').format(c.createdAt))),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        tooltip: 'Edit Details',
                        onPressed: () {
                          context.push('/cases/edit/${c.caseId}');
                        },
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: Colors.redAccent,
                        ),
                        tooltip: 'Delete Case',
                        onPressed: () => _deleteCase(c),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildMobileList(
    List<CaseModel> cases,
    BuildContext context,
    Color cardBg,
    Color textColor,
    Color subColor,
    Color borderColor,
  ) {
    return ListView.builder(
      itemCount: cases.length,
      itemBuilder: (context, index) {
        final c = cases[index];
        return Card(
          color: cardBg,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            onTap: () {
              ref.read(selectedCaseIdProvider.notifier).state = c.caseId;
              context.push('/cases/${c.caseId}');
            },
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  c.caseId,
                  style: const TextStyle(
                    color: AppColors.primaryTeal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  DateFormat('dd MMM yyyy').format(c.createdAt),
                  style: TextStyle(color: subColor, fontSize: 11),
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Text(
                  c.title,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Type: ${c.crimeType}',
                  style: TextStyle(color: subColor, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildPriorityBadge(c.priority),
                    const SizedBox(width: 8),
                    _buildStatusBadge(c.status),
                  ],
                ),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (val) {
                if (val == 'edit') {
                  context.push('/cases/edit/${c.caseId}');
                } else if (val == 'delete') {
                  _deleteCase(c);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit Case')),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text(
                    'Delete Case',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPriorityBadge(CasePriority priority) {
    Color color = _getPriorityColor(priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 0.5),
      ),
      child: Text(
        priority.displayName,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(CaseStatus status) {
    Color color = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 0.5),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
