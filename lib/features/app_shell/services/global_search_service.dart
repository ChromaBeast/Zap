import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/app_shell/models/global_search_result.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/history/history_service.dart';

class GlobalSearchService extends AppResource {
  GlobalSearchService({
    DeviceService? deviceService,
    FriendsService? friendsService,
    HistoryService? historyService,
  })  : _deviceService = deviceService ?? AppResources.find<DeviceService>(),
        _friendsService = friendsService ?? AppResources.find<FriendsService>(),
        _historyService = historyService ?? AppResources.find<HistoryService>();

  final DeviceService _deviceService;
  final FriendsService _friendsService;
  final HistoryService _historyService;

  Future<List<GlobalSearchResult>> search(String rawQuery) async {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return const [];

    final results = <GlobalSearchResult>[];

    for (final device in _deviceService.myDevices) {
      final haystack = '${device.name} ${device.os}'.toLowerCase();
      final score = _score(query, haystack);
      if (score == 0) continue;
      results.add(
        GlobalSearchResult(
          id: 'device:${device.id}',
          type: GlobalSearchResultType.device,
          title: device.name,
          subtitle: 'My Device - ${device.os}',
          payload: device,
          score: score,
        ),
      );
    }

    for (final friend in _friendsService.friends) {
      final label = friend.friendDisplayName.trim().isNotEmpty
          ? friend.friendDisplayName
          : friend.friendEmail;
      final haystack = '$label ${friend.friendEmail}'.toLowerCase();
      final score = _score(query, haystack);
      if (score == 0) continue;
      results.add(
        GlobalSearchResult(
          id: 'friend:${friend.friendUserId}',
          type: GlobalSearchResultType.friend,
          title: label,
          subtitle: friend.friendEmail,
          payload: friend,
          score: score,
        ),
      );
    }

    final history = await _historyService.getHistory(limit: 120);
    for (final item in history) {
      final haystack =
          '${item.fileName} ${item.userOrDeviceName}'.toLowerCase();
      final score = _score(query, haystack);
      if (score == 0) continue;
      results.add(
        GlobalSearchResult(
          id: 'history:${item.id}',
          type: GlobalSearchResultType.history,
          title: item.fileName,
          subtitle: item.userOrDeviceName,
          payload: item,
          score: score,
        ),
      );
    }

    results.sort((left, right) => right.score.compareTo(left.score));
    return results;
  }

  int _score(String query, String haystack) {
    if (haystack == query) return 120;
    if (haystack.startsWith(query)) return 90;
    if (haystack.contains(query)) return 70;
    return 0;
  }
}
