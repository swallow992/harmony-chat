///  WxPersonInfoPage.ets
///
///  Created by iotjin on 2025/01/03.
///  description:  个人信息

import { router } from '@kit.ArkUI'
import { BaseNavigation, JhAESPreferencesUtils, JhSetCell, KColors, kUserDefault_UserInfo } from 'JhCommon'
import { UserModel } from '../../model/UserModel';
import { AppSettings } from '../../../common/AppSettings';

const _cellH = 55.0;
const _rowSpace = 6.0;

@Entry
@Preview
@Component
struct WxPersonInfoPage {
  @State userInfo: UserModel = new UserModel();
  @StorageLink('profileAvatarUrl') profileAvatarUrl: string = '';
  @StorageLink('profileDisplayName') profileDisplayName: string = '';
  @StorageLink('profileAccount') profileAccount: string = '';
  @StorageLink('profileSignature') profileSignature: string = '';
  @StorageLink('profileVersion') profileVersion: number = 0;

  aboutToAppear() {
    this.reloadUser()
  }

  onPageShow() {
    this.reloadUser()
  }

  reloadUser(): void {
    this.userInfo = JhAESPreferencesUtils.getModel(kUserDefault_UserInfo) as UserModel || new UserModel()
  }

  build() {
    Column() {
      BaseNavigation({ title: AppSettings.t('profile'), bgColor: Color.Transparent })
      this.body()
    }
    .backgroundColor(AppSettings.pageBgColor())
  }

  @Builder
  body() {
    List() {
      ListItem() {
        Column() {
          JhSetCell({
            cellHeight: 75,
            title: '头像',
            rightWidget: () => {
              this.rightBuilder1()
            },
            clickCallBack: (): void => {
              router.pushUrl({ url: 'pages/four/pages/EditProfilePage' })
            },
          })
          JhSetCell({
            cellHeight: _cellH,
            title: '名字',
            text: this.displayNameText(),
            clickCallBack: (): void => {
              router.pushUrl({ url: 'pages/four/pages/EditProfilePage' })
            },
          })
          JhSetCell({
            cellHeight: _cellH,
            title: '个性签名',
            text: this.signatureText(),
            clickCallBack: (): void => {
              router.pushUrl({ url: 'pages/four/pages/EditProfilePage' })
            },
          })
          JhSetCell({
            cellHeight: _cellH,
            title: '账号',
            text: this.accountText()
          })
          JhSetCell({
            cellHeight: _cellH,
            title: '我的二维码',
            rightWidget: () => {
              this.rightBuilder2()
            }
          })
          JhSetCell({
            cellHeight: _cellH,
            title: '更多资料',
            text: this.userInfo?.email || '',
            hiddenLine: true
          })
          Blank().height(_rowSpace)
          JhSetCell({
            cellHeight: _cellH,
            title: '联系地址',
            text: this.userInfo?.address || '',
            hiddenLine: true,
            clickCallBack: (): void => {
              router.pushUrl({ url: 'pages/four/pages/EditProfilePage' })
            },
          })
          Blank().height(15)
        }
      }
    }
    .layoutWeight(1)
    .edgeEffect(EdgeEffect.Spring, {
      alwaysEnabled: true
    })
  }

  @Builder
  rightBuilder1() {
    if (this.isPresetAvatar(this.avatarPath())) {
      Image($rawfile(this.avatarPath()))
        .width(55)
        .height(55)
        .borderRadius(5)
        .objectFit(ImageFit.Cover)
        .id(`personAvatar${this.profileVersion}`)
    } else {
      Image(this.avatarPath())
        .width(55)
        .height(55)
        .borderRadius(5)
        .objectFit(ImageFit.Cover)
        .id(`personAvatar${this.profileVersion}`)
    }
  }

  @Builder
  rightBuilder2() {
    Row() {
      Text('ID')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
    }
      .width(24)
      .height(24)
      .borderRadius(6)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .backgroundColor(AppSettings.accentColor())
      .margin({ right: 15 })
  }

  isPresetAvatar(path: string): boolean {
    return path.startsWith('images/');
  }

  avatarPath(): string {
    if (this.profileAvatarUrl !== '') {
      return this.profileAvatarUrl
    }
    return this.userInfo?.avatarUrl || 'images/picture/touxiang.jpeg'
  }

  displayNameText(): string {
    if (this.profileDisplayName !== '') {
      return this.profileDisplayName
    }
    return this.userInfo?.userName || '未设置用户名'
  }

  accountText(): string {
    if (this.profileAccount !== '') {
      return this.profileAccount
    }
    return this.userInfo?.phone || this.userInfo?.userID || this.userInfo?.email || '未绑定账号'
  }

  signatureText(): string {
    if (this.profileSignature !== '') {
      return this.profileSignature
    }
    return this.userInfo?.signature || ''
  }
}
