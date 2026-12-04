// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/network_device.dart';
import '../models/cable.dart';
import '../providers/topology_provider.dart';

class TopologyCanvas extends ConsumerWidget {
  const TopologyCanvas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(topologyProvider);
    return InteractiveViewer(
      boundaryMargin: const EdgeInsets.all(2000), minScale: 0.2, maxScale: 4.0, constrained: false,
      child: GestureDetector(
        onTapDown: (_) => ref.read(topologyProvider.notifier).selectDevice(null),
        child: SizedBox(
          width: 3000, height: 3000,
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: CablePainter(state.devices, state.cables))),
              ...state.devices.map((device) {
                final isSelected = state.selectedDeviceId == device.id;
                final isPdu = state.pduSourceId == device.id;
                return Positioned(
                  left: device.x, top: device.y,
                  child: GestureDetector(
                    onPanUpdate: (d) => ref.read(topologyProvider.notifier).updateDevicePosition(device.id, device.x + d.delta.dx, device.y + d.delta.dy),
                    onTap: () {
                      if (state.isSimulationMode) {
                        ref.read(topologyProvider.notifier).handleDeviceTapInSimulation(device.id);
                      } else {
                        ref.read(topologyProvider.notifier).selectDevice(device.id);
                      }
                    },
                    child: Container(
                      width: 76, height: 76,
                      decoration: BoxDecoration(
                        color: isSelected || isPdu ? Colors.blue.withOpacity(0.3) : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: isSelected || isPdu ? Border.all(color: Colors.blueAccent, width: 2) : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.computer, size: 34, color: isPdu ? Colors.amber : Colors.white),
                          Text(device.name, style: const TextStyle(color: Colors.white, fontSize: 11)),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class CablePainter extends CustomPainter {
  final List<NetworkDevice> devices;
  final List<Cable> cables;
  CablePainter(this.devices, this.cables);
  @override
  void paint(Canvas canvas, Size size) {
    final map = {for (var d in devices) d.id: d};
    final paint = Paint()..color = Colors.grey..strokeWidth = 3;
    for (var c in cables) {
      final a = map[c.deviceAId];
      final b = map[c.deviceBId];
      if (a != null && b != null) {
        canvas.drawLine(Offset(a.x + 38, a.y + 38), Offset(b.x + 38, b.y + 38), paint);
      }
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

