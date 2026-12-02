import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/curated_memorial_repository.dart';
import '../domain/memorial_model.dart';

part 'memorials_controller.g.dart';

class MemorialsFilterState {
  const MemorialsFilterState({
    this.selectedRegion,
    this.searchQuery = '',
  });

  final MemorialRegion? selectedRegion;
  final String searchQuery;

  MemorialsFilterState copyWith({
    MemorialRegion? selectedRegion,
    bool clearRegion = false,
    String? searchQuery,
  }) {
    return MemorialsFilterState(
      selectedRegion:
          clearRegion ? null : (selectedRegion ?? this.selectedRegion),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

@Riverpod(keepAlive: true)
class MemorialsFilterController extends _$MemorialsFilterController {
  @override
  MemorialsFilterState build() => const MemorialsFilterState();

  void selectRegion(MemorialRegion? region) {
    state = state.copyWith(
      selectedRegion: region,
      clearRegion: region == null,
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }
}

@riverpod
Future<List<HipHopMemorial>> filteredMemorials(Ref ref) async {
  final filter = ref.watch(memorialsFilterControllerProvider);
  final repo = ref.watch(memorialRepositoryProvider);
  return repo.fetchMemorials(
    region: filter.selectedRegion,
    searchQuery: filter.searchQuery,
  );
}
