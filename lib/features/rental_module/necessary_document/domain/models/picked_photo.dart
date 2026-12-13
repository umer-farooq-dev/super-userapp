import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

base class PickedPhoto extends PlatformFile {
  @override
  final XFile xFile;
  final int _size;

  PickedPhoto(this.xFile, this._size);

  @override
  String get name => xFile.name;

  @override
  Uri get uri => Uri.file(xFile.path);

  @override
  int? lengthSync() => _size;

  @override
  Future<int?> length() async => _size;

  @override
  Future<Uint8List> readAsBytes() => xFile.readAsBytes();

  @override
  Stream<Uint8List> readAsByteStream() => xFile.openRead();
}

// SUMMARY
// A photo taken from the gallery, held as the same kind of picked file the file picker returns, so a photo and a
// document file are added to a rental document and uploaded in exactly the same way.
