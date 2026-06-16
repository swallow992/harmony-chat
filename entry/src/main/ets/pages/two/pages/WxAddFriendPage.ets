///  WxAddFriendPage.ets
///
///  Created by iotjin on 2025/01/14.
///  description:  添加联系人

import { router } from '@kit.ArkUI'
import { BaseNavigation, JhProgressHUD } from 'JhCommon'
import { WxAddFriendModel } from '../models/WxAddFriendModel'
import { WxAddFriendCell } from '../widgets/WxAddFriendCell'
import { AppSettings } from '../../../common/AppSettings'
import { CurrentUser } from '../../../common/CurrentUser'
import { RelayService, RelayUser } from '../../../common/RelayService'


@Entry
@Preview
@Component
struct WxAddFriendPage {
  @State dataArr: WxAddFriendModel[] = []
  @State selfAccount: string = ''
  @State relayAvailable: boolean = true
  @State onlineOnly: boolean = false
  private selfUser: RelayUser = new RelayUser()
  private friendIds: string[] = []

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>
    if (params && params['onlineOnly'] === '1') {
      this.onlineOnly = true
    } else {
      this.onlineOnly = false
    }
    this.syncUsers('')
  }

  build() {
    Column() {
      BaseNavigation({ title: this.onlineOnly ? '在线用户' : '添加联系人', bgColor: Color.Transparent })
      Scroll() {
        Column() {
          this.header()
          this.body()
        }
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
    List() {
      if (this.dataArr.length === 0) {
        ListItem() {
          Text(this.emptyText())
            .width('100%')
            .padding({ top: 50, left: 20, right: 20 })
            .textAlign(TextAlign.Center)
            .fontSize(15)
            .fontColor(AppSettings.mutedTextColor())
        }
      } else {
        ForEach(this.dataArr, (item: WxAddFriendModel, index: number) => {
          ListItem() {
            WxAddFriendCell({
              model: item,
              onClickCell: () => {
                this.clickCell(item)
              },
            })
          }
        })
      }
    }
    .layoutWeight(1)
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
          this.syncUsers(value)
        })
        .onChange((value: string) => {
          if (value.trim() === '') {
            this.syncUsers('')
          }
        })
      Row() {
        Text(`我的账号：${this.selfAccount}`)
          .fontSize(14)
          .fontColor(AppSettings.mutedTextColor())
        Blank().width(10)
      }
      .height(60)
      .justifyContent(FlexAlign.Center)
    }
  }

  async clickCell(item: WxAddFriendModel): Promise<void> {
    if (item.isFriend) {
      JhProgressHUD.showText('已经是联系人')
      return
    }
    const target = new RelayUser()
    target.id = item.userId || ''
    target.name = item.title || ''
    target.avatarUrl = item.avatarUrl || ''
    const request = await RelayService.sendFriendRequest(this.selfUser, target)
    if (request) {
      JhProgressHUD.showSuccess(request.status === 'accepted' ? '已经是联系人' : '好友请求已发送')
      this.syncUsers('')
    } else {
      JhProgressHUD.showError('发送失败，请先检查中转服务地址')
    }
  }

  async syncUsers(keyword: string): Promise<void> {
    this.relayAvailable = await RelayService.health()
    if (!this.relayAvailable) {
      this.dataArr = []
      this.selfAccount = CurrentUser.id(CurrentUser.get())
      return
    }
    this.selfUser = await CurrentUser.registerOnline()
    this.selfAccount = this.selfUser.id
    const friends = await RelayService.fetchFriends(this.selfUser.id)
    this.friendIds = []
    for (let i = 0; i < friends.length; i++) {
      this.friendIds.push(friends[i].id)
    }
    const users = await RelayService.fetchUsers(this.selfUser.id, keyword.trim(), this.onlineOnly)
    const list: WxAddFriendModel[] = []
    for (let i = 0; i < users.length; i++) {
      list.push(this.userToModel(users[i]))
    }
    this.dataArr = list
  }

  userToModel(user: RelayUser): WxAddFriendModel {
    const model = new WxAddFriendModel()
    model.userId = user.id
    model.title = user.name || user.id
    const status = user.online ? '在线' : '离线'
    const intro = user.signature || user.phone || user.id
    model.subtitle = `${status} · ${intro}`
    model.avatarUrl = user.avatarUrl
    model.isFriend = this.friendIds.indexOf(user.id) >= 0
    return model
  }

  emptyText(): string {
    if (!this.relayAvailable) {
      return '中转服务连接失败，请检查设置中的服务地址、VPN/网络和电脑防火墙'
    }
    if (this.onlineOnly) {
      return '暂无在线用户，请确认另一个项目已登录、未退出，并连接同一个中转服务'
    }
    return '暂无可添加用户，请确认另一个项目已注册并连接同一个中转服务'
  }
}
