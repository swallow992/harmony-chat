///  WxMinePage.ets
///
///  description: 我的

import { BaseNavigation, JhAESPreferencesUtils, kUserDefault_UserInfo } from 'JhCommon'
import { UserModel } from '../../model/UserModel';
import { router } from '@kit.ArkUI';
import { AppSettings } from '../../../common/AppSettings';
import { CurrentUser } from '../../../common/CurrentUser';

@Entry
@Preview
@Component
export struct WxMinePage {
  @State userInfo: UserModel = new UserModel();
  @StorageLink('profileAvatarUrl') profileAvatarUrl: string = '';
  @StorageLink('profileDisplayName') profileDisplayName: string = '';
  @StorageLink('profileAccount') profileAccount: string = '';
  @StorageLink('profileSignature') profileSignature: string = '';
  @StorageLink('profileVersion') profileVersion: number = 0;
  @StorageLink('vipVersion') vipVersion: number = 0;
  @State isPro: boolean = false;
  private profileTimer: number = -1;

  aboutToAppear() {
    this.reloadUser()
    CurrentUser.registerOnline()
    this.startProfileRefresh()
  }

  onPageShow() {
    this.reloadUser()
    CurrentUser.registerOnline()
  }

  aboutToDisappear() {
    if (this.profileTimer >= 0) {
      clearInterval(this.profileTimer)
      this.profileTimer = -1
    }
  }

  reloadUser(): void {
    const useInfo = JhAESPreferencesUtils.getModel(kUserDefault_UserInfo)
    this.userInfo = useInfo as UserModel || new UserModel()
    this.isPro = AppSettings.isPro()
    this.syncProfileState()
  }

  build() {
    Column() {
      BaseNavigation({
        title: AppSettings.t('mine'),
        bgColor: Color.Transparent,
        leftItem: {},
        rightImgPath: $rawfile("images/ic_set_black.png"),
        rightItemCallBack: () => {
          this.clickCell('设置')
        },
      })
      Scroll() {
        Column({ space: 12 }) {
          this.header()
          this.vipCard()
          this.inviteCard()
          this.menuRow('P', '个人资料', '管理头像、昵称、签名和地址', '个人信息')
          this.menuRow('S', '设置', '主题、语言和中转服务', '设置')
        }
        .padding({ left: 14, right: 14, top: 12, bottom: 24 })
      }
      .layoutWeight(1)
      .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
    }
    .backgroundColor(AppSettings.pageBgColor())
  }

  // ─── 顶部用户信息头 ────────────────────────────────────────

  @Builder
  header() {
    Row() {
      this.avatarImage(this.avatarPath())
      Column() {
        Row({ space: 6 }) {
          Text(this.displayNameText())
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppSettings.textColor())
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          if (this.isPro) {
            Text('👑')
              .fontSize(18)
              .padding({ left: 2, right: 6, top: 2, bottom: 2 })
              .backgroundColor('#FEF3C7')
              .borderRadius(8)
          }
        }
        Text(`账号：${this.accountText()}`)
          .fontSize(14)
          .fontColor(AppSettings.mutedTextColor())
          .margin({ top: 6 })
        if (this.signatureText() !== '') {
          Text(this.signatureText())
            .fontSize(13)
            .fontColor(AppSettings.mutedTextColor())
            .margin({ top: 4 })
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 14 })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 20, bottom: 20 })
    .backgroundColor(AppSettings.cardColor())
    .borderRadius(12)
    .onClick(() => {
      this.clickCell('个人信息')
    })
  }

  // ─── 会员卡片 ─────────────────────────────────────────────

  @Builder
  vipCard() {
    Row() {
      Text('👑').fontSize(26)
      Column() {
        Text(this.isPro ? 'Pro 会员 · 已开通' : '开通 Pro 会员')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
        Text(this.isPro
          ? `有效期至 ${AppSettings.vipExpireText()}`
          : '解锁全部功能：动态九宫格、无限群聊、专属皮肤…')
          .fontSize(12)
          .fontColor('rgba(255,255,255,0.85)')
          .margin({ top: 4 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      Text(this.isPro ? '管理 ›' : '立即开通 ›')
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(Color.White)
        .padding({ left: 12, right: 14, top: 6, bottom: 6 })
        .backgroundColor('rgba(255,255,255,0.22)')
        .borderRadius(20)
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding({ left: 18, right: 16, top: 16, bottom: 16 })
    .borderRadius(14)
    .linearGradient({
      angle: 135,
      colors: [['#F59E0B', 0.0], ['#D97706', 0.5], ['#92400E', 1.0]]
    })
    .shadow({ radius: 10, color: '#35D97706', offsetX: 0, offsetY: 5 })
    .onClick(() => {
      router.pushUrl({ url: 'pages/four/pages/VipPage' })
    })
  }

  // ─── 邀请好友卡片 ──────────────────────────────────────────

  @Builder
  inviteCard() {
    Row() {
      Text('🎁').fontSize(24).margin({ right: 12 })
      Column() {
        Text('邀请好友')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppSettings.textColor())
        Text('邀请码注册，双方各得 7 天 Pro 会员')
          .fontSize(12)
          .fontColor(AppSettings.mutedTextColor())
          .margin({ top: 3 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('›')
        .fontSize(22)
        .fontColor(AppSettings.mutedTextColor())
    }
    .width('100%')
    .padding({ left: 16, right: 14, top: 14, bottom: 14 })
    .backgroundColor(AppSettings.cardColor())
    .borderRadius(12)
    .onClick(() => {
      this.clickCell('邀请好友')
    })
  }

  // ─── 通用菜单行 ────────────────────────────────────────────

  @Builder
  menuRow(icon: string, title: string, subtitle: string, action: string) {
    Row() {
      Row() {
        Text(icon)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .width(42)
      .height(42)
      .borderRadius(12)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .backgroundColor(AppSettings.accentColor())
      Column() {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppSettings.textColor())
        Text(subtitle)
          .fontSize(13)
          .fontColor(AppSettings.mutedTextColor())
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 12 })
      Text('›')
        .fontSize(24)
        .fontColor(AppSettings.mutedTextColor())
    }
    .width('100%')
    .padding({ left: 14, right: 12, top: 14, bottom: 14 })
    .backgroundColor(AppSettings.cardColor())
    .borderRadius(12)
    .onClick(() => {
      this.clickCell(action)
    })
  }

  @Builder
  avatarImage(path: string) {
    if (path.startsWith('images/')) {
      Image($rawfile(path))
        .width(72)
        .height(72)
        .borderRadius(18)
        .objectFit(ImageFit.Cover)
        .id(`mineAvatar${this.profileVersion}`)
    } else {
      Image(path)
        .width(72)
        .height(72)
        .borderRadius(18)
        .objectFit(ImageFit.Cover)
        .id(`mineAvatar${this.profileVersion}`)
    }
  }

  clickCell(title: string) {
    if (title === '个人信息') {
      router.pushUrl({ url: 'pages/four/pages/WxPersonInfoPage' })
    } else if (title === '设置') {
      router.pushUrl({ url: 'pages/four/pages/SetPage' })
    } else if (title === '邀请好友') {
      router.pushUrl({ url: 'pages/four/pages/InvitePage' })
    }
  }

  startProfileRefresh(): void {
    if (this.profileTimer >= 0) {
      return
    }
    this.profileTimer = setInterval(() => {
      this.reloadUser()
    }, 1000)
  }

  syncProfileState(): void {
    this.profileAvatarUrl = this.userInfo.avatarUrl || ''
    this.profileDisplayName = this.userInfo.userName || this.userInfo.phone || this.userInfo.email || ''
    this.profileAccount = this.userInfo.phone || this.userInfo.userID || this.userInfo.email || ''
    this.profileSignature = this.userInfo.signature || ''
  }

  avatarPath(): string {
    if (this.profileAvatarUrl !== '') {
      return this.profileAvatarUrl
    }
    return CurrentUser.avatar(this.userInfo)
  }

  displayNameText(): string {
    if (this.profileDisplayName !== '') {
      return this.profileDisplayName
    }
    const name = this.userInfo.userName || this.userInfo.phone || this.userInfo.email || ''
    return name !== '' ? name : '未设置用户名'
  }

  accountText(): string {
    if (this.profileAccount !== '') {
      return this.profileAccount
    }
    const account = this.userInfo.phone || this.userInfo.userID || this.userInfo.email || ''
    return account !== '' ? account : '未绑定账号'
  }

  signatureText(): string {
    if (this.profileSignature !== '') {
      return this.profileSignature
    }
    return this.userInfo.signature || ''
  }
}
