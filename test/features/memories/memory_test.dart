import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/memories/domain/memory.dart';

void main() {
  final createdAt = DateTime(2026, 12, 12, 10, 30);

  group('MemoryDraft : règle 11 (photo, note ou audio)', () {
    test('brouillon vide → refusé', () {
      // Arrange
      const draft = MemoryDraft(title: 'Le forum');

      // Assert
      expect(draft.isValid, isFalse);
      expect(
        () => draft.toMemory(id: '1', createdAt: createdAt),
        throwsStateError,
      );
    });

    test('une note faite seulement d’espaces → refusée', () {
      expect(const MemoryDraft(note: '   ').isValid, isFalse);
    });

    test('une photo, une note ou un audio suffit', () {
      expect(const MemoryDraft(photoPath: 'photo.jpg').isValid, isTrue);
      expect(const MemoryDraft(note: 'Superbe vue').isValid, isTrue);
      expect(const MemoryDraft(audioPath: 'son.m4a').isValid, isTrue);
    });

    test('toMemory nettoie la note et le titre', () {
      // Arrange
      const draft = MemoryDraft(
        title: '  Capitole ',
        note: '  Trois temples  ',
        position: (lat: 35.24, lon: 9.12),
      );

      // Act
      final memory = draft.toMemory(id: 'm1', createdAt: createdAt);

      // Assert
      expect(memory.title, 'Capitole');
      expect(memory.note, 'Trois temples');
      expect(memory.position, (lat: 35.24, lon: 9.12));
      expect(memory.hasNote, isTrue);
      expect(memory.hasPhoto, isFalse);
    });

    test('copyWith peut retirer la photo', () {
      // Arrange
      const draft = MemoryDraft(photoPath: 'photo.jpg');

      // Act
      final withoutPhoto = draft.copyWith(photoPath: () => null);

      // Assert
      expect(withoutPhoto.photoPath, isNull);
      expect(withoutPhoto.isValid, isFalse);
    });
  });

  group('Memory.displayTitle', () {
    test('titre du joueur, sinon nom de l’étape, sinon « Souvenir »', () {
      expect(
        Memory(id: '1', createdAt: createdAt, title: 'Ma photo').displayTitle,
        'Ma photo',
      );
      expect(
        Memory(
          id: '2',
          createdAt: createdAt,
          stepName: 'Le forum',
        ).displayTitle,
        'Le forum',
      );
      expect(Memory(id: '3', createdAt: createdAt).displayTitle, 'Souvenir');
    });
  });
}
