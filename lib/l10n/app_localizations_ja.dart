// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Zap';

  @override
  String get homeTitle => 'Zap';

  @override
  String get profileTitle => 'プロフィール';

  @override
  String get settingsTitle => '設定';

  @override
  String get historyTitle => '履歴';

  @override
  String get friendsTitle => 'フレンド';

  @override
  String get receiveTitle => '受信';

  @override
  String get sendTitle => '送信';

  @override
  String get themeTitle => 'テーマ';

  @override
  String get languageTitle => '言語';

  @override
  String get settingsLanguage => '言語';

  @override
  String get languageEnglish => '英語';

  @override
  String get languageHindi => 'ヒンディー語';

  @override
  String get trayOpenZap => 'Zapを開く';

  @override
  String get trayStatusTransferring => 'Zap — 転送中';

  @override
  String get trayStatusReady => 'Zap — 受信準備完了';

  @override
  String get trayCloseMessage => 'Zapはシステムトレイで実行中です。終了するにはトレイメニューを使ってください。';

  @override
  String get onboardingSkip => 'スキップ';

  @override
  String get onboardingContinue => '続ける';

  @override
  String get onboardingFinish => 'はじめる';

  @override
  String get onboardingSetupChecklist => 'セットアップチェックリストを実行';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'ステップ $step/$total';
  }

  @override
  String get onboardingDiscoverTitle => 'デバイスを見つける';

  @override
  String get onboardingDiscoverDescription =>
      '近くのデバイスがすぐに表示されます。ペアリングもパスワードも不要。タップするだけ。';

  @override
  String get onboardingSelectTitle => 'ファイルを選ぶ';

  @override
  String get onboardingSelectDescription => '写真、動画、ドキュメント。まとめて選んで一度に送信。';

  @override
  String get onboardingTransferTitle => 'すぐに転送';

  @override
  String get onboardingTransferDescription =>
      'ファイルが部屋の向こうへリアルタイムで届きます。クラウド不要、待ち時間なし。';

  @override
  String get onboardingVerifyTitle => '常に検証済み';

  @override
  String get onboardingVerifyDescription =>
      'すべての転送はエンドツーエンドで検証され、送信したとおりのファイルが届きます。';

  @override
  String get qrMyCodeTitle => 'マイQRコード';

  @override
  String get qrSetupNotReadyTitle => 'QRの準備ができていません';

  @override
  String get qrSetupNotReadyMessage => 'デバイスの登録が完了するまで待ってから、この画面をもう一度開いてください。';

  @override
  String get qrScanToConnect => 'スキャンして接続';

  @override
  String get qrConnectionCode => '接続コード';

  @override
  String get qrCopyConnectionCode => 'コードをコピー';

  @override
  String get qrConnectionCodeCopied => '接続コードをコピーしました';

  @override
  String get qrShowConnectionDetails => '接続の詳細を表示';

  @override
  String get qrHideConnectionDetails => '接続の詳細を非表示';

  @override
  String get qrConnectionDetailsWarning => 'このコードは接続したい相手にだけ共有してください。';

  @override
  String get ui4d2cf951 => '接続中…';

  @override
  String ui65393754(String p0) {
    return '受信中… $p0%';
  }

  @override
  String get ui76fc465e => '問題が発生しました';

  @override
  String get uife2079dc => 'Zap';

  @override
  String get ui2fce4529 => 'Signal';

  @override
  String get uidb9cc3e => 'Pulse';

  @override
  String get uib6e9217c => 'Bloom';

  @override
  String get ui7354314e => 'エレクトリックブルーに温かみのあるアンバーの転送アクセント。';

  @override
  String get uif39caff4 => 'パープルのソーシャルな輝きにブルーの接続アクセント。';

  @override
  String get ui3c45c2e2 => 'アンバーの動きに生き生きとしたグリーンの完了アクセント。';

  @override
  String get ui29cc3b47 => 'デイライト';

  @override
  String get ui3f412a9e => 'エクリプス';

  @override
  String get uifc321421 => 'ミッドナイト';

  @override
  String get uic2954bc2 => '戻る';

  @override
  String get uicd86acc3 => '閉じる';

  @override
  String get ui9c70263c => 'カラースウォッチ';

  @override
  String get ui35afca3b => 'キャンセル';

  @override
  String get uif28e14cf => '送信';

  @override
  String get uiabcd3a39 => 'ファイルを削除';

  @override
  String get uia0fee571 => 'ファイルの種類';

  @override
  String get ui1a36a166 => '進行状況';

  @override
  String get ui826bac69 => 'コードをコピー';

  @override
  String get ui5a13e946 => '検索をクリア';

  @override
  String get ui500e3555 => 'パスワードを表示';

  @override
  String get uicd577cde => 'パスワードを隠す';

  @override
  String get uid36a45c0 => '共有の準備ができていません。もう一度お試しください。';

  @override
  String get ui71ab25f5 => '選択した項目の一部を読み込めませんでした。';

  @override
  String get ui521fb838 => '選択したファイルを置き換えますか？';

  @override
  String get uif18a56fc => '現在の下書きはエクスプローラーのファイルに置き換えられます。';

  @override
  String get uie4d54f63 => '置き換える';

  @override
  String get uic7d473a => 'Zapを終了しますか？';

  @override
  String get uiac87c7d => '進行中の転送は中断されます。次にZapを開いたときに再試行できます。';

  @override
  String get uic7b3d356 => '終了';

  @override
  String get ui545ead3e => 'クリップボードが空です';

  @override
  String get uicdff6b87 => 'クリップボードを読み取れませんでした';

  @override
  String get uifbaf1b33 => '送信先を同期';

  @override
  String get ui2bb86d40 => 'デバイスと保存済みの送信先を読み込み中';

  @override
  String get ui4e570d50 => 'フレンドを同期';

  @override
  String get ui327af582 => 'フレンドと共有先を読み込み中';

  @override
  String get uiba669c74 => 'バックグラウンドで転送中';

  @override
  String get uic60cabbb => 'iOSでは約30秒までです。大きなファイルはアプリを開いたままにしてください。';

  @override
  String get uid3c61db7 => '通知センター';

  @override
  String get ui6d267c97 => 'すべて既読にする';

  @override
  String get ui797a9445 => 'すべてクリア';

  @override
  String get ui265915f3 => '閉じる';

  @override
  String get uib057c8ee => 'デバイスに送信';

  @override
  String get ui766a583e => '転送を開始';

  @override
  String get uif629ec3e => 'セットアップチェックリスト';

  @override
  String get ui27ad7c16 => 'クリップボードから貼り付け';

  @override
  String get ui381d190f => '通知';

  @override
  String get ui9cb97ca5 => '非表示にする';

  @override
  String get ui48363871 =>
      '再びオンにするまで、フレンドにはオフラインとして表示されます。自分で開始した転送は引き続き動作します。';

  @override
  String get ui24d8dcdf => 'ステータスを更新できませんでした';

  @override
  String get ui48ef35cc => '接続を確認して、もう一度お試しください。';

  @override
  String get uie9ec213f => 'クイックアクション';

  @override
  String get ui8f185e21 => 'テキストやリンクを送信';

  @override
  String get ui6bbd49b1 => 'メモやリンクを共有';

  @override
  String get ui34f48578 => 'ファイルを送信';

  @override
  String get uieae74749 => 'あらゆるファイルやメディアを共有';

  @override
  String get ui13badd69 => 'ファイルを受信';

  @override
  String get ui94f2d1a3 => '接続用のQRコードを表示';

  @override
  String get ui334aaf1b => 'QRをスキャン';

  @override
  String get uiadef371b => 'デバイスのQRコードをスキャン';

  @override
  String get ui4b058728 => '設定';

  @override
  String get ui4c7552b0 => '環境設定を管理';

  @override
  String get ui50e888fe => '最近';

  @override
  String get ui708cee6e => '最近のアクティビティはありません';

  @override
  String get ui9e549ac6 => '完了した転送がここに表示されます。';

  @override
  String get ui5213420e => '受信トレイを確認してください';

  @override
  String get ui679a51e9 => 'パスワードをリセット';

  @override
  String uidcd01328(String p0) {
    return '$p0 にリセット用リンクを送信しました';
  }

  @override
  String get ui1742ce50 => 'メールアドレスを入力すると、リセット用リンクをお送りします。';

  @override
  String get ui5b7ba2af => 'ログインに戻る';

  @override
  String get ui43352167 => 'メール';

  @override
  String get ui94e61966 => 'email@example.com';

  @override
  String get uid36dc6d0 => 'メールアドレスを入力してください';

  @override
  String get uib3bf70c => '有効なメールアドレスを入力してください';

  @override
  String get uie10f2988 => 'リセット用リンクを送信';

  @override
  String get ui16437fb6 => 'ユーザー名を保存しました';

  @override
  String get uif074a3a2 => 'このユーザー名は使用できなくなりました';

  @override
  String get ui1086715 => '別のユーザー名を選んで、もう一度お試しください。';

  @override
  String get uife04fc0 => 'ユーザー名を保存できませんでした';

  @override
  String get uiddea5a0d => 'ユーザー名を選択';

  @override
  String get uif86cc04a => '固有のユーザー名があると、フレンドがZapであなたを見つけられます。';

  @override
  String get uiab43d664 => '続ける';

  @override
  String get ui1ed888f4 => 'ログインしましょう';

  @override
  String get ui377594b4 => '登録済みのアカウントで始める';

  @override
  String get ui2cc30838 => 'パスワード';

  @override
  String get uif8b9b41 => 'パスワードを入力してください';

  @override
  String get uic936ae54 => 'パスワードは6文字以上にしてください';

  @override
  String get ui844e6efc => 'ログイン状態を保持';

  @override
  String get uie2619568 => 'パスワードをお忘れですか？';

  @override
  String get ui744be623 => 'ログイン';

  @override
  String get ui50dc6622 => 'アカウントを作成';

  @override
  String get ui54251ef9 => '続けるにはアカウントを作成してください';

  @override
  String get ui3ec793ba => '確認メールを送信しました。';

  @override
  String get uid92a8284 => 'メールが確認されました。Zapを開いています。';

  @override
  String get ui39cc21f6 => 'まだ確認を待っています。';

  @override
  String get ui50ec3767 => 'メールアドレスを確認';

  @override
  String get ui8904008f => '送信したリンクを開いてから、ここに戻ってください。';

  @override
  String get uifdf49204 => '確認状況をチェック';

  @override
  String ui45102e8a(String p0) {
    return 'メールを再送信（$p0秒）';
  }

  @override
  String get ui329d64e6 => 'メールを再送信';

  @override
  String get ui7f914f2a => '有効なメールアドレスを入力してください。';

  @override
  String get uif481a681 => 'メールアドレスまたはパスワードが正しくありません。';

  @override
  String get ui8e631098 => 'メールアドレスとパスワードを確認して、もう一度お試しください。';

  @override
  String get uid3bc332e => 'このアカウントは無効になっています。';

  @override
  String get ui956341cc => 'アカウントを作成できませんでした。ログインを試すか、別のメールアドレスを使用してください。';

  @override
  String get uic9e0e45c => 'より強力なパスワードを選んでください。';

  @override
  String get ui3d1de66e => '試行回数が多すぎます。しばらく待ってからもう一度お試しください。';

  @override
  String get ui12b2ce2a => 'メールアドレスとパスワードでのログインは有効になっていません。';

  @override
  String get uidac1b838 => 'このログイン方法はすでに別のアカウントに関連付けられています。';

  @override
  String get uia7731081 => '続けるには再度ログインしてください。';

  @override
  String get ui637088ba => 'このリンクは有効期限が切れています。新しいリンクをリクエストしてください。';

  @override
  String get uia20799ab => 'このリンクは無効になりました。新しいリンクをリクエストしてください。';

  @override
  String get ui1553cfbc => 'このユーザー名はすでに使われています。別のものを選んでください。';

  @override
  String get ui3cf999d2 => 'ユーザー名の要件を満たしていません。';

  @override
  String get uib583a9e3 => 'ユーザー名の形式が正しくありません。';

  @override
  String get uib3c04cad => 'この操作を行う権限がありません。';

  @override
  String get uiad7b0fa9 => '続けるにはログインしてください。';

  @override
  String get ui452214db => 'サービスは一時的に利用できません。後でもう一度お試しください。';

  @override
  String get ui24546606 => 'アップデートをインストールしました';

  @override
  String ui98f5003c(String p0) {
    return 'パッチ $p0 をダウンロードしました。Zapを再起動するとアップデートが完了します。';
  }

  @override
  String get uic309c973 => '新しいアップデートをダウンロードしました。Zapを再起動すると適用されます。';

  @override
  String get ui8dfd6c42 => 'Zapを起動中…';

  @override
  String get uibbcf88 => 'Zapを開いています…';

  @override
  String get uid36ed6cc => '3〜20文字の英字、数字、アンダースコア';

  @override
  String get ui1c08d4d9 => 'ユーザー名';

  @override
  String get uic6127a81 => 'your_handle';

  @override
  String get ui373bfc47 => '3〜20文字の英字、数字、アンダースコアを使用してください';

  @override
  String get uiacf22070 => '利用可能なユーザー名を選んでください';

  @override
  String get ui56a785a9 => 'ユーザー名で見つけてもらう';

  @override
  String get uid450faf4 => 'この設定はメール検索とは別で、後から変更できます。';

  @override
  String get uif88ce2e9 => 'パスワードの強度';

  @override
  String get ui49614039 => '利用規約に同意します';

  @override
  String get ui2e6acad => '規約への同意が必要です';

  @override
  String get ui909885ac => '利用規約に同意してください。';

  @override
  String get uid0c9f614 => '確認メールを送信しました。受信トレイを確認してください。';

  @override
  String get ui9010932f => '氏名';

  @override
  String get ui45e079f8 => '山田 太郎';

  @override
  String get ui55f3e10b => '名前を入力してください';

  @override
  String get ui5ad9dc20 => 'パスワードの確認';

  @override
  String get uia8bf4976 => 'パスワードが一致しません';

  @override
  String get ui2c681f6f => '現在検索できません';

  @override
  String uifb1ac22a(String p0, String p1) {
    return '$p0/$p1 件のリクエストを承認しました';
  }

  @override
  String uie843d29a(String p0) {
    return '$p0 件のリクエストを承認しました';
  }

  @override
  String ui2ae1864f(String p0, String p1) {
    return '$p0/$p1 件のリクエストを拒否しました';
  }

  @override
  String ui1d6dd199(String p0) {
    return '$p0 件のリクエストを拒否しました';
  }

  @override
  String get ui1b6055cb => 'フレンドを削除';

  @override
  String uie3423280(String p0) {
    return '$p0 を削除してもよろしいですか？';
  }

  @override
  String get ui21a5901d => '削除';

  @override
  String get ui690f1139 => 'ユーザーをブロック';

  @override
  String ui36189d23(String p0) {
    return '$p0 をブロックしますか？相手はあなたを見つけたり、新しいリクエストを送ったりできなくなります。';
  }

  @override
  String get uibd074002 => 'ブロック';

  @override
  String get uib0a2dbb9 => 'ユーザーをブロックできませんでした';

  @override
  String get ui1e440972 => 'まず追加できる相手を検索してください';

  @override
  String get ui765bc5a9 => 'メール検索';

  @override
  String get ui3c2dfe59 => '非表示';

  @override
  String get ui9dada1a2 => 'メールアドレスの先頭部分であなたを見つけられます。';

  @override
  String get ui8acc49b4 => '「ユーザーを探す」のメール検索にあなたのプロフィールは表示されません。';

  @override
  String get uif955511d => 'ユーザーを探す';

  @override
  String get ui6e1e19e9 => 'ユーザー名またはメールで検索';

  @override
  String get ui63cc7b7a => 'フレンド';

  @override
  String get ui65720d51 => 'つながりとリクエストを管理';

  @override
  String get ui47a22ca6 => 'フレンドリクエストを送信しました';

  @override
  String get ui499ffd12 => '新しいフレンドリクエスト';

  @override
  String uie3932ed8(String p0) {
    return '$p0 からフレンドリクエストが届きました。';
  }

  @override
  String get ui8e251a0d => 'フレンドを削除しました';

  @override
  String get ui83750471 => 'フレンドを削除できませんでした';

  @override
  String get uia12c6979 => 'お気に入りを更新できませんでした';

  @override
  String get uid4027991 => 'フレンドリクエストを承認しました';

  @override
  String get uid349b94e => 'リクエストを承認できませんでした';

  @override
  String get ui3bde9a3a => 'フレンドリクエストを拒否しました';

  @override
  String get ui584d551d => 'リクエストを拒否できませんでした';

  @override
  String get ui84cf15cb => 'フレンドリクエストを取り消しました';

  @override
  String get ui266258b4 => 'リクエストを取り消せませんでした';

  @override
  String get uif4392052 => 'ユーザーをブロックしました';

  @override
  String get ui33be84c3 => 'ブロックを解除しました';

  @override
  String get ui71322d9f => 'フレンドの詳細';

  @override
  String get ui13788018 => 'ファイルをクイック共有';

  @override
  String get ui95ed8147 => 'お気に入りから削除';

  @override
  String get ui90dc84ec => 'お気に入りに追加';

  @override
  String get ui67624834 => 'フレンドを検索';

  @override
  String get ui5cf817d2 => '受信済み';

  @override
  String get ui3171a39a => '一括操作';

  @override
  String get ui74b18739 => 'すべてのリクエストを承認しますか？';

  @override
  String ui4ecbf2b9(String p0) {
    return '受信した $p0 件のリクエストを承認します。';
  }

  @override
  String get ui77e04f49 => 'すべてのリクエストを拒否しますか？';

  @override
  String uib763d4a9(String p0) {
    return '受信した $p0 件のリクエストを拒否します。';
  }

  @override
  String get uie28dfb9f => '送信済み';

  @override
  String get uia183c9ef => '確認';

  @override
  String get ui3074e04b => 'その他の操作';

  @override
  String get uif42ffecf => 'オフラインまたは非表示';

  @override
  String get ui50b26149 => '承認';

  @override
  String get ui58eaef39 => '拒否';

  @override
  String get uif47caeb8 => '近くのデバイスをすぐに見つける';

  @override
  String get ui4b7508ea => '同じWi-Fiやテザリングのデバイスがすぐに表示されます。ペアリングコードも手間もなし。';

  @override
  String get uiecaa0a37 => 'ペアリング不要';

  @override
  String get ui3b47703b => 'ローカルWi-Fiとテザリング';

  @override
  String get ui91174e97 => 'AndroidとWindows';

  @override
  String get ui8da5a8b1 => '何でも圧縮せずに送信';

  @override
  String get uibe5273e7 => 'RAW写真、4K動画、フォルダごと、大きなアーカイブも。すべてビット単位で同一のまま届きます。';

  @override
  String get ui23b67f3b => 'オリジナルの4KとRAW';

  @override
  String get ui8cd313dd => 'サイズ制限なし';

  @override
  String get ui2d382b77 => 'フォルダごと送信';

  @override
  String get uic6706d3a => '最高速度、クラウドを経由しない';

  @override
  String get ui8dca926a =>
      'ファイルはローカルの帯域幅をフルに使ってデバイス間で直接送られます。クラウドサーバーには一切触れません。';

  @override
  String get uiad890318 => '最大100+ MB/s';

  @override
  String get ui9cc40c3b => 'クラウド保存ゼロ';

  @override
  String get uibc3af3b2 => 'オフラインで動作';

  @override
  String get uidf37cdd1 => '設計からプライベート';

  @override
  String get ui4b56bf67 => '暗号学的検証付きのP2P直接接続。転送がその部屋の外に出ることはありません。';

  @override
  String get uia7f835fc => 'エンドツーエンドで検証';

  @override
  String get ui15661eb9 => '100%デバイス上で処理';

  @override
  String get ui4265a5f2 => '直接P2Pリンク';

  @override
  String get uie83ca5ee => 'はじめる';

  @override
  String get ui65f50b6b => 'セットアップチェックリストを実行';

  @override
  String get ui49e4f6f5 => 'フル画質';

  @override
  String get ui9570ab7e => '直接P2P';

  @override
  String get uid8afe88c => 'ログの共有はウェブでは利用できません';

  @override
  String get ui6241dfc => 'ログサービスを利用できません';

  @override
  String get uic595853 => 'ログファイルはまだありません';

  @override
  String get uid7ecab2a => 'ログファイルは空です';

  @override
  String get ui47971dfd => 'ログの消去はウェブでは利用できません';

  @override
  String get uid012157a => 'ログを消去しました';

  @override
  String get ui5bce1716 => 'エクスポートを作成しました';

  @override
  String get ui2ffbfcdc => 'エクスポートを作成できませんでした';

  @override
  String get ui9c9a92a1 => 'アカウントを削除しました';

  @override
  String get ui644e46a1 => 'アカウントを削除できませんでした';

  @override
  String get ui76a85421 => 'アカウントを削除';

  @override
  String get ui5a7b4d74 => '確認';

  @override
  String get uicfeba444 => 'DELETE と入力';

  @override
  String get ui7b5830fd => 'パスワードを入力';

  @override
  String get uid8100383 => '完全に削除';

  @override
  String get ui40192f12 => 'アカウントとデータ';

  @override
  String get ui68ed19b4 => '危険な操作';

  @override
  String get ui4cbbbdfc => 'エクスポートをリクエスト';

  @override
  String get uie87485d0 => 'エクスポートの準備完了';

  @override
  String get ui6964bb19 => 'ダウンロード';

  @override
  String get ui37cb16ff => 'プライバシーポリシー';

  @override
  String get ui70ad7706 => 'アップデートを確認';

  @override
  String get uif6458364 => 'メールアドレスをコピー';

  @override
  String get ui88c6d8b5 => 'ログアウト';

  @override
  String get ui114b5092 => 'このデバイスでZapからログアウトしますか？';

  @override
  String get uicd17328e => 'プロフィール';

  @override
  String get ui81f51acc => 'アプリ';

  @override
  String get ui58fd874f => '転送';

  @override
  String get ui9ea4ff9 => '接続';

  @override
  String get ui31018b9f => '外観';

  @override
  String get uida76db83 => 'プライバシーと検出';

  @override
  String get uifb84c56c => 'アカウントとセキュリティ';

  @override
  String get ui837a3d6 => 'セットアップ';

  @override
  String get ui18916907 => 'サポートと情報';

  @override
  String get uia0c93121 => '写真とファイルへのアクセス';

  @override
  String get ui6a53f14d => '送信するファイルと、受信ファイルの保存フォルダを選びます。';

  @override
  String get ui1684f7fd => 'カメラでQRペアリング';

  @override
  String get uibb8748ee => 'QRコードをスキャンしてデバイスをペアリングするため。';

  @override
  String get uied8c0511 => 'バックグラウンド通知';

  @override
  String get ui8693f92b => 'バックグラウンドで転送が完了したときにお知らせするため。';

  @override
  String get ui363398db => 'エクスポートはまだ作成されていません';

  @override
  String get uiff45ebb4 => 'サポートのメールアドレスをコピーしました';

  @override
  String get uie90c6bba => '最初のファイルを送信';

  @override
  String get ui829f4dad => 'フレンドを追加';

  @override
  String get ui3c004cbe => '転送の通知を設定';

  @override
  String get ui9978a05f => 'QRコードをスキャン';

  @override
  String get ui547179c9 => 'QR受信側に接続';

  @override
  String get ui9eacf9c8 => 'プロフィールとアバターをカスタマイズ';

  @override
  String get uibc3b88aa => 'オンライン';

  @override
  String get ui31c91431 => '自分のQRを表示';

  @override
  String get ui27acf320 => 'デバイス';

  @override
  String get ui6c31e08c => 'プロフィールを編集';

  @override
  String uid479447a(String p0) {
    return '$p0 にパスワードリセット用リンクを送信しますか？';
  }

  @override
  String get ui54c6f521 => 'リンクを送信';

  @override
  String get ui38e640cf => 'パスワードリセットのメールを送信しました';

  @override
  String get ui336da2ba => 'リセット用メールを送信できませんでした';

  @override
  String get ui54d2ca80 => 'アカウントデータとエクスポート';

  @override
  String get uia4b2c4d7 => '転送履歴をエクスポート、またはアカウントデータを管理';

  @override
  String ui6d09e012(String p0) {
    return '$p0 にパスワードリセット用リンクを送信';
  }

  @override
  String get ui8a2b0259 => '言語を選択';

  @override
  String get uif93c7238 => 'テーマを選択';

  @override
  String get ui4eaf7c92 => 'テーマ';

  @override
  String get ui9a73db9b => '言語';

  @override
  String uid238c97c(String p0) {
    return '現在: $p0';
  }

  @override
  String get uid1d5de63 => '接続ルーティング';

  @override
  String get ui70ef668d => 'ルーティング設定を更新しました';

  @override
  String get uifc85b24a => '自動（推奨）';

  @override
  String get uicfe7e163 => '利用可能な最速ルートを自動で選びます。';

  @override
  String get ui22fab1fb => 'ローカルネットワーク（LAN）を強制';

  @override
  String get ui1569be44 => '直接接続のみ。インターネット経由のリレーは無効です。';

  @override
  String get ui98651be4 => 'プライバシーリレー（TURNのみ）';

  @override
  String get ui71aeb879 => 'すべての通信をリレーサーバー経由にします。IPアドレスを隠します。';

  @override
  String get uieaa9a274 => 'カスタムSTUN/TURNサーバー';

  @override
  String get ui71c0f1f0 => 'stun:my-server.com:3478\n（1行に1つ、任意）';

  @override
  String get ui61efb279 => '変更を保存';

  @override
  String get ui7d7f936a => '自動（最適ルート）';

  @override
  String get uib66ebd5a => '詳細な接続設定';

  @override
  String get ui2bf6e11a => 'デスクトップ設定を更新できませんでした。もう一度お試しください。';

  @override
  String get uidb418603 => 'デスクトップの動作';

  @override
  String get ui3a50cdbd => 'Zapを閉じるとき';

  @override
  String get uibf2098b8 => 'Windowsの起動時に開始';

  @override
  String get uic9d7cf4d => 'エクスプローラーの「送る」メニューにZapを追加';

  @override
  String get uia61983c1 => '転送完了';

  @override
  String get uie72ef35f => 'ファイルの完了を通知';

  @override
  String get uic07e2bc4 => '転送リクエスト';

  @override
  String get ui23d195e1 => 'ファイルの受信を通知';

  @override
  String get uid40ba662 => '効果音';

  @override
  String get ui9398a773 => '転送の完了・失敗時に音を鳴らす';

  @override
  String get uiaf2641f5 => '触覚フィードバック';

  @override
  String get uic21b5ad6 => 'タップや結果に応じて振動';

  @override
  String get uiecb1db73 => 'おやすみ時間と例外';

  @override
  String get ui442ba761 => 'おやすみ時間を設定し、フレンドごとに通知を設定';

  @override
  String get uib9d1cbf9 => 'ユーザー名検索、メールの公開範囲、招待、ブロックしたユーザー';

  @override
  String get uia2e83a6c => '権限とオプションを設定';

  @override
  String get uid3dc12ac => 'サポートに問い合わせ';

  @override
  String get ui541948d9 => 'プライバシーへの取り組みを読む';

  @override
  String get ui51325705 => '問題を報告';

  @override
  String get uie8f636f6 => 'ログやフィードバックをメールで送信';

  @override
  String get uid98ffb79 => 'Zapについて';

  @override
  String get uie0635379 => 'バージョンと法的情報';

  @override
  String get ui9ccbf986 => 'デフォルトの保存先';

  @override
  String get uic4e2f181 => '読み込み中…';

  @override
  String get ui254f60a5 => '選択中…';

  @override
  String get uia1de2fdd => '変更';

  @override
  String get uie1eb1c2f => '重複ファイルの扱い';

  @override
  String get uib10902e => '既存ファイルへの対応';

  @override
  String get ui509b7286 => 'フレンドからの転送を自動承認';

  @override
  String get uieeb2e737 => '信頼するフレンドには確認をスキップ';

  @override
  String get ui87c520ea => 'データとストレージ';

  @override
  String get ui2f9e56fd => '転送の合計';

  @override
  String get ui8ff341c9 => '送信データ';

  @override
  String get ui1ebf690 => '受信データ';

  @override
  String get uife7aeb98 => '転送データの合計';

  @override
  String get uie54b24e9 => '転送履歴を消去';

  @override
  String get ui10a76e23 => '履歴を消去しますか？';

  @override
  String get ui6cd71667 => 'すべての転送履歴が完全に削除されます。';

  @override
  String get ui4a57fc2 => '消去';

  @override
  String get uif77ba266 => '転送履歴を消去しました';

  @override
  String get uic737aba3 => '名前を空にすることはできません';

  @override
  String get ui2247edc5 => 'プロフィールを更新しました';

  @override
  String get uia2efbfb7 => 'プロフィールを更新できませんでした';

  @override
  String get ui4e167b8c => '表示名';

  @override
  String get uida35da87 => '名前を入力';

  @override
  String get ui319d40af => 'ユーザー名を変更できませんでした';

  @override
  String get ui7dbb062c => 'すでに使われている可能性があります。別のものを選んで、もう一度お試しください。';

  @override
  String get ui9560812f => 'ユーザー名を変更';

  @override
  String get ui4d2d5d68 => '保存';

  @override
  String get uibe88f667 => 'システムの権限とアプリ内通知の設定';

  @override
  String get ui66fb0320 => 'アプリ内通知の設定';

  @override
  String get uic663e65c => 'これらのスイッチはこのデバイスに保存され、Zapの表示内容だけを変更します。';

  @override
  String get uie1ff4a96 => '受信した転送リクエスト';

  @override
  String get ui87ace084 => '誰かがファイルを送ろうとしたときに通知します。';

  @override
  String get ui84605b6d => '転送の進行状況';

  @override
  String get ui5d8a3798 => '転送中に進行状況を表示します。';

  @override
  String get ui970e09a8 => '転送の完了';

  @override
  String get uibd5cf30d => '転送が終わったときに最終通知を表示します。';

  @override
  String get ui721abce4 => 'おやすみ時間';

  @override
  String get ui9eedccd0 => 'この現地時間帯はすべての通知をオフにします。';

  @override
  String get uia5605bc0 => '開始（HH:mm）';

  @override
  String get uid596144d => '終了（HH:mm）';

  @override
  String get uic08934ed => 'おやすみ時間をクリア';

  @override
  String get uia61b1804 => '時間帯を保存';

  @override
  String get ui79d57a06 => '詳細な例外設定';

  @override
  String get uiea0dd92d => 'フレンドごと・デバイスごとの例外設定を有効にします。';

  @override
  String get ui2eed3132 => 'フレンドごとの例外';

  @override
  String get ui99605347 => '連絡先ごとの通知ルールを許可します。';

  @override
  String get ui25d3a27d => 'フレンドのルールを管理';

  @override
  String ui8d39bbdf(String p0) {
    return '$p0 件設定済み';
  }

  @override
  String get ui5c7cd9d8 => 'デバイスごとの例外';

  @override
  String get ui3e9afb6a => '送信先デバイスごとの通知ルールを許可します。';

  @override
  String get ui97aa1d3 => 'デバイスのルールを管理';

  @override
  String get ui760aaee6 => '通知を有効にしました';

  @override
  String get ui43bcacf1 => '通知はまだオフです。後でシステム設定から有効にできます。';

  @override
  String get uif66eef1d => '通知設定を保存できませんでした';

  @override
  String get uid5487daf => 'フレンドの通知ルール';

  @override
  String get uif998f5a9 => 'デバイスの通知ルール';

  @override
  String get ui340586f3 => 'リクエスト';

  @override
  String get uieb58d4c7 => '完了';

  @override
  String get uifff00206 => 'ユーザー名やメールでの検出、リクエスト、ブロックを管理';

  @override
  String get uiedfc4af6 => 'ユーザー名が未設定です';

  @override
  String get uia9ac1cbb => 'ユーザー名で見つけてもらう';

  @override
  String get uia70e3092 => 'ユーザー名の先頭部分であなたのアカウントを見つけられます。メール検索の公開範囲は変わりません。';

  @override
  String get ui1ac70285 => '新しいフレンドリクエストを受け付ける';

  @override
  String get ui432b5f5c => 'オフにすると「ユーザーを探す」やQRからの新しいリクエストを受け付けません。';

  @override
  String get ui21e3bb05 => 'オンライン状態を表示';

  @override
  String get ui9e3aa962 => 'オフにすると、Zapを使用中でもフレンドにはオフラインとして表示されます。';

  @override
  String get ui987c7d5f => 'ブロックを解除';

  @override
  String get ui1ed50feb => 'すべてのファイル';

  @override
  String get ui277ef7e2 => '選択したファイルを破棄しますか？';

  @override
  String get uifbcf46f0 => '送信準備中のファイルがあります。今離れると選択したファイルは削除されます。';

  @override
  String get ui1e706c21 => '破棄';

  @override
  String get uid233d38c => '編集を続ける';

  @override
  String get ui4dce18e => 'ファイルを選択';

  @override
  String get ui17ec53cb => '画像';

  @override
  String get ui63609fed => '動画';

  @override
  String get ui88971439 => '音声';

  @override
  String get ui8fcacbf2 => 'ドキュメント';

  @override
  String get ui542fed8a => 'フォルダ';

  @override
  String uifee74d6e(String p0, String p1) {
    return '$p0 件選択 - 合計 $p1';
  }

  @override
  String get uib27e438d => 'まずファイルを選び、次に送信先を選んでください。';

  @override
  String get uie71d1b30 => 'ファイル';

  @override
  String get uia6478e7c => 'サイズ';

  @override
  String get ui7914d749 => '推定';

  @override
  String get ui48d3f4c1 => '同じWi-Fiでは高速、インターネット経由では低速です。';

  @override
  String get uif99fb30d => '無効なファイルを削除';

  @override
  String get ui7c773c02 => 'ファイルが選択されていません';

  @override
  String get uib1bca6e => 'ファイルやフォルダを追加して送信リストを作りましょう。';

  @override
  String get uife07306 => '名前';

  @override
  String get uid155d06d => '種類';

  @override
  String get uieb66e456 => 'パス';

  @override
  String get ui8dd31791 => '完了';

  @override
  String get uib7b36609 => '送信先を選択';

  @override
  String get uidd45c7bb => 'ファイルを追加';

  @override
  String get uiee6f9829 => '代わりにQRコードをスキャン';

  @override
  String get uiee58d1e6 => '無効なファイル';

  @override
  String get uic554a193 => 'ファイルサイズが無効です。';

  @override
  String get uif1892a1a => 'ファイルが大きすぎます';

  @override
  String ui3ee793bb(String p0) {
    return '最大サイズは $p0 GB です。';
  }

  @override
  String get ui625e6b4b => 'このデバイスからは送信できません';

  @override
  String get ui15fdc3ba => 'このデバイスでは直接接続できません。Zapをアップデートするか、別のデバイスから送信してください。';

  @override
  String get uia7785792 => 'フレンドである必要があります';

  @override
  String get uif572bb6b => 'ファイルはフレンドにのみ送信できます。';

  @override
  String get ui1ad8fd82 => 'まとめて送るファイルが大きすぎます';

  @override
  String uif1a39bc(String p0) {
    return '合計サイズが $p0 GB を超えています。';
  }

  @override
  String get uiad344b0c => 'フレンドがオフラインのようです';

  @override
  String ui6683a89c(String p0) {
    return '$p0 はオフラインのようです。それでもリクエストを送信しますか？';
  }

  @override
  String get ui95b82514 => 'それでも送信';

  @override
  String get ui81d492e6 => '上限に達しました';

  @override
  String ui2bdd8816(String p0, String p1, String p2) {
    return '同じ相手には $p1 あたり最大 $p0 件までリクエストを送信できます。$p2 後にもう一度お試しください。';
  }

  @override
  String ui4ef954ed(String p0) {
    return '$p0 件の転送をキューに追加しました';
  }

  @override
  String get ui6fb649ee => '転送を開始できませんでした。もう一度お試しください。';

  @override
  String get uie3cc5c0a => 'キューから削除しました';

  @override
  String get uifc966021 => 'デバイスの準備ができていません';

  @override
  String get uiae9f3da4 => 'しばらくしてからもう一度お試しください。';

  @override
  String get ui9021f278 => '送信者の接続を待っています…';

  @override
  String get ui92243173 => '転送を承認しました';

  @override
  String get ui6c1f346c => 'リクエストは処理済みです';

  @override
  String get ui4896335f => '別のデバイスが承認または拒否しました。';

  @override
  String get ui14d643a6 => '承認に失敗しました';

  @override
  String get uiae4bc148 => 'Zapを開いて、しばらくしてからもう一度承認してください。';

  @override
  String get ui9b539395 => '転送が完了しました。';

  @override
  String get ui7c1c51d0 => '送信者が転送を停止しました。';

  @override
  String get ui878b22e0 => '送信者の進行状況を待つ間にタイムアウトしました。';

  @override
  String get uicdb373ba => '送信者の進行状況を読み取る権限がありません。';

  @override
  String get ui7128e835 => '送信者の進行状況を読み取れませんでした。';

  @override
  String ui8abd0241(String p0) {
    return '$p0 から受信中';
  }

  @override
  String get ui38a50b10 => '保存済みの受信設定を使用しています。';

  @override
  String get ui1aeb17a2 => '受信ファイル';

  @override
  String get uiaf565765 => '受信ファイル';

  @override
  String get ui708f6d67 => 'ストレージの空き容量が不足しています';

  @override
  String get ui9a8f1dc1 => '別のフォルダを選んで、もう一度お試しください。';

  @override
  String get ui7b9999aa => '「再試行」をタップして送信を続けます。';

  @override
  String get uie8a961bd => '元のファイルは利用できなくなりました。';

  @override
  String get ui18c6da5f => '見つからないファイルはこの再試行から除外されました。';

  @override
  String get ui8036af59 => '再試行';

  @override
  String get ui34a5f472 => '承認を待っています…';

  @override
  String get uif5910557 => 'もう一度送信';

  @override
  String get ui8d95e2ad => 'まとめて再試行';

  @override
  String get uia884d27c => '転送リクエストに失敗しました';

  @override
  String get ui3688ca7f => '「キャンセル」をタップして停止';

  @override
  String get ui6437cb8b => '接続を再試行';

  @override
  String get uie182a7a6 => '直接接続が開いています。';

  @override
  String get ui5bfa2ae0 => '受信者がファイルの保存を確認しました。';

  @override
  String ui93faae63(String p0) {
    return '$p0 がキャンセルしました。';
  }

  @override
  String get ui7cbb7401 => '転送をキャンセルしました。';

  @override
  String get ui9b839d1 => 'リクエストの状態を確認する権限がありません。';

  @override
  String get ui1bae747e => '転送リクエストは利用できなくなりました';

  @override
  String get ui61753079 => '受信者が転送を承認しませんでした。';

  @override
  String get ui3434c2ff => 'フレンドが転送を承認しませんでした。';

  @override
  String get ui3e21cc4b => 'フレンドが転送を承認しませんでした';

  @override
  String get uia9b0c64 => 'あなたがキャンセルしました。';

  @override
  String get uidc1b10a2 => 'あなたがキャンセルしました';

  @override
  String get ui35eb80b5 => '転送をキャンセルしました';

  @override
  String get uif93b3e8e => '接続がタイムアウトしました。もう一度お試しください。';

  @override
  String get uidf515d7 => '転送をキャンセルしますか？';

  @override
  String uib454ab75(String p0) {
    return '$p0 を停止し、現在のセッションを終了します。';
  }

  @override
  String get ui8228f82b => '転送を続ける';

  @override
  String get ui5f355512 => '転送をキャンセル';

  @override
  String get ui6d23bbbc => '転送を停止しています…';

  @override
  String get uib6e11c0e => 'ファイルを受信しました';

  @override
  String get ui538b10e9 => '開く';

  @override
  String get ui63890d31 => 'フォルダに表示';

  @override
  String get uia130993f => '別の転送が進行中です';

  @override
  String get ui17da6d71 => '現在の転送を終えてから、もう一度お試しください。';

  @override
  String ui10380094(String p0) {
    return '現在のセッション: $p0';
  }

  @override
  String get ui3f5decad => 'ファイルと履歴を削除しました';

  @override
  String get uifd4a0565 => '履歴から削除しました';

  @override
  String get uia8594442 => 'ファイルは利用できなくなりました';

  @override
  String get uibd78d3a1 => 'このプラットフォームでは開けません';

  @override
  String get ui7607c754 => 'このプラットフォームではフォルダに表示できません';

  @override
  String uie369b5f1(String p0) {
    return 'デバイス「$p0」が再接続しました。失敗した転送を再開しています…';
  }

  @override
  String ui9dd9e17a(String p0) {
    return 'フレンド「$p0」がオンラインです。失敗した転送を再開しています…';
  }

  @override
  String get ui9ed8952 => '選択したファイルは利用できなくなりました';

  @override
  String uic2540667(String p0) {
    return '$p0 個のファイルを再送信用に準備しました';
  }

  @override
  String get uifed724f6 => 'ファイルの準備ができました。送信先を選んでください。';

  @override
  String get uiba26331a => 'このまとまりは利用できなくなりました';

  @override
  String get uic658d87d => 'ファイルは利用できなくなりました';

  @override
  String ui56056156(String p0) {
    return '$p0 にもう一度送信しています…';
  }

  @override
  String ui9a89f696(String p0) {
    return '$p0 個のファイル';
  }

  @override
  String get uia2a24532 => 'ファイルと転送の詳細';

  @override
  String get uic6ad2d39 => 'ファイル情報';

  @override
  String get ui84aecf35 => 'ディスク上の状態';

  @override
  String get ui789c166c => 'ローカルで利用可能';

  @override
  String get ui21b18e23 => 'デバイス上にありません';

  @override
  String get uifd6a4df1 => '保存先のパス';

  @override
  String get ui8f1204 => '転送情報';

  @override
  String get ui61fefc0a => '方向';

  @override
  String get ui1e9b3a8b => '送信したファイル';

  @override
  String get uifb1b510 => '受信したファイル';

  @override
  String get ui3d8e8284 => '相手';

  @override
  String get ui282db3b3 => '完了日時';

  @override
  String get ui6ed44af3 => '転送ルート';

  @override
  String get uic2fe21db => 'セキュリティ';

  @override
  String get ui5a874e8 => 'エンドツーエンド暗号化';

  @override
  String get uic01ba290 => '標準接続';

  @override
  String get uibd385078 => 'クリップボードにコピーしました';

  @override
  String get uiaf6bd13a => '再接続時に自動再開';

  @override
  String get ui53557dd => '相手がオンラインになると自動で転送を開始します';

  @override
  String get ui210d68ec => '受領証を共有';

  @override
  String get ui2514b55c => 'ファイルを再送信';

  @override
  String get ui74b93237 => '受領証をエクスポートしました';

  @override
  String get ui2094b3ad => '証明をエクスポートできませんでした';

  @override
  String get ui500bcacd => 'ファイルパスが無効です';

  @override
  String get ui1acb7a85 => 'ファイルを開けませんでした';

  @override
  String get ui8d6d2c2f => 'ファイルを開けませんでした';

  @override
  String get ui59caa9be => 'ファイルを共有できませんでした';

  @override
  String get ui3e890e04 => '別のアプリで開く…';

  @override
  String get ui4f856dd8 => '共有';

  @override
  String get uiec24245 => '詳細';

  @override
  String get uie3e47f => 'ファイルはディスク上に存在しません';

  @override
  String get uiff50eb3 => 'この種類のファイルはプレビューできません';

  @override
  String get ui7beee351 => 'ファイルを削除';

  @override
  String ui91b42fd0(String p0) {
    return '選択した $p0 件の転送はこのデバイスから完全に削除され、履歴からも消去されます。';
  }

  @override
  String get ui5797ea6a => '削除';

  @override
  String get uie7409664 => '転送はまだありません';

  @override
  String get uie7ed6381 =>
      '完了、失敗、タイムアウト、キャンセルした転送がここに表示され、すぐに開き直したり、再送信したり、復旧したりできます。';

  @override
  String get ui3f5279c5 => 'データ';

  @override
  String get ui9c85df05 => 'ファイルを開く';

  @override
  String get ui136a35ae => '詳細を表示';

  @override
  String get uib26d54ce => '選択 / 一括操作';

  @override
  String get ui5f9ef9c3 => '履歴から削除';

  @override
  String get uicc200e59 => '不明';

  @override
  String get uif333e253 => '暗号化済み';

  @override
  String get ui7d96597f => '履歴';

  @override
  String uic25fc0d8(String p0, String p1, String p2) {
    return '転送 $p0 件  •  送信 $p1  •  合計 $p2';
  }

  @override
  String get ui3813826e => '履歴を消去';

  @override
  String get uic8612678 => 'ファイルを削除';

  @override
  String uiea033631(String p0) {
    return '「$p0」はこのデバイスから完全に削除され、履歴からも消去されます。';
  }

  @override
  String get uid485938d => 'プログラムから開く…';

  @override
  String get ui1236df3e => 'ファイルを共有';

  @override
  String get ui38781f66 => 'まとめて再送信';

  @override
  String get ui121c8c1e => '再送信';

  @override
  String get ui5d8d5261 => '信頼済みデバイスとして自動承認しました';

  @override
  String uid2ed9494(String p0) {
    return '$p0 に保存中';
  }

  @override
  String uiddec938b(String p0) {
    return '$p0 をダウンロード中…';
  }

  @override
  String get ui7348bc60 => '選択したデバイスで自動受信の準備をしています。';

  @override
  String get ui1c278f46 => '受信側デバイスがファイルの保存を確認しました。';

  @override
  String get uibf2605b5 => '受信側デバイスが時間内に接続しませんでした。';

  @override
  String get ui7ecf7d6a => '接続がタイムアウトしました';

  @override
  String get ui9d6aad16 => 'ネットワークを確認して、もう一度お試しください。';

  @override
  String get ui57610f00 => '転送をキャンセルできませんでした';

  @override
  String get ui7a27ff7d => 'コードをスキャン';

  @override
  String get ui912a6556 => 'コードを入力';

  @override
  String get ui5d7875 => '接続コードまたはリンク';

  @override
  String get uidb89a899 => '接続';

  @override
  String ui69e2109a(String p0) {
    return '$p0 に送信中';
  }

  @override
  String get ui213e90fa => 'もう一度試す';

  @override
  String get ui14f08730 => '手動コード';

  @override
  String get ui87f62cb7 => '確認中…';

  @override
  String get uicc19f4c0 => 'マイコード';

  @override
  String get ui9662f8e6 => 'リンクをクリップボードにコピーしました';

  @override
  String get uia15f37e4 => '接続リンクをコピー';

  @override
  String get ui8aa23e3f => '詳細を非表示';

  @override
  String get uidc152062 => '詳細を表示';

  @override
  String get ui81adfaaa => '接続コードをコピーしました';

  @override
  String get ui26237259 => '接続コードは「Zap://connect」で始まる必要があります';

  @override
  String get uia726bd10 => '接続コードの形式が無効です';

  @override
  String get uid1dcc966 => '接続コードに必要な情報が含まれていません';

  @override
  String get ui1db070cf => '接続コードにユーザー情報がありません。リンク全体を貼り付けてください。';

  @override
  String uifeb00abc(String p0) {
    return '$p0 に接続中…';
  }

  @override
  String get uidfbac333 => 'デバイスはまだ登録されていません。しばらくしてからもう一度お試しください。';

  @override
  String get ui91379574 => '接続するにはログインが必要です';

  @override
  String get ui70048249 => '接続コードを処理できませんでした';

  @override
  String get uic5358468 => 'QRコードをスキャン';

  @override
  String get uida059c79 => 'ZapのQRコードにカメラを向けてください';

  @override
  String ui330fe8a5(String p0) {
    return '$p0 に送信しますか？';
  }

  @override
  String get ui86b3c8a8 => '送信する前に、相手のデバイスに表示されている名前を確認してください。';

  @override
  String get ui65293d55 => '手動で接続';

  @override
  String get uia16fe8e4 => 'このプラットフォームではQRスキャンを利用できません。接続コードを手動で入力してください:';

  @override
  String get uicbc2fe2 => '接続コード';

  @override
  String get uief97074d => 'Zap://connect?id=...';

  @override
  String get ui659f8cca => 'カメラへのアクセス許可が必要です';

  @override
  String get uid014e1bd =>
      'カメラへのアクセスがシステム設定でブロックされています。設定を開いて有効にするか、接続コードを手動で入力してください。';

  @override
  String get uic55522fc =>
      'QRコードをスキャンするにはカメラへのアクセスが必要です。設定を開いて有効にするか、接続コードを手動で入力してください。';

  @override
  String get ui1336b4d6 => '設定を開く';

  @override
  String get ui34462 => '手動で入力';

  @override
  String get uif96641ba => 'まず共有するファイルを選択してください';

  @override
  String get ui79b86482 => '近くのデバイスを選択';

  @override
  String get ui14c7dcec => 'あなたのアカウントでログイン中';

  @override
  String ui5f6451c1(String p0) {
    return 'デバイス $p0';
  }

  @override
  String get uiad97af38 => 'アクティブな接続を待っています。';

  @override
  String get uidb6dc985 => 'ユーザーがまとめて送信をキャンセルしました。';

  @override
  String ui24e3c7be(String p0) {
    return '読み取れないファイルをスキップしました: $p0';
  }

  @override
  String get uif5dcb0bb => 'フレンドを選択';

  @override
  String get ui6d441aba => 'ローカル接続を利用できません';

  @override
  String get ui9620257b => '同じWi-Fiまたはテザリングにある近くのデバイスを選ぶか、「インターネット」を選んでください。';

  @override
  String ui6e664a47(String p0) {
    return 'メールアドレス $p0 のユーザーが見つかりません';
  }

  @override
  String get ui567eaecc => '受信者が転送を拒否しました。';

  @override
  String get ui5717ee8e => '承認されたリクエストに送信先デバイスがありません。';

  @override
  String get ui28765aea => '受信者から応答がありません。';

  @override
  String get uie1be7ddb => 'ここではフォルダに対応していません';

  @override
  String get uia55cd584 => 'フォルダの選択はモバイル版とデスクトップ版で利用できます。';

  @override
  String get ui52b8bfaa => 'フォルダが空です';

  @override
  String get uiaa3f8ce0 => '共有するファイルが入ったフォルダを選んでください。';

  @override
  String get ui58742b43 => 'フォルダを追加しました';

  @override
  String uiec8c7db2(String p0, String p1) {
    return '$p1 から $p0 個のファイルを追加しました。';
  }

  @override
  String uicc0eb1a(String p0) {
    return '重複する $p0 個のファイルをスキップしました';
  }

  @override
  String get ui835808fb => '転送を開始しました';

  @override
  String ui856d5122(String p0, String p1) {
    return '$p1 宛てに $p0 個のファイルをキューに追加しました。';
  }

  @override
  String get ui300cf4c9 => '両方のデバイスを同じWi-Fiまたはテザリングに接続するか、「インターネット」を選んでください。';

  @override
  String get uibdb86db1 => 'まずファイルを選んでください';

  @override
  String get ui1d90bf8e => '送信先を選ぶ前に、1つ以上のファイルを選んでください。';

  @override
  String get ui894da8a3 => 'ファイルを送信するにはログインが必要です';

  @override
  String get uiee3b7825 => '最近のファイルの再送信はここでは利用できません';

  @override
  String get ui7898aac4 => 'ブラウザでは通常のファイル選択を使ってください。';

  @override
  String get uie6036a04 => '最後のファイルは利用できなくなりました';

  @override
  String ui4757389d(String p0) {
    return '$p0 に送る別のファイルを選んでください。';
  }

  @override
  String get uie70470ef => '同じWi-Fiまたはテザリングにあるデバイスを選ぶか、「インターネット」を使ってください。';

  @override
  String get ui8aca607b => 'このデバイスで承認しました。';

  @override
  String get uid365c52f => '接続を待っています…';

  @override
  String get uia83cf3e4 => 'ログインが必要です';

  @override
  String get uifc27d663 => 'ファイルを送信する前にログインしてください。';

  @override
  String get ui141b4d41 => 'まずメールアドレスを確認してください';

  @override
  String get ui82ed0536 => '受信トレイを確認してアカウントを認証してから、もう一度お試しください。';

  @override
  String get uic66ecba3 => '除外されました: 同時に実行できるリモート転送の上限に達しました。';

  @override
  String get ui9710b1e6 => '転送が除外されました';

  @override
  String ui222d636a(String p0) {
    return '同時リモート転送の上限 $p0 件に達しました。最も古い転送をキャンセルしました。';
  }

  @override
  String get uia20e7220 => 'ファイルの受信リクエスト';

  @override
  String get ui9396bdf6 => '選択したフォルダに保存中。';

  @override
  String uif03a7352(String p0) {
    return '$p0 を停止し、現在の接続を切断します。';
  }

  @override
  String get ui7a1a59cc => '送信先';

  @override
  String get ui792e2160 => '受信者を選んでから、ファイルを選択してください。';

  @override
  String ui31d6d95d(String p0) {
    return '$p0 の受信者を選んでください。';
  }

  @override
  String get uic627bfbe => 'ファイルを変更';

  @override
  String get ui95bc003f => '受信者を検索';

  @override
  String get ui301a1bca => '近く';

  @override
  String get ui17b9f9c => 'マイデバイス';

  @override
  String get ui2db80312 => 'Wi-Fi直接受信を利用できません';

  @override
  String get uif71092f2 =>
      'このデバイスはローカル転送サーバーを起動できなかったため、他のデバイスからWi-Fiで直接受信できません。インターネット経由の転送は引き続き利用できます。';

  @override
  String get uid740be84 => 'ルート: LANソケット';

  @override
  String get ui44cad7a6 => 'LAN経由でこのデバイスに保存しました。';

  @override
  String get uif9663874 => 'ファイルがすでに存在するためスキップしました。';

  @override
  String get ui2b5d3fd5 => 'LAN経由で受信側デバイスに保存しました。';

  @override
  String ui32ab404a(String p0) {
    return 'LAN転送に失敗しました: $p0';
  }

  @override
  String ui927195cc(String p0) {
    return 'ルート: LANソケット | $p0';
  }

  @override
  String uif0a4409(String p0, String p1) {
    return 'ルート: LANソケット | $p0 | $p1';
  }

  @override
  String get ui9dadb872 => 'ルート: ネイティブ近距離共有';

  @override
  String get ui5e6f1bf1 => 'ネイティブ近距離共有でこのデバイスに保存しました。';

  @override
  String get ui2a951d42 => '近距離共有のファイルを受信';

  @override
  String get ui48eddaf4 => '受信者がネイティブ近距離共有の転送を拒否しました。';

  @override
  String get ui69cd4420 => '近距離共有を使うには再度ログインしてください。';

  @override
  String get ui54878ff8 => '近距離共有を使うには、このデバイスの登録を完了する必要があります。';

  @override
  String get uif36a7f67 => '近距離共有を開始できませんでした。もう一度お試しください。';

  @override
  String uic06fb671(String p0) {
    return '$p0 の間、近くのデバイスに表示されます';
  }

  @override
  String uib026ff84(String p0) {
    return '近距離共有を開始できませんでした。$p0';
  }

  @override
  String get uif0447a17 => 'ローカル共有を使うには、同じWi-Fiまたはテザリングに接続してください。';

  @override
  String get uic52d5021 => '近距離共有の準備ができました。';

  @override
  String get ui3b79aa8 => '受信者がキャンセルしました。';

  @override
  String get ui1a22b397 => '「再試行」をタップして同じローカルネットワークで続行します。';

  @override
  String get ui584b2813 => '近くのデバイスを確認';

  @override
  String get uie526e4a9 => 'コードが一致しています';

  @override
  String get uiaef49b77 => '近距離共有のセッションが期限切れです';

  @override
  String get ui1172895a => '近距離共有を開いて、もう一度お試しください。';

  @override
  String get uibff05de0 => '近距離共有を利用できません';

  @override
  String get ui7dd1497a => '近距離共有の転送が拒否されました';

  @override
  String get uic48aaa77 => '転送をキャンセルしますか？';

  @override
  String get ui76e862a => '続ける';

  @override
  String get ui8f6e8163 => '転送に失敗しました';

  @override
  String get ui8e848f3 => 'このセッションでは選択したファイルを読み取れませんでした。';

  @override
  String get ui993a9730 => 'LAN';

  @override
  String get ui7bfbbbbc => '直接';

  @override
  String get uibeea5c62 => 'リレー';

  @override
  String get uic0cc603d => 'バランス';

  @override
  String get uie7f50dc1 => 'LAN最適化';

  @override
  String get ui55e92233 => 'リレー最適化';

  @override
  String get uibecb56cc => '続行するには、このデバイスで転送内容を確認してください。';

  @override
  String get ui8061cac0 => '受信中の転送';

  @override
  String ui66888157(String p0) {
    return '$p0 を確認できます。';
  }

  @override
  String get uieaf9dad1 => '直接接続のみ';

  @override
  String get uia966d0f0 =>
      '現在リレーサーバーに接続できません。転送は直接接続を使用するため、制限の厳しいネットワークでは失敗する場合があります。';

  @override
  String uid66e00f2(String p0) {
    return '要対応: $p0 を確認してください';
  }

  @override
  String ui75655f13(String p0) {
    return '$p0 がファイルを送ろうとしています';
  }

  @override
  String get ui7f9bd4c => 'このファイルを受信できませんでした';

  @override
  String get uia62c1875 => 'このファイルを送信できませんでした';

  @override
  String get uia4392345 => '受信中';

  @override
  String get ui83fd00e9 => '送信中';

  @override
  String get uie84a8faf => '配信済み';

  @override
  String get uiffb5b7dd => '受信者の保存を待っています';

  @override
  String get ui4d2c3701 => '誰かがファイルを送ろうとしたときに通知します';

  @override
  String get ui5be345b4 => '送受信中のファイルを表示します';

  @override
  String get ui1d2c3b8b => '終了した転送';

  @override
  String get uif92c11a3 => '転送の完了・失敗時に通知します';

  @override
  String get uiae17e2d0 => '転送のライブ更新';

  @override
  String get ui9d70a4 => '進行中の転送をステータスバーでライブ表示します';

  @override
  String get ui4f5a851d => 'バックグラウンド転送';

  @override
  String get ui8cc7feb0 => 'Zapがバックグラウンドにあるときも転送を続けます';

  @override
  String get ui682e977 => 'その他の更新';

  @override
  String get uid5e1cfac => 'Zapからのその他の通知';

  @override
  String get ui3ecdc898 => '転送中';

  @override
  String get uid63ab2d5 => 'バックグラウンドで転送を続けています';

  @override
  String get ui9ddc09b => 'このデバイスに保存しました';

  @override
  String get uib3eed218 => '受信側デバイスに保存しました';

  @override
  String get ui7d00138b => 'このデバイスで転送中';

  @override
  String get uie51a102 => '受信者へ転送中';

  @override
  String get ui8877d311 => 'Zapを開いてこの更新を確認してください';

  @override
  String ui76965f17(String p0, String p1) {
    return '$p0 が「$p1」を送ろうとしています';
  }

  @override
  String get ui2ac7a3f9 => '受信の準備中';

  @override
  String get uif74cf0e => '転送の準備中';

  @override
  String get uic9854ac => '転送を拒否しました';

  @override
  String get uidb2a1cea => '転送を承認できませんでした';

  @override
  String get uif7b0257e => '転送を拒否できませんでした';

  @override
  String get ui4f748fdf => '転送リクエスト';

  @override
  String get ui183bdd3 => 'Zapを開いてこの転送の承認を完了してください。';

  @override
  String get ui85d95242 => 'Zapを開いてこのリクエストの拒否を完了してください。';

  @override
  String get uicc29904e => '時間内にアプリを開けませんでした。もう一度共有してください。';

  @override
  String get uic5e1f8b => 'Wi-Fi直接接続を利用できません。インターネット経由で接続しています';

  @override
  String get ui126befb6 => '自動';

  @override
  String get ui8570d5 => '直接接続を強制';

  @override
  String get uid8ab261d => 'リレーを強制';

  @override
  String get ui7a9b0017 => '両方を保持';

  @override
  String get ui60d134c0 => '既存ファイルを置き換え';

  @override
  String get ui75072687 => '重複をスキップ';

  @override
  String get ui3d54363b => '認証済みの接続の準備ができました。';

  @override
  String get uie030dc74 => 'テストがタイムアウトしました。';

  @override
  String get ui9dd9ee2a => '転送開始後にLANアップロードが失敗しました';

  @override
  String get ui28b223a8 => 'ローカル';

  @override
  String get uida0f373 => 'リモート';

  @override
  String get ui96668938 => 'ローカル接続を優先し、できない場合はインターネットを使用します。';

  @override
  String get ui328845a1 => '同じWi-Fiまたはテザリングを使用します。インターネットには切り替えません。';

  @override
  String get ui2ea7ce3d => 'インターネット接続を使って別のデバイスに接続します。';

  @override
  String ui9cbdb4d(String p0, String p1) {
    return '「$p0」を $p1 に送信できませんでした';
  }

  @override
  String ui77b9c131(String p0, String p1) {
    return '$p1 から「$p0」を受信できませんでした';
  }

  @override
  String get ui3352afdc => '保留中';

  @override
  String get ui383a8dc6 => '承認待ち';

  @override
  String get ui41d09a60 => '承認済み';

  @override
  String get ui30e84ec7 => '接続中';

  @override
  String get uiabc58ffc => '転送中';

  @override
  String get uif47b555d => '復旧中';

  @override
  String get uiec88aab2 => '完了';

  @override
  String get ui5579c3d4 => '失敗';

  @override
  String get uia62b09bc => 'キャンセル済み';

  @override
  String get ui478d190e => '未検証';

  @override
  String get uic89721e5 => '検証済み';

  @override
  String get uicfc2598b => '検証に失敗しました';

  @override
  String get uife5bd142 => '検証をスキップしました';

  @override
  String get uif7f62b49 => '後で';

  @override
  String get ui8614a9ee => '有効にする';

  @override
  String get ui2e823442 => '受信';

  @override
  String get uic4e23f84 => 'QRコードを表示';

  @override
  String get ui3bc0e3b7 => 'スキャンして接続';

  @override
  String get ui3dd0a1d9 => 'ファイルを選んで、同じアカウントの別のデバイスに送信します。';

  @override
  String get uie13c6bd0 => 'まずスキャンし、デバイスが見つかってからファイルを選びます。';

  @override
  String get uic0a8e29e => 'ファイルを選んで、連絡先の誰かに送信します。';

  @override
  String get ui2fce5efe => '自分のデバイス同士ですばやくスキャンして接続します。';

  @override
  String get ui90344cd2 => '近距離受信を停止しました';

  @override
  String get uib3e104e6 => 'このデバイスはローカルネットワーク上に表示されなくなりました。';

  @override
  String get uid9b1545a => '近距離受信を有効にしました';

  @override
  String get uidb25d2e4 => 'このデバイスは同じローカルネットワーク上に15分間表示されます。';

  @override
  String get ui37c9f0fa => 'インターネットを使う';

  @override
  String get ui6a7bbb34 => 'フレンドを追加';

  @override
  String get uiaff0c27f => '接続オプション';

  @override
  String get uiafa6c0a3 => 'もう一度探す';

  @override
  String get uib46dd872 => 'このコンテンツはプレビューできませんでした。';

  @override
  String get ui658f3664 => 'コピー';

  @override
  String get ui173a8def => 'リンクを開く';

  @override
  String get ui1ecc4ef9 => 'このリンクを開けませんでした。';

  @override
  String get ui6d2a6275 => '現在の下書きはこのテキストまたはリンクに置き換えられます。';

  @override
  String get uiff76963e => 'このコンテンツを準備できませんでした。もう一度お試しください。';

  @override
  String get ui8cffd9d1 => 'テキストまたはHTTP/HTTPSリンク';

  @override
  String get uif2d8afbf => '受信者を選択';

  @override
  String get ui98bfff6f => '準備中';

  @override
  String get uic9450e48 => '待機中';

  @override
  String get ui299ee3d4 => '検証中';

  @override
  String get uied8ccc73 => '安全なチャネルを準備中';

  @override
  String get ui4a737cc6 => '相手の確認を待っています';

  @override
  String get uib0a79728 => 'ファイルを転送中';

  @override
  String get uic9bf778 => '整合性をチェック中';

  @override
  String get ui6dc68a8b => '受領証は履歴で確認できます';

  @override
  String get ui675d458e => '操作ボタンから再試行してください';

  @override
  String get ui5207cfce => '履歴から再開または再送信できます';

  @override
  String get ui59ec076 => '続行するにはアップデートが必要です。';

  @override
  String get ui5edca568 => 'アプリは最新です。';

  @override
  String get ui40c424d6 => 'アプリのアップデート状態はまだ読み込まれていません。';

  @override
  String get ui27b05f68 => 'アップデートを確認中';

  @override
  String get ui825b7695 => 'アップデートが必要です';

  @override
  String get uibbbbda26 => '再起動してアップデート';

  @override
  String get ui676409df => 'アップデートがあります';

  @override
  String get ui889579c => 'アップデートを開始できませんでした';

  @override
  String uib883fc60(String p0) {
    return 'クラウド関数が失敗しました（HTTP $p0）';
  }

  @override
  String get ui4941342a => '処理がタイムアウトしました。接続を確認して、もう一度お試しください。';

  @override
  String get uia7c8539 => 'ネットワークに接続できません。再接続してからもう一度お試しください。';

  @override
  String get ui20fb27c9 => 'ストレージにアクセスできませんでした。ファイルの有無と権限を確認してください。';

  @override
  String get ui79280c61 => '続行するには権限が必要です。アクセス設定を更新してください。';

  @override
  String get ui7fc42596 => 'サービスは一時的に利用できません。しばらくしてからもう一度お試しください。';

  @override
  String get ui73a78f5c => 'アクセスが拒否されました。アカウントの権限を確認して、もう一度お試しください。';

  @override
  String get ui4877bc61 => '認証の有効期限が切れました。再度ログインしてからもう一度お試しください。';

  @override
  String get uib61a81f9 => 'サービスに接続できません。接続を確認して、もう一度お試しください。';

  @override
  String get uibaf32f26 => 'サービスは現在利用できません。しばらくしてからもう一度お試しください。';

  @override
  String get uib3e407d5 => 'ネットワークの問題が検出されました。接続を確認して、もう一度お試しください。';

  @override
  String get ui6a8b7280 => 'サービスは現在利用できません。しばらくしてからもう一度お試しください。';

  @override
  String get ui4670fe76 => '入力が無効か、対応していないデータです。確認してからもう一度お試しください。';

  @override
  String get uif7eb6dc4 => 'タイムアウト';

  @override
  String get uiddf203fe => 'このビルドではアップデートを利用できません。';

  @override
  String get ui23ca2c1c => 'アプリ内アップデートをテストするには、Shorebirdのリリースビルドを使用してください。';

  @override
  String get uia96577a4 => 'アプリはすでに最新です。';

  @override
  String get uib37ba663 => 'アップデートがあります。';

  @override
  String get ui2ea337a6 => 'Shorebirdはまだパッチのサイズやダウンロードの進行状況を提供していません。';

  @override
  String get ui429ca228 => 'アップデートをダウンロードしました。';

  @override
  String ui4f0090fc(String p0) {
    return 'パッチ $p0 の準備ができました。再起動後に適用されます。';
  }

  @override
  String get uia7fb6121 => 'ダウンロードしたパッチを適用するにはアプリを再起動してください。';

  @override
  String get uibe6379ec => 'ダウンロード済みのアップデートが適用を待っています。';

  @override
  String uidd414563(String p0) {
    return 'パッチ $p0 の準備ができました。アプリを再起動するとアップデートが完了します。';
  }

  @override
  String get ui2aebbf4 => 'アプリを再起動するとアップデートが完了します。';

  @override
  String get ui910d6c54 => 'スタックトレース:';

  @override
  String get uicb4844e6 => '拒否';

  @override
  String get ui744f18ca => '選択したものを承認';

  @override
  String uia8ce5bdf(String p0) {
    return '空き容量: $p0';
  }

  @override
  String get ui539307de => 'ダウンロード';

  @override
  String get uif8f3c436 => 'その他のファイル';

  @override
  String get ui6749c5ea => 'テキストまたはリンクを入力してください。';

  @override
  String get ui403528f5 => 'テキストは64 KiB以下にしてください。';

  @override
  String get uibafcdd26 => '有効なHTTPまたはHTTPSのリンクを入力してください。';

  @override
  String get ui93a27e55 => 'リセットに失敗しました';

  @override
  String get ui743c7de0 => 'もう一度お試しください。';

  @override
  String get uib62966b7 => 'ログインに失敗しました';

  @override
  String get uibb5088ab => '再送信に失敗しました';

  @override
  String get ui5a5fd5d => 'しばらくしてからお試しください。';

  @override
  String get ui6dc44571 => '更新に失敗しました';

  @override
  String get uicd97d886 => '登録に失敗しました';

  @override
  String get uia57007d7 => '名前を更新できませんでした';

  @override
  String get uia636709e => 'ログを送信できませんでした';

  @override
  String get uiddf4f36b => 'ストレージへのアクセスを確認して、もう一度お試しください。';

  @override
  String get ui68939bad => 'ログを消去できませんでした';

  @override
  String get ui96b112a1 => '設定を更新できませんでした';

  @override
  String get uif74b459a => 'ブロックを解除できませんでした';

  @override
  String get ui433d7a46 => '転送リクエストを承認できませんでした。';

  @override
  String get uidab04c8e => 'もう一度キャンセルしてください。';

  @override
  String get ui111d6118 => '履歴を消去できませんでした';

  @override
  String get uid85891e0 => '項目を削除できませんでした';

  @override
  String get ui37b532df => '再送信を準備できませんでした';

  @override
  String get ui659e4021 => 'ファイルが利用可能か確認して、もう一度お試しください。';

  @override
  String get ui9a1e579f => 'リモート転送に失敗しました';

  @override
  String get ui43abdc9 => '接続と送信先の状態を確認して、もう一度お試しください。';

  @override
  String get ui4593fae8 => 'ユーザーを特定できませんでした';

  @override
  String get ui6631dde3 => 'メールアドレスと接続を確認して、もう一度お試しください。';

  @override
  String get ui91d68789 => 'ファイルを選択できませんでした';

  @override
  String get ui2194336e => 'ストレージへのアクセスを確認して、もう一度お試しください。';

  @override
  String get ui939972b6 => 'フォルダを選択できませんでした';

  @override
  String get uif99572e0 => 'フォルダへのアクセス権限を確認して、もう一度お試しください。';

  @override
  String get ui6e13cbcb => '接続を確認して、もう一度送信してください。';

  @override
  String get uiff9fd14e => '受信者の状態を確認して、もう一度お試しください。';

  @override
  String get ui5f8d9a4a => '近距離共有の転送を開始できませんでした。もう一度お試しください。';

  @override
  String get uia79b77ff => '送信先デバイスに接続できません。しばらくしてからもう一度お試しください。';

  @override
  String get ui55c5943a => '近距離共有の転送に失敗しました';

  @override
  String get uiebb598e8 => '両方のデバイスが同じネットワークにあることを確認して、もう一度お試しください。';

  @override
  String get ui5dd76094 => '予期しないエラーが発生しました。チームに通知されました。';

  @override
  String get ui14515e31 => '不明なデバイス';

  @override
  String get uicc810ae4 => 'コピーしたリンクを共有';

  @override
  String get ui27e1123 => 'コピーしたテキストを共有';

  @override
  String get ui4b0fd830 => '× をタップして閉じる';

  @override
  String get uibbd12f21 => 'デバイス間で直接共有';

  @override
  String get uib71d4612 => '写真、動画、フォルダを選んで、近くのデバイスやフレンドに直接送信します。';

  @override
  String get uicb7a044f => 'フレンドに表示中';

  @override
  String get uidbaec539 => '非表示中 — タップして表示';

  @override
  String get uia9789e95 => 'Zapのアップデート';

  @override
  String get ui642d8934 => 'アップデートの確認';

  @override
  String get uiedd06259 => 'バージョンを取得できません';

  @override
  String ui1609c444(String p0) {
    return '現在のバージョン: $p0';
  }

  @override
  String get ui6f2c7466 => '続行すると、以下に同意したものとみなされます:';

  @override
  String get ui2526541f => 'プライバシーポリシー';

  @override
  String get uid63843d4 => '光の速さで転送';

  @override
  String get uic47c37c8 => 'オフライン';

  @override
  String get uid0efcbee => 'すべて承認';

  @override
  String get ui60937e5e => 'すべて拒否';

  @override
  String get uiccc53ed6 => 'お気に入り解除';

  @override
  String get ui7c6c19ed => 'お気に入り';

  @override
  String ui75995d2b(String p0) {
    return '$p0 · 保留中';
  }

  @override
  String get uic197c7e2 => 'スキップ';

  @override
  String get ui1742fd3e => 'MacBook Pro';

  @override
  String get ui8d5a8c84 => '受信準備完了';

  @override
  String get uif3e05a2c => 'AlexのPixel 9';

  @override
  String get ui5f1c1daf => '同じWi-Fiネットワーク';

  @override
  String get uib8b931bf => 'Vacation_RAW';

  @override
  String get uiaed3c5d8 => '48ファイル · 4.8 GB';

  @override
  String get uia36eb1db => 'Project_Film_4K.mov';

  @override
  String get uifb771552 => 'ProRes · 8.2 GB';

  @override
  String get uie427b7c => 'エンドツーエンドで検証済み';

  @override
  String get ui959e38be => 'セキュリティコード:';

  @override
  String get uic02ae80 => '転送はローカルネットワークの外に出ません';

  @override
  String get ui694c5671 => '58 MB/s';

  @override
  String get uibdaa9426 => '3.2 GB / 4.5 GB';

  @override
  String get uife5eef91 => '残り18秒';

  @override
  String get uia143683f =>
      'アカウント、プロフィール、転送のメタデータが完全に削除されます。最後の操作を有効にするには DELETE と入力してください。';

  @override
  String get ui819f3fe => 'あなたのデータ';

  @override
  String get uib307f160 => 'アカウント設定と転送メタデータの統計を含むパッケージを作成します。';

  @override
  String uic748bef3(String p0) {
    return '最終リクエスト: $p0';
  }

  @override
  String get uib10d4f4e => 'アカウントを削除すると、元に戻すことはできません。';

  @override
  String get uia620b366 => 'ご質問やデータのリクエストはありますか？';

  @override
  String get ui3d2097b4 => '初回セットアップ';

  @override
  String get ui32e60e16 => '後で完了する';

  @override
  String get uib281961f => 'ほかにも試せること';

  @override
  String get ui603ef3f7 => 'アクティビティとストレージ';

  @override
  String get ui6a180d15 => 'ファイルを管理';

  @override
  String uif8c2e14f(String p0, String p1) {
    return 'Zapは $p1 回の転送で $p0 を送受信しました。';
  }

  @override
  String get ui7ca39490 => 'すべてのシステムが稼働中';

  @override
  String get ui77006e3e => 'システム構成';

  @override
  String get ui884edc85 => 'すぐにファイルを送受信できます。';

  @override
  String get ui72bb6e29 => '近距離共有を有効にするには、以下の必要な権限を許可してください。';

  @override
  String ui917dae9(String p0, String p1) {
    return '$p1 件中 $p0 件設定済み';
  }

  @override
  String get ui7da450dc => 'Zapの接続ルートを選び、カスタムSTUN/TURNサーバーを設定します。';

  @override
  String get uie352a53a => 'タスクトレイに最小化';

  @override
  String get uief198661 => 'アプリを終了';

  @override
  String get uib4bb78d9 => 'アバターを選択';

  @override
  String get ui6e3c0713 => '背景色を選択';

  @override
  String get uif9528907 => 'システムの権限は、下の3つの通知カテゴリとは別に管理します。';

  @override
  String get ui97c1cc57 => 'システム通知は現在ブロックされています。権限が戻るとこれらの設定が適用されます。';

  @override
  String get ui83fd046f => 'メール検索での公開範囲';

  @override
  String get ui1fc1a882 => 'ブロック中のユーザー';

  @override
  String get ui4a4ae4ba => '現在ブロックしているユーザーはいません。';

  @override
  String get uic2c76cb1 => '編集';

  @override
  String get ui138f40b0 => 'ファイルを参照';

  @override
  String get ui43efba47 => '写真、動画、ドキュメント、アーカイブを選択';

  @override
  String get uif4acc73a => '送信先の選択準備完了';

  @override
  String get ui74a0ae7 => '送信キューを作成';

  @override
  String uid7a29917(String p0) {
    return '$p0 個のファイルにパスがありません。送信する前に削除するか置き換えてください。';
  }

  @override
  String get ui13d0aec => '0ファイル · 0 KB';

  @override
  String uic4eeaa73(String p0, String p1) {
    return '$p0 件準備完了 | $p1';
  }

  @override
  String get ui3bef723f => '詳細はありません';

  @override
  String get ui72a02209 => 'メディアファイルが見つかりません';

  @override
  String get ui927aaf9a => '動画を再生できませんでした';

  @override
  String get uibcade02b => '統計';

  @override
  String ui3826ddde(String p0) {
    return '$p0 件選択中';
  }

  @override
  String get ui2124c3c5 => '7日間の転送量';

  @override
  String uidfa4f7c7(String p0) {
    return '最大: $p0';
  }

  @override
  String get uibba2a3f0 => '表示';

  @override
  String get uiade3b28d => 'ファイルと履歴を削除';

  @override
  String uiece34790(String p0, String p1) {
    return '$p0 • $p1 ファイル';
  }

  @override
  String get ui8300979f => 'まとめての概要';

  @override
  String get uiee83229e => '転送の概要';

  @override
  String get uic5f11e28 => '転送が完了しました';

  @override
  String get ui1b927d2 => '送信先:';

  @override
  String get ui72ad2498 => '送信元:';

  @override
  String get uib4a5eeab => 'カメラでのスキャンを利用できません';

  @override
  String get ui4bc33d06 => '相手のデバイスに表示されている接続コードを入力して、ペアリングしてファイルを送信します。';

  @override
  String get ui21350d43 => '接続しました';

  @override
  String get uicba1427f => '接続用QRをスキャン中…';

  @override
  String get uid781bc61 => 'まだコードを表示できません';

  @override
  String get ui9391d555 => 'このデバイスのセットアップを完了しています。しばらくしてからもう一度お試しください。';

  @override
  String get ui90a7e9cd => '近くのデバイスが本人であることを確認できるよう、Zapにログインしてください。';

  @override
  String ui7d564449(String p0) {
    return 'デバイス: $p0';
  }

  @override
  String ui58007d04(String p0) {
    return 'ユーザー: $p0';
  }

  @override
  String get uifd349395 => '現在利用できる近くのデバイスはありません';

  @override
  String get ui5808e843 => 'ローカル近距離';

  @override
  String get ui5c29b1fb => 'フレンドが見つかりません';

  @override
  String ui1cae4d3b(String p0) {
    return '$p0 から自動承認しました。転送を開始します';
  }

  @override
  String ui6199fa64(String p0) {
    return '送信する前に、このコードを $p0 と照合してください。';
  }

  @override
  String ui5455f616(String p0) {
    return 'ファイルを受信する前に、$p0 にこのコードを確認してもらってください。';
  }

  @override
  String ui4289de6b(String p0) {
    return '今すぐ $p0 を停止しますか？途中までのデータは削除され、転送は再開されません。';
  }

  @override
  String get uif174705b => 'ステータスバーの更新を有効にする';

  @override
  String get ui1d350ed9 => 'ステータスバーのチップと常駐通知で、ファイル転送の進行状況をリアルタイムで確認できます。';

  @override
  String get ui4da23db0 => '受信者を選んでからファイルを選択';

  @override
  String get uib7833b1d => 'まずファイルを選び、次に送信先を選びます。';

  @override
  String get ui5ba40b6c => '他のデバイスがこのデバイスにファイルを送る方法を選びます。';

  @override
  String get ui9a76fea7 => '進行中の転送';

  @override
  String get ui4e66f4c5 => '利用できる受信者がいません';

  @override
  String get ui18f82bd3 =>
      '両方のデバイスを同じWi-Fiまたはテザリングに接続し、Zapを開いてください。ローカルモードではインターネットに切り替えません。';

  @override
  String get uid3ffc33f =>
      '両方のデバイスをインターネットに接続し、Zapを開いてください。フレンドを追加するか、相手のQRコードをスキャンして接続します。';

  @override
  String get ui76d1b7d7 =>
      '別のデバイスでZapを開いてください。ローカル接続には同じWi-Fiを使い、インターネット経由で送るにはフレンドを追加します。';

  @override
  String get ui8fd4cc07 => '最近のアクティビティ';

  @override
  String get uia475d9f3 => 'すべて表示';

  @override
  String get ui1b4eb2a => '自動（推奨）';

  @override
  String get ui3e142d5e => 'テキスト';

  @override
  String get ui8e08e589 => 'リンク';

  @override
  String ui7e289577(String p0, String p1) {
    return 'ファイル $p0/$p1';
  }

  @override
  String get uide98eb3e => 'この画面を表示できませんでした:';

  @override
  String get uif1c67ab1 => '保存先';

  @override
  String get uief87c8fb => 'ファイルがすでに存在する場合';

  @override
  String get uic6e4fcbf => '今後のリクエストでは保存済みのフォルダと重複時の設定が使われます。';

  @override
  String ui3f51462b(String p0) {
    return '選択したサイズ: $p0';
  }

  @override
  String get ui823681e8 => '受信するファイル';

  @override
  String uie7855fa0(String p0, String p1) {
    return '$p0/$p1 件選択';
  }

  @override
  String uic75b62f6(String p0, String p1) {
    return '$p0 ファイル · $p1';
  }

  @override
  String get ui52f50eae => 'ホーム';

  @override
  String get ui6de87ae9 => '弱い';

  @override
  String get ui82fa0d53 => '普通';

  @override
  String get ui7a8c7df8 => '良い';

  @override
  String get uidad409a => '強い';

  @override
  String get ui1b9ae0bb => 'English';

  @override
  String get ui6afed25 => '温かみのある羊皮紙のライトテーマ';

  @override
  String get ui55e3ba2f => '深いチャコールのダークテーマ';

  @override
  String get uif6fe6860 => '純粋なOLEDブラック';

  @override
  String get ui6a4179d8 => '追加の権限は不要です';

  @override
  String get ui3966b4e5 => 'このデバイスでは通知の許可を別途求めずにZapの通知を表示できます。';

  @override
  String get ui59a6ebea => '通知はオンです';

  @override
  String get uiab0ffc47 => 'このデバイスでは転送の通知が有効です。';

  @override
  String get uibdb15edc => '通知はオフです';

  @override
  String get ui81aead6b => 'オンにすると転送リクエストや進行状況の通知を受け取れます。';

  @override
  String get ui3fe0ca70 => 'システム設定でブロックされています';

  @override
  String get uiea76c8ab => 'システム設定を開いて、通知を再度有効にしてください。';

  @override
  String get ui79d04770 => '履歴を表示';

  @override
  String get ui4e4885ac => '受領証を表示';

  @override
  String get ui5353e207 => 'Zapの転送';

  @override
  String get uid48ce16f => '受信の準備中…';

  @override
  String get uid6a53243 => 'このデバイスで対応が必要です';

  @override
  String get ui67dde974 => '受信リクエスト';

  @override
  String get ui444dd63a => '送信の準備中';

  @override
  String get ui349f4172 => '送信中の転送';

  @override
  String get uie6cbf045 => '送信者に接続中';

  @override
  String get ui980aa8d3 => '受信者に接続中';

  @override
  String get ui1c282c33 => '承認済み。送信者を待っています';

  @override
  String get ui92a54e06 => '承認を待っています';

  @override
  String get ui38be57e4 => 'このデバイスで受信中';

  @override
  String get ui5d93a339 => '受信者に送信中';

  @override
  String get ui6e0a640c => '受信を再開中';

  @override
  String get uif4f6d601 => '送信を再開中';

  @override
  String get uid285f18e => 'このデバイスに保存中';

  @override
  String get uia613a292 => '受信者の保存確認を待っています';

  @override
  String get ui652ef2f5 => '受信を完了中';

  @override
  String get ui4a9494b6 => '送信を完了中';

  @override
  String get ui699ef19 => '転送完了';

  @override
  String get ui36df4431 => 'このデバイスの既存ファイルを保持しました';

  @override
  String get ui3bd2fc46 => '受信者が既存のファイルを保持しました';

  @override
  String get uia5d944ca => '転送をスキップしました';

  @override
  String get uia16b60bf => 'このデバイスに保存できませんでした';

  @override
  String get ui1cd10190 => '受信者がファイルを保存できませんでした';

  @override
  String get ui5290260f => '転送を停止しました';

  @override
  String get uid95075eb => '転送の更新';

  @override
  String get ui9e437c74 => 'キュー待ち';

  @override
  String get ui86e0e3ee => '完了処理中';

  @override
  String get uiSidebarExpand => 'サイドバーを展開';

  @override
  String get uiSidebarCollapse => 'サイドバーを折りたたむ';

  @override
  String get uiManageSavedDevice => '保存済みデバイスを管理';

  @override
  String get uiRemoveSavedDevice => '保存済みデバイスを削除';

  @override
  String uiQueuePosition(String p0) {
    return 'キュー $p0 番目';
  }

  @override
  String get uiaf34335c => 'インターネット';

  @override
  String get ui62fda38d => '接続方法';

  @override
  String get ui4b91d34b => '代わりにインターネットを使う';

  @override
  String get uic5f1f3fb => '可能なら近距離で、できなければインターネット経由で接続します。';

  @override
  String get ui982b5338 => '同じWi-Fiまたはテザリングのみ。インターネットは不要です。';

  @override
  String get ui1b5b590f => '両方のデバイスがオンラインならどこでも使えます。';

  @override
  String get uie99bd022 => 'デバイスを探しています…';

  @override
  String get uie3f24339 => '別のデバイスでZapを開くか、フレンドを追加してください。';

  @override
  String get uife31b3f8 => '同じWi-FiまたはテザリングのデバイスでZapを開いてください。';

  @override
  String get ui13820c38 => 'フレンドを追加するか、相手のQRコードをスキャンして接続します。';

  @override
  String get uifd8a0849 => '送受信したものはすべてここに表示されます。';

  @override
  String uif61870e7(String p0) {
    return '$p0 件の転送が進行中';
  }

  @override
  String get ui502b7d7a => '完了するまでZapを開いたままにしてください';

  @override
  String get ui1aed6aaa => 'アプリを離れて約30秒後に、iOSは転送を一時停止します。';

  @override
  String get ui5d0f1e01 => 'ファイルをドロップして送信';

  @override
  String get ui32d7a557 => 'スキップ済み';

  @override
  String get uif050c067 => '拒否済み';

  @override
  String get uid29421ef => '一致するものがありません';

  @override
  String get uic7dd223e => '検索条件やフィルタに一致するものはありません。';

  @override
  String get ui240d53c9 => 'フィルタをクリア';

  @override
  String get ui4c107cc7 => '過去の転送を検索中…';

  @override
  String get uie7c0775e => '今日';

  @override
  String get ui93ae68c7 => '昨日';

  @override
  String get uif0a1b2c3 => '共有するフォルダを選択';

  @override
  String ui3c9d5e71(String p0) {
    return '読み取れない $p0 個の項目をスキップしました';
  }

  @override
  String ui7a2e4b90(String p0) {
    return 'フォルダをスキャン中… $p0 ファイル';
  }

  @override
  String get uid4e6f803 => 'インターネット経由で自分のデバイスやフレンドと共有します。';

  @override
  String get uiSenderCancelled => '送信者がキャンセルしました';

  @override
  String get uiChooseReceiveFolder => '受信ファイルの保存先を選択';

  @override
  String get uiVerifyEmailPending =>
      'まだ確認されていません。お送りしたメールのリンクを開いてから、もう一度確認してください。少し時間がかかる場合があるので、迷惑メールフォルダも確認してください。';

  @override
  String get uiVerifyEmailWrongAddress => 'アドレスが間違っていますか？';

  @override
  String get uiVerifyEmailUseDifferent => '別のメールアドレスを使う';

  @override
  String get uiTransferSendingNow => '送信中…';

  @override
  String get uiTransferReceivingNow => '受信中…';

  @override
  String get uiTransferSending => '送信中';

  @override
  String get uiTransferReceiving => '受信中';

  @override
  String uiTransferTimeLeft(String p0) {
    return '残り約$p0';
  }

  @override
  String uiTransferToTarget(String p0) {
    return '$p0 へ';
  }

  @override
  String uiTransferFromTarget(String p0) {
    return '$p0 から';
  }

  @override
  String get uiTransferWaitingForSender => '送信者を待っています';

  @override
  String uiTransferWaitingForNamed(String p0) {
    return '$p0 の送信を待っています';
  }

  @override
  String get uiTransferFailedSendHint =>
      'このファイルの転送が終わる前に接続が切れました。履歴からもう一度送信できます。';

  @override
  String get uiTransferFailedReceiveHint =>
      'このファイルの転送が終わる前に接続が切れました。送信者にもう一度送ってもらってください。';

  @override
  String get uiTargetNearbyDevice => '近くのデバイス';

  @override
  String get uiTargetOnYourNetwork => '同じネットワーク上';

  @override
  String get uiTargetCloseBy => '近く';

  @override
  String get uiTargetOpenZapOnDevice => 'このデバイスでZapを開いてください';

  @override
  String get uiTargetOnYourWifi => '同じWi-Fi上';

  @override
  String get uiTargetNotFoundNearby => '近くでまだ見つかりません';

  @override
  String get uiTargetOverInternet => 'インターネット経由';

  @override
  String get uiTargetOfflineRequest => 'オフライン · リクエストが届きます';

  @override
  String get uiTargetFriendFallback => 'フレンド';

  @override
  String get uiTargetRoleMyDevice => '自分のデバイス';

  @override
  String get uiTargetAvailable => '利用可能';

  @override
  String get uiModeAutoSummary => '自動で接続します。可能なら近距離で、できなければインターネット経由です。';

  @override
  String get uiHotspotHelpLink => 'Wi-Fiがない場合はテザリングを使う';

  @override
  String get uiHotspotHelpTitle => 'Wi-Fiなしで共有';

  @override
  String get uiHotspotHelpIntro =>
      '1台のスマートフォンのテザリングをネットワークにできます。Zapは2台のデバイス間で直接送信します。';

  @override
  String get uiHotspotStepTurnOn => '1台のスマートフォンの設定でテザリングをオンにします。';

  @override
  String get uiHotspotStepJoin => 'もう一方のデバイスで、そのテザリングのWi-Fiに接続します。';

  @override
  String get uiHotspotStepOpen => '両方でZapを開きます。もう一方のデバイスが「近く」に表示されます。';

  @override
  String get uiHotspotHelpNoData => 'この方法で送るファイルはモバイルデータを使いません。';

  @override
  String get uiHotspotHelpDone => 'OK';

  @override
  String uiPickerNoMatches(String p0) {
    return '「$p0」に一致する人はいません';
  }

  @override
  String get uiFileCountOne => '1ファイル';

  @override
  String uiFileCountMany(String p0) {
    return '$p0 ファイル';
  }

  @override
  String uiFilesQueuedOne(String p0) {
    return '$p0 宛てに1個のファイルをキューに追加しました。';
  }

  @override
  String uiFilesAddedOne(String p0) {
    return '$p0 から1個のファイルを追加しました。';
  }

  @override
  String get uiDuplicatesSkippedOne => '重複する1個のファイルをスキップしました';

  @override
  String get uiMissingPathOne => '1個のファイルにパスがありません。送信する前に削除するか置き換えてください。';

  @override
  String get uiPickerNoOneYet => 'まだ送信できる相手がいません';

  @override
  String get uiSelectionDirectPicks => '選んだファイル';

  @override
  String get uiSelectionRootFolder => '最上位フォルダ';

  @override
  String get uiCancelAll => 'すべてキャンセル';

  @override
  String get uiCancelAllTitle => 'すべての転送をキャンセルしますか？';

  @override
  String uiCancelAllBody(String p0) {
    return '実行中の $p0 件の転送が停止します。';
  }

  @override
  String uiTransferBytesOf(String p0, String p1) {
    return '$p0 / $p1';
  }

  @override
  String uiFriendInternetLimitNote(String p0) {
    return 'インターネット経由では、フレンドは1回の送信につき最大 $p0 まで受信できます。自分のデバイスならもっと送れます。';
  }

  @override
  String get uiDropToAddFiles => 'ドロップしてファイルを追加';

  @override
  String get uiBrowseOrDropFiles => 'ここにファイルをドロップするか、写真、動画、ドキュメント、アーカイブを選択';

  @override
  String get uiUndo => '元に戻す';

  @override
  String get uiSelectionClearedOne => '選択から1個のファイルを削除しました';

  @override
  String uiSelectionClearedMany(String p0) {
    return '選択から $p0 個のファイルを削除しました';
  }

  @override
  String uiDurationSeconds(String p0) {
    return '$p0秒';
  }

  @override
  String uiDurationMinutes(String p0) {
    return '$p0分';
  }

  @override
  String uiDurationHours(String p0) {
    return '$p0時間';
  }

  @override
  String uiNavItemWithCount(String p0, String p1) {
    return '$p0、新着$p1件';
  }

  @override
  String get uiSignOut => 'サインアウト';

  @override
  String get uiHandleRules => 'ユーザー名に使えるのは英字、数字、アンダースコアのみです（3〜20文字）';

  @override
  String get uiHandleAvailable => '利用できます';

  @override
  String get uiHandleTaken => 'このユーザー名は使用されています';

  @override
  String get uiHandleCheckFailed => '利用可能か確認できませんでした。もう一度お試しください。';

  @override
  String get uiRestartApp => 'アプリを再起動';

  @override
  String get uiZapUser => 'Zap ユーザー';

  @override
  String get uiSetupFilesReady => 'ファイル選択を使用できます。';

  @override
  String get uiSetupNoSetupNeeded => '設定は不要です';

  @override
  String get uiSetupCameraWeb => 'スキャン時にブラウザーがカメラへのアクセスを求めます。';

  @override
  String get uiSetupCameraReady => '準備万端です！';

  @override
  String get uiSetupNearbyTitle => '近くの共有';

  @override
  String get uiSetupNearbyReady => 'Zap は近くのスマートフォンを見つけられます。';

  @override
  String get uiSetupNotificationsReady => '転送の通知が有効になりました！';

  @override
  String uiSetupTimeSeconds(String p0) {
    return '約$p0秒';
  }

  @override
  String get uiChecklistAllActive => 'すべて有効です！';

  @override
  String get uiChecklistHalfway => '半分以上完了しました！';

  @override
  String get uiChecklistGreatStart => 'いいスタートです！続けましょう。';

  @override
  String get uiChecklistAlreadyDone => '完了済み';

  @override
  String get uiSaveFolderIos => 'アプリの書類フォルダーに保存（iOS が管理）';

  @override
  String get uiSaveFolderAndroid => 'Downloads/Zap に保存（Android が管理）';

  @override
  String get uiChooseDefaultReceiveFolder => '既定の受信フォルダーを選択';

  @override
  String get uiSaveFolderWeb => 'ダウンロードはブラウザーが保存します。';

  @override
  String get uiAnalyticsTitle => '製品の改善にご協力ください';

  @override
  String get uiAnalyticsSubtitle => '匿名の接続・パフォーマンスデータを共有';

  @override
  String get uiUpdatePreferenceSaveFailed =>
      'アップデートの設定を保存できませんでした。もう一度お試しください。';

  @override
  String get uiDiscoveryOn => 'ユーザー名で見つけてもらえるようになりました';

  @override
  String get uiDiscoveryOff => 'ユーザー名での検索をオフにしました';

  @override
  String get uiVisibilityUpdated => '公開範囲を更新しました';

  @override
  String get uiFriendRequestsOn => '友達リクエストをオンにしました';

  @override
  String get uiFriendRequestsOff => '友達リクエストをオフにしました';

  @override
  String get uiPresenceOnline => '友達にオンラインと表示されます';

  @override
  String get uiPresenceOffline => 'オフラインと表示されるようになりました';

  @override
  String get uiTurnOnNotifications => '通知をオンにする';

  @override
  String get uiOpenSystemSettings => 'システム設定を開く';

  @override
  String get uiNoDevicesFound => 'デバイスが見つかりません';

  @override
  String get uiFriendRequestSent => 'リクエスト送信済み';

  @override
  String get uiFriendRequestReceived => 'リクエストを受信';

  @override
  String get uiNoPendingRequests => '保留中のリクエストはありません';

  @override
  String get uiNoPendingRequestsBody => '新しいリクエストはここに表示されます。';

  @override
  String get uiAddFirstFriend => '最初の友達を追加';

  @override
  String get uiAddFirstFriendBody => '信頼できる相手とインターネット経由でファイルを共有しましょう。';

  @override
  String uiIncomingRequestFrom(String p0) {
    return '受信リクエスト • $p0';
  }

  @override
  String get uiRemoveSavedDeviceTitle => '保存したデバイスを削除しますか？';

  @override
  String uiRemoveSavedDeviceBody(String p0, String p1) {
    return '「$p0」をデバイス一覧から削除しますか？そのデバイスで Zap を開くと再び表示されます。\n\n最終アクティブ：$p1';
  }

  @override
  String get uiSavedDeviceRemoved => '保存したデバイスを削除しました';

  @override
  String get uiRemoveDeviceFailed => 'デバイスを削除できませんでした。もう一度お試しください。';

  @override
  String uiSentToPeer(String p0) {
    return '$p0 に送信';
  }

  @override
  String uiReceivedFromPeer(String p0) {
    return '$p0 から受信';
  }

  @override
  String get uiDismissPreview => 'プレビューを閉じる';

  @override
  String get uiCategoryMusicAudio => '音楽・オーディオ';

  @override
  String get uiCategoryDocuments => '書類';

  @override
  String get uiCategoryArchives => 'アーカイブ';

  @override
  String get uiTransferWasCancelled => '転送はキャンセルされました。';

  @override
  String get uiTransferFailedToComplete => '転送を完了できませんでした。';

  @override
  String get uiInvalidQrCode => '無効な QR コード';

  @override
  String get uiFileSendFailed => 'ファイルを送信できませんでした';

  @override
  String get uiNoNotificationsYet => 'まだ通知はありません';

  @override
  String get uiNoNotificationsBody => '転送の更新や友達リクエストがここに表示されます。';

  @override
  String uiAlertSettingOn(String p0) {
    return '$p0：オン';
  }

  @override
  String uiAlertSettingOff(String p0) {
    return '$p0：オフ';
  }

  @override
  String get uiGreetingAnonymous => 'こんにちは';

  @override
  String uiGreetingNamed(String p0) {
    return 'こんにちは、$p0さん';
  }

  @override
  String get uiKeychainError =>
      'Zap が安全なキーチェーンにアクセスできませんでした。最新の Mac 版をインストールし、求められたら macOS のキーチェーンへのアクセスを許可してください。';

  @override
  String get uiDesktopUpdateTitle => 'アプリのアップデート';

  @override
  String get uiDesktopUpdatePreference => 'アップデートの設定';

  @override
  String get uiDesktopUpdateManual => '手動確認のみ';

  @override
  String get uiDesktopUpdateNotify => '起動時に通知';

  @override
  String get uiDesktopUpdateAutomatic => '起動時に自動インストール';

  @override
  String get uiDesktopUpdateCheck => 'アップデートを確認';

  @override
  String get uiDesktopUpdateInstall => 'インストールして再起動';

  @override
  String get uiDesktopUpdateCancel => '保留中のアップデートをキャンセル';

  @override
  String get uiDesktopUpdateDescription =>
      'Zap の実行中は 6 時間ごとに確認します。アップデートは進行中の転送が終わるまで待ちます。';

  @override
  String get uiDesktopUpdateManualDescription =>
      'Zap は「アップデートを確認」を選んだときだけ確認します。インストールは進行中の転送が終わるまで待ちます。';

  @override
  String get uiDesktopUpdateUnconfigured =>
      'このビルドではアップデートを利用できません。公式リリースをインストールしてください。';

  @override
  String get uiDesktopUpdateAvailableTitle => 'Zap のアップデートがあります';

  @override
  String uiDesktopUpdateAvailableBody(String p0) {
    return 'Zap $p0 の準備ができました。設定 → アプリのアップデートからインストールしてください。';
  }

  @override
  String get uiDesktopUpdateIdle => '準備ができたら確認してください。';

  @override
  String get uiDesktopUpdateChecking => 'アップデートを確認しています…';

  @override
  String get uiDesktopUpdateCurrent => '最新バージョンです。';

  @override
  String uiDesktopUpdateVersionAvailable(String p0) {
    return 'バージョン $p0 が利用できます。';
  }

  @override
  String uiDesktopUpdateDownloading(String p0) {
    return 'アップデートをダウンロード中… $p0%';
  }

  @override
  String get uiDesktopUpdateWaiting =>
      'アップデートをダウンロードしました。再起動の前に転送が終わるのを待っています。';

  @override
  String get uiDesktopUpdateInstalling => 'アップデートをインストール中です。Zap は再度開きます…';

  @override
  String get uiDesktopUpdateReadOnly =>
      'Zap を書き込み可能なアプリケーションフォルダーに移動してから、もう一度アップデートしてください。';

  @override
  String get uiDesktopUpdateFailed => 'アップデートを完了できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get uiChecklistGetStarted => 'セットアップを始めましょう！';

  @override
  String get uiThemeMatchDevice => '端末に合わせる';

  @override
  String get uiThemeMatchDeviceHint => '端末の設定に合わせてライトまたはダーク';

  @override
  String get uiLanguageMatchDevice => '端末の言語';

  @override
  String get uiRiskyFilesWarning =>
      '一部のファイルは端末上でコードを実行する可能性があります（例：.apk、.exe）。送信者を信頼できる場合のみ受け入れてください。';

  @override
  String uiTransferFromSender(String p0) {
    return '$p0 から';
  }

  @override
  String uiAlwaysAcceptFrom(String p0) {
    return '$p0 からは常に受け入れる';
  }

  @override
  String get uiSomeone => '誰か';

  @override
  String get uiThisFriend => 'このフレンド';

  @override
  String get uiDeclineFailed => 'リクエストを辞退できませんでした';

  @override
  String get uiShareUsageDataTitle => '利用状況データを共有しますか？';

  @override
  String get uiShareUsageDataBody =>
      '匿名のクラッシュレポートと利用統計は、不具合の修正に役立ちます。ファイルが含まれることはありません。設定でいつでも変更できます。';

  @override
  String get uiNotNow => '今はしない';

  @override
  String get uiAllow => '許可';

  @override
  String get uiOpenWithDefaultApp => '既定のアプリで開く';

  @override
  String get uiSendWithAnotherApp => '別のアプリで送信';

  @override
  String get uiSendRequest => 'リクエストを送信';

  @override
  String get uiResendMessageCopied => 'メッセージをコピーしました。送信者に貼り付けて送ってください。';

  @override
  String get uiCopyResendRequest => '再送リクエストをコピー';

  @override
  String uiResendRequestNamed(String p0, String p1) {
    return '$p0、「$p1」が最後まで届きませんでした。もう一度送っていただけますか？Zap は中断した場所から再開します。';
  }

  @override
  String uiResendRequestUnnamed(String p0) {
    return '「$p0」が最後まで届きませんでした。もう一度送っていただけますか？Zap は中断した場所から再開します。';
  }

  @override
  String uiAskNameToSendAgain(String p0) {
    return '$p0 さんにもう一度送ってもらってください。';
  }

  @override
  String get uiConnectionDroppedBeforeFinish => 'このファイルが完了する前に接続が切れました。';

  @override
  String get uiStalled => '停止中';

  @override
  String get uiCalculating => '計算中…';

  @override
  String get uiBulkRemovedOne => '履歴から1件を削除しました';

  @override
  String uiBulkRemovedOther(String p0) {
    return '履歴から$p0件を削除しました';
  }

  @override
  String uiBulkRemovedFailed(String p0, String p1) {
    return '$p0件を削除、$p1件は失敗しました';
  }

  @override
  String get uiBulkSkippedOne => '1件をスキップ: ファイルはこの端末にありません';

  @override
  String uiBulkSkippedOther(String p0) {
    return '$p0件をスキップ: ファイルはこの端末にありません';
  }

  @override
  String get uiSearchHistory => '履歴を検索';

  @override
  String get uiSharedStat => '共有済み';

  @override
  String get uiFileKindImage => '画像';

  @override
  String get uiFileKindVideo => '動画';

  @override
  String get uiFileKindDocument => 'ドキュメント';

  @override
  String get uiFileKindArchive => 'アーカイブ';

  @override
  String get uiFileKindFile => 'ファイル';

  @override
  String get uiSelect => '選択';

  @override
  String get uiReview => '確認';

  @override
  String get uiWaitingForYourDecision => 'あなたの判断を待っています';

  @override
  String get uiLocalConnectionUnavailableDetail =>
      'ローカル接続を利用できません。同じ Wi-Fi 上の近くのデバイスを選ぶか、インターネットを使用してください。';

  @override
  String get uiCouldNotSignOut => 'サインアウトできませんでした。もう一度お試しください。';

  @override
  String get uiAddFriendCodeOnlyId =>
      'このコードにはIDしか含まれていません。相手に @ハンドルを共有してもらい、ここで検索してください。';

  @override
  String get uiAddFriendScanMismatch =>
      'この人物はスキャンしたコードと一致しません。リクエストは送信されませんでした。';

  @override
  String uiAddPersonTitle(String p0) {
    return '$p0 を追加しますか？';
  }

  @override
  String get uiAddPersonBody => 'Zap が相手にフレンドリクエストを送信します。正しい相手か確認してください。';

  @override
  String get uiFriendCodeScanHint => 'これはフレンドコードです。「ユーザーを探す」からフレンドを追加してください。';

  @override
  String get uiTorchOff => 'ライトをオフにする';

  @override
  String get uiTorchOn => 'ライトをオンにする';

  @override
  String get uiShareConnectionLink => '接続リンクを共有';

  @override
  String get uiQrConnectLabel => 'この端末と接続するための QR コード';

  @override
  String uiInternetLimitBanner(String p0) {
    return '$p0 を超えています。Wi-Fi または近くのデバイスで送信してください。インターネット経由では失敗します。';
  }

  @override
  String uiStorageNoSpace(String p0) {
    return '$p0 の空き容量が足りません。別のフォルダを選んでください。';
  }

  @override
  String uiStorageCannotSave(String p0) {
    return '$p0 には保存できません。別のフォルダを選んでください。';
  }

  @override
  String get uiYou => 'あなた';

  @override
  String get uiAdd => '追加';

  @override
  String get uiYourEmail => 'メールアドレス';

  @override
  String get uiAboutLegalese => '© 2026 Zap の作者';

  @override
  String get uiDeleteConfirmPhrase => '削除';

  @override
  String uiTypePhrase(String p0) {
    return '$p0 と入力';
  }

  @override
  String uiDeleteAccountConfirmBody(String p0) {
    return 'アカウント、プロフィール、転送のメタデータが完全に削除されます。最後の操作を有効にするには $p0 と入力してください。';
  }
}
