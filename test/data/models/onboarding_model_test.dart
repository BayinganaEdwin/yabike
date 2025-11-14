import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/data/models/onboarding_model.dart';

void main() {
  group('OnboardingModel', () {
    test('should create instance with required properties', () {
      // Arrange & Act
      const model = OnboardingModel(
        title: 'Test Title',
        description: 'Test Description',
        imagePath: 'assets/test.png',
      );

      // Assert
      expect(model.title, 'Test Title');
      expect(model.description, 'Test Description');
      expect(model.imagePath, 'assets/test.png');
    });

    test('should be immutable', () {
      // Arrange
      const model1 = OnboardingModel(
        title: 'Title',
        description: 'Description',
        imagePath: 'assets/image.png',
      );

      const model2 = OnboardingModel(
        title: 'Title',
        description: 'Description',
        imagePath: 'assets/image.png',
      );

      // Assert
      expect(model1.title, model2.title);
      expect(model1.description, model2.description);
      expect(model1.imagePath, model2.imagePath);
    });

    test('should support const constructor', () {
      // This test verifies that the model can be used in const contexts
      const models = [
        OnboardingModel(
          title: 'Title 1',
          description: 'Description 1',
          imagePath: 'assets/1.png',
        ),
        OnboardingModel(
          title: 'Title 2',
          description: 'Description 2',
          imagePath: 'assets/2.png',
        ),
      ];

      expect(models.length, 2);
      expect(models[0].title, 'Title 1');
      expect(models[1].title, 'Title 2');
    });
  });
}
