import 'package:flutter_test/flutter_test.dart';
import 'package:front/models/patient_media.dart';

void main() {
  group('PatientMedia Model Tests', () {
    test('parses json correctly and exposes clinical categories and tags', () {
      final json = {
        'id': 10,
        'model_id': 5,
        'model_type': 'App\\Models\\Patient',
        'category': 'rx',
        'title': 'RX Tórax PA',
        'description': 'Sin consolidaciones activas',
        'filename': 'torax_rx.png',
        'mime_type': 'image/png',
        'size': 512000,
        'human_size': '500.00 KB',
        'is_image': true,
        'is_video': false,
        'meta': {
          'evolution_stage': 'before_treatment',
        },
        'evolution_stage': 'before_treatment',
        'stream_url': 'http://localhost/api/patients/5/media/10/stream',
        'download_url': 'http://localhost/api/patients/5/media/10/download',
        'created_at': '2026-09-10T14:30:00Z',
      };

      final media = PatientMedia.fromJson(json);

      expect(media.id, 10);
      expect(media.modelId, 5);
      expect(media.category, 'rx');
      expect(media.isRx, isTrue);
      expect(media.isSkinLesion, isFalse);
      expect(media.prettyCategory, 'Rayos X (RX)');
      expect(media.title, 'RX Tórax PA');
      expect(media.filename, 'torax_rx.png');
      expect(media.isImage, isTrue);
      expect(media.isVideo, isFalse);
      expect(media.evolutionStage, 'before_treatment');
      expect(media.isBeforeTreatment, isTrue);
      expect(media.isAfterTreatment, isFalse);
      expect(media.prettyEvolutionStage, 'Antes de tratamiento');
      expect(media.humanSize, '500.00 KB');
      expect(media.streamUrl, contains('/stream'));
    });

    test('handles skin lesion with after_treatment evolution tag', () {
      final json = {
        'id': 12,
        'model_id': 5,
        'model_type': 'App\\Models\\Patient',
        'category': 'skin_lesion',
        'title': 'Eritema brazo post-terapia',
        'filename': 'eritema.jpg',
        'mime_type': 'image/jpeg',
        'is_image': true,
        'is_video': false,
        'meta': {
          'evolution_stage': 'after_treatment',
        },
        'evolution_stage': 'after_treatment',
        'stream_url': 'http://localhost/api/patients/5/media/12/stream',
        'download_url': 'http://localhost/api/patients/5/media/12/download',
      };

      final media = PatientMedia.fromJson(json);

      expect(media.isSkinLesion, isTrue);
      expect(media.prettyCategory, 'Lesión en Piel');
      expect(media.isAfterTreatment, isTrue);
      expect(media.prettyEvolutionStage, 'Posterior a tratamiento');
    });

    test('handles procedure video category', () {
      final json = {
        'id': 15,
        'model_id': 8,
        'model_type': 'App\\Models\\Patient',
        'category': 'procedure_video',
        'title': 'Prueba de marcha',
        'filename': 'marcha.mp4',
        'mime_type': 'video/mp4',
        'is_image': false,
        'is_video': true,
        'stream_url': 'http://localhost/api/patients/8/media/15/stream',
        'download_url': 'http://localhost/api/patients/8/media/15/download',
      };

      final media = PatientMedia.fromJson(json);

      expect(media.isProcedureVideo, isTrue);
      expect(media.isVideo, isTrue);
      expect(media.isImage, isFalse);
      expect(media.prettyCategory, 'Video Clínico');
    });

    test('serializes to json properly', () {
      final media = PatientMedia(
        id: 20,
        modelId: 3,
        modelType: 'App\\Models\\Patient',
        category: 'rx',
        title: 'RX Cadera',
        filename: 'cadera.jpg',
        isImage: true,
        streamUrl: 'http://example.com/stream',
        downloadUrl: 'http://example.com/download',
      );

      final json = media.toJson();

      expect(json['id'], 20);
      expect(json['model_id'], 3);
      expect(json['category'], 'rx');
      expect(json['title'], 'RX Cadera');
      expect(json['filename'], 'cadera.jpg');
      expect(json['is_image'], isTrue);
    });
  });
}
