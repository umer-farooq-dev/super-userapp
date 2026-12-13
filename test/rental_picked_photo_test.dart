import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/models/picked_photo.dart';

void main() {
  late Directory directory;
  late File photo;
  final Uint8List bytes = Uint8List.fromList(List<int>.generate(2048, (int index) => index % 256));

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('picked_photo_test');
    photo = await File('${directory.path}/scaled_licence.JPG').writeAsBytes(bytes);
  });

  tearDown(() => directory.delete(recursive: true));

  test('a gallery photo reads like any other picked file', () async {
    final PickedPhoto picked = PickedPhoto(XFile(photo.path), bytes.length);

    expect(picked.name, 'scaled_licence.JPG');
    expect(picked.extension, 'JPG');
    expect(picked.path, photo.path);
    expect(picked.lengthSync(), 2048);
    expect(await picked.length(), 2048);
  });

  test('its contents are what gets uploaded, whole', () async {
    final PickedPhoto picked = PickedPhoto(XFile(photo.path), bytes.length);

    expect(await picked.readAsBytes(), bytes);
    final List<int> streamed = [await for (final Uint8List chunk in picked.readAsByteStream()) ...chunk];
    expect(streamed, bytes);
  });
}

// SUMMARY
// Checks a photo picked from the gallery stands in for a picked file: its name, extension, path and size are
// reported, and its bytes are read back whole for the upload.
