import 'package:flutter_test/flutter_test.dart';
import 'package:govt_scheme_app/core/network/api_service.dart';
import 'package:govt_scheme_app/core/services/storage_service.dart';
import 'package:govt_scheme_app/models/application.dart';
import 'package:govt_scheme_app/repositories/application_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ResponseApiService extends ApiService {
  _ResponseApiService({required super.storageService, required this.response});

  final Object response;

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async => response;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('returns null when the API reports no saved draft', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final repository = ApplicationRepository(
      _ResponseApiService(
        storageService: storage,
        response: {'success': true, 'message': 'Draft retrieved', 'data': null},
      ),
    );

    expect(await repository.draft('scheme-1'), isNull);
  });

  test(
    'restores the scheme identifier for an application history entry',
    () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.create();
      final repository = ApplicationRepository(
        _ResponseApiService(
          storageService: storage,
          response: {
            'success': true,
            'data': {
              'id': 'application-1',
              'scheme_id': 'pmay-g',
              'scheme_name': 'PMAY-G',
              'status': 'draft',
              'application_data': {},
              'missing_required_fields': [],
              'missing_optional_fields': [],
            },
          },
        ),
      );

      final application = await repository.getApplication('application-1');

      expect(application.schemeId, 'pmay-g');
    },
  );

  test('parses JSON select options and profile keys', () {
    final field = ApplicationField.fromJson({
      'key': 'gender',
      'label': 'Gender',
      'type': 'select',
      'required': true,
      'profile_key': 'gender',
      'options': ['Male', 'Female', 'Transgender'],
    });

    expect(field.type, 'select');
    expect(field.profileKey, 'gender');
    expect(field.options.map((option) => option.value).toList(), [
      'Male',
      'Female',
      'Transgender',
    ]);
  });
}
