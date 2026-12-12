// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Zap';

  @override
  String get homeTitle => 'Zap';

  @override
  String get profileTitle => '个人资料';

  @override
  String get settingsTitle => '设置';

  @override
  String get historyTitle => '历史记录';

  @override
  String get friendsTitle => '好友';

  @override
  String get receiveTitle => '接收';

  @override
  String get sendTitle => '发送';

  @override
  String get themeTitle => '主题';

  @override
  String get languageTitle => '语言';

  @override
  String get settingsLanguage => '语言';

  @override
  String get languageEnglish => '英语';

  @override
  String get languageHindi => '印地语';

  @override
  String get trayOpenZap => '打开 Zap';

  @override
  String get trayStatusTransferring => 'Zap — 正在传输';

  @override
  String get trayStatusReady => 'Zap — 准备接收';

  @override
  String get trayCloseMessage => 'Zap 仍在系统托盘中运行。请使用托盘菜单退出。';

  @override
  String get onboardingSkip => '跳过';

  @override
  String get onboardingContinue => '继续';

  @override
  String get onboardingFinish => '开始使用';

  @override
  String get onboardingSetupChecklist => '运行设置清单';

  @override
  String onboardingStepLabel(int step, int total) {
    return '第 $step 步，共 $total 步';
  }

  @override
  String get onboardingDiscoverTitle => '发现设备';

  @override
  String get onboardingDiscoverDescription => '附近的设备即刻出现。无需配对，无需密码，轻点即传。';

  @override
  String get onboardingSelectTitle => '选择文件';

  @override
  String get onboardingSelectDescription => '照片、视频、文档。一次选好，整批发送。';

  @override
  String get onboardingTransferTitle => '即时传输';

  @override
  String get onboardingTransferDescription => '实时看着文件穿过房间。不经云端，无需等待。';

  @override
  String get onboardingVerifyTitle => '始终经过验证';

  @override
  String get onboardingVerifyDescription => '每次传输都经过端到端验证，文件到达时与发送时完全一致。';

  @override
  String get qrMyCodeTitle => '我的二维码';

  @override
  String get qrSetupNotReadyTitle => '二维码设置尚未就绪';

  @override
  String get qrSetupNotReadyMessage => '请等待设备注册完成，然后重新打开此页面。';

  @override
  String get qrScanToConnect => '扫码连接';

  @override
  String get qrConnectionCode => '连接码';

  @override
  String get qrCopyConnectionCode => '复制连接码';

  @override
  String get qrConnectionCodeCopied => '连接码已复制';

  @override
  String get qrShowConnectionDetails => '显示连接详情';

  @override
  String get qrHideConnectionDetails => '隐藏连接详情';

  @override
  String get qrConnectionDetailsWarning => '只与你想连接的人分享此连接码。';

  @override
  String get ui4d2cf951 => '正在连接…';

  @override
  String ui65393754(String p0) {
    return '正在接收… $p0%';
  }

  @override
  String get ui76fc465e => '出现了一些问题';

  @override
  String get uife2079dc => 'Zap';

  @override
  String get ui2fce4529 => 'Signal';

  @override
  String get uidb9cc3e => 'Pulse';

  @override
  String get uib6e9217c => 'Bloom';

  @override
  String get ui7354314e => '电光蓝，搭配温暖的琥珀色传输点缀。';

  @override
  String get uif39caff4 => '紫色社交光晕，搭配蓝色连接点缀。';

  @override
  String get ui3c45c2e2 => '琥珀色动感，搭配鲜活的绿色完成点缀。';

  @override
  String get ui29cc3b47 => '日光';

  @override
  String get ui3f412a9e => '日食';

  @override
  String get uifc321421 => '午夜';

  @override
  String get uic2954bc2 => '返回';

  @override
  String get uicd86acc3 => '关闭';

  @override
  String get ui9c70263c => '色板';

  @override
  String get ui35afca3b => '取消';

  @override
  String get uif28e14cf => '发送';

  @override
  String get uiabcd3a39 => '移除文件';

  @override
  String get uia0fee571 => '文件类型';

  @override
  String get ui1a36a166 => '进度';

  @override
  String get ui826bac69 => '复制连接码';

  @override
  String get ui5a13e946 => '清除搜索';

  @override
  String get ui500e3555 => '显示密码';

  @override
  String get uicd577cde => '隐藏密码';

  @override
  String get uid36a45c0 => '分享尚未就绪，请重试。';

  @override
  String get ui71ab25f5 => '部分所选项目无法读取。';

  @override
  String get ui521fb838 => '替换所选文件？';

  @override
  String get uif18a56fc => '当前草稿将被资源管理器中的文件替换。';

  @override
  String get uie4d54f63 => '替换';

  @override
  String get uic7d473a => '退出 Zap？';

  @override
  String get uiac87c7d => '正在进行的传输将被中断。下次打开 Zap 时可以重试。';

  @override
  String get uic7b3d356 => '退出';

  @override
  String get ui545ead3e => '剪贴板为空';

  @override
  String get uicdff6b87 => '无法读取剪贴板';

  @override
  String get uifbaf1b33 => '目标同步';

  @override
  String get ui2bb86d40 => '正在加载设备和已保存的目标';

  @override
  String get ui4e570d50 => '好友同步';

  @override
  String get ui327af582 => '正在加载好友和共享目标';

  @override
  String get uiba669c74 => '传输正在后台进行';

  @override
  String get uic60cabbb => 'iOS 仅允许约 30 秒后台运行，传输大文件时请保持应用打开。';

  @override
  String get uid3c61db7 => '通知中心';

  @override
  String get ui6d267c97 => '全部标为已读';

  @override
  String get ui797a9445 => '全部清除';

  @override
  String get ui265915f3 => '关闭';

  @override
  String get uib057c8ee => '发送到设备';

  @override
  String get ui766a583e => '开始传输';

  @override
  String get uif629ec3e => '设置清单';

  @override
  String get ui27ad7c16 => '从剪贴板粘贴';

  @override
  String get ui381d190f => '通知';

  @override
  String get ui9cb97ca5 => '隐身';

  @override
  String get ui48363871 => '在你重新开启之前，好友会看到你处于离线状态。你自己发起的传输不受影响。';

  @override
  String get ui24d8dcdf => '无法更新你的状态';

  @override
  String get ui48ef35cc => '请检查网络连接后重试。';

  @override
  String get uie9ec213f => '快捷操作';

  @override
  String get ui8f185e21 => '发送文字或链接';

  @override
  String get ui6bbd49b1 => '分享笔记和链接';

  @override
  String get ui34f48578 => '发送文件';

  @override
  String get uieae74749 => '分享任意文件或媒体';

  @override
  String get ui13badd69 => '接收文件';

  @override
  String get ui94f2d1a3 => '显示二维码以连接';

  @override
  String get ui334aaf1b => '扫描二维码';

  @override
  String get uiadef371b => '扫描设备二维码';

  @override
  String get ui4b058728 => '设置';

  @override
  String get ui4c7552b0 => '管理偏好设置';

  @override
  String get ui50e888fe => '最近';

  @override
  String get ui708cee6e => '暂无最近活动';

  @override
  String get ui9e549ac6 => '已完成的传输会显示在这里。';

  @override
  String get ui5213420e => '请查看收件箱';

  @override
  String get ui679a51e9 => '重置密码';

  @override
  String uidcd01328(String p0) {
    return '我们已向 $p0 发送重置链接';
  }

  @override
  String get ui1742ce50 => '输入你的邮箱，我们会发送重置链接。';

  @override
  String get ui5b7ba2af => '返回登录';

  @override
  String get ui43352167 => '邮箱';

  @override
  String get ui94e61966 => 'email@example.com';

  @override
  String get uid36dc6d0 => '请输入邮箱';

  @override
  String get uib3bf70c => '请输入有效的邮箱';

  @override
  String get uie10f2988 => '发送重置链接';

  @override
  String get ui16437fb6 => '用户名已保存';

  @override
  String get uif074a3a2 => '该用户名已不可用';

  @override
  String get ui1086715 => '请换一个用户名后重试。';

  @override
  String get uife04fc0 => '无法保存用户名';

  @override
  String get uiddea5a0d => '选择你的用户名';

  @override
  String get uif86cc04a => '独一无二的用户名可让好友在 Zap 中找到你。';

  @override
  String get uiab43d664 => '继续';

  @override
  String get ui1ed888f4 => '登录';

  @override
  String get ui377594b4 => '使用已注册的账号开始';

  @override
  String get ui2cc30838 => '密码';

  @override
  String get uif8b9b41 => '请输入密码';

  @override
  String get uic936ae54 => '密码至少需要 6 个字符';

  @override
  String get ui844e6efc => '记住我';

  @override
  String get uie2619568 => '忘记密码？';

  @override
  String get ui744be623 => '登录';

  @override
  String get ui50dc6622 => '创建账号';

  @override
  String get ui54251ef9 => '创建账号以继续';

  @override
  String get ui3ec793ba => '验证邮件已发送。';

  @override
  String get uid92a8284 => '邮箱已验证，正在打开 Zap。';

  @override
  String get ui39cc21f6 => '仍在等待验证。';

  @override
  String get ui50ec3767 => '验证你的邮箱';

  @override
  String get ui8904008f => '打开我们发送的链接，然后回到这里。';

  @override
  String get uifdf49204 => '检查验证状态';

  @override
  String ui45102e8a(String p0) {
    return '重新发送邮件（$p0 秒）';
  }

  @override
  String get ui329d64e6 => '重新发送邮件';

  @override
  String get ui7f914f2a => '请输入有效的邮箱地址。';

  @override
  String get uif481a681 => '邮箱或密码不正确。';

  @override
  String get ui8e631098 => '请检查邮箱和密码后重试。';

  @override
  String get uid3bc332e => '此账号已被停用。';

  @override
  String get ui956341cc => '无法创建账号。请尝试登录或使用其他邮箱。';

  @override
  String get uic9e0e45c => '请选择更强的密码。';

  @override
  String get ui3d1de66e => '尝试次数过多，请稍后再试。';

  @override
  String get ui12b2ce2a => '未启用邮箱和密码登录。';

  @override
  String get uidac1b838 => '该登录方式已关联到其他账号。';

  @override
  String get uia7731081 => '请重新登录以继续。';

  @override
  String get ui637088ba => '此链接已过期，请重新申请。';

  @override
  String get uia20799ab => '此链接已失效，请重新申请。';

  @override
  String get ui1553cfbc => '该用户名已被占用，请换一个。';

  @override
  String get ui3cf999d2 => '用户名不符合要求。';

  @override
  String get uib583a9e3 => '用户名格式无效。';

  @override
  String get uib3c04cad => '你没有执行此操作的权限。';

  @override
  String get uiad7b0fa9 => '请登录以继续。';

  @override
  String get ui452214db => '服务暂时不可用，请稍后再试。';

  @override
  String get ui24546606 => '更新已安装';

  @override
  String ui98f5003c(String p0) {
    return '补丁 $p0 已下载。重启 Zap 即可完成更新。';
  }

  @override
  String get uic309c973 => '新的更新已下载。重启 Zap 即可完成应用。';

  @override
  String get ui8dfd6c42 => '正在启动 Zap…';

  @override
  String get uibbcf88 => '正在打开 Zap…';

  @override
  String get uid36ed6cc => '3–20 个字母、数字或下划线';

  @override
  String get ui1c08d4d9 => '用户名';

  @override
  String get uic6127a81 => 'your_handle';

  @override
  String get ui373bfc47 => '使用 3–20 个字母、数字或下划线';

  @override
  String get uiacf22070 => '选择一个可用的用户名';

  @override
  String get ui56a785a9 => '允许他人通过用户名找到我';

  @override
  String get uid450faf4 => '此设置独立于邮箱搜索，之后可随时更改。';

  @override
  String get uif88ce2e9 => '密码强度';

  @override
  String get ui49614039 => '我同意条款和条件';

  @override
  String get ui2e6acad => '需要同意条款';

  @override
  String get ui909885ac => '请接受条款和条件。';

  @override
  String get uid0c9f614 => '验证邮件已发送，请查看收件箱。';

  @override
  String get ui9010932f => '全名';

  @override
  String get ui45e079f8 => '张三';

  @override
  String get ui55f3e10b => '请输入你的姓名';

  @override
  String get ui5ad9dc20 => '确认密码';

  @override
  String get uia8bf4976 => '两次输入的密码不一致';

  @override
  String get ui2c681f6f => '暂时无法搜索';

  @override
  String uifb1ac22a(String p0, String p1) {
    return '已接受 $p0/$p1 个请求';
  }

  @override
  String uie843d29a(String p0) {
    return '已接受 $p0 个请求';
  }

  @override
  String ui2ae1864f(String p0, String p1) {
    return '已拒绝 $p0/$p1 个请求';
  }

  @override
  String ui1d6dd199(String p0) {
    return '已拒绝 $p0 个请求';
  }

  @override
  String get ui1b6055cb => '删除好友';

  @override
  String uie3423280(String p0) {
    return '确定要删除 $p0 吗？';
  }

  @override
  String get ui21a5901d => '删除';

  @override
  String get ui690f1139 => '屏蔽用户';

  @override
  String ui36189d23(String p0) {
    return '屏蔽 $p0？对方将无法找到你或发送新的请求。';
  }

  @override
  String get uibd074002 => '屏蔽';

  @override
  String get uib0a2dbb9 => '无法屏蔽该用户';

  @override
  String get ui1e440972 => '请先搜索一个可以添加的人';

  @override
  String get ui765bc5a9 => '邮箱搜索';

  @override
  String get ui3c2dfe59 => '已隐藏';

  @override
  String get ui9dada1a2 => '他人可以通过你邮箱地址的开头部分找到你。';

  @override
  String get ui8acc49b4 => '你的资料不会出现在“查找用户”的邮箱搜索中。';

  @override
  String get uif955511d => '查找用户';

  @override
  String get ui6e1e19e9 => '按用户名或邮箱搜索';

  @override
  String get ui63cc7b7a => '好友';

  @override
  String get ui65720d51 => '管理你的好友和请求';

  @override
  String get ui47a22ca6 => '好友请求已发送';

  @override
  String get ui499ffd12 => '新的好友请求';

  @override
  String uie3932ed8(String p0) {
    return '$p0 向你发送了好友请求。';
  }

  @override
  String get ui8e251a0d => '好友已删除';

  @override
  String get ui83750471 => '删除好友失败';

  @override
  String get uia12c6979 => '更新收藏失败';

  @override
  String get uid4027991 => '已接受好友请求';

  @override
  String get uid349b94e => '接受请求失败';

  @override
  String get ui3bde9a3a => '已拒绝好友请求';

  @override
  String get ui584d551d => '拒绝请求失败';

  @override
  String get ui84cf15cb => '已取消好友请求';

  @override
  String get ui266258b4 => '取消请求失败';

  @override
  String get uif4392052 => '已屏蔽用户';

  @override
  String get ui33be84c3 => '已取消屏蔽';

  @override
  String get ui71322d9f => '好友详情';

  @override
  String get ui13788018 => '快速分享文件';

  @override
  String get ui95ed8147 => '取消收藏';

  @override
  String get ui90dc84ec => '设为收藏';

  @override
  String get ui67624834 => '搜索好友';

  @override
  String get ui5cf817d2 => '收到的';

  @override
  String get ui3171a39a => '批量操作';

  @override
  String get ui74b18739 => '接受所有请求？';

  @override
  String ui4ecbf2b9(String p0) {
    return '将接受 $p0 个收到的请求。';
  }

  @override
  String get ui77e04f49 => '拒绝所有请求？';

  @override
  String uib763d4a9(String p0) {
    return '将拒绝 $p0 个收到的请求。';
  }

  @override
  String get uie28dfb9f => '已发送';

  @override
  String get uia183c9ef => '确认';

  @override
  String get ui3074e04b => '更多操作';

  @override
  String get uif42ffecf => '离线或隐身';

  @override
  String get ui50b26149 => '接受';

  @override
  String get ui58eaef39 => '拒绝';

  @override
  String get uif47caeb8 => '即刻发现附近设备';

  @override
  String get ui4b7508ea => '同一 Wi-Fi 或热点下的设备会立即出现。无需配对码，毫无阻碍。';

  @override
  String get uiecaa0a37 => '无需配对';

  @override
  String get ui3b47703b => '本地 Wi-Fi 和热点';

  @override
  String get ui91174e97 => 'Android 和 Windows';

  @override
  String get ui8da5a8b1 => '任何内容，原样发送';

  @override
  String get uibe5273e7 => 'RAW 照片、4K 视频、整个文件夹和大型压缩包，全部逐位一致地送达。';

  @override
  String get ui23b67f3b => '原始 4K 和 RAW';

  @override
  String get ui8cd313dd => '无大小限制';

  @override
  String get ui2d382b77 => '完整目录';

  @override
  String get uic6706d3a => '极速传输，不绕道云端';

  @override
  String get ui8dca926a => '文件以完整的本地带宽在设备间直接传输，不经过任何云服务器。';

  @override
  String get uiad890318 => '高达 100+ MB/s';

  @override
  String get ui9cc40c3b => '零云端存储';

  @override
  String get uibc3af3b2 => '离线可用';

  @override
  String get uidf37cdd1 => '隐私为本';

  @override
  String get ui4b56bf67 => '直接点对点连接，并经过加密验证。你的传输从不离开这个房间。';

  @override
  String get uia7f835fc => '端到端验证';

  @override
  String get ui15661eb9 => '100% 在设备端';

  @override
  String get ui4265a5f2 => '直接 P2P 连接';

  @override
  String get uie83ca5ee => '开始使用';

  @override
  String get ui65f50b6b => '运行设置清单';

  @override
  String get ui49e4f6f5 => '原画质';

  @override
  String get ui9570ab7e => '直接 P2P';

  @override
  String get uid8afe88c => '网页版不支持分享日志';

  @override
  String get ui6241dfc => '日志服务不可用';

  @override
  String get uic595853 => '暂无日志文件';

  @override
  String get uid7ecab2a => '日志文件为空';

  @override
  String get ui47971dfd => '网页版不支持清除日志';

  @override
  String get uid012157a => '日志已清除';

  @override
  String get ui5bce1716 => '导出已生成';

  @override
  String get ui2ffbfcdc => '无法生成导出';

  @override
  String get ui9c9a92a1 => '账号已删除';

  @override
  String get ui644e46a1 => '无法删除账号';

  @override
  String get ui76a85421 => '删除账号';

  @override
  String get ui5a7b4d74 => '确认';

  @override
  String get uicfeba444 => '输入 DELETE';

  @override
  String get ui7b5830fd => '输入你的密码';

  @override
  String get uid8100383 => '永久删除';

  @override
  String get ui40192f12 => '账号与数据';

  @override
  String get ui68ed19b4 => '危险区域';

  @override
  String get ui4cbbbdfc => '申请导出';

  @override
  String get uie87485d0 => '导出已就绪';

  @override
  String get ui6964bb19 => '下载';

  @override
  String get ui37cb16ff => '隐私政策';

  @override
  String get ui70ad7706 => '检查更新';

  @override
  String get uif6458364 => '复制邮箱';

  @override
  String get ui88c6d8b5 => '退出登录';

  @override
  String get ui114b5092 => '要在此设备上退出 Zap 吗？';

  @override
  String get uicd17328e => '个人资料';

  @override
  String get ui81f51acc => '应用';

  @override
  String get ui58fd874f => '传输';

  @override
  String get ui9ea4ff9 => '连接';

  @override
  String get ui31018b9f => '外观';

  @override
  String get uida76db83 => '隐私与发现';

  @override
  String get uifb84c56c => '账号与安全';

  @override
  String get ui837a3d6 => '设置向导';

  @override
  String get ui18916907 => '支持与关于';

  @override
  String get uia0c93121 => '照片和文件访问权限';

  @override
  String get ui6a53f14d => '选择要发送的文件，以及存放接收文件的文件夹。';

  @override
  String get ui1684f7fd => '相机二维码配对';

  @override
  String get uibb8748ee => '用于扫描二维码配对设备。';

  @override
  String get uied8c0511 => '后台通知';

  @override
  String get ui8693f92b => '用于在后台传输完成时提醒你。';

  @override
  String get ui363398db => '尚未生成导出';

  @override
  String get uiff45ebb4 => '支持邮箱已复制';

  @override
  String get uie90c6bba => '发送你的第一个文件';

  @override
  String get ui829f4dad => '添加好友';

  @override
  String get ui3c004cbe => '设置传输提醒';

  @override
  String get ui9978a05f => '扫描二维码';

  @override
  String get ui547179c9 => '连接二维码接收方';

  @override
  String get ui9eacf9c8 => '自定义资料和头像';

  @override
  String get uibc3b88aa => '在线';

  @override
  String get ui31c91431 => '显示我的二维码';

  @override
  String get ui27acf320 => '设备';

  @override
  String get ui6c31e08c => '编辑资料';

  @override
  String uid479447a(String p0) {
    return '要向 $p0 发送密码重置链接吗？';
  }

  @override
  String get ui54c6f521 => '发送链接';

  @override
  String get ui38e640cf => '密码重置邮件已发送';

  @override
  String get ui336da2ba => '发送重置邮件失败';

  @override
  String get ui54d2ca80 => '账号数据与导出';

  @override
  String get uia4b2c4d7 => '导出传输历史或管理账号数据';

  @override
  String ui6d09e012(String p0) {
    return '向 $p0 发送密码重置链接';
  }

  @override
  String get ui8a2b0259 => '选择语言';

  @override
  String get uif93c7238 => '选择主题';

  @override
  String get ui4eaf7c92 => '主题';

  @override
  String get ui9a73db9b => '语言';

  @override
  String uid238c97c(String p0) {
    return '当前：$p0';
  }

  @override
  String get uid1d5de63 => '连接路由';

  @override
  String get ui70ef668d => '路由设置已更新';

  @override
  String get uifc85b24a => '自动（推荐）';

  @override
  String get uicfe7e163 => '自动选择最快的可用路线。';

  @override
  String get ui22fab1fb => '强制局域网（LAN）';

  @override
  String get ui1569be44 => '仅直接连接，禁用互联网中继。';

  @override
  String get ui98651be4 => '隐私中继（仅 TURN）';

  @override
  String get ui71aeb879 => '强制所有流量通过中继服务器，隐藏你的 IP。';

  @override
  String get uieaa9a274 => '自定义 STUN/TURN 服务器';

  @override
  String get ui71c0f1f0 => 'stun:my-server.com:3478\n（每行一个，可选）';

  @override
  String get ui61efb279 => '保存更改';

  @override
  String get ui7d7f936a => '自动（最佳路线）';

  @override
  String get uib66ebd5a => '高级连接设置';

  @override
  String get ui2bf6e11a => '无法更新桌面设置，请重试。';

  @override
  String get uidb418603 => '桌面行为';

  @override
  String get ui3a50cdbd => '关闭 Zap 时';

  @override
  String get uibf2098b8 => '开机启动';

  @override
  String get uic9d7cf4d => '将 Zap 添加到资源管理器的“发送到”菜单';

  @override
  String get uia61983c1 => '传输完成';

  @override
  String get uie72ef35f => '文件完成时通知';

  @override
  String get uic07e2bc4 => '传输请求';

  @override
  String get ui23d195e1 => '有文件传入时提醒';

  @override
  String get uid40ba662 => '音效';

  @override
  String get ui9398a773 => '传输完成或失败时播放提示音';

  @override
  String get uiaf2641f5 => '触感反馈';

  @override
  String get uic21b5ad6 => '点击和结果时振动';

  @override
  String get uiecb1db73 => '免打扰时段与例外';

  @override
  String get ui442ba761 => '安排免打扰时段，并按好友设置提醒';

  @override
  String get uib9d1cbf9 => '用户名搜索、邮箱可见性、邀请和已屏蔽用户';

  @override
  String get uia2e83a6c => '配置权限和选项';

  @override
  String get uid3dc12ac => '联系支持';

  @override
  String get ui541948d9 => '阅读我们的隐私承诺';

  @override
  String get ui51325705 => '报告问题';

  @override
  String get uie8f636f6 => '通过邮件发送日志或反馈';

  @override
  String get uid98ffb79 => '关于 Zap';

  @override
  String get uie0635379 => '版本和法律信息';

  @override
  String get ui9ccbf986 => '默认保存位置';

  @override
  String get uic4e2f181 => '正在加载…';

  @override
  String get ui254f60a5 => '正在选择…';

  @override
  String get uia1de2fdd => '更改';

  @override
  String get uie1eb1c2f => '重复文件处理';

  @override
  String get uib10902e => '已有文件的处理方式';

  @override
  String get ui509b7286 => '自动接受好友传输';

  @override
  String get uieeb2e737 => '对可信好友跳过确认';

  @override
  String get ui87c520ea => '数据与存储';

  @override
  String get ui2f9e56fd => '传输总数';

  @override
  String get ui8ff341c9 => '已发送数据';

  @override
  String get ui1ebf690 => '已接收数据';

  @override
  String get uife7aeb98 => '传输数据总量';

  @override
  String get uie54b24e9 => '清除传输历史';

  @override
  String get ui10a76e23 => '清除历史？';

  @override
  String get ui6cd71667 => '这将永久删除所有传输历史记录。';

  @override
  String get ui4a57fc2 => '清除';

  @override
  String get uif77ba266 => '传输历史已清除';

  @override
  String get uic737aba3 => '名称不能为空';

  @override
  String get ui2247edc5 => '资料已更新';

  @override
  String get uia2efbfb7 => '更新资料失败';

  @override
  String get ui4e167b8c => '显示名称';

  @override
  String get uida35da87 => '输入你的姓名';

  @override
  String get ui319d40af => '无法更改用户名';

  @override
  String get ui7dbb062c => '它可能已被占用。请换一个后重试。';

  @override
  String get ui9560812f => '更改用户名';

  @override
  String get ui4d2d5d68 => '保存';

  @override
  String get uibe88f667 => '系统权限和应用内提醒偏好';

  @override
  String get ui66fb0320 => '应用内提醒偏好';

  @override
  String get uic663e65c => '这些开关保存在此设备上，只影响 Zap 显示的内容。';

  @override
  String get uie1ff4a96 => '收到的传输请求';

  @override
  String get ui87ace084 => '有人想给你发送文件时显示提醒。';

  @override
  String get ui84605b6d => '传输进度';

  @override
  String get ui5d8a3798 => '传输进行时显示进度更新。';

  @override
  String get ui970e09a8 => '传输完成';

  @override
  String get uibd5cf30d => '传输结束时显示最终提醒。';

  @override
  String get ui721abce4 => '免打扰时段';

  @override
  String get ui9eedccd0 => '在此本地时间段内静音所有通知。';

  @override
  String get uia5605bc0 => '开始（HH:mm）';

  @override
  String get uid596144d => '结束（HH:mm）';

  @override
  String get uic08934ed => '清除免打扰时段';

  @override
  String get uia61b1804 => '保存时段';

  @override
  String get ui79d57a06 => '高级例外';

  @override
  String get uiea0dd92d => '启用按好友或按设备的偏好例外。';

  @override
  String get ui2eed3132 => '按好友例外';

  @override
  String get ui99605347 => '允许按联系人设置通知规则。';

  @override
  String get ui25d3a27d => '管理好友规则';

  @override
  String ui8d39bbdf(String p0) {
    return '已配置 $p0 项';
  }

  @override
  String get ui5c7cd9d8 => '按设备例外';

  @override
  String get ui3e9afb6a => '允许为特定目标设备设置通知规则。';

  @override
  String get ui97aa1d3 => '管理设备规则';

  @override
  String get ui760aaee6 => '通知已开启';

  @override
  String get ui43bcacf1 => '通知仍处于关闭状态。你可以稍后在系统设置中开启。';

  @override
  String get uif66eef1d => '无法保存通知偏好';

  @override
  String get uid5487daf => '好友通知规则';

  @override
  String get uif998f5a9 => '设备通知规则';

  @override
  String get ui340586f3 => '请求';

  @override
  String get uieb58d4c7 => '完成';

  @override
  String get uifff00206 => '控制用户名和邮箱发现、请求及屏蔽';

  @override
  String get uiedfc4af6 => '未设置用户名';

  @override
  String get uia9ac1cbb => '允许通过用户名找到我';

  @override
  String get uia70e3092 => '他人可以通过用户名前缀找到你的账号。这不会改变邮箱搜索的可见性。';

  @override
  String get ui1ac70285 => '接受新的好友请求';

  @override
  String get ui432b5f5c => '关闭后将不再接收来自“查找用户”和二维码的新请求。';

  @override
  String get ui21e3bb05 => '显示我的在线状态';

  @override
  String get ui9e3aa962 => '关闭后，你使用 Zap 时在好友看来处于离线状态。';

  @override
  String get ui987c7d5f => '取消屏蔽';

  @override
  String get ui1ed50feb => '所有文件';

  @override
  String get ui277ef7e2 => '放弃所选文件？';

  @override
  String get uifbcf46f0 => '你有一批待发送的文件。现在离开将移除所选文件。';

  @override
  String get ui1e706c21 => '放弃';

  @override
  String get uid233d38c => '继续编辑';

  @override
  String get ui4dce18e => '选择文件';

  @override
  String get ui17ec53cb => '图片';

  @override
  String get ui63609fed => '视频';

  @override
  String get ui88971439 => '音频';

  @override
  String get ui8fcacbf2 => '文档';

  @override
  String get ui542fed8a => '文件夹';

  @override
  String uifee74d6e(String p0, String p1) {
    return '已选 $p0 - 共 $p1';
  }

  @override
  String get uib27e438d => '请先选择文件，再选择目标。';

  @override
  String get uie71d1b30 => '文件';

  @override
  String get uia6478e7c => '大小';

  @override
  String get ui7914d749 => '预计';

  @override
  String get ui48d3f4c1 => '同一 Wi-Fi 下更快，通过互联网较慢。';

  @override
  String get uif99fb30d => '移除无效文件';

  @override
  String get ui7c773c02 => '未选择文件';

  @override
  String get uib1bca6e => '添加文件或文件夹以创建一批传输。';

  @override
  String get uife07306 => '名称';

  @override
  String get uid155d06d => '类型';

  @override
  String get uieb66e456 => '路径';

  @override
  String get ui8dd31791 => '完成';

  @override
  String get uib7b36609 => '选择目标';

  @override
  String get uidd45c7bb => '添加文件';

  @override
  String get uiee6f9829 => '改为扫描二维码';

  @override
  String get uiee58d1e6 => '无效文件';

  @override
  String get uic554a193 => '文件大小无效。';

  @override
  String get uif1892a1a => '文件过大';

  @override
  String ui3ee793bb(String p0) {
    return '最大为 $p0 GB。';
  }

  @override
  String get ui625e6b4b => '无法从此设备发送';

  @override
  String get ui15fdc3ba => '此设备无法建立直接连接。请更新 Zap 或从其他设备发送。';

  @override
  String get uia7785792 => '需要是好友';

  @override
  String get uif572bb6b => '你只能向好友发送文件。';

  @override
  String get ui1ad8fd82 => '批次过大';

  @override
  String uif1a39bc(String p0) {
    return '总大小超过 $p0 GB。';
  }

  @override
  String get uiad344b0c => '好友似乎离线';

  @override
  String ui6683a89c(String p0) {
    return '$p0 似乎离线。仍要发送请求吗？';
  }

  @override
  String get ui95b82514 => '仍然发送';

  @override
  String get ui81d492e6 => '已达频率上限';

  @override
  String ui2bdd8816(String p0, String p1, String p2) {
    return '你每 $p1 最多可向同一接收方发送 $p0 个请求。请在 $p2 后重试。';
  }

  @override
  String ui4ef954ed(String p0) {
    return '已将 $p0 个传输加入队列';
  }

  @override
  String get ui6fb649ee => '传输无法开始，请重试。';

  @override
  String get uie3cc5c0a => '已从队列移除';

  @override
  String get uifc966021 => '设备未就绪';

  @override
  String get uiae9f3da4 => '请稍后重试。';

  @override
  String get ui9021f278 => '正在等待发送方连接…';

  @override
  String get ui92243173 => '已接受传输';

  @override
  String get ui6c1f346c => '请求已处理';

  @override
  String get ui4896335f => '另一台设备已接受或拒绝该请求。';

  @override
  String get ui14d643a6 => '接受失败';

  @override
  String get uiae4bc148 => '请打开 Zap，稍后再试一次。';

  @override
  String get ui9b539395 => '传输完成。';

  @override
  String get ui7c1c51d0 => '发送方已停止传输。';

  @override
  String get ui878b22e0 => '等待发送方进度超时。';

  @override
  String get uicdb373ba => '读取发送方进度时权限被拒绝。';

  @override
  String get ui7128e835 => '无法读取发送方进度。';

  @override
  String ui8abd0241(String p0) {
    return '正在接收来自 $p0 的文件';
  }

  @override
  String get ui38a50b10 => '正在使用你保存的接收默认设置。';

  @override
  String get ui1aeb17a2 => '传入文件';

  @override
  String get uiaf565765 => '传入文件';

  @override
  String get ui708f6d67 => '存储空间不足';

  @override
  String get ui9a8f1dc1 => '请选择其他文件夹后重试。';

  @override
  String get ui7b9999aa => '点按“重试”继续发送。';

  @override
  String get uie8a961bd => '原始文件已不可用。';

  @override
  String get ui18c6da5f => '缺失的文件已从本次重试中移除。';

  @override
  String get ui8036af59 => '重试';

  @override
  String get ui34a5f472 => '正在等待接受…';

  @override
  String get uif5910557 => '再次发送';

  @override
  String get ui8d95e2ad => '重试整批';

  @override
  String get uia884d27c => '传输请求失败';

  @override
  String get ui3688ca7f => '点按“取消”以停止';

  @override
  String get ui6437cb8b => '重新连接';

  @override
  String get uie182a7a6 => '直接连接已打开。';

  @override
  String get ui5bfa2ae0 => '接收方已确认文件已保存。';

  @override
  String ui93faae63(String p0) {
    return '已被 $p0 取消。';
  }

  @override
  String get ui7cbb7401 => '传输已取消。';

  @override
  String get ui9b839d1 => '检查请求状态时权限被拒绝。';

  @override
  String get ui1bae747e => '传输请求已不可用';

  @override
  String get ui61753079 => '接收方未接受传输。';

  @override
  String get ui3434c2ff => '好友未接受传输。';

  @override
  String get ui3e21cc4b => '好友未接受传输';

  @override
  String get uia9b0c64 => '已由你取消。';

  @override
  String get uidc1b10a2 => '已由你取消';

  @override
  String get ui35eb80b5 => '传输已取消';

  @override
  String get uif93b3e8e => '连接超时，请重试。';

  @override
  String get uidf515d7 => '取消传输？';

  @override
  String uib454ab75(String p0) {
    return '这将停止 $p0 并结束当前会话。';
  }

  @override
  String get ui8228f82b => '继续传输';

  @override
  String get ui5f355512 => '取消传输';

  @override
  String get ui6d23bbbc => '正在停止传输…';

  @override
  String get uib6e11c0e => '已收到文件';

  @override
  String get ui538b10e9 => '打开';

  @override
  String get ui63890d31 => '在文件夹中显示';

  @override
  String get uia130993f => '另一个传输正在进行';

  @override
  String get ui17da6d71 => '请完成当前传输后再试。';

  @override
  String ui10380094(String p0) {
    return '当前会话：$p0';
  }

  @override
  String get ui3f5decad => '已删除文件和历史记录';

  @override
  String get uifd4a0565 => '已从历史记录中移除';

  @override
  String get uia8594442 => '文件已不可用';

  @override
  String get uibd78d3a1 => '此平台不支持打开';

  @override
  String get ui7607c754 => '此平台不支持在文件夹中显示';

  @override
  String uie369b5f1(String p0) {
    return '设备“$p0”已重新连接，正在恢复失败的传输…';
  }

  @override
  String ui9dd9e17a(String p0) {
    return '好友“$p0”已上线，正在恢复失败的传输…';
  }

  @override
  String get ui9ed8952 => '所选文件已不可用';

  @override
  String uic2540667(String p0) {
    return '已准备 $p0 个文件重新发送';
  }

  @override
  String get uifed724f6 => '文件已就绪，请选择发送目标。';

  @override
  String get uiba26331a => '该批次已不可用';

  @override
  String get uic658d87d => '文件已不可用';

  @override
  String ui56056156(String p0) {
    return '正在重新发送给 $p0…';
  }

  @override
  String ui9a89f696(String p0) {
    return '$p0 个文件';
  }

  @override
  String get uia2a24532 => '文件与传输详情';

  @override
  String get uic6ad2d39 => '文件信息';

  @override
  String get ui84aecf35 => '磁盘状态';

  @override
  String get ui789c166c => '本地可用';

  @override
  String get ui21b18e23 => '不在设备上';

  @override
  String get uifd6a4df1 => '存储路径';

  @override
  String get ui8f1204 => '传输信息';

  @override
  String get ui61fefc0a => '方向';

  @override
  String get ui1e9b3a8b => '已发送文件';

  @override
  String get uifb1b510 => '已接收文件';

  @override
  String get ui3d8e8284 => '对方';

  @override
  String get ui282db3b3 => '完成时间';

  @override
  String get ui6ed44af3 => '传输路线';

  @override
  String get uic2fe21db => '安全性';

  @override
  String get ui5a874e8 => '端到端加密';

  @override
  String get uic01ba290 => '标准连接';

  @override
  String get uibd385078 => '已复制到剪贴板';

  @override
  String get uiaf6bd13a => '重新连接时自动恢复';

  @override
  String get ui53557dd => '对方上线时自动开始传输';

  @override
  String get ui210d68ec => '分享回执';

  @override
  String get ui2514b55c => '重新发送文件';

  @override
  String get ui74b93237 => '回执已导出';

  @override
  String get ui2094b3ad => '无法导出凭证';

  @override
  String get ui500bcacd => '文件路径无效';

  @override
  String get ui1acb7a85 => '无法打开文件';

  @override
  String get ui8d6d2c2f => '打开文件失败';

  @override
  String get ui59caa9be => '无法分享文件';

  @override
  String get ui3e890e04 => '打开方式…';

  @override
  String get ui4f856dd8 => '分享';

  @override
  String get uiec24245 => '详情';

  @override
  String get uie3e47f => '文件已不在磁盘上';

  @override
  String get uiff50eb3 => '不支持预览此类文件';

  @override
  String get ui7beee351 => '删除文件';

  @override
  String ui91b42fd0(String p0) {
    return '所选的 $p0 个传输将从此设备永久删除，并从历史记录中移除。';
  }

  @override
  String get ui5797ea6a => '删除';

  @override
  String get uie7409664 => '暂无传输';

  @override
  String get uie7ed6381 => '已完成、失败、超时和已取消的传输会显示在这里，方便你快速重新打开、重新发送和恢复。';

  @override
  String get ui3f5279c5 => '数据';

  @override
  String get ui9c85df05 => '打开文件';

  @override
  String get ui136a35ae => '查看详情';

  @override
  String get uib26d54ce => '选择 / 批量操作';

  @override
  String get ui5f9ef9c3 => '从历史记录中移除';

  @override
  String get uicc200e59 => '未知';

  @override
  String get uif333e253 => '已加密';

  @override
  String get ui7d96597f => '历史记录';

  @override
  String uic25fc0d8(String p0, String p1, String p2) {
    return '$p0 次传输  •  已发送 $p1  •  总量 $p2';
  }

  @override
  String get ui3813826e => '清除历史记录';

  @override
  String get uic8612678 => '删除文件';

  @override
  String uiea033631(String p0) {
    return '“$p0”将从此设备永久删除，并从历史记录中移除。';
  }

  @override
  String get uid485938d => '打开方式…';

  @override
  String get ui1236df3e => '分享文件';

  @override
  String get ui38781f66 => '重新发送整批';

  @override
  String get ui121c8c1e => '重新发送';

  @override
  String get ui5d8d5261 => '受信任设备已自动接受';

  @override
  String uid2ed9494(String p0) {
    return '正在保存到 $p0';
  }

  @override
  String uiddec938b(String p0) {
    return '正在下载 $p0…';
  }

  @override
  String get ui7348bc60 => '正在让所选设备准备自动接收。';

  @override
  String get ui1c278f46 => '接收设备已确认文件已保存。';

  @override
  String get uibf2605b5 => '接收设备未能及时连接。';

  @override
  String get ui7ecf7d6a => '连接超时';

  @override
  String get ui9d6aad16 => '请检查网络后重试。';

  @override
  String get ui57610f00 => '取消传输失败';

  @override
  String get ui7a27ff7d => '扫描连接码';

  @override
  String get ui912a6556 => '输入连接码';

  @override
  String get ui5d7875 => '连接码或链接';

  @override
  String get uidb89a899 => '连接';

  @override
  String ui69e2109a(String p0) {
    return '正在发送给 $p0';
  }

  @override
  String get ui213e90fa => '再试一次';

  @override
  String get ui14f08730 => '手动输入码';

  @override
  String get ui87f62cb7 => '正在检查…';

  @override
  String get uicc19f4c0 => '我的连接码';

  @override
  String get ui9662f8e6 => '链接已复制到剪贴板';

  @override
  String get uia15f37e4 => '复制连接链接';

  @override
  String get ui8aa23e3f => '隐藏详情';

  @override
  String get uidc152062 => '显示详情';

  @override
  String get ui81adfaaa => '连接码已复制';

  @override
  String get ui26237259 => '连接码必须以“Zap://connect”开头';

  @override
  String get uia726bd10 => '连接码格式无效';

  @override
  String get uid1dcc966 => '连接码缺少必要信息';

  @override
  String get ui1db070cf => '连接码缺少用户信息，请粘贴完整链接。';

  @override
  String uifeb00abc(String p0) {
    return '正在连接 $p0…';
  }

  @override
  String get uidfbac333 => '设备尚未注册，请稍后重试。';

  @override
  String get ui91379574 => '需要登录才能连接';

  @override
  String get ui70048249 => '处理连接码失败';

  @override
  String get uic5358468 => '扫描二维码';

  @override
  String get uida059c79 => '将相机对准 Zap 二维码';

  @override
  String ui330fe8a5(String p0) {
    return '发送给 $p0？';
  }

  @override
  String get ui86b3c8a8 => '发送前请核对另一台设备上的名称。';

  @override
  String get ui65293d55 => '手动连接';

  @override
  String get uia16fe8e4 => '此平台不支持扫描二维码。请手动输入连接码：';

  @override
  String get uicbc2fe2 => '连接码';

  @override
  String get uief97074d => 'Zap://connect?id=...';

  @override
  String get ui659f8cca => '需要相机权限';

  @override
  String get uid014e1bd => '系统设置中已禁止访问相机。请打开设置启用，或手动输入连接码。';

  @override
  String get uic55522fc => '扫描二维码需要相机权限。请打开设置启用，或手动输入连接码。';

  @override
  String get ui1336b4d6 => '打开设置';

  @override
  String get ui34462 => '手动输入';

  @override
  String get uif96641ba => '请先选择要分享的文件';

  @override
  String get ui79b86482 => '选择附近设备';

  @override
  String get ui14c7dcec => '已使用你的账号登录';

  @override
  String ui5f6451c1(String p0) {
    return '设备 $p0';
  }

  @override
  String get uiad97af38 => '正在等待活动连接。';

  @override
  String get uidb6dc985 => '用户已取消该批次。';

  @override
  String ui24e3c7be(String p0) {
    return '已跳过无法读取的文件：$p0';
  }

  @override
  String get uif5dcb0bb => '选择好友';

  @override
  String get ui6d441aba => '本地连接不可用';

  @override
  String get ui9620257b => '请选择同一 Wi-Fi 或热点下的附近设备，或选择“互联网”。';

  @override
  String ui6e664a47(String p0) {
    return '未找到邮箱为 $p0 的用户';
  }

  @override
  String get ui567eaecc => '接收方已拒绝传输。';

  @override
  String get ui5717ee8e => '已接受的请求缺少目标设备。';

  @override
  String get ui28765aea => '接收方无响应。';

  @override
  String get uie1be7ddb => '此处不支持文件夹';

  @override
  String get uia55cd584 => '移动端和桌面版支持选择文件夹。';

  @override
  String get ui52b8bfaa => '文件夹为空';

  @override
  String get uiaa3f8ce0 => '请选择包含可分享文件的文件夹。';

  @override
  String get ui58742b43 => '已添加文件夹';

  @override
  String uiec8c7db2(String p0, String p1) {
    return '已从 $p1 添加 $p0 个文件。';
  }

  @override
  String uicc0eb1a(String p0) {
    return '已跳过 $p0 个重复文件';
  }

  @override
  String get ui835808fb => '传输已开始';

  @override
  String ui856d5122(String p0, String p1) {
    return '已为 $p1 排队 $p0 个文件。';
  }

  @override
  String get ui300cf4c9 => '请将两台设备连接到同一 Wi-Fi 或热点，或选择“互联网”。';

  @override
  String get uibdb86db1 => '请先选择文件';

  @override
  String get ui1d90bf8e => '选择目标前，请先选择一个或多个文件。';

  @override
  String get ui894da8a3 => '需要登录才能发送文件';

  @override
  String get uiee3b7825 => '此处无法重新发送最近的文件';

  @override
  String get ui7898aac4 => '请使用常规选择器在浏览器中选择文件。';

  @override
  String get uie6036a04 => '上一个文件已不可用';

  @override
  String ui4757389d(String p0) {
    return '请另选一个文件发送给 $p0。';
  }

  @override
  String get uie70470ef => '请选择同一 Wi-Fi 或热点下的设备，或使用“互联网”。';

  @override
  String get ui8aca607b => '已在此设备上接受。';

  @override
  String get uid365c52f => '正在等待连接…';

  @override
  String get uia83cf3e4 => '需要登录';

  @override
  String get uifc27d663 => '发送文件前请先登录。';

  @override
  String get ui141b4d41 => '请先验证邮箱';

  @override
  String get ui82ed0536 => '请查看收件箱并验证账号，然后重试。';

  @override
  String get uic66ecba3 => '已移出：活动远程传输已达上限。';

  @override
  String get ui9710b1e6 => '传输已被移出';

  @override
  String ui222d636a(String p0) {
    return '已达到 $p0 个活动远程传输的上限，最早的传输已被取消。';
  }

  @override
  String get uia20e7220 => '收到文件请求';

  @override
  String get ui9396bdf6 => '正在保存到你选择的文件夹。';

  @override
  String uif03a7352(String p0) {
    return '这将停止 $p0 并断开当前连接。';
  }

  @override
  String get ui7a1a59cc => '发送给';

  @override
  String get ui792e2160 => '先选择接收方，再选择文件。';

  @override
  String ui31d6d95d(String p0) {
    return '为 $p0 选择接收方。';
  }

  @override
  String get uic627bfbe => '更换文件';

  @override
  String get ui95bc003f => '搜索接收方';

  @override
  String get ui301a1bca => '附近';

  @override
  String get ui17b9f9c => '我的设备';

  @override
  String get ui2db80312 => 'Wi-Fi 直连接收不可用';

  @override
  String get uif71092f2 =>
      '此设备无法启动本地传输服务器，因此其他设备无法通过 Wi-Fi 直接向它发送文件。互联网传输仍可使用。';

  @override
  String get uid740be84 => '路线：LAN 套接字';

  @override
  String get ui44cad7a6 => '已通过 LAN 保存到此设备。';

  @override
  String get uif9663874 => '文件已存在，已跳过。';

  @override
  String get ui2b5d3fd5 => '已通过 LAN 保存到接收设备。';

  @override
  String ui32ab404a(String p0) {
    return 'LAN 传输失败：$p0';
  }

  @override
  String ui927195cc(String p0) {
    return '路线：LAN 套接字 | $p0';
  }

  @override
  String uif0a4409(String p0, String p1) {
    return '路线：LAN 套接字 | $p0 | $p1';
  }

  @override
  String get ui9dadb872 => '路线：原生附近传输';

  @override
  String get ui5e6f1bf1 => '已通过原生附近传输保存到此设备。';

  @override
  String get ui2a951d42 => '收到附近文件';

  @override
  String get ui48eddaf4 => '接收方拒绝了原生附近传输。';

  @override
  String get ui69cd4420 => '请重新登录以使用附近传输。';

  @override
  String get ui54878ff8 => '需要先完成此设备的注册才能使用附近传输。';

  @override
  String get uif36a7f67 => '附近传输无法启动，请重试。';

  @override
  String uic06fb671(String p0) {
    return '附近可见 $p0';
  }

  @override
  String uib026ff84(String p0) {
    return '附近传输无法启动。$p0';
  }

  @override
  String get uif0447a17 => '请连接到同一 Wi-Fi 或热点以使用本地分享。';

  @override
  String get uic52d5021 => '附近传输已就绪。';

  @override
  String get ui3b79aa8 => '已被接收方取消。';

  @override
  String get ui1a22b397 => '点按“重试”以在同一局域网中继续。';

  @override
  String get ui584b2813 => '验证附近设备';

  @override
  String get uie526e4a9 => '连接码一致';

  @override
  String get uiaef49b77 => '附近传输会话已过期';

  @override
  String get ui1172895a => '请打开附近分享后重试。';

  @override
  String get uibff05de0 => '附近传输不可用';

  @override
  String get ui7dd1497a => '附近传输被拒绝';

  @override
  String get uic48aaa77 => '取消传输？';

  @override
  String get ui76e862a => '继续';

  @override
  String get ui8f6e8163 => '传输失败';

  @override
  String get ui8e848f3 => '本次会话中无法读取所选文件。';

  @override
  String get ui993a9730 => 'LAN';

  @override
  String get ui7bfbbbbc => '直连';

  @override
  String get uibeea5c62 => '中继';

  @override
  String get uic0cc603d => '均衡';

  @override
  String get uie7f50dc1 => 'LAN 优化';

  @override
  String get ui55e92233 => '中继优化';

  @override
  String get uibecb56cc => '请在此设备上查看传输以继续。';

  @override
  String get ui8061cac0 => '传入的传输';

  @override
  String ui66888157(String p0) {
    return '$p0 已可供查看。';
  }

  @override
  String get uieaf9dad1 => '仅直接连接';

  @override
  String get uia966d0f0 => '当前无法访问中继服务器。传输将使用直接连接，在限制严格的网络中可能会失败。';

  @override
  String uid66e00f2(String p0) {
    return '需要操作：查看 $p0';
  }

  @override
  String ui75655f13(String p0) {
    return '$p0 想给你发送文件';
  }

  @override
  String get ui7f9bd4c => '无法接收此文件';

  @override
  String get uia62c1875 => '无法发送此文件';

  @override
  String get uia4392345 => '正在接收';

  @override
  String get ui83fd00e9 => '正在发送';

  @override
  String get uie84a8faf => '已送达';

  @override
  String get uiffb5b7dd => '等待接收方保存';

  @override
  String get ui4d2c3701 => '有人想给你发送文件时提醒你';

  @override
  String get ui5be345b4 => '在发送或接收文件时显示文件';

  @override
  String get ui1d2c3b8b => '已结束的传输';

  @override
  String get uif92c11a3 => '传输完成或失败时通知你';

  @override
  String get uiae17e2d0 => '实时传输动态';

  @override
  String get ui9d70a4 => '在状态栏中实时显示进行中的传输';

  @override
  String get ui4f5a851d => '后台传输';

  @override
  String get ui8cc7feb0 => 'Zap 在后台时保持传输进行';

  @override
  String get ui682e977 => '其他动态';

  @override
  String get uid5e1cfac => '来自 Zap 的其他通知';

  @override
  String get ui3ecdc898 => '传输进行中';

  @override
  String get uid63ab2d5 => '正在后台保持你的传输';

  @override
  String get ui9ddc09b => '已保存到此设备';

  @override
  String get uib3eed218 => '已保存到接收设备';

  @override
  String get ui7d00138b => '此设备上的传输进行中';

  @override
  String get uie51a102 => '向接收方的传输进行中';

  @override
  String get ui8877d311 => '打开 Zap 查看此更新';

  @override
  String ui76965f17(String p0, String p1) {
    return '$p0 想向你发送“$p1”';
  }

  @override
  String get ui2ac7a3f9 => '正在准备接收';

  @override
  String get uif74cf0e => '正在准备传输';

  @override
  String get uic9854ac => '传输已拒绝';

  @override
  String get uidb2a1cea => '接受传输失败';

  @override
  String get uif7b0257e => '拒绝传输失败';

  @override
  String get ui4f748fdf => '传输请求';

  @override
  String get ui183bdd3 => '打开 Zap 以完成接受此传输。';

  @override
  String get ui85d95242 => '打开 Zap 以完成拒绝此请求。';

  @override
  String get uicc29904e => '未能及时打开应用，请重新分享。';

  @override
  String get uic5e1f8b => 'Wi-Fi 直连不可用，正在使用互联网路线';

  @override
  String get ui126befb6 => '自动';

  @override
  String get ui8570d5 => '强制直连';

  @override
  String get uid8ab261d => '强制中继';

  @override
  String get ui7a9b0017 => '保留两者';

  @override
  String get ui60d134c0 => '替换现有文件';

  @override
  String get ui75072687 => '跳过重复文件';

  @override
  String get ui3d54363b => '已认证的连接已就绪。';

  @override
  String get uie030dc74 => '探测超时。';

  @override
  String get ui9dd9ee2a => '传输开始后 LAN 上传失败';

  @override
  String get ui28b223a8 => '本地';

  @override
  String get uida0f373 => '远程';

  @override
  String get ui96668938 => '优先使用本地连接，否则使用互联网。';

  @override
  String get ui328845a1 => '使用同一 Wi-Fi 或热点，不回退到互联网。';

  @override
  String get ui2ea7ce3d => '通过互联网连接其他设备。';

  @override
  String ui9cbdb4d(String p0, String p1) {
    return '无法将“$p0”发送给 $p1';
  }

  @override
  String ui77b9c131(String p0, String p1) {
    return '无法接收来自 $p1 的“$p0”';
  }

  @override
  String get ui3352afdc => '待处理';

  @override
  String get ui383a8dc6 => '等待接受';

  @override
  String get ui41d09a60 => '已接受';

  @override
  String get ui30e84ec7 => '连接中';

  @override
  String get uiabc58ffc => '传输中';

  @override
  String get uif47b555d => '恢复中';

  @override
  String get uiec88aab2 => '已完成';

  @override
  String get ui5579c3d4 => '失败';

  @override
  String get uia62b09bc => '已取消';

  @override
  String get ui478d190e => '未验证';

  @override
  String get uic89721e5 => '已验证';

  @override
  String get uicfc2598b => '验证失败';

  @override
  String get uife5bd142 => '已跳过验证';

  @override
  String get uif7f62b49 => '稍后';

  @override
  String get ui8614a9ee => '开启';

  @override
  String get ui2e823442 => '接收';

  @override
  String get uic4e23f84 => '显示二维码';

  @override
  String get ui3bc0e3b7 => '扫码连接';

  @override
  String get ui3dd0a1d9 => '选择文件，然后发送到你账号下的另一台设备。';

  @override
  String get uie13c6bd0 => '先扫描，找到设备后再选择文件。';

  @override
  String get uic0a8e29e => '选择文件，然后发送给你的一位联系人。';

  @override
  String get ui2fce5efe => '让你自己的设备快速扫码连接。';

  @override
  String get ui90344cd2 => '附近接收已停止';

  @override
  String get uib3e104e6 => '此设备在局域网中已不可见。';

  @override
  String get uid9b1545a => '附近接收已开启';

  @override
  String get uidb25d2e4 => '此设备将在同一局域网中可见 15 分钟。';

  @override
  String get ui37c9f0fa => '使用互联网';

  @override
  String get ui6a7bbb34 => '添加好友';

  @override
  String get uiaff0c27f => '连接选项';

  @override
  String get uiafa6c0a3 => '重新搜索';

  @override
  String get uib46dd872 => '无法预览此内容。';

  @override
  String get ui658f3664 => '复制';

  @override
  String get ui173a8def => '打开链接';

  @override
  String get ui1ecc4ef9 => '无法打开此链接。';

  @override
  String get ui6d2a6275 => '当前草稿将被此文字或链接替换。';

  @override
  String get uiff76963e => '无法准备此内容，请重试。';

  @override
  String get ui8cffd9d1 => '文字或 HTTP/HTTPS 链接';

  @override
  String get uif2d8afbf => '选择接收方';

  @override
  String get ui98bfff6f => '准备中';

  @override
  String get uic9450e48 => '等待中';

  @override
  String get ui299ee3d4 => '验证中';

  @override
  String get uied8ccc73 => '正在准备安全通道';

  @override
  String get ui4a737cc6 => '正在等待对方确认';

  @override
  String get uib0a79728 => '正在传输文件';

  @override
  String get uic9bf778 => '正在进行完整性检查';

  @override
  String get ui6dc68a8b => '回执可在历史记录中查看';

  @override
  String get ui675d458e => '通过操作按钮重试';

  @override
  String get ui5207cfce => '从历史记录中恢复或重新发送';

  @override
  String get ui59ec076 => '需要更新才能继续。';

  @override
  String get ui5edca568 => '应用已是最新版本。';

  @override
  String get ui40c424d6 => '尚未加载应用更新状态。';

  @override
  String get ui27b05f68 => '正在检查更新';

  @override
  String get ui825b7695 => '需要更新';

  @override
  String get uibbbbda26 => '重启以更新';

  @override
  String get ui676409df => '有可用更新';

  @override
  String get ui889579c => '无法开始更新';

  @override
  String uib883fc60(String p0) {
    return '云函数失败（HTTP $p0）';
  }

  @override
  String get ui4941342a => '操作超时。请检查网络连接后重试。';

  @override
  String get uia7c8539 => '网络不可用。请重新连接后重试。';

  @override
  String get ui20fb27c9 => '存储访问失败。请检查文件是否可用以及权限设置。';

  @override
  String get ui79280c61 => '需要权限才能继续。请更新访问设置。';

  @override
  String get ui7fc42596 => '服务暂时不可用，请稍后重试。';

  @override
  String get ui73a78f5c => '访问被拒绝。请检查账号权限后重试。';

  @override
  String get ui4877bc61 => '身份验证已过期。请重新登录后重试。';

  @override
  String get uib61a81f9 => '无法连接到服务。请检查网络连接后重试。';

  @override
  String get uibaf32f26 => '服务当前不可用，请稍后重试。';

  @override
  String get uib3e407d5 => '检测到网络问题。请检查网络连接后重试。';

  @override
  String get ui6a8b7280 => '服务暂不可用，请稍后重试。';

  @override
  String get ui4670fe76 => '输入无效或数据不受支持。请检查后重试。';

  @override
  String get uif7eb6dc4 => '已超时';

  @override
  String get uiddf203fe => '此版本不支持更新。';

  @override
  String get ui23ca2c1c => '请使用 Shorebird 正式版构建来测试应用内更新。';

  @override
  String get uia96577a4 => '应用已是最新版本。';

  @override
  String get uib37ba663 => '有可用更新。';

  @override
  String get ui2ea337a6 => 'Shorebird 暂未提供补丁大小和下载进度。';

  @override
  String get ui429ca228 => '更新下载成功。';

  @override
  String ui4f0090fc(String p0) {
    return '补丁 $p0 已就绪，将在重启后应用。';
  }

  @override
  String get uia7fb6121 => '重启应用以应用已下载的补丁。';

  @override
  String get uibe6379ec => '有一个已下载的更新等待应用。';

  @override
  String uidd414563(String p0) {
    return '补丁 $p0 已就绪。重启应用即可完成更新。';
  }

  @override
  String get ui2aebbf4 => '重启应用即可完成更新。';

  @override
  String get ui910d6c54 => '堆栈跟踪：';

  @override
  String get uicb4844e6 => '拒绝';

  @override
  String get ui744f18ca => '接受所选';

  @override
  String uia8ce5bdf(String p0) {
    return '可用空间：$p0';
  }

  @override
  String get ui539307de => '下载';

  @override
  String get uif8f3c436 => '其他文件';

  @override
  String get ui6749c5ea => '请输入文字或链接。';

  @override
  String get ui403528f5 => '文字不能超过 64 KiB。';

  @override
  String get uibafcdd26 => '请输入有效的 HTTP 或 HTTPS 链接。';

  @override
  String get ui93a27e55 => '重置失败';

  @override
  String get ui743c7de0 => '请重试。';

  @override
  String get uib62966b7 => '登录失败';

  @override
  String get uibb5088ab => '重新发送失败';

  @override
  String get ui5a5fd5d => '请稍后重试。';

  @override
  String get ui6dc44571 => '刷新失败';

  @override
  String get uicd97d886 => '注册失败';

  @override
  String get uia57007d7 => '无法更新名称';

  @override
  String get uia636709e => '无法发送日志';

  @override
  String get uiddf4f36b => '请检查存储访问权限后重试。';

  @override
  String get ui68939bad => '无法清除日志';

  @override
  String get ui96b112a1 => '无法更新设置';

  @override
  String get uif74b459a => '无法取消屏蔽该用户';

  @override
  String get ui433d7a46 => '无法接受传输请求。';

  @override
  String get uidab04c8e => '请再次尝试取消。';

  @override
  String get ui111d6118 => '清除历史记录失败';

  @override
  String get uid85891e0 => '无法移除该项';

  @override
  String get ui37b532df => '无法准备重新发送';

  @override
  String get ui659e4021 => '请检查文件是否可用后重试。';

  @override
  String get ui9a1e579f => '远程传输失败';

  @override
  String get ui43abdc9 => '请检查网络连接和目标是否可用，然后重试。';

  @override
  String get ui4593fae8 => '无法识别用户';

  @override
  String get ui6631dde3 => '请检查邮箱和网络连接，然后重试。';

  @override
  String get ui91d68789 => '选择文件失败';

  @override
  String get ui2194336e => '请检查存储访问权限后重试。';

  @override
  String get ui939972b6 => '选择文件夹失败';

  @override
  String get uif99572e0 => '请检查文件夹访问权限后重试。';

  @override
  String get ui6e13cbcb => '请检查网络连接后再次发送。';

  @override
  String get uiff9fd14e => '请检查接收方是否可用后重试。';

  @override
  String get ui5f8d9a4a => '附近传输无法开始，请重试。';

  @override
  String get uia79b77ff => '无法连接到目标设备，请稍后重试。';

  @override
  String get ui55c5943a => '附近传输失败';

  @override
  String get uiebb598e8 => '请确保两台设备在同一网络中，然后重试。';

  @override
  String get ui5dd76094 => '发生意外错误，团队已收到通知。';

  @override
  String get ui14515e31 => '未知设备';

  @override
  String get uicc810ae4 => '分享已复制的链接';

  @override
  String get ui27e1123 => '分享已复制的文字';

  @override
  String get ui4b0fd830 => '点按 × 关闭';

  @override
  String get uibbd12f21 => '设备间直接分享';

  @override
  String get uib71d4612 => '选择照片、视频或文件夹，直接发送到附近设备或好友。';

  @override
  String get uicb7a044f => '对好友可见';

  @override
  String get uidbaec539 => '已隐身，点按以显示';

  @override
  String get uia9789e95 => 'Zap 更新';

  @override
  String get ui642d8934 => '检查更新';

  @override
  String get uiedd06259 => '版本不可用';

  @override
  String ui1609c444(String p0) {
    return '当前版本：$p0';
  }

  @override
  String get ui6f2c7466 => '继续即表示你同意并接受我们的';

  @override
  String get ui2526541f => '隐私政策';

  @override
  String get uid63843d4 => '以光速传输';

  @override
  String get uic47c37c8 => '离线';

  @override
  String get uid0efcbee => '全部接受';

  @override
  String get ui60937e5e => '全部拒绝';

  @override
  String get uiccc53ed6 => '取消收藏';

  @override
  String get ui7c6c19ed => '收藏';

  @override
  String ui75995d2b(String p0) {
    return '$p0 · 待处理';
  }

  @override
  String get uic197c7e2 => '跳过';

  @override
  String get ui1742fd3e => 'MacBook Pro';

  @override
  String get ui8d5a8c84 => '准备接收';

  @override
  String get uif3e05a2c => 'Alex 的 Pixel 9';

  @override
  String get ui5f1c1daf => '同一 Wi-Fi 网络';

  @override
  String get uib8b931bf => 'Vacation_RAW';

  @override
  String get uiaed3c5d8 => '48 个文件 · 4.8 GB';

  @override
  String get uia36eb1db => 'Project_Film_4K.mov';

  @override
  String get uifb771552 => 'ProRes · 8.2 GB';

  @override
  String get uie427b7c => '端到端验证';

  @override
  String get ui959e38be => '安全码：';

  @override
  String get uic02ae80 => '传输从不离开你的局域网';

  @override
  String get ui694c5671 => '58 MB/s';

  @override
  String get uibdaa9426 => '3.2 GB / 4.5 GB';

  @override
  String get uife5eef91 => '剩余 18 秒';

  @override
  String get uia143683f => '这将永久删除你的账号、资料和传输元数据。输入 DELETE 以解锁最后一步。';

  @override
  String get ui819f3fe => '你的数据';

  @override
  String get uib307f160 => '生成一个包含你的账号设置和传输元数据统计的数据包。';

  @override
  String uic748bef3(String p0) {
    return '上次申请：$p0';
  }

  @override
  String get uib10d4f4e => '账号一旦删除，将无法恢复。';

  @override
  String get uia620b366 => '有疑问或数据请求？';

  @override
  String get ui3d2097b4 => '首次设置';

  @override
  String get ui32e60e16 => '稍后再完成';

  @override
  String get uib281961f => '更多可尝试的功能';

  @override
  String get ui603ef3f7 => '活动与存储';

  @override
  String get ui6a180d15 => '管理文件';

  @override
  String uif8c2e14f(String p0, String p1) {
    return 'Zap 已在 $p1 次传输中传送 $p0。';
  }

  @override
  String get ui7ca39490 => '所有系统正常';

  @override
  String get ui77006e3e => '系统配置';

  @override
  String get ui884edc85 => '你已准备好即时收发文件。';

  @override
  String get ui72bb6e29 => '请授予下方所需权限以启用附近分享。';

  @override
  String ui917dae9(String p0, String p1) {
    return '已配置 $p0/$p1';
  }

  @override
  String get ui7da450dc => '选择 Zap 的连接路由方式，并配置自定义 STUN/TURN 服务器。';

  @override
  String get uie352a53a => '最小化到托盘';

  @override
  String get uief198661 => '退出应用';

  @override
  String get uib4bb78d9 => '选择头像';

  @override
  String get ui6e3c0713 => '选择背景颜色';

  @override
  String get uif9528907 => '系统权限与下方三类提醒分开控制。';

  @override
  String get ui97c1cc57 => '系统通知当前被禁止，权限恢复后这些偏好才会生效。';

  @override
  String get ui83fd046f => '邮箱搜索可见性';

  @override
  String get ui1fc1a882 => '已屏蔽的用户';

  @override
  String get ui4a4ae4ba => '目前没有屏蔽任何人。';

  @override
  String get uic2c76cb1 => '编辑';

  @override
  String get ui138f40b0 => '浏览文件';

  @override
  String get ui43efba47 => '选择照片、视频、文档或压缩包';

  @override
  String get uif4acc73a => '准备选择目标';

  @override
  String get ui74a0ae7 => '创建你的发送队列';

  @override
  String uid7a29917(String p0) {
    return '$p0 个文件缺少路径。发送前请移除或替换它们。';
  }

  @override
  String get ui13d0aec => '0 个文件 · 0 KB';

  @override
  String uic4eeaa73(String p0, String p1) {
    return '$p0 个就绪 | $p1';
  }

  @override
  String get ui3bef723f => '暂无详情';

  @override
  String get ui72a02209 => '未找到媒体文件';

  @override
  String get ui927aaf9a => '视频播放失败';

  @override
  String get uibcade02b => '统计';

  @override
  String ui3826ddde(String p0) {
    return '已选 $p0 项';
  }

  @override
  String get ui2124c3c5 => '7 天传输量';

  @override
  String uidfa4f7c7(String p0) {
    return '最大：$p0';
  }

  @override
  String get uibba2a3f0 => '显示';

  @override
  String get uiade3b28d => '删除文件和历史记录';

  @override
  String uiece34790(String p0, String p1) {
    return '$p0 • $p1 个文件';
  }

  @override
  String get ui8300979f => '批次摘要';

  @override
  String get uiee83229e => '传输摘要';

  @override
  String get uic5f11e28 => '传输成功';

  @override
  String get ui1b927d2 => '发送给：';

  @override
  String get ui72ad2498 => '接收自：';

  @override
  String get uib4a5eeab => '相机扫描不可用';

  @override
  String get ui4bc33d06 => '输入另一台设备上显示的连接码，即可配对并发送文件。';

  @override
  String get ui21350d43 => '连接已建立';

  @override
  String get uicba1427f => '正在扫描连接二维码…';

  @override
  String get uid781bc61 => '暂时无法显示你的连接码';

  @override
  String get ui9391d555 => '正在完成此设备的设置，请稍后重试。';

  @override
  String get ui90a7e9cd => '登录 Zap，以便附近设备确认真的是你。';

  @override
  String ui7d564449(String p0) {
    return '设备：$p0';
  }

  @override
  String ui58007d04(String p0) {
    return '用户：$p0';
  }

  @override
  String get uifd349395 => '目前没有可用的附近设备';

  @override
  String get ui5808e843 => '本地附近';

  @override
  String get ui5c29b1fb => '未找到好友';

  @override
  String ui1cae4d3b(String p0) {
    return '已自动接受来自 $p0 的传输，即将开始';
  }

  @override
  String ui6199fa64(String p0) {
    return '发送前请与 $p0 核对此码。';
  }

  @override
  String ui5455f616(String p0) {
    return '接收文件前请让 $p0 确认此码。';
  }

  @override
  String ui4289de6b(String p0) {
    return '立即停止 $p0？部分数据将被删除，传输不会恢复。';
  }

  @override
  String get uif174705b => '开启状态栏更新';

  @override
  String get ui1d350ed9 => '直接在状态栏胶囊和常驻通知中查看实时传输进度。';

  @override
  String get ui4da23db0 => '先选接收方，再选文件';

  @override
  String get uib7833b1d => '先选择文件，再选择发送目标。';

  @override
  String get ui5ba40b6c => '选择其他设备向此设备发送文件的方式。';

  @override
  String get ui9a76fea7 => '进行中的传输';

  @override
  String get ui4e66f4c5 => '没有可用的接收方';

  @override
  String get ui18f82bd3 => '将两台设备连接到同一 Wi-Fi 或热点，并打开 Zap。本地模式不会回退到互联网。';

  @override
  String get uid3ffc33f => '将两台设备连接到互联网，并打开 Zap。添加好友或扫描对方二维码即可连接。';

  @override
  String get ui76d1b7d7 => '在另一台设备上打开 Zap。使用同一 Wi-Fi 进行本地连接，或添加好友通过互联网发送。';

  @override
  String get ui8fd4cc07 => '最近活动';

  @override
  String get uia475d9f3 => '查看全部';

  @override
  String get ui1b4eb2a => '自动（推荐）';

  @override
  String get ui3e142d5e => '文字';

  @override
  String get ui8e08e589 => '链接';

  @override
  String ui7e289577(String p0, String p1) {
    return '第 $p0 个文件，共 $p1 个';
  }

  @override
  String get uide98eb3e => '无法显示此界面：';

  @override
  String get uif1c67ab1 => '保存到';

  @override
  String get uief87c8fb => '如果文件已存在';

  @override
  String get uic6e4fcbf => '之后的请求将使用你保存的文件夹和重复文件处理方式。';

  @override
  String ui3f51462b(String p0) {
    return '所选大小：$p0';
  }

  @override
  String get ui823681e8 => '待接收文件';

  @override
  String uie7855fa0(String p0, String p1) {
    return '已选 $p0/$p1';
  }

  @override
  String uic75b62f6(String p0, String p1) {
    return '$p0 个文件 · $p1';
  }

  @override
  String get ui52f50eae => '首页';

  @override
  String get ui6de87ae9 => '弱';

  @override
  String get ui82fa0d53 => '一般';

  @override
  String get ui7a8c7df8 => '良好';

  @override
  String get uidad409a => '强';

  @override
  String get ui1b9ae0bb => 'English';

  @override
  String get ui6afed25 => '温暖羊皮纸浅色主题';

  @override
  String get ui55e3ba2f => '深炭灰深色主题';

  @override
  String get uif6fe6860 => '纯 OLED 黑';

  @override
  String get ui6a4179d8 => '无需额外权限';

  @override
  String get ui3966b4e5 => '此设备无需单独的通知授权即可显示 Zap 提醒。';

  @override
  String get ui59a6ebea => '通知已开启';

  @override
  String get uiab0ffc47 => '此设备已开启传输提醒。';

  @override
  String get uibdb15edc => '通知已关闭';

  @override
  String get ui81aead6b => '开启后可接收传输请求和进度提醒。';

  @override
  String get ui3fe0ca70 => '已在系统设置中禁止';

  @override
  String get uiea76c8ab => '打开系统设置以重新开启通知。';

  @override
  String get ui79d04770 => '查看历史记录';

  @override
  String get ui4e4885ac => '查看回执';

  @override
  String get ui5353e207 => 'Zap 传输';

  @override
  String get uid48ce16f => '正在准备接收…';

  @override
  String get uid6a53243 => '需要在此设备上操作';

  @override
  String get ui67dde974 => '收到请求';

  @override
  String get ui444dd63a => '正在准备发送';

  @override
  String get ui349f4172 => '传出的传输';

  @override
  String get uie6cbf045 => '正在连接发送方';

  @override
  String get ui980aa8d3 => '正在连接接收方';

  @override
  String get ui1c282c33 => '已接受，等待发送方';

  @override
  String get ui92a54e06 => '等待批准';

  @override
  String get ui38be57e4 => '正在此设备上接收';

  @override
  String get ui5d93a339 => '正在发送给接收方';

  @override
  String get ui6e0a640c => '正在恢复接收';

  @override
  String get uif4f6d601 => '正在恢复发送';

  @override
  String get uid285f18e => '正在保存到此设备';

  @override
  String get uia613a292 => '等待接收方确认保存';

  @override
  String get ui652ef2f5 => '正在完成接收';

  @override
  String get ui4a9494b6 => '正在完成发送';

  @override
  String get ui699ef19 => '传输完成';

  @override
  String get ui36df4431 => '已在此设备上保留现有文件';

  @override
  String get ui3bd2fc46 => '接收方保留了现有文件';

  @override
  String get uia5d944ca => '传输已跳过';

  @override
  String get uia16b60bf => '无法保存到此设备';

  @override
  String get ui1cd10190 => '接收方无法保存文件';

  @override
  String get ui5290260f => '传输已停止';

  @override
  String get uid95075eb => '传输更新';

  @override
  String get ui9e437c74 => '排队中';

  @override
  String get ui86e0e3ee => '即将完成';

  @override
  String get uiSidebarExpand => '展开侧边栏';

  @override
  String get uiSidebarCollapse => '收起侧边栏';

  @override
  String get uiManageSavedDevice => '管理已保存的设备';

  @override
  String get uiRemoveSavedDevice => '移除已保存的设备';

  @override
  String uiQueuePosition(String p0) {
    return '队列第 $p0 位';
  }

  @override
  String get uiaf34335c => '互联网';

  @override
  String get ui62fda38d => '连接方式';

  @override
  String get ui4b91d34b => '改用互联网';

  @override
  String get uic5f1f3fb => '尽可能使用附近传输，否则通过互联网。';

  @override
  String get ui982b5338 => '仅限同一 Wi-Fi 或热点，无需互联网。';

  @override
  String get ui1b5b590f => '只要两台设备都在线，随处可用。';

  @override
  String get uie99bd022 => '正在查找设备…';

  @override
  String get uie3f24339 => '在你的另一台设备上打开 Zap，或添加好友。';

  @override
  String get uife31b3f8 => '在同一 Wi-Fi 或热点下的设备上打开 Zap。';

  @override
  String get ui13820c38 => '添加好友或扫描对方二维码即可连接。';

  @override
  String get uifd8a0849 => '你发送或接收的所有内容都会显示在这里。';

  @override
  String uif61870e7(String p0) {
    return '$p0 个传输进行中';
  }

  @override
  String get ui502b7d7a => '完成前请保持 Zap 打开';

  @override
  String get ui1aed6aaa => '离开应用约 30 秒后，iOS 会暂停传输。';

  @override
  String get ui5d0f1e01 => '拖放文件以发送';

  @override
  String get ui32d7a557 => '已跳过';

  @override
  String get uif050c067 => '已拒绝';

  @override
  String get uid29421ef => '无匹配结果';

  @override
  String get uic7dd223e => '没有符合搜索或筛选条件的内容。';

  @override
  String get ui240d53c9 => '清除筛选';

  @override
  String get ui4c107cc7 => '正在搜索更早的传输…';

  @override
  String get uie7c0775e => '今天';

  @override
  String get ui93ae68c7 => '昨天';

  @override
  String get uif0a1b2c3 => '选择要分享的文件夹';

  @override
  String ui3c9d5e71(String p0) {
    return '已跳过 $p0 个无法读取的项目';
  }

  @override
  String ui7a2e4b90(String p0) {
    return '正在扫描文件夹… $p0 个文件';
  }

  @override
  String get uid4e6f803 => '通过互联网与你的设备和好友分享。';

  @override
  String get uiSenderCancelled => '发送方已取消';

  @override
  String get uiChooseReceiveFolder => '选择接收文件的保存位置';

  @override
  String get uiVerifyEmailPending =>
      '尚未验证。请打开我们发送的邮件中的链接，然后再次检查。可能需要一分钟，也请查看垃圾邮件文件夹。';

  @override
  String get uiVerifyEmailWrongAddress => '地址有误？';

  @override
  String get uiVerifyEmailUseDifferent => '使用其他邮箱';

  @override
  String get uiTransferSendingNow => '正在发送…';

  @override
  String get uiTransferReceivingNow => '正在接收…';

  @override
  String get uiTransferSending => '正在发送';

  @override
  String get uiTransferReceiving => '正在接收';

  @override
  String uiTransferTimeLeft(String p0) {
    return '约剩 $p0';
  }

  @override
  String uiTransferToTarget(String p0) {
    return '发送给 $p0';
  }

  @override
  String uiTransferFromTarget(String p0) {
    return '来自 $p0';
  }

  @override
  String get uiTransferWaitingForSender => '等待发送方';

  @override
  String uiTransferWaitingForNamed(String p0) {
    return '等待 $p0 发送';
  }

  @override
  String get uiTransferFailedSendHint => '此文件传完之前连接已断开。你可以在历史记录中重新发送。';

  @override
  String get uiTransferFailedReceiveHint => '此文件传完之前连接已断开。请让发送方重新发送。';

  @override
  String get uiTargetNearbyDevice => '附近设备';

  @override
  String get uiTargetOnYourNetwork => '在你的网络中';

  @override
  String get uiTargetCloseBy => '就在附近';

  @override
  String get uiTargetOpenZapOnDevice => '在此设备上打开 Zap';

  @override
  String get uiTargetOnYourWifi => '在你的 Wi-Fi 中';

  @override
  String get uiTargetNotFoundNearby => '附近暂未发现';

  @override
  String get uiTargetOverInternet => '通过互联网';

  @override
  String get uiTargetOfflineRequest => '离线 · 对方会收到请求';

  @override
  String get uiTargetFriendFallback => '好友';

  @override
  String get uiTargetRoleMyDevice => '我的设备';

  @override
  String get uiTargetAvailable => '可用';

  @override
  String get uiModeAutoSummary => '自动连接：尽可能就近连接，否则通过互联网。';

  @override
  String get uiHotspotHelpLink => '没有 Wi-Fi？使用热点';

  @override
  String get uiHotspotHelpTitle => '无需 Wi-Fi 即可分享';

  @override
  String get uiHotspotHelpIntro => '一部手机的热点就可以作为网络，Zap 会在两台设备之间直接传输。';

  @override
  String get uiHotspotStepTurnOn => '在一部手机的设置中打开个人热点。';

  @override
  String get uiHotspotStepJoin => '在另一台设备上连接该热点的 Wi-Fi。';

  @override
  String get uiHotspotStepOpen => '在两台设备上打开 Zap，另一台设备会出现在“附近”中。';

  @override
  String get uiHotspotHelpNoData => '以这种方式发送文件不消耗移动数据。';

  @override
  String get uiHotspotHelpDone => '知道了';

  @override
  String uiPickerNoMatches(String p0) {
    return '没有与“$p0”匹配的人';
  }

  @override
  String get uiFileCountOne => '1 个文件';

  @override
  String uiFileCountMany(String p0) {
    return '$p0 个文件';
  }

  @override
  String uiFilesQueuedOne(String p0) {
    return '已为 $p0 排队 1 个文件。';
  }

  @override
  String uiFilesAddedOne(String p0) {
    return '已从 $p0 添加 1 个文件。';
  }

  @override
  String get uiDuplicatesSkippedOne => '已跳过 1 个重复文件';

  @override
  String get uiMissingPathOne => '1 个文件缺少路径。发送前请移除或替换它。';

  @override
  String get uiPickerNoOneYet => '暂时没有可发送的对象';

  @override
  String get uiSelectionDirectPicks => '已选文件';

  @override
  String get uiSelectionRootFolder => '顶层文件夹';

  @override
  String get uiCancelAll => '全部取消';

  @override
  String get uiCancelAllTitle => '取消所有传输？';

  @override
  String uiCancelAllBody(String p0) {
    return '$p0 个进行中的传输将停止。';
  }

  @override
  String uiTransferBytesOf(String p0, String p1) {
    return '$p0 / $p1';
  }

  @override
  String uiFriendInternetLimitNote(String p0) {
    return '通过互联网，好友每次最多可接收 $p0。你自己的设备可以接收更多。';
  }

  @override
  String get uiDropToAddFiles => '拖放以添加文件';

  @override
  String get uiBrowseOrDropFiles => '将文件拖放到此处，或选择照片、视频、文档或压缩包';

  @override
  String get uiUndo => '撤销';

  @override
  String get uiSelectionClearedOne => '已从所选内容中移除 1 个文件';

  @override
  String uiSelectionClearedMany(String p0) {
    return '已从所选内容中移除 $p0 个文件';
  }

  @override
  String uiDurationSeconds(String p0) {
    return '$p0秒';
  }

  @override
  String uiDurationMinutes(String p0) {
    return '$p0分钟';
  }

  @override
  String uiDurationHours(String p0) {
    return '$p0小时';
  }

  @override
  String uiNavItemWithCount(String p0, String p1) {
    return '$p0，$p1 条新内容';
  }

  @override
  String get uiSignOut => '退出登录';

  @override
  String get uiHandleRules => '用户名只能包含字母、数字和下划线（3-20 个字符）';

  @override
  String get uiHandleAvailable => '可用';

  @override
  String get uiHandleTaken => '该用户名已被占用';

  @override
  String get uiHandleCheckFailed => '无法检查是否可用，请重试。';

  @override
  String get uiRestartApp => '重启应用';

  @override
  String get uiZapUser => 'Zap 用户';

  @override
  String get uiSetupFilesReady => '文件选择器已就绪。';

  @override
  String get uiSetupNoSetupNeeded => '无需设置';

  @override
  String get uiSetupCameraWeb => '扫描时浏览器会请求使用相机。';

  @override
  String get uiSetupCameraReady => '已经很正式了！';

  @override
  String get uiSetupNearbyTitle => '附近共享';

  @override
  String get uiSetupNearbyReady => 'Zap 可以找到你附近的手机。';

  @override
  String get uiSetupNotificationsReady => '已开启传输提醒！';

  @override
  String uiSetupTimeSeconds(String p0) {
    return '约 $p0 秒';
  }

  @override
  String get uiChecklistAllActive => '全部就绪！';

  @override
  String get uiChecklistHalfway => '已完成一半以上！';

  @override
  String get uiChecklistGreatStart => '开局不错！继续加油。';

  @override
  String get uiChecklistAlreadyDone => '已完成';

  @override
  String get uiSaveFolderIos => '保存到应用的文稿文件夹（由 iOS 管理）';

  @override
  String get uiSaveFolderAndroid => '保存到 Downloads/Zap（由 Android 管理）';

  @override
  String get uiChooseDefaultReceiveFolder => '选择默认接收文件夹';

  @override
  String get uiSaveFolderWeb => '下载内容由浏览器保存。';

  @override
  String get uiAnalyticsTitle => '帮助我们改进产品';

  @override
  String get uiAnalyticsSubtitle => '共享匿名的连接和性能数据';

  @override
  String get uiUpdatePreferenceSaveFailed => '无法保存更新偏好，请重试。';

  @override
  String get uiDiscoveryOn => '现在别人可以通过用户名找到你';

  @override
  String get uiDiscoveryOff => '已关闭通过用户名查找';

  @override
  String get uiVisibilityUpdated => '可见性已更新';

  @override
  String get uiFriendRequestsOn => '已开启好友请求';

  @override
  String get uiFriendRequestsOff => '已关闭好友请求';

  @override
  String get uiPresenceOnline => '好友会看到你在线';

  @override
  String get uiPresenceOffline => '你现在显示为离线';

  @override
  String get uiTurnOnNotifications => '开启通知';

  @override
  String get uiOpenSystemSettings => '打开系统设置';

  @override
  String get uiNoDevicesFound => '未找到设备';

  @override
  String get uiFriendRequestSent => '已发送请求';

  @override
  String get uiFriendRequestReceived => '收到请求';

  @override
  String get uiNoPendingRequests => '没有待处理的请求';

  @override
  String get uiNoPendingRequestsBody => '新请求会显示在这里。';

  @override
  String get uiAddFirstFriend => '添加你的第一位好友';

  @override
  String get uiAddFirstFriendBody => '通过互联网与信任的人分享文件。';

  @override
  String uiIncomingRequestFrom(String p0) {
    return '收到的请求 • $p0';
  }

  @override
  String get uiRemoveSavedDeviceTitle => '移除已保存的设备？';

  @override
  String uiRemoveSavedDeviceBody(String p0, String p1) {
    return '要从设备列表中移除“$p0”吗？在该设备上打开 Zap 后它会再次出现。\n\n上次活跃：$p1';
  }

  @override
  String get uiSavedDeviceRemoved => '已移除保存的设备';

  @override
  String get uiRemoveDeviceFailed => '无法移除设备，请重试。';

  @override
  String uiSentToPeer(String p0) {
    return '已发送给 $p0';
  }

  @override
  String uiReceivedFromPeer(String p0) {
    return '接收自 $p0';
  }

  @override
  String get uiDismissPreview => '关闭预览';

  @override
  String get uiCategoryMusicAudio => '音乐与音频';

  @override
  String get uiCategoryDocuments => '文档';

  @override
  String get uiCategoryArchives => '压缩包';

  @override
  String get uiTransferWasCancelled => '传输已取消。';

  @override
  String get uiTransferFailedToComplete => '传输未能完成。';

  @override
  String get uiInvalidQrCode => '无效的二维码';

  @override
  String get uiFileSendFailed => '文件发送失败';

  @override
  String get uiNoNotificationsYet => '暂无通知';

  @override
  String get uiNoNotificationsBody => '传输动态和好友请求会显示在这里。';

  @override
  String uiAlertSettingOn(String p0) {
    return '$p0：开';
  }

  @override
  String uiAlertSettingOff(String p0) {
    return '$p0：关';
  }

  @override
  String get uiGreetingAnonymous => '你好';

  @override
  String uiGreetingNamed(String p0) {
    return '你好，$p0';
  }

  @override
  String get uiKeychainError =>
      'Zap 无法访问安全钥匙串。请安装最新的 Mac 版本，并在提示时允许访问 macOS 钥匙串。';

  @override
  String get uiDesktopUpdateTitle => '应用更新';

  @override
  String get uiDesktopUpdatePreference => '更新偏好';

  @override
  String get uiDesktopUpdateManual => '仅手动检查';

  @override
  String get uiDesktopUpdateNotify => '启动时通知我';

  @override
  String get uiDesktopUpdateAutomatic => '启动时自动安装';

  @override
  String get uiDesktopUpdateCheck => '检查更新';

  @override
  String get uiDesktopUpdateInstall => '安装并重启';

  @override
  String get uiDesktopUpdateCancel => '取消待安装的更新';

  @override
  String get uiDesktopUpdateDescription => 'Zap 运行期间每 6 小时检查一次。更新会等待进行中的传输完成。';

  @override
  String get uiDesktopUpdateManualDescription =>
      '只有在你选择“检查更新”时 Zap 才会检查。安装会等待进行中的传输完成。';

  @override
  String get uiDesktopUpdateUnconfigured => '此版本无法更新，请安装正式版本。';

  @override
  String get uiDesktopUpdateAvailableTitle => 'Zap 有可用更新';

  @override
  String uiDesktopUpdateAvailableBody(String p0) {
    return 'Zap $p0 已就绪。打开 设置 → 应用更新 进行安装。';
  }

  @override
  String get uiDesktopUpdateIdle => '准备好后再检查。';

  @override
  String get uiDesktopUpdateChecking => '正在检查更新…';

  @override
  String get uiDesktopUpdateCurrent => '你已是最新版本。';

  @override
  String uiDesktopUpdateVersionAvailable(String p0) {
    return '版本 $p0 可用。';
  }

  @override
  String uiDesktopUpdateDownloading(String p0) {
    return '正在下载更新… $p0%';
  }

  @override
  String get uiDesktopUpdateWaiting => '更新已下载。正在等待传输完成后重启。';

  @override
  String get uiDesktopUpdateInstalling => '正在安装更新，Zap 将重新打开…';

  @override
  String get uiDesktopUpdateReadOnly => '请将 Zap 移到可写入的“应用程序”文件夹，然后重试更新。';

  @override
  String get uiDesktopUpdateFailed => '无法完成更新。请检查网络后重试。';

  @override
  String get uiChecklistGetStarted => '我们来完成设置吧！';

  @override
  String get uiThemeMatchDevice => '跟随设备';

  @override
  String get uiThemeMatchDeviceHint => '根据设备显示浅色或深色';

  @override
  String get uiLanguageMatchDevice => '设备语言';

  @override
  String get uiRiskyFilesWarning =>
      '某些文件可能会在你的设备上运行代码（例如 .apk 或 .exe）。仅在信任发件人时才接受。';

  @override
  String uiTransferFromSender(String p0) {
    return '来自 $p0';
  }

  @override
  String uiAlwaysAcceptFrom(String p0) {
    return '始终接受来自 $p0 的内容';
  }

  @override
  String get uiSomeone => '某人';

  @override
  String get uiThisFriend => '该好友';

  @override
  String get uiDeclineFailed => '无法拒绝该请求';

  @override
  String get uiShareUsageDataTitle => '分享使用数据？';

  @override
  String get uiShareUsageDataBody =>
      '匿名崩溃报告和使用统计可帮助我们修复问题，绝不包含你的文件。你可以随时在设置中更改。';

  @override
  String get uiNotNow => '以后再说';

  @override
  String get uiAllow => '允许';

  @override
  String get uiOpenWithDefaultApp => '用默认应用打开';

  @override
  String get uiSendWithAnotherApp => '用其他应用发送';

  @override
  String get uiSendRequest => '发送请求';

  @override
  String get uiResendMessageCopied => '消息已复制，请粘贴发送给对方。';

  @override
  String get uiCopyResendRequest => '复制重发请求';

  @override
  String uiResendRequestNamed(String p0, String p1) {
    return '$p0，“$p1”没有完整传到我这边。你能再发一次吗？Zap 会从中断的地方继续。';
  }

  @override
  String uiResendRequestUnnamed(String p0) {
    return '“$p0”没有完整传到我这边。你能再发一次吗？Zap 会从中断的地方继续。';
  }

  @override
  String uiAskNameToSendAgain(String p0) {
    return '请让 $p0 再发送一次。';
  }

  @override
  String get uiConnectionDroppedBeforeFinish => '此文件传输完成前连接已断开。';

  @override
  String get uiStalled => '已停滞';

  @override
  String get uiCalculating => '正在计算…';

  @override
  String get uiBulkRemovedOne => '已从历史记录中移除 1 项';

  @override
  String uiBulkRemovedOther(String p0) {
    return '已从历史记录中移除 $p0 项';
  }

  @override
  String uiBulkRemovedFailed(String p0, String p1) {
    return '已移除 $p0 项，$p1 项失败';
  }

  @override
  String get uiBulkSkippedOne => '已跳过 1 项：文件已不在此设备上';

  @override
  String uiBulkSkippedOther(String p0) {
    return '已跳过 $p0 项：文件已不在此设备上';
  }

  @override
  String get uiSearchHistory => '搜索历史记录';

  @override
  String get uiSharedStat => '已分享';

  @override
  String get uiFileKindImage => '图片';

  @override
  String get uiFileKindVideo => '视频';

  @override
  String get uiFileKindDocument => '文档';

  @override
  String get uiFileKindArchive => '压缩包';

  @override
  String get uiFileKindFile => '文件';

  @override
  String get uiSelect => '选择';

  @override
  String get uiReview => '查看';

  @override
  String get uiWaitingForYourDecision => '等待你的决定';

  @override
  String get uiLocalConnectionUnavailableDetail =>
      '本地连接不可用。请选择同一 Wi-Fi 下的附近设备，或改用互联网。';

  @override
  String get uiCouldNotSignOut => '无法退出登录，请重试。';

  @override
  String get uiAddFriendCodeOnlyId => '此二维码只包含 ID。请让对方分享其 @用户名，然后在这里搜索。';

  @override
  String get uiAddFriendScanMismatch => '此用户与扫描的二维码不匹配，未发送任何请求。';

  @override
  String uiAddPersonTitle(String p0) {
    return '添加 $p0？';
  }

  @override
  String get uiAddPersonBody => 'Zap 将向对方发送好友请求。请确认这是你要添加的人。';

  @override
  String get uiFriendCodeScanHint => '这是好友码。请使用“查找用户”来添加好友。';

  @override
  String get uiTorchOff => '关闭手电筒';

  @override
  String get uiTorchOn => '打开手电筒';

  @override
  String get uiShareConnectionLink => '分享连接链接';

  @override
  String get uiQrConnectLabel => '用于连接此设备的二维码';

  @override
  String uiInternetLimitBanner(String p0) {
    return '超过 $p0：请通过 Wi-Fi 或附近设备发送，否则经互联网发送会失败。';
  }

  @override
  String uiStorageNoSpace(String p0) {
    return '$p0 空间不足：请选择其他文件夹。';
  }

  @override
  String uiStorageCannotSave(String p0) {
    return '无法保存到 $p0：请选择其他文件夹。';
  }

  @override
  String get uiYou => '你';

  @override
  String get uiAdd => '添加';

  @override
  String get uiYourEmail => '你的邮箱';

  @override
  String get uiAboutLegalese => '© 2026 Zap 作者';

  @override
  String get uiDeleteConfirmPhrase => '删除';

  @override
  String uiTypePhrase(String p0) {
    return '输入 $p0';
  }

  @override
  String uiDeleteAccountConfirmBody(String p0) {
    return '这将永久删除你的账号、资料和传输元数据。输入 $p0 以解锁最后一步。';
  }
}
