/// Public Dart entry point for the CamCat camera plugin.
///
/// Native camera capture is not implemented yet. This file intentionally
/// exposes no fake capture API; callers should use the app's guarded camera
/// service until the native CameraX/AVFoundation pipeline is completed.
library camcat_camera_platform;
