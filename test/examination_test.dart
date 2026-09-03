import 'package:flutter_test/flutter_test.dart';
import 'package:front/models/examination.dart';

void main() {
  group('Examination Model Tests', () {
    test('parses json correctly and handles types and status getters', () {
      final json = {
        'id': 1,
        'patient_id': 10,
        'name': 'Perfil 20 Completo',
        'type': 'laboratory',
        'examined_at': '2026-09-01',
        'laboratory_name': 'Laboratorio Pasteur',
        'findings': 'Glicemia: 95 mg/dL. Normal.',
        'status': 'completed',
        'files_count': 1,
        'files': [
          {
            'id': 100,
            'model_id': 1,
            'model_type': 'App\\Models\\Examination',
            'category': 'examination',
            'title': 'Reporte Pasteur',
            'filename': 'resultado.pdf',
            'mime_type': 'application/pdf',
            'size': 102400,
            'human_size': '100.00 KB',
            'is_image': false,
            'is_video': false,
            'stream_url': 'http://localhost/stream',
            'download_url': 'http://localhost/download',
          }
        ],
      };

      final exam = Examination.fromJson(json);

      expect(exam.id, 1);
      expect(exam.patientId, 10);
      expect(exam.name, 'Perfil 20 Completo');
      expect(exam.type, 'laboratory');
      expect(exam.isLaboratory, isTrue);
      expect(exam.isImaging, isFalse);
      expect(exam.prettyType, 'Laboratorio Clínico');
      expect(exam.isCompleted, isTrue);
      expect(exam.isPending, isFalse);
      expect(exam.prettyStatus, 'Completado');
      expect(exam.laboratoryName, 'Laboratorio Pasteur');
      expect(exam.findings, 'Glicemia: 95 mg/dL. Normal.');
      expect(exam.filesCount, 1);
      expect(exam.files.length, 1);
      expect(exam.files.first.filename, 'resultado.pdf');
    });

    test('handles cardiology and pending status', () {
      final json = {
        'id': 2,
        'patient_id': 10,
        'name': 'Ecocardiograma Doppler',
        'type': 'cardiology',
        'status': 'pending',
      };

      final exam = Examination.fromJson(json);

      expect(exam.isCardiology, isTrue);
      expect(exam.prettyType, 'Cardiología');
      expect(exam.isPending, isTrue);
      expect(exam.prettyStatus, 'Pendiente');
    });

    test('handles imaging and reviewed status', () {
      final json = {
        'id': 3,
        'patient_id': 10,
        'name': 'Ecografía Abdominal',
        'type': 'imaging',
        'status': 'reviewed',
      };

      final exam = Examination.fromJson(json);

      expect(exam.isImaging, isTrue);
      expect(exam.prettyType, 'Imagenología / Ecografía');
      expect(exam.isReviewed, isTrue);
      expect(exam.prettyStatus, 'Revisado');
    });

    test('serializes to json properly', () {
      final exam = Examination(
        id: 4,
        patientId: 12,
        name: 'Urocultivo',
        type: 'laboratory',
        examinedAt: DateTime(2026, 9, 2),
        laboratoryName: 'Lab San Rafael',
        findings: 'Negativo',
        status: 'completed',
      );

      final json = exam.toJson();

      expect(json['id'], 4);
      expect(json['patient_id'], 12);
      expect(json['name'], 'Urocultivo');
      expect(json['type'], 'laboratory');
      expect(json['examined_at'], '2026-09-02');
      expect(json['laboratory_name'], 'Lab San Rafael');
      expect(json['findings'], 'Negativo');
      expect(json['status'], 'completed');
    });
  });
}
