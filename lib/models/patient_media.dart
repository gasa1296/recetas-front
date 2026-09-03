class PatientMedia {
  final int id;
  final int modelId;
  final String modelType;
  final String category;
  final String? title;
  final String? description;
  final String filename;
  final String? mimeType;
  final int? size;
  final String? humanSize;
  final bool isImage;
  final bool isVideo;
  final Map<String, dynamic> meta;
  final String? evolutionStage;
  final String streamUrl;
  final String downloadUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PatientMedia({
    required this.id,
    required this.modelId,
    required this.modelType,
    required this.category,
    this.title,
    this.description,
    required this.filename,
    this.mimeType,
    this.size,
    this.humanSize,
    this.isImage = false,
    this.isVideo = false,
    this.meta = const {},
    this.evolutionStage,
    required this.streamUrl,
    required this.downloadUrl,
    this.createdAt,
    this.updatedAt,
  });

  bool get isRx => category == 'rx';
  bool get isSkinLesion => category == 'skin_lesion';
  bool get isProcedureVideo => category == 'procedure_video';
  bool get isClinicalPhoto => category == 'clinical_photo';
  bool get isExamination => category == 'examination';

  String get prettyCategory {
    switch (category) {
      case 'rx':
        return 'Rayos X (RX)';
      case 'skin_lesion':
        return 'Lesión en Piel';
      case 'procedure_video':
        return 'Video Clínico';
      case 'clinical_photo':
        return 'Fotografía Clínica';
      case 'examination':
        return 'Examen Adjunto';
      default:
        return 'General';
    }
  }

  bool get isBeforeTreatment => evolutionStage == 'before_treatment';
  bool get isEvolutionControl => evolutionStage == 'evolution_control';
  bool get isAfterTreatment => evolutionStage == 'after_treatment';

  String get prettyEvolutionStage {
    switch (evolutionStage) {
      case 'before_treatment':
        return 'Antes de tratamiento';
      case 'evolution_control':
        return 'Control evolutivo';
      case 'after_treatment':
        return 'Posterior a tratamiento';
      default:
        return '';
    }
  }

  factory PatientMedia.fromJson(Map<String, dynamic> json) {
    return PatientMedia(
      id: json['id'],
      modelId: json['model_id'] ?? 0,
      modelType: json['model_type'] ?? '',
      category: json['category'] ?? 'general',
      title: json['title'],
      description: json['description'],
      filename: json['filename'] ?? '',
      mimeType: json['mime_type'],
      size: json['size'],
      humanSize: json['human_size'],
      isImage: json['is_image'] == true,
      isVideo: json['is_video'] == true,
      meta: json['meta'] is Map<String, dynamic> ? json['meta'] : {},
      evolutionStage: json['evolution_stage'],
      streamUrl: json['stream_url'] ?? '',
      downloadUrl: json['download_url'] ?? '',
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'model_id': modelId,
      'category': category,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      'filename': filename,
      if (mimeType != null) 'mime_type': mimeType,
      if (size != null) 'size': size,
      'is_image': isImage,
      'is_video': isVideo,
      'meta': meta,
      if (evolutionStage != null) 'evolution_stage': evolutionStage,
      'stream_url': streamUrl,
      'download_url': downloadUrl,
    };
  }
}
