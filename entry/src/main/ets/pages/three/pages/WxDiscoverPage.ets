///  WxDiscoverPage.ets
///
///  description: 动态

import { BaseNavigation, JhProgressHUD } from 'JhCommon'
import { router } from '@kit.ArkUI';
import { AppSettings } from '../../../common/AppSettings';

@Entry
@Preview
@Component
export struct WxDiscoverPage {
  build() {
    Column() {
      BaseNavigation({ title: AppSettings.t('activity'), bgColor: Color.Transparent, leftItem: {} })
      Scroll() {
        Column({ space: 10 }) {
          this.actionRow('📷', '扫一扫', '扫描二维码添加好友 · 展示我的名片', false)
          this.actionRow('A', '动态圈', '来自本机和局域网用户的真实动态', true)
          this.actionRow('S', '全局搜索', '搜索联系人、会话和动态内容', false)
          this.actionRow('N', '附近用户', '查看同一中转服务中的在线用户', false)
          this.actionRow('T', '工具中心', '联系人、群聊、动态和设置入口', false)
        }
        .padding({ left: 14, right: 14, top: 12, bottom: 20 })
      }
      .layoutWeight(1)
      .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
    }
    .backgroundColor(AppSettings.pageBgColor())
  }

  @Builder
  actionRow(icon: string, title: string, subtitle: string, primary: boolean) {
    Row() {
      Row() {
        Text(icon)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .width(44)
      .height(44)
      .borderRadius(12)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .backgroundColor(primary ? AppSettings.accentColor() : '#64748B')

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

      Text('›')
        .fontSize(24)
        .fontColor(AppSettings.mutedTextColor())
    }
    .width('100%')
    .padding({ left: 14, right: 12, top: 14, bottom: 14 })
    .backgroundColor(AppSettings.cardColor())
    .borderRadius(10)
    .onClick(() => {
      this.clickCell(title)
    })
  }

  clickCell(title: string) {
    if (title === '扫一扫') {
      router.pushUrl({ url: 'pages/four/pages/QRCodePage' })
    } else if (title === '动态圈') {
      router.pushUrl({ url: 'pages/three/pages/WxFriendsCirclePage' })
    } else if (title === '全局搜索') {
      router.pushUrl({ url: 'pages/feature/FeaturePage', params: { title: '全局搜索' } })
    } else if (title === '附近用户') {
      router.pushUrl({ url: 'pages/two/pages/WxAddFriendPage', params: { onlineOnly: '1' } })
    } else if (title === '工具中心') {
      router.pushUrl({ url: 'pages/four/pages/WxPayPage' })
    } else {
      JhProgressHUD.showText(`${title}功能已触发`)
    }
  }
}
