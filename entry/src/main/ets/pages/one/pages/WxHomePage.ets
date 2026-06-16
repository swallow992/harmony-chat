///  WxHomePage.ets
///
///  Created by iotjin on 2024/11/07.
///  description: 消息首页

import { promptAction, router } from '@kit.ArkUI'
import { BaseNavigation, JhProgressHUD, KColors } from 'JhCommon'
import { WxHomeModel } from '../models/WxHomeModel'
import { WxHomeCell } from '../widgets/WxHomeCell'
import { ChatSessionModel, ChatStore } from '../../../common/ChatStore'
import { AppSettings } from '../../../common/AppSettings'
import { CurrentUser } from '../../../common/CurrentUser'
import { RelayService, RelaySession } from '../../../common/RelayService'


@Entry
@Preview
@Component
export struct WxHomePage {
  @State dataArr: WxHomeModel[] = []
  scroller: ListScroller = new ListScroller()
  private selfId: string = ''
  private pollTimer: number = -1

  aboutToAppear() {
    const user = CurrentUser.get()
    this.selfId = CurrentUser.id(user)
    this.dataArr = this.applyCachedSessions([])
    this.syncSessions()
    this.pollTimer = setInterval(() => {
      this.syncSessions()
    }, 5000)
  }

  aboutToDisappear() {
    if (this.pollTimer >= 0) {
      clearInterval(this.pollTimer)
      this.pollTimer = -1
    }
  }

  build() {
    Column() {
      BaseNavigation({
        title: AppSettings.t('messages'),
        leftItem: {},
        rightImgPath: $rawfile("images/ic_nav_add.png"),
        rightItemCallBack: () => {
          console.log('点击了右侧图标')
          this.onClickRightItem()
        },
      })
      this.body()
    }
    .backgroundColor(AppSettings.softBgColor())
  }

  @Builder
  body() {
    List({ scroller: this.scroller }) {
      if (this.dataArr.length === 0) {
        ListItem() {
          Column() {
            Text(AppSettings.t('emptyMessages'))
              .fontSize(16)
              .fontColor(AppSettings.mutedTextColor())
              .margin({ top: 80 })
            Button('添加联系人')
              .height(38)
              .margin({ top: 16 })
              .backgroundColor(AppSettings.accentColor())
              .onClick(() => {
                router.pushUrl({ url: 'pages/two/pages/WxAddFriendPage' })
              })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
        }
      } else {
        ForEach(this.dataArr, (item: WxHomeModel, index: number) => {
          ListItem() {
            WxHomeCell({
              model: item,
              onClickCell: () => {
                this.clickCell(item)
              },
            })
          }
          .swipeAction({
            end: {
              builder: () => {
                this.itemSwipeEnd(item.type, index)
              },
              actionAreaDistance: 0, // 设置组件长距离滑动删除距离阈值。 默认56
              onAction: () => {
                animateTo({ duration: 1000 }, () => {
                })
              },
            },
          })
        })
      }
    }
    .layoutWeight(1)
    .edgeEffect(EdgeEffect.Spring, {
      alwaysEnabled: true
    })
    .divider({
      strokeWidth: 0.5,
      startMargin: 70,
      endMargin: 0,
      color: AppSettings.lineColor()
    })
  }

  @Builder
  itemSwipeEnd(type: string, index: number) {
    if (type == '0') {
      Row()
    }
    if (type == '1') {
      Row() {
        Text('删除')
          .fontSize(14)
          .fontWeight(400)
          .fontColor(Color.White)
      }
      .width('25%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor(Color.Red)
      .onClick(() => {
        this.deleteConversation(index)
        this.scroller.closeAllSwipeActions()
      })
    }
    if (type == '2') {
      Row() {
        Row() {
          Text('标为待办')
            .fontSize(14)
            .fontColor(Color.White)
        }
        .width('50%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#74736D')
        .onClick(() => {
          this.markTodo(index)
          this.scroller.closeAllSwipeActions()
        })

        Row() {
          Text('删除')
            .fontSize(14)
            .fontWeight(400)
            .fontColor(Color.White)
        }
        .width('50%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor(Color.Red)
        .onClick(() => {
          this.deleteConversation(index)
          this.scroller.closeAllSwipeActions()
        })
      }
      .width('50%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor(Color.Red)
      .onClick(() => {
        this.deleteConversation(index)
        this.scroller.closeAllSwipeActions()
      })
    }
    if (type == '3') {
      Row() {
        Row() {
          Text('取消订阅')
            .fontSize(14)
            .fontColor(Color.White)
        }
        .width('50%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#74736D')
        .onClick(() => {
          this.deleteConversation(index)
          this.scroller.closeAllSwipeActions()
        })

        Row() {
          Text('删除')
            .fontSize(14)
            .fontWeight(400)
            .fontColor(Color.White)
        }
        .width('50%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor(Color.Red)
        .onClick(() => {
          this.deleteConversation(index)
          this.scroller.closeAllSwipeActions()
        })
      }
      .width('50%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor(Color.Red)
      .onClick(() => {
        this.deleteConversation(index)
        this.scroller.closeAllSwipeActions()
      })
    }
  }

  deleteConversation(index: number) {
    const newData = this.dataArr.slice()
    ChatStore.removeSession(newData[index].roomId || newData[index].title || '')
    newData.splice(index, 1)
    this.dataArr = newData
    JhProgressHUD.showToast('已删除')
  }

  markTodo(index: number) {
    const newData = this.dataArr.slice()
    newData[index].isNew = true
    this.dataArr = newData
    const item = newData[index]
    ChatStore.upsertSession(item.title || '', item.subtitle || '', item.time || '', true, item.img || '',
      item.roomId || item.title || '', item.peerId || '', item.avatarUrl || '')
    JhProgressHUD.showToast('已标为待办')
  }

  markRead(roomId: string) {
    const index = this.dataArr.findIndex((item: WxHomeModel) => (item.roomId || item.title) === roomId)
    if (index < 0) {
      return
    }
    const newData = this.dataArr.slice()
    newData[index].isNew = false
    this.dataArr = newData
    const item = newData[index]
    ChatStore.upsertSession(item.title || '', item.subtitle || '', item.time || '', false, item.img || '',
      item.roomId || item.title || '', item.peerId || '', item.avatarUrl || '')
  }

  /* openCustomDialog API12+

    创建并弹出dialogContent对应的自定义弹窗，使用Promise异步回调。

    https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/js-apis-arkui-uicontext-V5#opencustomdialog12
   */

  /* promptAction.openCustomDialog API11+

    打开自定义弹窗

   https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/js-apis-promptaction-V5#promptactionopencustomdialog11
   */

  private customDialogId: number = 0

  onClickRightItem() {
    promptAction.openCustomDialog({
      builder: () => {
        this.customDialogComponent()
      },
      width: '160vp',
      height: this.popData.length * 50 + 6,
      offset: { dx: -10, dy: 56 },
      alignment: DialogAlignment.TopEnd,
      // backgroundColor: '#2D2D2D',
      backgroundColor: Color.Transparent,
      cornerRadius: 5,
    }).then((dialogId: number) => {
      this.customDialogId = dialogId
    })
  }

  @Builder
  customDialogComponent() {
    Column() {
      Row() {
        Image($rawfile('images/popMenus/ic_menu_up_arrow.png')).height(6)
        Blank().width(10)
      }
      .width('100%')
      .justifyContent(FlexAlign.End)

      List() {
        ForEach(this.popData, (item: ESObject, index: number) => {
          ListItem() {
            Row() {
              Blank().width(15)
              Image(item['icon']).width(22)
              Blank().width(15)
              Text(item['text'])
                .fontColor(Color.White)
                .fontSize(16)
            }
            .width('100%')
            .height(50)
            .alignItems(VerticalAlign.Center)
          }
          .onClick(() => {
            promptAction.closeCustomDialog(this.customDialogId)
            this.clickPopCell(item['text'])
          })
        })
      }
      .enableScrollInteraction(false)
      .layoutWeight(1)
      .divider({
        strokeWidth: 1,
        startMargin: 50,
        endMargin: 0,
        color: '#E6E6E6',
      })
      .backgroundColor('#2D2D2D')
      .borderRadius(5)
    }
  }

  clickCell(item: WxHomeModel) {
    console.log('点击cell', JSON.stringify(item))
    this.markRead(item.roomId || item.title || '')
    router.pushUrl({
      url: 'pages/chat/ChatPage',
      params: {
        title: item.title,
        roomId: item.roomId,
        peerId: item.peerId,
        avatarUrl: item.avatarUrl
      }
    })
  }

  clickPopCell(text: string) {
    console.log('点击', JSON.stringify(text))
    if (text == '添加联系人') {
      router.pushUrl({ url: 'pages/two/pages/WxAddFriendPage' })
    } else if (text == '新建群聊') {
      router.pushUrl({ url: 'pages/two/pages/WxGroupChatPage' })
    } else if (text == '工具中心') {
      router.pushUrl({ url: 'pages/four/pages/WxPayPage' })
    } else if (text == '扫码') {
      router.pushUrl({ url: 'pages/feature/FeaturePage', params: { title: '扫码' } })
    } else {
      JhProgressHUD.showText(`${text}功能已触发`)
    }
  }

  applyCachedSessions(source: WxHomeModel[]): WxHomeModel[] {
    const dataArr = source.slice()
    const sessions = ChatStore.getSessions()
    for (let i = sessions.length - 1; i >= 0; i--) {
      const session: ChatSessionModel = sessions[i]
      const index = dataArr.findIndex((item: WxHomeModel) => item.title === session.title)
      if (index >= 0) {
        dataArr[index].subtitle = session.subtitle
        dataArr[index].time = session.time
        dataArr[index].isNew = session.isNew
      } else {
        dataArr.unshift({
          'title': session.title,
          'subtitle': session.subtitle,
          'img': session.img,
          'avatarUrl': session.avatarUrl,
          'roomId': session.roomId || session.title,
          'peerId': session.peerId,
          'time': session.time,
          'isNew': session.isNew,
          'type': '2',
        })
      }
    }
    return dataArr
  }

  getData() {
    let dataArr: WxHomeModel[] = [];
    return dataArr;
  }

  async syncSessions(): Promise<void> {
    const self = await CurrentUser.registerOnline()
    this.selfId = self.id
    const sessions = await RelayService.fetchSessions(this.selfId)
    if (sessions.length === 0) {
      this.dataArr = this.applyCachedSessions([])
      return
    }
    const dataArr: WxHomeModel[] = []
    for (let i = 0; i < sessions.length; i++) {
      dataArr.push(this.sessionToHomeModel(sessions[i]))
    }
    this.dataArr = dataArr
  }

  sessionToHomeModel(session: RelaySession): WxHomeModel {
    const model = new WxHomeModel()
    model.title = session.peerName || session.peerId
    model.subtitle = session.subtitle
    model.time = session.time
    model.roomId = session.room
    model.peerId = session.peerId
    model.avatarUrl = session.peerAvatarUrl
    model.img = 'images/picture/touxiang.jpeg'
    model.isNew = false
    model.type = '2'
    return model
  }

  popData: ESObject = [
    {
      'text': '新建群聊',
      'icon': $rawfile('images/popMenus/ic_chat.png'),
    },
    {
      'text': '添加联系人',
      'icon': $rawfile('images/popMenus/ic_add.png'),
    },
    {
      'text': '扫码',
      'icon': $rawfile('images/popMenus/ic_scan.png'),
    },
    {
      'text': '工具中心',
      'icon': $rawfile('images/popMenus/ic_pay.png'),
    },
  ];
}
