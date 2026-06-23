import 'dart:async';
import 'dart:io';

import 'package:zap/shared/state/app_runtime.dart';

/// A pooled connection to a LAN device.
class _PooledConnection {
  _PooledConnection({
    required this.socket,
    required this.host,
    required this.port,
    required this.createdAt,
  });

  final Socket socket;
  final String host;
  final int port;
  final DateTime createdAt;
  DateTime lastUsedAt = DateTime.now();
  bool inUse = false;

  bool get isExpired => DateTime.now().difference(createdAt).inMinutes >= 5;
  bool get isIdle => !inUse && DateTime.now().difference(lastUsedAt).inSeconds >= 30;
}

/// Connection pool for LAN socket transfers.
/// 
/// Maintains reusable connections to reduce TCP slow-start penalty
/// and improve transfer latency for repeated transfers to the same device.
class LanConnectionPool extends AppResource {
  LanConnectionPool({
    this.maxConnectionsPerHost = 2,
    this.connectionTimeout = const Duration(seconds: 4),
    this.idleTimeout = const Duration(minutes: 2),
  });

  final int maxConnectionsPerHost;
  final Duration connectionTimeout;
  final Duration idleTimeout;

  final Map<String, _PooledConnection> _connections = {};
  final Map<String, Completer<Socket>> _waiters = {};
  Timer? _cleanupTimer;

  /// Gets a connection to the specified host:port.
  /// 
  /// If an existing connection is available, it will be reused.
  /// Otherwise, a new connection will be created.
  Future<Socket> acquire(String host, int port) async {
    final key = '$host:$port';
    
    // Check for existing available connection
    final existing = _connections[key];
    if (existing != null && !existing.inUse && !existing.isExpired) {
      existing.inUse = true;
      existing.lastUsedAt = DateTime.now();
      Zap.log('LanConnectionPool: reusing connection to $key');
      return existing.socket;
    }

    // Wait for in-use connection to become available
    if (existing != null && existing.inUse && !existing.isExpired) {
      final waiter = _waiters.putIfAbsent(key, () => Completer<Socket>());
      try {
        // Wait for the connection to be released or timeout
        final socket = await waiter.future.timeout(
          const Duration(seconds: 2),
          onTimeout: () => throw TimeoutException('Connection not available'),
        );
        return socket;
      } catch (_) {
        _waiters.remove(key);
        // Fall through to create new connection
      }
    }

    // Create new connection
    Zap.log('LanConnectionPool: creating new connection to $key');
    final socket = await Socket.connect(
      host,
      port,
      timeout: connectionTimeout,
    );
    
    final connection = _PooledConnection(
      socket: socket,
      host: host,
      port: port,
      createdAt: DateTime.now(),
    );
    connection.inUse = true;
    _connections[key] = connection;
    
    _startCleanupTimer();
    return socket;
  }

  /// Releases a connection back to the pool for reuse.
  void release(String host, int port, Socket socket) {
    final key = '$host:$port';
    final connection = _connections[key];
    
    if (connection != null && identical(connection.socket, socket)) {
      connection.inUse = false;
      connection.lastUsedAt = DateTime.now();
      
      // Notify waiters
      final waiter = _waiters.remove(key);
      if (waiter != null && !waiter.isCompleted) {
        connection.inUse = true;
        waiter.complete(socket);
      }
      
      Zap.log('LanConnectionPool: released connection to $key');
    } else {
      // Unknown connection, close it
      try {
        socket.destroy();
      } catch (_) {}
    }
  }

  /// Removes a connection from the pool (e.g., on error).
  void remove(String host, int port, Socket socket) {
    final key = '$host:$port';
    final connection = _connections[key];
    
    if (connection != null && identical(connection.socket, socket)) {
      _connections.remove(key);
      try {
        connection.socket.destroy();
      } catch (_) {}
      Zap.log('LanConnectionPool: removed connection to $key');
    }
  }

  /// Closes all connections to a specific host.
  void closeHost(String host, int port) {
    final key = '$host:$port';
    final connection = _connections.remove(key);
    if (connection != null) {
      try {
        connection.socket.destroy();
      } catch (_) {}
    }
    _waiters.remove(key);
  }

  /// Closes all connections in the pool.
  void closeAll() {
    for (final connection in _connections.values) {
      try {
        connection.socket.destroy();
      } catch (_) {}
    }
    _connections.clear();
    for (final waiter in _waiters.values) {
      if (!waiter.isCompleted) {
        waiter.completeError(StateError('Pool closed'));
      }
    }
    _waiters.clear();
    _cleanupTimer?.cancel();
    _cleanupTimer = null;
  }

  void _startCleanupTimer() {
    if (_cleanupTimer != null) return;
    _cleanupTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _cleanupExpired();
    });
  }

  void _cleanupExpired() {
    final keysToRemove = <String>[];
    
    for (final entry in _connections.entries) {
      final connection = entry.value;
      if (connection.isExpired || (connection.isIdle && !connection.inUse)) {
        keysToRemove.add(entry.key);
      }
    }
    
    for (final key in keysToRemove) {
      final connection = _connections.remove(key);
      if (connection != null) {
        try {
          connection.socket.destroy();
        } catch (_) {}
        Zap.log('LanConnectionPool: cleaned up expired connection to $key');
      }
    }
    
    if (_connections.isEmpty) {
      _cleanupTimer?.cancel();
      _cleanupTimer = null;
    }
  }

  @override
  void onClose() {
    closeAll();
    super.onClose();
  }
}
