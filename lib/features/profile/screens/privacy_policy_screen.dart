import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/services/privacy_policy_repository.dart';
import 'package:zap/features/profile/utils/support_actions.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  final PrivacyPolicyRepository? repository;

  const PrivacyPolicyScreen({super.key, this.repository});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  late final PrivacyPolicyRepository _repository;
  late String _markdown;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? PrivacyPolicyRepository();
    _markdown = _repository.getLocalMarkdown();
    _refreshPolicy();
  }

  Future<void> _refreshPolicy() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    final fresh = await _repository.fetchLatestMarkdown();
    if (mounted) {
      setState(() {
        _markdown = fresh;
        _isRefreshing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      ambient: AmbientMode.breathe,
      ambientColor: AppTokens.signalPurple,
      padding: EdgeInsets.zero,
      safeArea: false,
      appBar: AppAppBar(
        titleText: 'Privacy policy',
        actions: [
          if (_isRefreshing)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(right: AppTokens.space16),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Check for updates',
              onPressed: _refreshPolicy,
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _refreshPolicy,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.space20,
                  AppTokens.space16,
                  AppTokens.space20,
                  AppTokens.space32,
                ),
                sliver: SliverList.list(
                  children: [
                    AppMarkdownView(markdown: _markdown),
                    const SizedBox(height: AppTokens.space24),
                    const _ContactCard(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppGlassCard(
      blur: 20,
      opacity: isDark ? 0.45 : 0.65,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Questions or Data Requests?',
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.textFor(context),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            SupportActions.supportEmail,
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context).withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          AppButton(
            label: 'Copy email',
            icon: Icons.copy_rounded,
            variant: AppButtonVariant.ghost,
            onTap: SupportActions.copySupportEmail,
          ),
        ],
      ),
    );
  }
}
