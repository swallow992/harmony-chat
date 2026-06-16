///  WxUserInfoPage.ets
///
///  Created by iotjin on 2025/01/15.
///  description:  用户信息

import { router } from '@kit.ArkUI'
import { BaseNavigation, JhProgressHUD, JhSetCell, KColors } from 'JhCommon'
import { WxContactsModel } from '../models/WxContactsModel';
import { AppSettings } from '../../../common/AppSettings';
import { CurrentUser } from '../../../common/CurrentUser';
import { RelayService } from '../../../common/RelayService';
import { ContactMetaStore } from '../../../common/ContactMetaStore';

const _cellH = 55.0;
const _rowSpace = 6.0;

@Entry
@Preview
@Component
struct WxUserInfoPage {
  jumpParams = (router.getParams() as Record<string, string>)['data']
  @State model: WxContactsModel = new WxContactsModel()

  aboutToAppear() {
    console.error('jumpParams', JSON.stringify(this.jumpParams))
    console.error('用户名称：', JSON.stringify(this.jumpParams['name']))

    this.model = ContactMetaStore.apply(this.jumpParams as WxContactsModel)
  }

  onPageShow() {
    this.model = ContactMetaStore.apply(this.jumpParams as WxContactsModel)
  }

  build() {
    Column() {
      BaseNavigation({
        title: '用户信息',
        bgColor: Color.Transparent,
        rightImgPath: $rawfile("images/ic_more_black.png"),
        rightItemCallBack: () => {
          router.pushUrl({ url: 'pages/two/pages/WxInfoSetPage', params: { data: this.jumpParams } })
        },
      })
      List() {
        this.header()
        this.body()
      }
      .layoutWeight(1)
      .edgeEffect(EdgeEffect.Spring, {
        alwaysEnabled: true
      })
    }
    .backgroundColor(AppSettings.pageBgColor())
  }

  @Builder
  body() {
    Blank().height(0.5).width('100%').backgroundColor(AppSettings.lineColor())
    JhSetCell({
      cellHeight: _cellH,
      title: '备注和标签',
      text: this.model.label,
      textAlign: TextAlign.Start,
      clickCallBack: (): void => this.clickCell('备注和标签'),
    })
    JhSetCell({
      cellHeight: _cellH,
      title: '联系人权限',
      text: this.model.isBlocked ? '已加入黑名单' : '',
      textAlign: TextAlign.Start,
      hiddenLine: true,
      clickCallBack: (): void => this.clickCell('联系人权限'),
    })
    Blank().height(_rowSpace)
    JhSetCell({
      cellHeight: _cellH + 20,
      title: '动态圈',
      clickCallBack: (): void => this.clickCell('动态圈'),
    })
    JhSetCell({
      cellHeight: _cellH,
      title: '更多信息',
      hiddenLine: true,
      clickCallBack: (): void => this.clickCell('更多信息'),
    })
    Blank().height(_rowSpace)
    Row() {
      Text('发消息').fontSize(17).fontWeight(FontWeight.Bold).fontColor(Color.White)
    }
    .width('100%')
    .height(_cellH)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(AppSettings.accentColor())
    .onClick(() => this.clickCell('发消息'))

    Blank().height(0.5).width('100%').backgroundColor(AppSettings.lineColor())
    Row() {
      Text('音视频通话').fontSize(17).fontWeight(FontWeight.Bold).fontColor(AppSettings.accentColor())
    }
    .width('100%')
    .height(_cellH)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(AppSettings.cardColor())
    .onClick(() => this.clickCell('音视频通话'))
  }

  @Builder
  header() {
    Row() {
      this.avatar()

      Column() {
        Row() {
          Text(this.model.name)
            .fontWeight(FontWeight.Bold)
            .fontSize(20)
          Blank().width(5)
          Text() {
            SymbolSpan($r('sys.symbol.person'))
              .fontWeight(FontWeight.Bold)
              .fontSize(20)
              .fontColor([this.model.sex == '0' ? '#2196F3' : '#FF5252'])
          }
        }

        Blank().height(3)
        Text('昵称：' + (this.model.namePinyin || this.model.name || '')).fontSize(16).fontColor(Color.Gray)
        Blank().height(3)
        Text('手机号：' + this.model.phone).fontSize(16).fontColor(Color.Gray)
        Blank().height(3)
        Text('地区：' + this.model.region).fontSize(16).fontColor(Color.Gray)
      }
      .justifyContent(FlexAlign.Start)
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(70)

      if (this.model.isStar) {
        Text() {
          SymbolSpan($r('sys.symbol.star_fill'))
            .fontWeight(FontWeight.Bold)
            .fontSize(20)
            .fontColor([Color.Yellow])
        }
        .layoutWeight(15)
      }
    }
    .alignItems(VerticalAlign.Top)
    .width('100%')
    .padding({ top: 10, bottom: 20 })
    .backgroundColor(AppSettings.cardColor())
  }

  clickCell(text: string) {
    if (text === '发消息') {
      const selfId = CurrentUser.id(CurrentUser.get())
      router.pushUrl({
        url: 'pages/chat/ChatPage',
        params: {
          title: this.model.name || '聊天',
          peerId: this.model.userId || this.model.phone || '',
          roomId: RelayService.makeRoomId(selfId, this.model.userId || this.model.phone || ''),
          avatarUrl: this.model.avatarUrl || ''
        }
      })
    } else if (text === '音视频通话') {
      JhProgressHUD.showLoadingText('正在发起音视频通话...')
      setTimeout(() => {
        JhProgressHUD.showText('对方暂未接听')
      }, 800)
    } else if (text === '动态圈') {
      router.pushUrl({ url: 'pages/three/pages/WxFriendsCirclePage' })
    } else {
      router.pushUrl({ url: 'pages/feature/FeaturePage', params: { title: text } })
    }
  }

  @Builder
  avatar() {
    if (this.model.avatarUrl && this.model.avatarUrl !== '') {
      if (this.model.avatarUrl.startsWith('images/')) {
        Image($rawfile(this.model.avatarUrl))
          .width(66)
          .height(66)
          .margin({ left: 20, top: 3, right: 15 })
          .borderRadius(16)
          .objectFit(ImageFit.Cover)
      } else {
        Image(this.model.avatarUrl)
          .width(66)
          .height(66)
          .margin({ left: 20, top: 3, right: 15 })
          .borderRadius(16)
          .objectFit(ImageFit.Cover)
      }
    } else {
      Text((this.model.name || '用').substring(0, 1))
        .fontColor(Color.White)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)
        .width(66)
        .height(66)
        .margin({ left: 20, top: 3, right: 15 })
        .borderRadius(16)
        .backgroundColor(this.model.color || AppSettings.accentColor())
    }
  }
}
