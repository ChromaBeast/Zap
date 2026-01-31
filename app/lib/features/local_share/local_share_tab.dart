import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/local_discovery_service.dart';
import 'package:nsd/nsd.dart';

class LocalShareTab extends StatefulWidget {
  const LocalShareTab({super.key});

  @override
  State<LocalShareTab> createState() => _LocalShareTabState();
}

class _LocalShareTabState extends State<LocalShareTab> {
  bool _isDiscovering = false;

  void _toggleDiscovery() async {
    final discoveryService =
        Provider.of<LocalDiscoveryService>(context, listen: false);
    if (_isDiscovering) {
      await discoveryService.stopDiscovery();
      await discoveryService.unregisterService();
    } else {
      await discoveryService.startDiscovery();
      await discoveryService.registerService(
          8080); // Using fixed port 8080 for simplicity in this step, or ephemeral
    }
    setState(() => _isDiscovering = !_isDiscovering);
  }

  @override
  Widget build(BuildContext context) {
    final discoveryService = Provider.of<LocalDiscoveryService>(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton.icon(
            onPressed: _toggleDiscovery,
            icon: Icon(_isDiscovering ? Icons.stop : Icons.radar),
            label: Text(_isDiscovering ? 'Stop Discovery' : 'Start Discovery'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              backgroundColor: _isDiscovering ? Colors.redAccent : null,
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<Service>>(
            stream: discoveryService.servicesStream,
            initialData: const [],
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              final services = snapshot.data ?? [];
              if (services.isEmpty) {
                return const Center(child: Text('No devices found nearby.'));
              }
              return ListView.builder(
                itemCount: services.length,
                itemBuilder: (context, index) {
                  final service = services[index];
                  return ListTile(
                    leading: const Icon(Icons.laptop),
                    title: Text(service.name ?? 'Unknown Device'),
                    subtitle:
                        Text('${service.host ?? "Unknown IP"}:${service.port}'),
                    trailing: const Icon(Icons.send),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content:
                                Text('Selected ${service.name} for transfer')),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
