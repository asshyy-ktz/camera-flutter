import 'package:permission_handler/permission_handler.dart';

/// The result of requesting a permission, decoupled from the plugin enum.
enum PermissionResult { granted, denied, permanentlyDenied }

/// Thin, testable wrapper around `permission_handler`.
///
/// Every method returns a [PermissionResult] so callers (blocs / pages) never
/// need to import the plugin directly, which also keeps them unit-testable by
/// swapping this service for a fake.
class PermissionService {
  const PermissionService();

  static PermissionResult _map(PermissionStatus status) {
    if (status.isGranted || status.isLimited) return PermissionResult.granted;
    if (status.isPermanentlyDenied || status.isRestricted) {
      return PermissionResult.permanentlyDenied;
    }
    return PermissionResult.denied;
  }

  Future<PermissionResult> requestCamera() async {
    return _map(await Permission.camera.request());
  }

  Future<PermissionResult> requestMicrophone() async {
    return _map(await Permission.microphone.request());
  }

  /// Requests photo-library access. On Android 13+ this maps to `photos`,
  /// on older Android to `storage`; `permission_handler` resolves this per OS.
  Future<PermissionResult> requestPhotos() async {
    return _map(await Permission.photos.request());
  }

  Future<PermissionResult> cameraStatus() async {
    return _map(await Permission.camera.status);
  }

  /// Opens the OS app-settings page (used for permanently-denied state).
  Future<bool> openSettings() => openAppSettings();
}
