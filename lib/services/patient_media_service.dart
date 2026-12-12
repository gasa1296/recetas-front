import 'dart:typed_data';
import 'api_client.dart';
import 'api_service.dart';
import '../models/pagination.dart';
import '../models/patient_media.dart';

class PatientMediaService {
  final IApiClient _api;

  PatientMediaService({IApiClient? api}) : _api = api ?? ApiService();

  Future<Paged<PatientMedia>> list(
    int patientId, {
    String? category,
    String? evolutionStage,
    String? search,
    int page = 1,
  }) async {
    final queryParams = <String, String>{
      'page': '$page',
    };
    if (category != null && category.isNotEmpty) {
      queryParams['category'] = category;
    }
    if (evolutionStage != null && evolutionStage.isNotEmpty) {
      queryParams['evolution_stage'] = evolutionStage;
    }
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }

    final response = await _api.get('/patients/$patientId/media', queryParams: queryParams);
    final items = (response['data'] as List)
        .map((j) => PatientMedia.fromJson(j))
        .toList();
    final meta = PaginationMeta.fromJson(response['meta'] as Map<String, dynamic>?);
    return Paged(items: items, meta: meta);
  }

  Future<PatientMedia> get(int patientId, int fileId) async {
    final response = await _api.get('/patients/$patientId/media/$fileId');
    return PatientMedia.fromJson(response['data']);
  }

  Future<PatientMedia> upload(
    int patientId, {
    List<int>? bytes,
    String? filePath,
    required String filename,
    required String category,
    String? title,
    String? description,
    String? evolutionStage,
  }) async {
    final fields = <String, String>{
      'category': category,
    };
    if (title != null && title.isNotEmpty) fields['title'] = title;
    if (description != null && description.isNotEmpty) fields['description'] = description;
    if (evolutionStage != null && evolutionStage.isNotEmpty) fields['evolution_stage'] = evolutionStage;

    final response = await _api.postMultipart(
      '/patients/$patientId/media',
      fileField: 'file',
      fileBytes: bytes,
      filePath: filePath,
      filename: filename,
      fields: fields,
    );

    return PatientMedia.fromJson(response['data']);
  }

  Future<PatientMedia> update(
    int patientId,
    int fileId, {
    String? category,
    String? title,
    String? description,
    String? evolutionStage,
  }) async {
    final body = <String, dynamic>{};
    if (category != null) body['category'] = category;
    if (title != null) body['title'] = title;
    if (description != null) body['description'] = description;
    if (evolutionStage != null) body['evolution_stage'] = evolutionStage;

    final response = await _api.put('/patients/$patientId/media/$fileId', body: body);
    return PatientMedia.fromJson(response['data']);
  }

  Future<void> delete(int patientId, int fileId) async {
    await _api.delete('/patients/$patientId/media/$fileId');
  }

  Future<Uint8List> downloadBytes(int patientId, int fileId) async {
    return _api.getBytes('/patients/$patientId/media/$fileId/stream');
  }
}
