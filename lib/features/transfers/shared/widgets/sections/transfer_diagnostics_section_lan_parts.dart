part of 'transfer_diagnostics_section.dart';

class _LanDiscoveryDiagnosticBlock extends StatelessWidget {
  const _LanDiscoveryDiagnosticBlock({
    required this.hostingPort,
    required this.endpoints,
  });

  final int? hostingPort;
  final List<LanDiscoveredEndpoint> endpoints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final subtleColor = theme.colorScheme.onSurface.withValues(alpha: 0.72);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hostingPort == null
              ? 'Advertising: inactive'
              : 'Advertising: active on port $hostingPort',
          style: textTheme.bodySmall?.copyWith(
            color: subtleColor,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 6),
        if (endpoints.isEmpty)
          Text(
            'No resolved _zap._tcp peers yet.',
            style: textTheme.bodySmall?.copyWith(
              color: subtleColor,
              height: 1.3,
            ),
          )
        else
          for (var i = 0; i < endpoints.length; i++) ...[
            _LanDiscoveryEndpointRow(endpoint: endpoints[i]),
            if (i < endpoints.length - 1)
              Divider(
                height: 14,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
              ),
          ],
      ],
    );
  }
}

class _LanDiscoveryEndpointRow extends StatelessWidget {
  const _LanDiscoveryEndpointRow({required this.endpoint});

  final LanDiscoveredEndpoint endpoint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detailStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
      height: 1.3,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          endpoint.displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${endpoint.host}:${endpoint.port} | ${endpoint.ownerUid} | ${endpoint.deviceId}',
          style: detailStyle,
        ),
        const SizedBox(height: 2),
        Text(
          'Service ${endpoint.serviceName} | v${endpoint.version}',
          style: detailStyle,
        ),
      ],
    );
  }
}
