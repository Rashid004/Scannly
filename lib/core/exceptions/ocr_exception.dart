import 'app_exception.dart';

class OcrException extends AppException {
  const OcrException(super.message, {super.code});

  factory OcrException.noTextFound() =>
      const OcrException('No text found in the image. Try a clearer image.', code: 'no_text');

  factory OcrException.imageTooLarge() =>
      const OcrException('Image is too large. Please choose a smaller image.', code: 'image_too_large');

  factory OcrException.unsupportedFormat() =>
      const OcrException('Image format not supported. Use JPG or PNG.', code: 'unsupported_format');
}
