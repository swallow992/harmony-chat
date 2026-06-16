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

  @Builder
  header() {
    Row() {
      this.avatarImage(this.avatarPath())
      Column() {
        Text(this.displayNameText())
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppSettings.textColor())
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(`账号：${this.accountText()}`)
          .fontSize(14)
          .fontColor(AppSettings.mutedTextColor())
          .margin({ top: 8 })
        if (this.signatureText() !== '') {
          Text(this.signatureText())
            .fontSize(13)
            .fontColor(AppSettings.mutedTextColor())
            .margin({ top: 6 })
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
