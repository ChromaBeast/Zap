import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/local_share/controllers/local_share_accept_policy.dart';

LocalIncomingRoute _route({
  String name = 'photo.jpg',
  int size = 1000,
  bool plan = false,
  bool same = false,
  bool quick = false,
  bool room = true,
  String? path,
}) =>
    LocalShareAcceptPolicy.route(
      fileName: name,
      size: size,
      autoPlanAccepts: plan,
      autoAcceptSameAccount: same,
      quickAccept: quick,
      roomForAutoAccept: room,
      relativePath: path,
    );

void main() {
  test('safe files follow the auto-accept settings', () {
    expect(_route(plan: true, same: true), LocalIncomingRoute.autoPlan);
    expect(_route(same: true), LocalIncomingRoute.autoSameAccount);
    expect(_route(quick: true), LocalIncomingRoute.quick);
    expect(_route(), LocalIncomingRoute.prompt);
  });

  test('no room blocks auto routes but not quick-accept', () {
    expect(
        _route(plan: true, same: true, room: false), LocalIncomingRoute.prompt);
    expect(_route(quick: true, room: false), LocalIncomingRoute.quick);
  });

  test('risky extensions always prompt', () {
    for (final name in ['setup.exe', 'a.APK', 'run.sh', 'x.exe. ']) {
      expect(_route(name: name, plan: true, same: true, quick: true),
          LocalIncomingRoute.prompt,
          reason: name);
    }
  });

  test('a risky relative path prompts even when the name looks safe', () {
    expect(_route(path: 'trip/setup.exe', plan: true, same: true, quick: true),
        LocalIncomingRoute.prompt);
    expect(_route(path: 'trip/photo.jpg', same: true),
        LocalIncomingRoute.autoSameAccount);
  });

  test('oversized files always prompt', () {
    expect(_route(size: 1024 * 1024 * 1024 + 1, plan: true, quick: true),
        LocalIncomingRoute.prompt);
    expect(_route(size: 1024 * 1024 * 1024, quick: true),
        LocalIncomingRoute.quick);
  });
}
