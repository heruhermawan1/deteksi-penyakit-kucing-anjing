// Stub kosong untuk platform yang tidak mendukung permission_handler
// (web, Windows, Linux, macOS). Conditional import di image_picker_service.dart
// akan memilih file ini ketika dart.library.html tersedia (= web).

// ignore_for_file: avoid_classes_with_only_static_members

class Permission {
  static final camera = _PermissionStub();
  static final photos = _PermissionStub();
  static final storage = _PermissionStub();
}

class _PermissionStub {
  Future<_StatusStub> request() async => _StatusStub();
  Future<_StatusStub> get status async => _StatusStub();
}

class _StatusStub {
  bool get isGranted => true;
  bool get isDenied => false;
  bool get isPermanentlyDenied => false;
  bool get isRestricted => false;
}

Future<void> openAppSettings() async {}
