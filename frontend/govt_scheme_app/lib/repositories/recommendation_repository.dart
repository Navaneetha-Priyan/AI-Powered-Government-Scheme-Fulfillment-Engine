import '../core/constants/api_constants.dart';
import '../core/network/api_service.dart';
import '../models/recommendation.dart';

class RecommendationRepository {
  RecommendationRepository(ApiService? apiService) : _apiService = apiService;

  final ApiService? _apiService;
  String _languageCode = 'en';

  void setLanguageCode(String languageCode) {
    _languageCode = languageCode.trim().toLowerCase() == 'ta' ? 'ta' : 'en';
  }

  Future<RecommendationSummary> getLatest() async {
    assert(_apiService != null, 'Use the real repository in app runtime');
    final response = await _apiService!.get(
      ApiConstants.recommendations,
      queryParameters: {'lang': _languageCode},
    );
    final data = _dataMap(response);
    return RecommendationSummary.fromJson(data);
  }

  Future<RecommendationSummary> generate({
    int limit = 5,
    String? category,
    String? state,
  }) async {
    assert(_apiService != null, 'Use the real repository in app runtime');
    final response = await _apiService!.postWithQuery(
      ApiConstants.recommendationGenerate,
      data: {
        'limit': limit,
        if (category != null && category.isNotEmpty) 'category': category,
        if (state != null && state.isNotEmpty) 'state': state,
      },
      queryParameters: {'lang': _languageCode},
      // Recommendation generation runs the full eligibility + ranking
      // pipeline (and, on a cold server, the one-time embedding-model load).
      // This is a single long-lived request -- NOT a retry -- so it needs a
      // generous receive timeout; otherwise the client times out at 20s while
      // the server is still working, producing the first-tap error/empty
      // state even though the backend eventually succeeds.
      receiveTimeout: const Duration(seconds: 90),
    );
    final data = _dataMap(response);
    return RecommendationSummary.fromJson(data);
  }

  Future<RecommendationSummary> refresh({
    int limit = 5,
    String? category,
    String? state,
  }) async {
    assert(_apiService != null, 'Use the real repository in app runtime');
    final response = await _apiService!.postWithQuery(
      ApiConstants.recommendationRefresh,
      data: {
        'limit': limit,
        if (category != null && category.isNotEmpty) 'category': category,
        if (state != null && state.isNotEmpty) 'state': state,
      },
      queryParameters: {'lang': _languageCode},
      // Same long-running pipeline as generate (see above).
      receiveTimeout: const Duration(seconds: 90),
    );
    final data = _dataMap(response);
    return RecommendationSummary.fromJson(data);
  }

  Future<RecommendationMatch> getRecommendation(String recommendationId) async {
    assert(_apiService != null, 'Use the real repository in app runtime');
    final response = await _apiService!.get(
      ApiConstants.recommendationDetail(recommendationId),
      queryParameters: {'lang': _languageCode},
    );
    final data = _dataMap(response);
    return RecommendationMatch.fromJson(data);
  }

  Future<List<RecommendationHistory>> getHistory({int limit = 20}) async {
    assert(_apiService != null, 'Use the real repository in app runtime');
    final response = await _apiService!.get(
      ApiConstants.recommendationHistory,
      queryParameters: {
        'limit': limit.toString(),
        'lang': _languageCode,
      },
    );
    return _historyList(response);
  }

  Map<String, dynamic> _dataMap(dynamic response) {
    final payload = response is Map<String, dynamic>
        ? response
        : <String, dynamic>{};
    return payload['data'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(payload['data'] as Map)
        : payload;
  }

  List<RecommendationHistory> _historyList(dynamic response) {
    final payload = response is Map<String, dynamic>
        ? response
        : <String, dynamic>{};
    final data = payload['data'] is List ? payload['data'] as List : const [];
    return data
        .whereType<Map>()
        .map(
          (item) =>
              RecommendationHistory.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }
}
