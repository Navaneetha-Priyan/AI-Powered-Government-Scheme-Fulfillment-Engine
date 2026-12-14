import 'document_intelligence.dart';

class ApplicationField {
  const ApplicationField({
    required this.key,
    required this.label,
    required this.required,
    required this.source,
    this.type = 'text',
    this.helpText = '',
    this.options = const [],
    this.editable = true,
    this.section = '',
    this.documentType,
    this.profileKey,
    this.labelTa,
  });
  final String key;
  final String label;
  final bool required;
  final String source;
  final String type;
  final String helpText;
  final List<ApplicationOption> options;
  final bool editable;
  final String section;
  final String? documentType;
  final String? profileKey;
  final String? labelTa;

  factory ApplicationField.fromJson(Map<String, dynamic> json) =>
      ApplicationField(
        key: (json['key'] ?? json['field_key']).toString(),
        label: json['label'].toString(),
        required: json['required'] == true,
        source: (json['source'] ?? 'manual').toString(),
        type: (json['field_type'] ?? json['type'] ?? 'text').toString(),
        helpText: (json['help_text'] ?? '').toString(),
        options: (json['options'] as List? ?? const [])
            .map(
              (item) => item is String
                  ? ApplicationOption(label: item, value: item)
                  : ApplicationOption.fromJson(
                      Map<String, dynamic>.from(item as Map),
                    ),
            )
            .toList(),
        editable: json['editable'] != false,
        section: (json['section'] ?? '').toString(),
        documentType: json['document_type']?.toString(),
        profileKey: json['profile_key']?.toString(),
        labelTa: json['label_ta']?.toString(),
      );
}

class ApplicationOption {
  const ApplicationOption({required this.label, required this.value});

  final String label;
  final String value;

  factory ApplicationOption.fromJson(Map<String, dynamic> json) =>
      ApplicationOption(
        label: json['label'].toString(),
        value: json['value'].toString(),
      );
}

class ApplicationRequirements {
  const ApplicationRequirements({
    required this.schemeName,
    required this.fields,
    required this.documents,
    required this.instructions,
    this.schemeId = '',
    this.formId = '',
    this.formName = '',
    this.formVersion = 0,
    this.description,
    this.formType = 'unavailable',
    this.verificationStatus = 'unverified',
    this.sourceUrl,
    this.applicationUrl,
    this.applicationType = 'application',
    this.applyChannel,
    this.officialUrl,
    this.disclaimer,
    this.available = false,
    this.availabilityMessage =
        'An application form is not currently available for this scheme.',
  });
  final String schemeId;
  final String schemeName;
  final List<ApplicationField> fields;
  final List<String> documents;
  final List<String> instructions;
  final String formId;
  final String formName;
  final int formVersion;
  final String? description;
  final String formType;
  final String verificationStatus;
  final String? sourceUrl;
  final String? applicationUrl;
  final String applicationType;
  final String? applyChannel;
  final String? officialUrl;
  final String? disclaimer;
  final bool available;
  final String availabilityMessage;

  factory ApplicationRequirements.fromJson(
    Map<String, dynamic> json,
  ) => ApplicationRequirements(
    schemeName: json['scheme_name'].toString(),
    schemeId: (json['scheme_id'] ?? '').toString(),
    formId: (json['form_id'] ?? '').toString(),
    formName: (json['form_name'] ?? '').toString(),
    formVersion: (json['form_version'] as num?)?.toInt() ?? 0,
    description: json['description']?.toString(),
    formType: (json['form_type'] ?? 'unavailable').toString(),
    verificationStatus: (json['verification_status'] ?? 'unverified')
        .toString(),
    sourceUrl: json['source_url']?.toString(),
    applicationUrl: json['application_url']?.toString(),
    applicationType: (json['application_type'] ?? 'application').toString(),
    applyChannel: json['apply_channel']?.toString(),
    officialUrl: json['official_url']?.toString(),
    disclaimer: json['disclaimer']?.toString(),
    available: json['available'] == true,
    availabilityMessage:
        (json['availability_message'] ??
                'An application form is not currently available for this scheme.')
            .toString(),
    fields: (json['fields'] as List? ?? const [])
        .whereType<Map>()
        .map(
          (item) => ApplicationField.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(),
    documents: (json['required_documents'] as List? ?? const [])
        .map((item) => item.toString())
        .toList(),
    instructions: (json['instructions'] as List? ?? const [])
        .map((item) => item.toString())
        .toList(),
  );
}

class CitizenApplication {
  const CitizenApplication({
    required this.id,
    required this.schemeName,
    required this.status,
    required this.data,
    required this.missingRequired,
    required this.missingOptional,
    this.schemeId = '',
    this.fileName,
    this.fieldSources = const {},
    this.fieldConflicts = const {},
    this.validationErrors = const {},
    this.completionPercentage = 0,
    this.requiresReview = false,
    this.generatedAt,
    this.validationStatus = 'incomplete',
    this.pdfDownloadUrl,
  });
  final String id;
  final String schemeId;
  final String schemeName;
  final String status;
  final Map<String, dynamic> data;
  final List<String> missingRequired;
  final List<String> missingOptional;
  final String? fileName;
  final Map<String, dynamic> fieldSources;
  final Map<String, dynamic> fieldConflicts;
  final Map<String, dynamic> validationErrors;
  final int completionPercentage;
  final bool requiresReview;
  final DateTime? generatedAt;
  final String validationStatus;
  final String? pdfDownloadUrl;

  factory CitizenApplication.fromJson(
    Map<String, dynamic> json,
  ) => CitizenApplication(
    id: json['id'].toString(),
    schemeId: (json['scheme_id'] ?? '').toString(),
    schemeName: json['scheme_name'].toString(),
    status: json['status'].toString(),
    data: Map<String, dynamic>.from(
      json['application_data'] as Map? ?? const {},
    ),
    missingRequired: (json['missing_required_fields'] as List? ?? const [])
        .map((item) => item.toString())
        .toList(),
    missingOptional: (json['missing_optional_fields'] as List? ?? const [])
        .map((item) => item.toString())
        .toList(),
    fileName: json['generated_file_name']?.toString(),
    fieldSources: Map<String, dynamic>.from(
      json['field_sources'] as Map? ?? const {},
    ),
    fieldConflicts: Map<String, dynamic>.from(
      json['field_conflicts'] as Map? ?? const {},
    ),
    validationErrors: Map<String, dynamic>.from(
      json['validation_errors'] as Map? ?? const {},
    ),
    completionPercentage: (json['completion_percentage'] as num?)?.toInt() ?? 0,
    requiresReview: json['requires_review'] == true,
    generatedAt: DateTime.tryParse(json['generated_at']?.toString() ?? ''),
    validationStatus: (json['validation_status'] ?? 'incomplete').toString(),
    pdfDownloadUrl: json['pdf_download_url']?.toString(),
  );
}

class ApplicationRecord {
  const ApplicationRecord({
    required this.id,
    required this.schemeId,
    required this.schemeName,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.generatedAt,
    this.fileName,
    this.completionPercentage = 0,
  });

  final String id;
  final String schemeId;
  final String schemeName;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? generatedAt;
  final String? fileName;
  final int completionPercentage;

  factory ApplicationRecord.fromJson(Map<String, dynamic> json) =>
      ApplicationRecord(
        id: json['id'].toString(),
        schemeId: json['scheme_id'].toString(),
        schemeName: json['scheme_name'].toString(),
        status: json['status'].toString(),
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
        updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? ''),
        generatedAt: DateTime.tryParse(json['generated_at']?.toString() ?? ''),
        fileName: json['generated_file_name']?.toString(),
        completionPercentage:
            (json['completion_percentage'] as num?)?.toInt() ?? 0,
      );
}

extension ApplicationFieldDocuments on ApplicationField {
  List<CitizenDocument> matchingDocuments(List<CitizenDocument> documents) {
    return documents
        .where(
          (document) =>
              document.type == documentType &&
              document.uploadStatus != 'failed',
        )
        .toList();
  }
}
