import 'api_client.dart';
import 'api_service.dart';
import '../models/examination.dart';
import '../models/pagination.dart';
import '../models/patient_media.dart';

class ExaminationService {
  final IApiClient _api;

  ExaminationService({IApiClient? api}) : _api = api ?? ApiService();

  Future<Paged<Examination>> list(
    int patientId, {
    String? type,
    String? status,
    String? from,
    String? to,
    String? search,
    int page = 1,
  }) async {
    final queryParams = <String, String>{
      'page': '$page',
    };
    if (type != null && type.isNotEmpty) queryParams['type'] = type;
    if (status != null && status.isNotEmpty) queryParams['status'] = status;
    if (from != null && from.isNotEmpty) queryParams['from'] = from;
    if (to != null && to.isNotEmpty) queryParams['to'] = to;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    final response = await _api.get('/patients/$patientId/examinations', queryParams: queryParams);
    final items = (response['data'] as List)
        .map((j) => Examination.fromJson(j))
        .toList();
    final meta = PaginationMeta.fromJson(response['meta'] as Map<String, dynamic>?);
    return Paged(items: items, meta: meta);
  }

  Future<Examination> get(int patientId, int examinationId) async {
    final response = await _api.get('/patients/$patientId/examinations/$examinationId');
    return Examination.fromJson(response['data']);
  }

  Future<Examination> create(
    int patientId, {
    required String name,
    required String type,
    DateTime? examinedAt,
    String? laboratoryName,
    String? findings,
    String status = 'completed',
    List<int>? fileBytes,
    String? filename,
  }) async {
    if (fileBytes != null && filename != null) {
      final fields = <String, String>{
        'name': name,
        'type': type,
        'status': status,
      };
      if (examinedAt != null) {
        fields['examined_at'] = examinedAt.toIso8601String().split('T').first;
      }
      if (laboratoryName != null && laboratoryName.isNotEmpty) {
        fields['laboratory_name'] = laboratoryName;
      }
      if (findings != null && findings.isNotEmpty) {
        fields['findings'] = findings;
      }

      final response = await _api.postMultipart(
        '/patients/$patientId/examinations',
        fileField: 'file',
        fileBytes: fileBytes,
        filename: filename,
        fields: fields,
      );
      return Examination.fromJson(response['data']);
    } else {
      final body = <String, dynamic>{
        'name': name,
        'type': type,
        'status': status,
      };
      if (examinedAt != null) {
        body['examined_at'] = examinedAt.toIso8601String().split('T').first;
      }
      if (laboratoryName != null && laboratoryName.isNotEmpty) {
        body['laboratory_name'] = laboratoryName;
      }
      if (findings != null && findings.isNotEmpty) {
        body['findings'] = findings;
      }

      final response = await _api.post('/patients/$patientId/examinations', body: body);
      return Examination.fromJson(response['data']);
    }
  }

  Future<Examination> update(
    int patientId,
    int examinationId, {
    String? name,
    String? type,
    DateTime? examinedAt,
    String? laboratoryName,
    String? findings,
    String? status,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (type != null) body['type'] = type;
    if (examinedAt != null) body['examined_at'] = examinedAt.toIso8601String().split('T').first;
    if (laboratoryName != null) body['laboratory_name'] = laboratoryName;
    if (findings != null) body['findings'] = findings;
    if (status != null) body['status'] = status;

    final response = await _api.put('/patients/$patientId/examinations/$examinationId', body: body);
    return Examination.fromJson(response['data']);
  }

  Future<void> delete(int patientId, int examinationId) async {
    await _api.delete('/patients/$patientId/examinations/$examinationId');
  }

  Future<PatientMedia> addFile(
    int patientId,
    int examinationId, {
    required List<int> bytes,
    required String filename,
    String? title,
    String? description,
  }) async {
    final fields = <String, String>{};
    if (title != null && title.isNotEmpty) fields['title'] = title;
    if (description != null && description.isNotEmpty) fields['description'] = description;

    final response = await _api.postMultipart(
      '/patients/$patientId/examinations/$examinationId/files',
      fileField: 'file',
      fileBytes: bytes,
      filename: filename,
      fields: fields,
    );

    return PatientMedia.fromJson(response['data']);
  }

  Future<void> removeFile(int patientId, int examinationId, int fileId) async {
    await _api.delete('/patients/$patientId/examinations/$examinationId/files/$fileId');
  }
}
