import 'port.dart';

enum DeviceType { pc, l2Switch, router, firewall, server }

class NetworkDevice {
  final String id;
  final String name;
  final DeviceType type;
  final double x;
  final double y;
  final List<Port> ports;
  final Map<String, dynamic> config;

  const NetworkDevice({
    required this.id,
    required this.name,
    required this.type,
    required this.x,
    required this.y,
    required this.ports,
    this.config = const {},
  });

  factory NetworkDevice.fromJson(Map<String, dynamic> json) {
    return NetworkDevice(
      id: json['id'] as String,
      name: json['name'] as String,
      type: DeviceType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => DeviceType.pc,
      ),
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      ports: (json['ports'] as List<dynamic>?)
              ?.map((p) => Port.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
      config: json['config'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'x': x,
      'y': y,
      'ports': ports.map((p) => p.toJson()).toList(),
      'config': config,
    };
  }

  NetworkDevice copyWith({
    String? id,
    String? name,
    DeviceType? type,
    double? x,
    double? y,
    List<Port>? ports,
    Map<String, dynamic>? config,
  }) {
    return NetworkDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      x: x ?? this.x,
      y: y ?? this.y,
      ports: ports ?? this.ports,
      config: config ?? this.config,
    );
  }
}
