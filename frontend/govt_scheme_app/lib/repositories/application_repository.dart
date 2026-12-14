import '../core/constants/api_constants.dart';
import '../core/network/api_service.dart';
import '../models/application.dart';
import '../models/document_intelligence.dart';

class ApplicationRepository {
  ApplicationRepository(this._api);
  final ApiService _api;

  Map<String, dynamic> _data(dynamic response) {
    final payload = Map<String, dynamic>.from(response as Map);
    return Map<String, dynamic>.from(payload['data'] as Map? ?? payload);
  }

  Future<ApplicationRequirements> requirements(String schemeId) async =>
      ApplicationRequirements.fromJson(
        _data(await _api.get(ApiConstants.applicationForm(schemeId))),
      );
  Future<CitizenApplication> create(
    String schemeId,
    Map<String, dynamic> data,
  ) async => CitizenApplication.fromJson(
    _data(
      await _api.post(
        ApiConstants.applicationDrafts,
        data: {'scheme_id': schemeId, 'data': data},
      ),
    ),
  );
  Future<CitizenApplication?> draft(String schemeId) async {
    final payload = Map<String, dynamic>.from(
      await _api.get(ApiConstants.applicationDraft(schemeId)) as Map,
    );
    if (payload['data'] == null) return null;
    return CitizenApplication.fromJson(_data(payload));
  }

  Future<CitizenApplication> update(
    String id,
    Map<String, dynamic> data,
  ) async => CitizenApplication.fromJson(
    _data(
      await _api.put(
        ApiConstants.applicationDetail(id),
        data: {'data': data},
      ),
    ),
  );
  Future<CitizenApplication> getApplication(String id) async =>
      CitizenApplication.fromJson(
        _data(await _api.get(ApiConstants.applicationDetail(id))),
      );
  Future<List<ApplicationRecord>> myApplications() async {
    final response = Map<String, dynamic>.from(
      await _api.get(ApiConstants.myApplications) as Map,
    );
    final items = response['data'] as List? ?? const [];
    return items
        .whereType<Map>()
        .map(
          (item) => ApplicationRecord.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
  Future<CitizenApplication> generate(String id) async =>
      CitizenApplication.fromJson(
        _data(await _api.post(ApiConstants.applicationGenerate(id))),
      );
  Future<CitizenApplication> validate(String id) async =>
      CitizenApplication.fromJson(
        _data(await _api.post(ApiConstants.applicationValidate(id))),
      );
  Future<List<CitizenDocument>> documents() async {
    final response = _data(await _api.get(ApiConstants.intelligentDocuments));
    return (response['items'] as List? ?? const [])
        .whereType<Map>()
        .map(
          (item) => CitizenDocument.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }
  Future<List<int>> pdf(String id) =>
      _api.getBytes(ApiConstants.applicationPdf(id));
}
