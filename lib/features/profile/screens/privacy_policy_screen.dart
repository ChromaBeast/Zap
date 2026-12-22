import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/services/privacy_policy_repository.dart';
import 'package:zap/features/profile/utils/support_actions.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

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
      ambient: AmbientMode.none,
      ambientColor: AppTokens.signalPurple,
      padding: EdgeInsets.zero,
      safeArea: false,
      appBar: AppAppBar(
        contentMaxWidth: 760,
        titleText: AppCopy.text('ui37cb16ff'),
        actions: [
          if (_isRefreshing)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(right: AppTokens.space16),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: AppProgressIndicator(size: 18, strokeWidth: 2),
                ),
              ),
            )
          else
            AppIconButton(
              icon: LucideIcons.refresh_cw,
              tooltip: AppCopy.text('ui70ad7706'),
              onTap: _refreshPolicy,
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
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppMarkdownView(markdown: _markdown),
                          const SizedBox(height: AppTokens.space24),
                          const _ContactCard(),
                        ],
                      ),
                    ),
                  ),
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
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppCopy.text('uia620b366'),
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.textFor(context),
            ),
          ),
          const SizedBox(height: AppTokens.space2),
          Text(
            SupportActions.supportEmail,
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          AppButton(
            label: AppCopy.text('uif6458364'),
            icon: LucideIcons.copy,
            variant: AppButtonVariant.secondary,
            onTap: SupportActions.copySupportEmail,
          ),
        ],
      ),
    );
  }
}
