import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../models/application.dart';
import '../models/document_intelligence.dart';
import '../repositories/application_repository.dart';

class ApplicationProvider extends ChangeNotifier {
  ApplicationProvider(this._repository);
  final ApplicationRepository _repository;
  ApplicationRequirements? requirementsData;
  CitizenApplication? application;
  List<CitizenDocument> documents = const [];
  List<ApplicationRecord> history = const [];
  bool loading = false;
  bool historyLoading = false;
  String? errorMessage;

  Future<void> begin(String schemeId, {String? applicationId}) async {
    requirementsData = null;
    application = null;
    documents = const [];
    loading = true;
    errorMessage = null;
    notifyListeners();
    try {
      if (applicationId != null) {
        application = await _repository.getApplication(applicationId);
        schemeId = application!.schemeId;
      }
      requirementsData = await _repository.requirements(schemeId);
      if (requirementsData!.available) {
        application ??= await _repository.draft(schemeId);
        application ??= await _repository.create(schemeId, {});
        if (requirementsData!.fields.any(
          (field) => field.type == 'document_upload',
        )) {
          documents = await _repository.documents();
        }
      }
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reloadDocuments() async {
    try {
      documents = await _repository.documents();
      errorMessage = null;
    } catch (error) {
      errorMessage = error.toString();
    }
    notifyListeners();
  }

  Future<void> loadHistory() async {
    historyLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      history = await _repository.myApplications();
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      historyLoading = false;
      notifyListeners();
    }
  }

  Future<void> update(Map<String, dynamic> data) async {
    final current = application;
    if (current == null) return;
    loading = true;
    notifyListeners();
    try {
      application = await _repository.update(current.id, data);
      errorMessage = null;
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> generate() async {
    final current = application;
    if (current == null) return;
    loading = true;
    notifyListeners();
    try {
      application = await _repository.generate(current.id);
      errorMessage = null;
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> validate() async {
    final current = application;
    if (current == null) return;
    loading = true;
    notifyListeners();
    try {
      application = await _repository.validate(current.id);
      errorMessage = null;
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<Uri?> savePdf() async {
    final current = application;
    if (current == null || current.fileName == null) return null;
    return savePdfFor(current.id, current.fileName!);
  }

  Future<Uri?> savePdfFor(String applicationId, String fileName) async {
    return FilePicker.saveFile(
      dialogTitle: 'Save application PDF',
      fileName: fileName,
      mimeType: 'application/pdf',
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      bytes: Uint8List.fromList(await _repository.pdf(applicationId)),
    );
  }

  Future<Uint8List> pdfBytes() async {
    final current = application;
    if (current == null) return Uint8List(0);
    return Uint8List.fromList(await _repository.pdf(current.id));
  }
}
