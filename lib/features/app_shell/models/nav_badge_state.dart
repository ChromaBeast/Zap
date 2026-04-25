class NavBadgeState {
  const NavBadgeState({
    this.friendsRequests = 0,
    this.transferRequests = 0,
    this.attentionTransfers = 0,
  });

  final int friendsRequests;
  final int transferRequests;
  final int attentionTransfers;

  int get friendsTabBadge => friendsRequests + transferRequests;

  int get historyTabBadge => attentionTransfers;
}
