// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'canvas/topology_canvas.dart';
import 'providers/topology_provider.dart';
import 'models/network_device.dart';

void main() => runApp(const PacketFlowApp());

class PacketFlowApp extends StatelessWidget {
  const PacketFlowApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const ProviderScope(
      child: MaterialApp(
        title: 'PacketFlow',
        home: HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(topologyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('PacketFlow • Network Simulator'),
        actions: [
          Row(
            children: [
              Text(state.isSimulationMode ? 'Sim' : 'Live', style: const TextStyle(fontWeight: FontWeight.bold)),
              Switch(value: state.isSimulationMode, onChanged: (v) => ref.read(topologyProvider.notifier).setSimulationMode(v)),
            ],
          ),
          IconButton(icon: const Icon(Icons.note_add), onPressed: () => ref.read(topologyProvider.notifier).newTopology()),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.grey[850], padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                _Btn(icon: Icons.near_me, label: 'Select', sel: state.activeTool == InteractionTool.select, onTap: () => ref.read(topologyProvider.notifier).setActiveTool(InteractionTool.select)),
                const SizedBox(width: 4),
                _Btn(icon: Icons.delete, label: 'Delete', sel: state.activeTool == InteractionTool.delete, onTap: () => ref.read(topologyProvider.notifier).setActiveTool(InteractionTool.delete)),
                const SizedBox(width: 4),
                _Btn(icon: Icons.linear_scale, label: 'Cable', sel: state.activeTool == InteractionTool.connectStraight, onTap: () => ref.read(topologyProvider.notifier).setActiveTool(InteractionTool.connectStraight)),
                const SizedBox(width: 4),
                _Btn(icon: Icons.mail, label: 'PDU', sel: state.activeTool == InteractionTool.pduPing, onTap: () => ref.read(topologyProvider.notifier).setActiveTool(InteractionTool.pduPing)),
                const Spacer(),
                if (state.isSimulationMode)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.event_note, size: 14),
                    label: Text('Events (${state.events.length})'),
                    onPressed: () => showModalBottomSheet(
                      context: context, backgroundColor: Colors.grey[900],
                      builder: (_) => Container(
                        padding: const EdgeInsets.all(16), height: 280,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Event List', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                            const Divider(color: Colors.grey),
                            Expanded(
                              child: ListView.builder(
                                itemCount: state.events.length,
                                itemBuilder: (_, i) {
                                  final ev = state.events[i];
                                  return ListTile(dense: true, title: Text('${ev.type}: ${ev.source} ➔ ${ev.destination}', style: const TextStyle(color: Colors.white, fontSize: 12)), subtitle: Text(ev.info, style: const TextStyle(color: Colors.blueAccent, fontSize: 11)));
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Expanded(child: TopologyCanvas()),
          Container(
            color: Colors.grey[850], height: 75,
            child: ListView(
              scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _Dock(icon: Icons.computer, label: 'PC', onTap: () => ref.read(topologyProvider.notifier).addDevice(DeviceType.pc, 200, 200)),
                _Dock(icon: Icons.hub, label: 'Switch', onTap: () => ref.read(topologyProvider.notifier).addDevice(DeviceType.l2Switch, 200, 200)),
                _Dock(icon: Icons.router, label: 'Router', onTap: () => ref.read(topologyProvider.notifier).addDevice(DeviceType.router, 200, 200)),
                _Dock(icon: Icons.dns, label: 'Server', onTap: () => ref.read(topologyProvider.notifier).addDevice(DeviceType.server, 200, 200)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final IconData icon; final String label; final bool sel; final VoidCallback onTap;
  const _Btn({required this.icon, required this.label, required this.sel, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(color: sel ? Colors.blue.withOpacity(0.4) : Colors.transparent, borderRadius: BorderRadius.circular(4)),
        child: Row(children: [Icon(icon, size: 14, color: Colors.white), const SizedBox(width: 3), Text(label, style: const TextStyle(color: Colors.white, fontSize: 10))]),
      ),
    );
  }
}

class _Dock extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap;
  const _Dock({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: Colors.grey[800], borderRadius: BorderRadius.circular(6)), child: Icon(icon, size: 20, color: Colors.white)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 9)),
          ],
        ),
      ),
    );
  }
}
