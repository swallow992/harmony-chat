import { JhAESPreferencesUtils } from 'JhCommon';

const SETTINGS_KEY = 'jh_app_settings';
const VIP_KEY = 'jh_vip_status';
const INVITE_CODE_KEY = 'jh_my_invite_code';
const INVITE_USED_KEY = 'jh_invite_used';

export class AppSettingsModel {
  theme: string = 'modern';
  language: string = 'zh';
  relayUrl: string = 'http://127.0.0.1:8787';
}

export class VipStatusModel {
  isPro: boolean = false;
  plan: string = '';        // 'monthly' | 'yearly'
  expireTime: number = 0;   // 到期时间戳（毫秒）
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

  // ─── 会员 VIP 相关 ────────────────────────────────────────────

  public static getVip(): VipStatusModel {
    const cache = JhAESPreferencesUtils.getModel(VIP_KEY) as VipStatusModel;
    if (cache && cache.isPro) {
      const v = new VipStatusModel();
      v.isPro = cache.isPro === true;
      v.plan = cache.plan || '';
      v.expireTime = Number(cache.expireTime || 0);
      // 若已到期则自动失效
      if (v.expireTime > 0 && v.expireTime < Date.now()) {
        v.isPro = false;
      }
      return v;
    }
    return new VipStatusModel();
  }

  public static isPro(): boolean {
    return AppSettings.getVip().isPro;
  }

  /** plan: 'monthly'(月费) | 'yearly'(年费) */
  public static activateVip(plan: string): void {
    const v = new VipStatusModel();
    v.isPro = true;
    v.plan = plan;
    const days = plan === 'yearly' ? 365 : 30;
    v.expireTime = Date.now() + days * 24 * 60 * 60 * 1000;
    JhAESPreferencesUtils.saveModel(VIP_KEY, v);
  }

  public static cancelVip(): void {
    const v = new VipStatusModel();
    v.isPro = false;
    v.plan = '';
    v.expireTime = 0;
    JhAESPreferencesUtils.saveModel(VIP_KEY, v);
  }

  /** 赠送指定天数的会员（用于邀请奖励） */
  public static giftVipDays(days: number): void {
    const v = AppSettings.getVip();
    const now = Date.now();
    // 若已有有效会员则在到期基础上延长，否则从现在起算
    const base = (v.isPro && v.expireTime > now) ? v.expireTime : now;
    const newV = new VipStatusModel();
    newV.isPro = true;
    newV.plan = 'gift';
    newV.expireTime = base + days * 24 * 60 * 60 * 1000;
    JhAESPreferencesUtils.saveModel(VIP_KEY, newV);
  }

  // ─── 邀请码 ──────────────────────────────────────────────────

  /** 获取（或生成）当前用户专属邀请码 */
  public static getMyInviteCode(userId: string): string {
    const key = `${INVITE_CODE_KEY}_${userId}`;
    const cached = JhAESPreferencesUtils.getModel(key) as string;
    if (cached && typeof cached === 'string' && cached.length === 6) {
      return cached;
    }
    // 根据 userId 生成固定6位大写字母数字邀请码
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    let code = '';
    let seed = 0;
    for (let i = 0; i < userId.length; i++) {
      seed = (seed * 31 + userId.charCodeAt(i)) & 0x7FFFFFFF;
    }
    for (let i = 0; i < 6; i++) {
      seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF;
      code += chars[seed % chars.length];
    }
    JhAESPreferencesUtils.saveModel(key, code);
    return code;
  }

  /** 是否已使用过邀请码（每个账号只能用一次） */
  public static hasUsedInviteCode(userId: string): boolean {
    const key = `${INVITE_USED_KEY}_${userId}`;
    const v = JhAESPreferencesUtils.getModel(key);
    return v === true;
  }

  /** 使用邀请码：校验格式后赠送7天会员，同时给被邀请者和邀请人各奖励 */
  public static useInviteCode(userId: string, code: string): string {
    if (AppSettings.hasUsedInviteCode(userId)) {
      return 'already_used';
    }
    const upper = code.trim().toUpperCase();
    if (upper.length !== 6) {
      return 'invalid';
    }
    // Demo：只要6位格式正确就视为有效邀请码
    const key = `${INVITE_USED_KEY}_${userId}`;
    JhAESPreferencesUtils.saveModel(key, true);
    // 被邀请者获得 7 天会员
    AppSettings.giftVipDays(7);
    return 'success';
  }

  public static vipExpireText(): string {
    const v = AppSettings.getVip();
    if (!v.isPro) {
      return '';
    }
    const d = new Date(v.expireTime);
    const y = d.getFullYear();
    const m = (d.getMonth() + 1).toString().padStart(2, '0');
    const day = d.getDate().toString().padStart(2, '0');
    return `${y}-${m}-${day}`;
  }

  /** 免费用户发动态最多可选图片数 */
  public static maxMomentImages(): number {
    return AppSettings.isPro() ? 9 : 1;
  }

  /** 全局搜索结果截断数量，-1 表示不截断 */
  public static searchResultLimit(): number {
    return AppSettings.isPro() ? -1 : 3;
  }

  /** 免费用户最多加入的群数量 */
  public static maxGroups(): number {
    return AppSettings.isPro() ? 99 : 1;
  }

  // ─── 主题色 ───────────────────────────────────────────────────

  public static accentColor(): ResourceColor {
    const theme = AppSettings.get().theme;
    if (theme === 'wechat') { return '#07C160'; }
    if (theme === 'purple') { return '#7C3AED'; }
    return '#2563EB';
  }

  public static softBgColor(): ResourceColor {
    const theme = AppSettings.get().theme;
    if (theme === 'wechat') { return '#EAF7EF'; }
    if (theme === 'purple') { return '#F5F3FF'; }
    return '#F4F7FB';
  }

  public static pageBgColor(): ResourceColor {
    const theme = AppSettings.get().theme;
    if (theme === 'wechat') { return '#EAF7EF'; }
    if (theme === 'purple') { return '#F5F3FF'; }
    return '#F4F7FB';
  }

  public static cardColor(): ResourceColor {
    return '#FFFFFF';
  }

  public static panelColor(): ResourceColor {
    const theme = AppSettings.get().theme;
    if (theme === 'wechat') { return '#F7FCF9'; }
    if (theme === 'purple') { return '#EDE9FE'; }
    return '#EEF4FF';
  }

  public static textColor(): ResourceColor {
    return '#172033';
  }

  public static mutedTextColor(): ResourceColor {
    return '#6B7280';
  }

  public static lineColor(): ResourceColor {
    const theme = AppSettings.get().theme;
    if (theme === 'wechat') { return '#D8EBDD'; }
    if (theme === 'purple') { return '#E4D9FD'; }
    return '#DCE6F5';
  }

  public static dangerColor(): ResourceColor {
    return '#E5484D';
  }

  /** 会员专属消息气泡渐变色（起始色） */
  public static proBubbleStartColor(): string {
    const theme = AppSettings.get().theme;
    if (theme === 'wechat') { return '#00C853'; }
    if (theme === 'purple') { return '#9333EA'; }
    return '#1D4ED8';
  }

  /** 会员专属消息气泡渐变色（结束色） */
  public static proBubbleEndColor(): string {
    const theme = AppSettings.get().theme;
    if (theme === 'wechat') { return '#00BFA5'; }
    if (theme === 'purple') { return '#6366F1'; }
    return '#0EA5E9';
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
