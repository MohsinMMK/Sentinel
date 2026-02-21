enum CameraStatus {
  live,
  offline,
  recording,
}

class CameraFeed {
  final String id;
  final String name;
  final CameraStatus status;
  final String imgUrl;

  CameraFeed({
    required this.id,
    required this.name,
    required this.status,
    required this.imgUrl,
  });
}
