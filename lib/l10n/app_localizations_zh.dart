// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '在线记事本';

  @override
  String get newNote => '新建笔记';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get settings => '设置';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get darkMode => '深色模式';

  @override
  String get lightMode => '浅色模式';

  @override
  String get systemMode => '系统模式';

  @override
  String get language => '语言';

  @override
  String get english => '英语';

  @override
  String get spanish => '西班牙语';

  @override
  String get chinese => '简体中文';

  @override
  String get noNotes => '暂无笔记，创建一个吧！';

  @override
  String get untitled => '无标题';

  @override
  String get confirmDelete => '确定要删除此笔记吗？';

  @override
  String get cancel => '取消';

  @override
  String get ok => '确定';

  @override
  String get privacyPolicyContent =>
      '此应用将所有笔记存储在您的设备本地。您的数据使用 AES-256 加密，仅在此应用内可读。我们不会将您的数据分享给任何外部服务或第三方。';

  @override
  String get selectNotes => '选择笔记';

  @override
  String get deleteSelected => '删除所选';

  @override
  String confirmDeleteMultiple(Object count) {
    return '删除 $count 条笔记？';
  }

  @override
  String notesDeleted(Object count) {
    return '已删除 $count 条笔记';
  }

  @override
  String selectedCount(Object count) {
    return '已选 $count 项';
  }

  @override
  String get appLock => '应用锁';

  @override
  String get setPin => '设置 PIN 码';

  @override
  String get changePin => '更改 PIN 码';

  @override
  String get removePin => '移除 PIN 码';

  @override
  String get pinEnabled => 'PIN 锁已启用';

  @override
  String get pinDisabled => 'PIN 锁已禁用';

  @override
  String get pinUnlockTitle => 'Notepad Online';

  @override
  String get pinEnterPin => '输入 PIN';

  @override
  String get pinSetPin => '设置 PIN';

  @override
  String get pinConfirmPin => '确认 PIN';

  @override
  String get pinEnterCurrentPin => '输入当前 PIN';

  @override
  String get pinEnterNewPin => '输入新 PIN';

  @override
  String get pinConfirmNewPin => '确认新 PIN';

  @override
  String get pinTooManyAttempts => '尝试次数过多';

  @override
  String get pinMismatch => 'PIN 不匹配';

  @override
  String pinRemaining(Object attempts) {
    return '剩余 $attempts 次尝试';
  }

  @override
  String pinLockout(Object seconds) {
    return '请 $seconds 秒后重试';
  }

  @override
  String get pinAppUnlocked => '已解锁';

  @override
  String get pinLockNow => '立即锁定';

  @override
  String get pinCurrentPinIncorrect => '当前 PIN 不正确';

  @override
  String get pinSetupTitle => '创建 PIN';

  @override
  String get pinSetupInstruction => '输入 4 位 PIN 码';

  @override
  String get pinSetupConfirmInstruction => '再次输入 PIN 以确认';

  @override
  String get pinChangeTitle => '更改 PIN';

  @override
  String get pinChangeCurrentInstruction => '输入当前 PIN';

  @override
  String get pinChangeNewInstruction => '输入新的 4 位 PIN';

  @override
  String get pinChangeConfirmInstruction => '确认新 PIN';

  @override
  String get pinSetupSuccess => 'PIN 设置成功';

  @override
  String get pinChangeSuccess => 'PIN 更改成功';

  @override
  String get errorUnknown => '发生未知错误';
}
