// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Encrypted Notes';

  @override
  String get settings => '设置';

  @override
  String get darkMode => '深色模式';

  @override
  String get lightMode => '浅色模式';

  @override
  String get systemMode => '跟随系统';

  @override
  String get language => '语言';

  @override
  String get english => '英语';

  @override
  String get spanish => '西班牙语';

  @override
  String get chinese => '简体中文';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get noNotes => '暂无笔记';

  @override
  String get untitled => '无标题';

  @override
  String get cancel => '取消';

  @override
  String get delete => '删除';

  @override
  String get save => '保存';

  @override
  String get confirmDelete => '删除笔记？';

  @override
  String get confirmDeleteMessage => '确定要删除此笔记吗？';

  @override
  String confirmDeleteMultiple(Object count) {
    return '删除$count条笔记？';
  }

  @override
  String selectedCount(Object count) {
    return '已选$count项';
  }

  @override
  String get noteEditorTitle => '笔记';

  @override
  String get appLock => '应用锁';

  @override
  String get pinEnabled => 'PIN已启用';

  @override
  String get pinDisabled => 'PIN已移除';

  @override
  String get setPin => '设置PIN';

  @override
  String get changePin => '更改PIN';

  @override
  String get removePin => '移除PIN';

  @override
  String get pinSetupSuccess => 'PIN设置成功';

  @override
  String get pinChangeSuccess => 'PIN更改成功';

  @override
  String get pinUnlockTitle => 'Encrypted Notes';

  @override
  String get pinSetupTitle => '设置PIN';

  @override
  String get pinChangeTitle => '更改PIN';

  @override
  String get pinEnterPin => '输入您的PIN';

  @override
  String get pinSetupInstruction => '输入4位数字PIN';

  @override
  String get pinSetupConfirmInstruction => '确认您的PIN';

  @override
  String get pinChangeCurrentInstruction => '输入当前PIN';

  @override
  String get pinChangeNewInstruction => '输入新PIN';

  @override
  String get pinChangeConfirmInstruction => '确认新PIN';

  @override
  String get pinMismatch => 'PIN不匹配';

  @override
  String get pinAppUnlocked => '应用已解锁';

  @override
  String get pinLockNow => '立即锁定';

  @override
  String get pinCurrentPinIncorrect => '当前PIN不正确';

  @override
  String pinRemaining(Object attempts) {
    return '还剩$attempts次尝试';
  }

  @override
  String pinLockout(Object seconds) {
    return '已锁定。$seconds秒后重试';
  }

  @override
  String get newNote => 'New note';

  @override
  String get privacyPolicyContent =>
      'This application stores all your notes locally on your device. Your data is encrypted using AES-256 and can only be read within this application. We do not share your data with external services or third parties.';

  @override
  String get errorUnknown => '出了点问题';

  @override
  String get shadowVault => '暗影保险库';

  @override
  String get shadowVaultEnabled => '暗影保险库已启用';

  @override
  String get shadowVaultDisabled => '暗影保险库已禁用';

  @override
  String get shadowVaultSetupSuccess => '暗影保险库PIN设置成功';

  @override
  String get shadowVaultChangeSuccess => '暗影保险库PIN更改成功';

  @override
  String get shadowVaultRemoved => '暗影保险库已移除';

  @override
  String get enableShadowVault => '启用暗影保险库';

  @override
  String get disableShadowVault => '移除暗影保险库';

  @override
  String get shadowVaultPinTitle => '暗影保险库';

  @override
  String get shadowVaultPinEnter => '输入暗影保险库PIN';

  @override
  String get shadowVaultPinSetupTitle => '设置暗影保险库PIN';

  @override
  String get shadowVaultPinSetupInstruction => '为暗影保险库输入4位数字PIN';

  @override
  String get shadowVaultPinConfirmInstruction => '确认暗影保险库PIN';

  @override
  String get shadowVaultPinChangeTitle => '更改暗影保险库PIN';

  @override
  String get shadowVaultPinChangeCurrentInstruction => '输入当前暗影保险库PIN';

  @override
  String get shadowVaultPinChangeNewInstruction => '输入新暗影保险库PIN';

  @override
  String get shadowVaultPinChangeConfirmInstruction => '确认新暗影保险库PIN';
}
