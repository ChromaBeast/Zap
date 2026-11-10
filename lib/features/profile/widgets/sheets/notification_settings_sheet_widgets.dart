part of 'notification_settings_sheet.dart';

class _NotificationPreferenceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  const _NotificationPreferenceCard({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.textFor(context),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _NotificationPreferenceTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final WidgetStateProperty<Icon?>? thumbIcon;

  const _NotificationPreferenceTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.thumbIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
      child: AppToggle(
        label: title,
        subtitle: subtitle,
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}

class _OverrideEditorTile extends StatefulWidget {
  const _OverrideEditorTile({
    required this.title,
    required this.subtitle,
    required this.initial,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final NotificationPreferenceOverride? initial;
  final ValueChanged<NotificationPreferenceOverride> onChanged;

  @override
  State<_OverrideEditorTile> createState() => _OverrideEditorTileState();
}

class _OverrideEditorTileState extends State<_OverrideEditorTile> {
  bool _request = true;
  bool _progress = true;
  bool _completion = true;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _request = widget.initial?.requestAlertsEnabled ?? true;
    _progress = widget.initial?.progressAlertsEnabled ?? true;
    _completion = widget.initial?.completionAlertsEnabled ?? true;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: ExpansionTile(
        initiallyExpanded: _expanded,
        onExpansionChanged: (value) => setState(() => _expanded = value),
        tilePadding: EdgeInsets.zero,
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: AppTokens.mutedTextFor(context),
        collapsedIconColor: AppTokens.mutedTextFor(context),
        title: Text(
          widget.title,
          style: AppTokens.titleMd.copyWith(color: AppTokens.textFor(context)),
        ),
        subtitle: Text(
          widget.subtitle,
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.mutedTextFor(context),
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12, right: 8, bottom: 8),
            child: AppToggle(
              label: AppCopy.text('ui340586f3'),
              value: _request,
              onChanged: (value) {
                setState(() => _request = value);
                _emit();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 12, right: 8, bottom: 8),
            child: AppToggle(
              label: AppCopy.text('ui1a36a166'),
              value: _progress,
              onChanged: (value) {
                setState(() => _progress = value);
                _emit();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 12, right: 8, bottom: 8),
            child: AppToggle(
              label: AppCopy.text('uieb58d4c7'),
              value: _completion,
              onChanged: (value) {
                setState(() => _completion = value);
                _emit();
              },
            ),
          ),
        ],
      ),
    );
  }

  void _emit() {
    widget.onChanged(
      NotificationPreferenceOverride(
        requestAlertsEnabled: _request,
        progressAlertsEnabled: _progress,
        completionAlertsEnabled: _completion,
      ),
    );
  }
}
