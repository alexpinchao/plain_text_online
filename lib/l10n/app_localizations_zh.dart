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
  String get noNotes => '还没有笔记，创建一个吧！';

  @override
  String get untitled => '无标题';

  @override
  String get confirmDelete => '确定要删除这条笔记吗？';

  @override
  String get cancel => '取消';

  @override
  String get ok => '确定';

  @override
  String get privacyPolicyContent =>
      '此应用程序将所有笔记本地存储在您的设备上。您的数据使用 AES-256 加密，仅可在本应用程序内读取。我们不会与任何外部服务或第三方共享您的数据。';

  @override
  String get selectNotes => '选择笔记';

  @override
  String get deleteSelected => '删除选中';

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
}
