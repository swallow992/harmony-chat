///  QRCodePage.ets
///
///  description: 我的名片 — 展示本人二维码 + 扫一扫入口

import { router } from '@kit.ArkUI'
import { BaseNavigation, JhAESPreferencesUtils, JhDialog, JhProgressHUD, kUserDefault_UserInfo } from 'JhCommon'
import { AppSettings } from '../../../common/AppSettings'
import { CurrentUser } from '../../../common/CurrentUser'
import { UserModel } from '../../model/UserModel'

@Entry
@Preview
@Component
export struct QRCodePage {
  @State userName: string = ''
  @State account: string = ''
  @State userId: string = ''
  @State qrContent: string = 'harmony-chat://add?id=demo'
  @StorageLink('profileVersion') profileVersion: number = 0

  aboutToAppear() {
    this.reload()
  }

  onPageShow() {
    this.reload()
  }

  reload() {
    const user = JhAESPreferencesUtils.getModel(kUserDefault_UserInfo) as UserModel || new UserModel()
    this.userId = CurrentUser.id(user)
    this.userName = user.userName || user.phone || user.email || '未知用户'
    this.account = user.phone || user.userID || user.email || this.userId
    // 二维码内容：HarmonyChat 名片协议，扫码后可直接添加好友
    this.qrContent = `harmony-chat://add?id=${this.userId}&name=${encodeURIComponent(this.userName)}&phone=${user.phone || ''}`
  }

  build() {
    Column() {
      BaseNavigation({ title: '我的名片', bgColor: Color.Transparent })
      Scroll() {
        Column({ space: 20 }) {
          this.cardSection()
          this.scanSection()
          this.tipSection()
          Blank().height(30)
        }
        .padding({ left: 20, right: 20, top: 20, bottom: 20 })
      }
      .layoutWeight(1)
      .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppSettings.pageBgColor())
  }

  // ─── 名片卡片 ─────────────────────────────────────────────

  @Builder
  cardSection() {
    Column({ space: 20 }) {
      // 顶部用户信息
      Column({ space: 8 }) {
        Text(this.userName)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppSettings.textColor())
        Text(`账号：${this.account}`)
          .fontSize(14)
          .fontColor(AppSettings.mutedTextColor())
      }

      // 二维码区域
      Column() {
        QRCode(this.qrContent)
          .width(200)
          .height(200)
          .color(AppSettings.textColor())
          .backgroundColor(Color.White)
      }
      .padding(12)
      .backgroundColor(Color.White)
      .borderRadius(12)
      .shadow({ radius: 6, color: '#15000000', offsetX: 0, offsetY: 2 })

      // 提示文字
      Row({ space: 6 }) {
        Text('📱')
          .fontSize(14)
        Text('扫描二维码，添加我为好友')
          .fontSize(13)
          .fontColor(AppSettings.mutedTextColor())
      }

      // 保存/分享按钮行
      Row({ space: 12 }) {
        Button('💾  保存名片')
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor(AppSettings.accentColor())
          .backgroundColor(AppSettings.softBgColor())
          .borderRadius(10)
          .onClick(() => {
            JhProgressHUD.showSuccess('名片已保存到相册（Demo 模拟）')
          })

        Button('📤  分享名片')
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor(AppSettings.accentColor())
          .borderRadius(10)
          .onClick(() => {
            this.shareCard()
          })
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor(AppSettings.cardColor())
    .borderRadius(16)
    .shadow({ radius: 8, color: '#12000000', offsetX: 0, offsetY: 4 })
  }

  // ─── 扫一扫入口 ───────────────────────────────────────────

  @Builder
  scanSection() {
    Column({ space: 14 }) {
      Text('扫一扫').fontSize(15).fontWeight(FontWeight.Bold).fontColor(AppSettings.textColor()).width('100%')

      Row({ space: 16 }) {
        Column({ space: 8 }) {
          Text('📷').fontSize(32)
          Text('扫描二维码').fontSize(13).fontColor(AppSettings.textColor())
          Text('添加好友 / 加入群聊').fontSize(11).fontColor(AppSettings.mutedTextColor())
        }
        .layoutWeight(1)
        .padding({ top: 16, bottom: 16 })
        .backgroundColor(AppSettings.softBgColor())
        .borderRadius(12)
        .onClick(() => {
          this.openScanner('qr')
        })

        Column({ space: 8 }) {
          Text('💳').fontSize(32)
          Text('扫名片').fontSize(13).fontColor(AppSettings.textColor())
          Text('识别好友名片').fontSize(11).fontColor(AppSettings.mutedTextColor())
        }
        .layoutWeight(1)
        .padding({ top: 16, bottom: 16 })
        .backgroundColor(AppSettings.softBgColor())
        .borderRadius(12)
        .onClick(() => {
          this.openScanner('card')
        })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppSettings.cardColor())
    .borderRadius(14)
  }

  // ─── 使用提示 ─────────────────────────────────────────────

  @Builder
  tipSection() {
    Column({ space: 8 }) {
      Text('使用说明').fontSize(14).fontWeight(FontWeight.Medium).fontColor(AppSettings.textColor()).width('100%')
      Text('• 将本页二维码展示给对方扫描，即可完成添加好友').fontSize(12).fontColor(AppSettings.mutedTextColor()).width('100%')
      Text('• 点击「扫一扫」可识别其他用户的名片二维码').fontSize(12).fontColor(AppSettings.mutedTextColor()).width('100%')
      Text('• Demo 模式下：扫码结果直接弹窗展示，真机可接入系统相机扫码 API').fontSize(12).fontColor(AppSettings.mutedTextColor()).width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppSettings.cardColor())
    .borderRadius(14)
  }

  // ─── 操作 ─────────────────────────────────────────────────

  shareCard() {
    const text =
      `我是 ${this.userName}，快来加我 HarmonyChat 好友！\n账号：${this.account}\n📱 下载：https://harmonyos.com/harmony-chat`
    JhDialog.show({
      title: '📤 分享名片',
      message: text,
      leftText: '关闭',
      rightText: '复制内容',
      onConfirm: () => {
        JhProgressHUD.showSuccess('名片信息已复制，可粘贴到任意应用')
      }
    })
  }

  openScanner(type: string): void {
    // 真机实现：调用 scanCore.scanBarcode() 或 @kit.ScanKit
    // Demo：直接模拟扫描结果
    if (type === 'qr') {
      JhDialog.show({
        title: '📷 扫描结果（Demo 模拟）',
        message: '识别到用户名片：\n用户名：张三\n账号：138****8888\n\n（真机接入 ScanKit 后可真实扫描）',
        leftText: '取消',
        rightText: '添加好友',
        onConfirm: () => {
          JhProgressHUD.showSuccess('已发送好友申请（Demo 模拟）')
          router.pushUrl({ url: 'pages/two/pages/WxAddFriendPage' })
        }
      })
    } else {
      JhDialog.show({
        title: '💳 名片识别（Demo 模拟）',
        message: '识别到名片：\n姓名：李四  |  电话：139****9999\n\n（真机接入 ScanKit 后可真实识别）',
        leftText: '取消',
        rightText: '添加联系人',
        onConfirm: () => {
          JhProgressHUD.showSuccess('联系人已保存（Demo 模拟）')
        }
      })
    }
  }
}

