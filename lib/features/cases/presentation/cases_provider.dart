import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/case_model.dart';
import '../../../core/services/providers.dart';

class CasesFilterState {
  final String searchQuery;
  final List<CaseStatus> selectedStatuses;
  final List<CasePriority> selectedPriorities;
  final String sortBy; // 'date_desc', 'date_asc', 'priority_desc'

  CasesFilterState({
    this.searchQuery = '',
    this.selectedStatuses = const [],
    this.selectedPriorities = const [],
    this.sortBy = 'date_desc',
  });

  CasesFilterState copyWith({
    String? searchQuery,
    List<CaseStatus>? selectedStatuses,
    List<CasePriority>? selectedPriorities,
    String? sortBy,
  }) {
    return CasesFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedStatuses: selectedStatuses ?? this.selectedStatuses,
      selectedPriorities: selectedPriorities ?? this.selectedPriorities,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

class CasesFilterNotifier extends StateNotifier<CasesFilterState> {
  CasesFilterNotifier() : super(CasesFilterState());

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void toggleStatus(CaseStatus status) {
    final list = List<CaseStatus>.from(state.selectedStatuses);
    if (list.contains(status)) {
      list.remove(status);
    } else {
      list.add(status);
    }
    state = state.copyWith(selectedStatuses: list);
  }

  void clearStatusFilter() {
    state = state.copyWith(selectedStatuses: []);
  }

  void togglePriority(CasePriority priority) {
    final list = List<CasePriority>.from(state.selectedPriorities);
    if (list.contains(priority)) {
      list.remove(priority);
    } else {
      list.add(priority);
    }
    state = state.copyWith(selectedPriorities: list);
  }

  void clearPriorityFilter() {
    state = state.copyWith(selectedPriorities: []);
  }

  void setSortBy(String sort) {
    state = state.copyWith(sortBy: sort);
  }

  void resetFilters() {
    state = CasesFilterState();
  }
}

final casesFilterProvider =
    StateNotifierProvider<CasesFilterNotifier, CasesFilterState>((ref) {
      return CasesFilterNotifier();
    });

// Watch raw cases stream
final rawCasesStreamProvider = StreamProvider<List<CaseModel>>((ref) {
  final repo = ref.watch(casesRepositoryProvider);
  return repo.watchCases();
});

// Filtered and sorted cases provider
final filteredCasesProvider = Provider<List<CaseModel>>((ref) {
  final rawCasesAsync = ref.watch(rawCasesStreamProvider);
  final filters = ref.watch(casesFilterProvider);

  return rawCasesAsync.when(
    data: (cases) {
      Iterable<CaseModel> result = cases;

      // Apply search query
      if (filters.searchQuery.isNotEmpty) {
        final query = filters.searchQuery.toLowerCase();
        result = result.where(
          (c) =>
              c.caseId.toLowerCase().contains(query) ||
              c.title.toLowerCase().contains(query) ||
              c.description.toLowerCase().contains(query) ||
              c.victim.toLowerCase().contains(query) ||
              c.suspect.toLowerCase().contains(query) ||
              c.crimeType.toLowerCase().contains(query) ||
              c.location.toLowerCase().contains(query),
        );
      }

      // Apply status filter
      if (filters.selectedStatuses.isNotEmpty) {
        result = result.where(
          (c) => filters.selectedStatuses.contains(c.status),
        );
      }

      // Apply priority filter
      if (filters.selectedPriorities.isNotEmpty) {
        result = result.where(
          (c) => filters.selectedPriorities.contains(c.priority),
        );
      }

      // Apply sorting
      final list = result.toList();
      if (filters.sortBy == 'date_desc') {
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } else if (filters.sortBy == 'date_asc') {
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      } else if (filters.sortBy == 'priority_desc') {
        list.sort((a, b) => b.priority.index.compareTo(a.priority.index));
      }

      return list;
    },
    loading: () => [],
    error: (_, _) => [],
  );
});

// Selected single case provider
final selectedCaseIdProvider = StateProvider<String?>((ref) => null);

final selectedCaseProvider = Provider<AsyncValue<CaseModel?>>((ref) {
  final selectedId = ref.watch(selectedCaseIdProvider);
  if (selectedId == null) return const AsyncValue.data(null);

  final rawCases = ref.watch(rawCasesStreamProvider);
  return rawCases.when(
    data: (cases) {
      try {
        final match = cases.firstWhere((c) => c.caseId == selectedId);
        return AsyncValue.data(match);
      } catch (_) {
        return const AsyncValue.data(null);
      }
    },
    loading: () => const AsyncValue.loading(),
    error: (err, stack) => AsyncValue.error(err, stack),
  );
});
