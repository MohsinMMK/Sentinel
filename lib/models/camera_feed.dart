enum CameraStatus {
  live,
  offline,
  recording,
}

final class CameraFeed {

  CameraFeed({
    required this.id,
    required this.name,
    required this.status,
    required this.imgUrl,
  });
  final String id;
  final String name;
  final CameraStatus status;
  final String imgUrl;
}
