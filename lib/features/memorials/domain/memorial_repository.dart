import 'memorial_model.dart';

/// Repository contract for coast-to-coast publicly documented hip-hop
/// historical memorial sites.
abstract class MemorialRepository {
  Future<List<HipHopMemorial>> fetchMemorials({
    MemorialRegion? region,
    String? searchQuery,
  });
}
