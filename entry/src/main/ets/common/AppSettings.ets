import { JhAESPreferencesUtils } from 'JhCommon';

const SETTINGS_KEY = 'jh_app_settings';

export class AppSettingsModel {
  theme: string = 'modern';
  language: string = 'zh';
  relayUrl: string = 'http://127.0.0.1:8787';
}

export class AppSettings {
  public static get(): AppSettingsModel {
    const cache = JhAESPreferencesUtils.getModel(SETTINGS_KEY) as AppSettingsModel;
    if (cache) {
      const settings = new AppSettingsModel();
      settings.theme = cache.theme || 'modern';
      settings.language = cache.language || 'zh';
      settings.relayUrl = cache.relayUrl || 'http://127.0.0.1:8787';
      return settings;
    }
    return new AppSettingsModel();
  }

  public static save(settings: AppSettingsModel): void {
    JhAESPreferencesUtils.saveModel(SETTINGS_KEY, settings);
  }

  public static setTheme(theme: string): void {
    const settings = AppSettings.get();
    settings.theme = theme;
    AppSettings.save(settings);
  }

  public static setLanguage(language: string): void {
    const settings = AppSettings.get();
    settings.language = language;
    AppSettings.save(settings);
  }

  public static setRelayUrl(relayUrl: string): void {
    const settings = AppSettings.get();
    settings.relayUrl = relayUrl.trim();
    AppSettings.save(settings);
  }

  public static accentColor(): ResourceColor {
    return AppSettings.get().theme === 'wechat' ? '#07C160' : '#2563EB';
  }

  public static softBgColor(): ResourceColor {
    return AppSettings.get().theme === 'wechat' ? '#EAF7EF' : '#F4F7FB';
  }

  public static pageBgColor(): ResourceColor {
    return AppSettings.get().theme === 'wechat' ? '#EAF7EF' : '#F4F7FB';
  }

  public static cardColor(): ResourceColor {
    return AppSettings.get().theme === 'wechat' ? '#FFFFFF' : '#FFFFFF';
  }

  public static panelColor(): ResourceColor {
    return AppSettings.get().theme === 'wechat' ? '#F7FCF9' : '#EEF4FF';
  }

  public static textColor(): ResourceColor {
    return '#172033';
  }

  public static mutedTextColor(): ResourceColor {
    return '#6B7280';
  }

  public static lineColor(): ResourceColor {
    return AppSettings.get().theme === 'wechat' ? '#D8EBDD' : '#DCE6F5';
  }

  public static dangerColor(): ResourceColor {
    return '#E5484D';
  }

  public static isEnglish(): boolean {
    return AppSettings.get().language === 'en';
  }

  public static t(key: string): string {
    if (!AppSettings.isEnglish()) {
      return AppSettings.zh(key);
    }
    return AppSettings.en(key);
  }

  private static zh(key: string): string {
    switch (key) {
      case 'messages':
        return '消息';
      case 'contacts':
        return '联系人';
      case 'activity':
        return '动态';
      case 'mine':
        return '我的';
      case 'settings':
        return '设置';
      case 'theme':
        return '主题设置';
      case 'language':
        return '语言';
      case 'cache':
        return '清理缓存';
      case 'about':
        return '关于';
      case 'logout':
        return '退出登录';
      case 'profile':
        return '个人资料';
      case 'editProfile':
        return '编辑资料';
      case 'save':
        return '保存';
      case 'displayName':
        return '用户名';
      case 'signature':
        return '个性签名';
      case 'address':
        return '联系地址';
      case 'avatar':
        return '头像';
      case 'pickAvatar':
        return '上传头像';
      case 'relayUrl':
        return '中转服务地址';
      case 'activityCircle':
        return '动态圈';
      case 'publish':
        return '发布动态';
      case 'send':
        return '发送';
      case 'emptyMessages':
        return '暂无会话，先添加联系人并发送消息';
      case 'emptyContacts':
        return '暂无联系人';
      case 'onlineUsers':
        return '可添加的用户';
      case 'newContacts':
        return '新联系人';
      case 'searchAccount':
        return '搜索账号/昵称/手机号';
      default:
        return key;
    }
  }

  private static en(key: string): string {
    switch (key) {
      case 'messages':
        return 'Messages';
      case 'contacts':
        return 'Contacts';
      case 'activity':
        return 'Activity';
      case 'mine':
        return 'Me';
      case 'settings':
        return 'Settings';
      case 'theme':
        return 'Theme';
      case 'language':
        return 'Language';
      case 'cache':
        return 'Clear Cache';
      case 'about':
        return 'About';
      case 'logout':
        return 'Log Out';
      case 'profile':
        return 'Profile';
      case 'editProfile':
        return 'Edit Profile';
      case 'save':
        return 'Save';
      case 'displayName':
        return 'Display Name';
      case 'signature':
        return 'Signature';
      case 'address':
        return 'Address';
      case 'avatar':
        return 'Avatar';
      case 'pickAvatar':
        return 'Upload Avatar';
      case 'relayUrl':
        return 'Relay URL';
      case 'activityCircle':
        return 'Activity Feed';
      case 'publish':
        return 'Publish';
      case 'send':
        return 'Send';
      case 'emptyMessages':
        return 'No conversations yet';
      case 'emptyContacts':
        return 'No contacts yet';
      case 'onlineUsers':
        return 'Users Nearby';
      case 'newContacts':
        return 'New Contacts';
      case 'searchAccount':
        return 'Search ID, name, phone';
      default:
        return key;
    }
  }
}
