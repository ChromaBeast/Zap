import 'dart:async';
import 'dart:typed_data';
import 'package:nsd/nsd.dart' as nsd;
import 'package:uuid/uuid.dart';

class LocalDiscoveryService {
  final String _serviceType;

  LocalDiscoveryService({String serviceType = '_unishare._tcp'})
      : _serviceType = serviceType;
  final StreamController<List<nsd.Service>> _servicesController =
      StreamController.broadcast();
  final List<nsd.Service> _discoveredServices = [];
  nsd.Discovery? _discovery;
  nsd.Registration? _registration;

  Stream<List<nsd.Service>> get servicesStream => _servicesController.stream;

  Future<void> startDiscovery() async {
    _discoveredServices.clear();
    _servicesController.add([]);

    _discovery = await nsd.startDiscovery(_serviceType);
    _discovery!.addServiceListener((service, status) {
      if (status == nsd.ServiceStatus.found) {
        _discoveredServices.add(service);
        _servicesController.add(List.from(_discoveredServices));
      } else if (status == nsd.ServiceStatus.lost) {
        _discoveredServices.removeWhere((s) => s.name == service.name);
        _servicesController.add(List.from(_discoveredServices));
      }
    });
  }

  Future<void> stopDiscovery() async {
    await nsd.stopDiscovery(_discovery!);
    _discovery = null;
    _discoveredServices.clear();
    _servicesController.add([]);
  }

  Future<void> registerService(int port,
      {String? name, Map<String, Uint8List>? txt}) async {
    final serviceName = name ?? 'UniShare-${Uuid().v4().substring(0, 8)}';
    _registration = await nsd.register(
      nsd.Service(name: serviceName, type: _serviceType, port: port, txt: txt),
    );
  }

  Future<void> unregisterService() async {
    if (_registration != null) {
      await nsd.unregister(_registration!);
      _registration = null;
    }
  }
}
