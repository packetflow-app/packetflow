enum NetworkProtocol { icmp, tcp, udp, arp, http, dns }

class Packet {
  final String id;
  final String sourceMac;
  final String destMac;
  final String sourceIp;
  final String destIp;
  final NetworkProtocol protocol;
  final Map<String, dynamic> payload;
  final double progress; // 0.0 to 1.0 along the cable
  final String currentCableId;
  final String fromDeviceId;
  final String toDeviceId;

  const Packet({
    required this.id,
    required this.sourceMac,
    required this.destMac,
    required this.sourceIp,
    required this.destIp,
    required this.protocol,
    this.payload = const {},
    this.progress = 0.0,
    required this.currentCableId,
    required this.fromDeviceId,
    required this.toDeviceId,
  });

  factory Packet.fromJson(Map<String, dynamic> json) {
    return Packet(
      id: json['id'] as String,
      sourceMac: json['sourceMac'] as String? ?? '',
      destMac: json['destMac'] as String? ?? '',
      sourceIp: json['sourceIp'] as String? ?? '',
      destIp: json['destIp'] as String? ?? '',
      protocol: NetworkProtocol.values.firstWhere(
        (e) => e.name == json['protocol'],
        orElse: () => NetworkProtocol.icmp,
      ),
      payload: json['payload'] as Map<String, dynamic>? ?? {},
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      currentCableId: json['currentCableId'] as String? ?? '',
      fromDeviceId: json['fromDeviceId'] as String? ?? '',
      toDeviceId: json['toDeviceId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sourceMac': sourceMac,
      'destMac': destMac,
      'sourceIp': sourceIp,
      'destIp': destIp,
      'protocol': protocol.name,
      'payload': payload,
      'progress': progress,
      'currentCableId': currentCableId,
      'fromDeviceId': fromDeviceId,
      'toDeviceId': toDeviceId,
    };
  }

  Packet copyWith({
    String? id,
    String? sourceMac,
    String? destMac,
    String? sourceIp,
    String? destIp,
    NetworkProtocol? protocol,
    Map<String, dynamic>? payload,
    double? progress,
    String? currentCableId,
    String? fromDeviceId,
    String? toDeviceId,
  }) {
    return Packet(
      id: id ?? this.id,
      sourceMac: sourceMac ?? this.sourceMac,
      destMac: destMac ?? this.destMac,
      sourceIp: sourceIp ?? this.sourceIp,
      destIp: destIp ?? this.destIp,
      protocol: protocol ?? this.protocol,
      payload: payload ?? this.payload,
      progress: progress ?? this.progress,
      currentCableId: currentCableId ?? this.currentCableId,
      fromDeviceId: fromDeviceId ?? this.fromDeviceId,
      toDeviceId: toDeviceId ?? this.toDeviceId,
    );
  }
}
