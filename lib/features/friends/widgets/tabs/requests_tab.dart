import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/shared/state/app_runtime.dart';

class RequestsTab extends StatelessWidget {
  final FriendsFeatureState controller;

  const RequestsTab({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final incoming = controller.incomingRequests;
      final outgoing = controller.outgoingRequests;

      if (incoming.isEmpty && outgoing.isEmpty) {
        return const ZapEmptyState(
          title: 'No Pending Requests',
          subtitle: 'You have no incoming or outgoing friend requests.',
        );
      }

      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20, vertical: ZapTokens.space12),
        children: [
          if (incoming.isNotEmpty) ...[
            ZapSectionHeader(
              title: 'Incoming Requests',
              actionLabel: 'Accept All',
              onAction: controller.acceptAllIncomingRequests,
            ),
            const SizedBox(height: ZapTokens.space12),
            ...incoming.map((req) => _IncomingRequestItem(
                  key: ValueKey(req.id),
                  req: req,
                  onAccept: () => controller.acceptRequest(req),
                  onDecline: () => controller.rejectRequest(req),
                )),
            const SizedBox(height: ZapTokens.space24),
          ],
          if (outgoing.isNotEmpty) ...[
            const ZapSectionHeader(title: 'Sent Requests'),
            const SizedBox(height: ZapTokens.space12),
            ...outgoing.map((req) {
              final name = req.toEmail.isNotEmpty ? req.toEmail.split('@').first : 'Pending Friend';
              return Padding(
                padding: const EdgeInsets.only(bottom: ZapTokens.space8),
                child: ZapCard(
                  child: Row(
                    children: [
                      ZapAvatar(initials: name.substring(0, 1), size: 40),
                      const SizedBox(width: ZapTokens.space16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: ZapTokens.titleMd.copyWith(
                                color: ZapTokens.textFor(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              req.toEmail,
                              style: ZapTokens.bodyMd.copyWith(
                                color: ZapTokens.tertiaryTextFor(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ZapButton(
                        label: 'Cancel',
                        variant: ZapButtonVariant.ghost,
                        compact: true,
                        onTap: () => controller.cancelOutgoingRequest(req),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      );
    });
  }
}

class _IncomingRequestItem extends StatefulWidget {
  final FriendRequest req;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _IncomingRequestItem({
    super.key,
    required this.req,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  State<_IncomingRequestItem> createState() => _IncomingRequestItemState();
}

class _IncomingRequestItemState extends State<_IncomingRequestItem> with TickerProviderStateMixin {
  late final AnimationController _acceptController;
  late final AnimationController _declineController;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  bool _isAccepting = false;
  bool _isDeclining = false;
  bool _isCollapsed = false;

  @override
  void initState() {
    super.initState();
    _acceptController = AnimationController(vsync: this, duration: ZapMotion.normal);
    _slideAnimation = Tween<Offset>(begin: Offset.zero, end: const Offset(1.5, 0.0)).animate(
      CurvedAnimation(parent: _acceptController, curve: ZapMotion.spring),
    );

    _declineController = AnimationController(vsync: this, duration: ZapMotion.quick);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _declineController, curve: ZapMotion.ease),
    );
    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _declineController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _acceptController.dispose();
    _declineController.dispose();
    super.dispose();
  }

  void _handleAccept() {
    if (_isAccepting || _isDeclining) return;
    setState(() => _isAccepting = true);
    _acceptController.forward().then((_) {
      if (mounted) {
        setState(() => _isCollapsed = true);
        Future.delayed(const Duration(milliseconds: 150), widget.onAccept);
      }
    });
  }

  void _handleDecline() {
    if (_isAccepting || _isDeclining) return;
    setState(() => _isDeclining = true);
    _declineController.forward().then((_) {
      if (mounted) {
        setState(() => _isCollapsed = true);
        Future.delayed(const Duration(milliseconds: 150), widget.onDecline);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isCollapsed) return const SizedBox.shrink();

    final name = widget.req.fromDisplayName.isNotEmpty
        ? widget.req.fromDisplayName
        : widget.req.fromEmail.split('@').first;

    Widget cardContent = ZapCard(
      elevated: true,
      glow: _isAccepting ? ZapTokens.signalGreen : null,
      padding: const EdgeInsets.all(ZapTokens.space16),
      child: Column(
        children: [
          ZapAvatar(
            initials: name.substring(0, 1),
            size: 64, // Large avatar
          ),
          const SizedBox(height: ZapTokens.space12),
          Text(
            name,
            style: ZapTokens.titleLg.copyWith(
              color: ZapTokens.textFor(context),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Mutual friends: 3',
            style: ZapTokens.bodyMd.copyWith(
              color: ZapTokens.mutedTextFor(context),
            ),
          ),
          const SizedBox(height: ZapTokens.space16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ZapButton(
                label: 'Accept',
                variant: ZapButtonVariant.primary,
                compact: true,
                onTap: _handleAccept,
              ),
              const SizedBox(width: ZapTokens.space12),
              ZapButton(
                label: 'Decline',
                variant: ZapButtonVariant.ghost,
                compact: true,
                onTap: _handleDecline,
              ),
            ],
          ),
        ],
      ),
    );

    if (_isAccepting) {
      cardContent = SlideTransition(position: _slideAnimation, child: cardContent);
    } else if (_isDeclining) {
      cardContent = ScaleTransition(
        scale: _scaleAnimation,
        child: FadeTransition(opacity: _fadeAnimation, child: cardContent),
      );
    }

    return AnimatedSize(
      duration: ZapMotion.quick,
      curve: ZapMotion.ease,
      child: Padding(
        padding: const EdgeInsets.only(bottom: ZapTokens.space12),
        child: cardContent,
      ),
    );
  }
}
