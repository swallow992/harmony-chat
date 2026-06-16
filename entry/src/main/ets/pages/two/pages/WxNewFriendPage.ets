///  WxAddFriendPage.ets
///
///  Created by iotjin on 2025/01/14.
///  description:  新联系人

import { router } from '@kit.ArkUI'
import { BaseNavigation, JhProgressHUD } from 'JhCommon'
import { WxNewFriendModel } from '../models/WxNewFriendModel'
import { WxNewFriendCell } from '../widgets/WxNewFriendCell'
import { AppSettings } from '../../../common/AppSettings'
import { CurrentUser } from '../../../common/CurrentUser'
import { RelayFriendRequest, RelayService } from '../../../common/RelayService'


@Entry
@Preview
@Component
struct WxNewFriendPage {
  @State dataArr: WxNewFriendModel[] = []
  private selfId: string = ''
  private pollTimer: number = -1

  aboutToAppear() {
    this.syncRequests()
    this.pollTimer = setInterval(() => {
      this.syncRequests()
    }, 6000)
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
        title: AppSettings.t('newContacts'),
        bgColor: Color.Transparent,
        rate: 28,
        rightText: '添加联系人',
        rightItemCallBack: () => {
          router.pushUrl({ url: 'pages/two/pages/WxAddFriendPage' })
        },
      })
      this.body()
    }
    .backgroundColor(AppSettings.pageBgColor())
  }

  @Builder
  body() {
    List() {
      this.header()
      if (this.dataArr.length === 0) {
        ListItem() {
          Text('暂无好友请求')
            .width('100%')
            .padding({ top: 40 })
            .textAlign(TextAlign.Center)
            .fontSize(15)
            .fontColor(AppSettings.mutedTextColor())
        }
      } else {
        ForEach(this.dataArr, (item: WxNewFriendModel, index: number) => {
          ListItem() {
            WxNewFriendCell({
              model: item,
              onClickCell: () => {
                this.clickCell(item)
              },
              onClickBtn: () => {
                this.acceptFriend(index)
              },
            })
          }
        })
      }
    }
    .layoutWeight(1)
    .edgeEffect(EdgeEffect.Spring, {
      alwaysEnabled: true
    })
    .divider({
      strokeWidth: 0.5,
      startMargin: 0,
      endMargin: 0,
      color: AppSettings.lineColor()
    })
  }

  @Builder
  header() {
    Column() {
      Search({ value: '', placeholder: AppSettings.t('searchAccount') })
        .borderRadius(10)
        .margin(10)
        .backgroundColor(AppSettings.cardColor())
        .onSubmit((value: string) => {
          router.pushUrl({ url: 'pages/feature/FeaturePage', params: { title: '添加联系人' } })
        })
        .onChange((value: string) => {
          console.log('搜索框 onChange 文字：', JSON.stringify(value))
        })
    }
  }

  async acceptFriend(index: number): Promise<void> {
    if (!this.dataArr[index].canAccept) {
      JhProgressHUD.showText('请求已发送，等待对方接受')
      return
    }
    const ok = await RelayService.acceptFriendRequest(this.dataArr[index].requestId || 0, this.selfId)
    if (!ok) {
      JhProgressHUD.showError('接受失败，请检查中转服务')
      return
    }
    const newData = this.dataArr.slice()
    newData[index].isAdd = true
    newData[index].canAccept = false
    this.dataArr = newData
    JhProgressHUD.showSuccess('已添加到联系人')
    this.syncRequests()
  }

  clickCell(model: WxNewFriendModel) {
    if (model.isAdd) {
      router.pushUrl({
        url: 'pages/chat/ChatPage',
        params: {
          title: model.title,
          peerId: model.userId,
          roomId: RelayService.makeRoomId(this.selfId, model.userId || ''),
          avatarUrl: model.avatarUrl
        }
      })
    }
  }

  async syncRequests(): Promise<void> {
    const self = await CurrentUser.registerOnline()
    this.selfId = self.id
    const requests = await RelayService.fetchFriendRequests(this.selfId, 'pending')
    const list: WxNewFriendModel[] = []
    for (let i = 0; i < requests.length; i++) {
      list.push(this.requestToModel(requests[i]))
    }
    this.dataArr = list
  }

  requestToModel(request: RelayFriendRequest): WxNewFriendModel {
    const model = new WxNewFriendModel()
    model.requestId = request.id
    if (request.fromId === this.selfId) {
      model.userId = request.toId
      model.title = request.toName
      model.subtitle = '请求已发送，等待对方接受'
      model.isAdd = true
      model.canAccept = false
    } else {
      model.userId = request.fromId
      model.title = request.fromName
      model.subtitle = '请求添加你为联系人'
      model.avatarUrl = request.fromAvatarUrl
      model.isAdd = false
      model.canAccept = true
    }
    return model
  }
}
