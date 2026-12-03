enum CableType { straightThrough, crossOver, serial, console }

class Cable {
  final String id;
  final CableType type;
  final String deviceAId;
  final String portAId;
  final String deviceBId;
  final String portBId;

  const Cable({
    required this.id,
    required this.type,
    required this.deviceAId,
    required this.portAId,
    required this.deviceBId,
    required this.portBId,
  });

  factory Cable.fromJson(Map<String, dynamic> json) {
    return Cable(
      id: json['id'] as String,
      type: CableType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => CableType.straightThrough,
      ),
      deviceAId: json['deviceAId'] as String,
      portAId: json['portAId'] as String,
      deviceBId: json['deviceBId'] as String,
      portBId: json['portBId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'deviceAId': deviceAId,
      'portAId': portAId,
      'deviceBId': deviceBId,
      'portBId': portBId,
    };
  }

  Cable copyWith({
    String? id,
    CableType? type,
    String? deviceAId,
    String? portAId,
    String? deviceBId,
    String? portBId,
  }) {
    return Cable(
      id: id ?? this.id,
      type: type ?? this.type,
      deviceAId: deviceAId ?? this.deviceAId,
      portAId: portAId ?? this.portAId,
      deviceBId: deviceBId ?? this.deviceBId,
      portBId: portBId ?? this.portBId,
    );
  }
}
