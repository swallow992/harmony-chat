///  WxGroupChatPage.ets
///
///  description:  群聊

import { router } from '@kit.ArkUI'
import { BaseNavigation, JhDialog, JhProgressHUD } from 'JhCommon'
import { AppSettings } from '../../../common/AppSettings';
// AppSettings.isPro / maxGroups 已在此文件中使用
import { ChatStore } from '../../../common/ChatStore';
import { CurrentUser } from '../../../common/CurrentUser';
import { RelayGroup, RelayService, RelayUser } from '../../../common/RelayService';

@Entry
@Preview
@Component
struct WxGroupChatPage {
  @State groups: RelayGroup[] = []
  @State keyword: string = ''
  @State isLoading: boolean = false
  private selfUser: RelayUser = new RelayUser()
  private pollTimer: number = -1

  aboutToAppear() {
    this.loadGroups()
    this.pollTimer = setInterval(() => {
      this.loadGroups()
    }, 8000)
  }

  aboutToDisappear() {
    if (this.pollTimer >= 0) {
      clearInterval(this.pollTimer)
      this.pollTimer = -1
    }
  }

  build() {
    Column() {
      BaseNavigation({ title: AppSettings.isEnglish() ? 'Groups' : '群聊', bgColor: Color.Transparent })
      this.header()
      this.body()
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppSettings.pageBgColor())
  }

  @Builder
  header() {
    Column({ space: 10 }) {
      Search({ value: this.keyword, placeholder: AppSettings.isEnglish() ? 'Search or enter group name' : '搜索或输入群名称' })
        .height('42vp')
        .borderRadius('8vp')
        .backgroundColor(AppSettings.cardColor())
        .onChange((value: string) => {
          this.keyword = value
          this.loadGroups()
        })
        .onSubmit(() => {
          this.createOrJoinGroup()
        })
      Button(AppSettings.isEnglish() ? 'Create / Join' : '创建 / 加入群聊')
        .width('100%')
        .height('40vp')
        .fontSize('15fp')
        .backgroundColor(AppSettings.accentColor())
        .enabled(this.keyword.trim().length > 0)
        .opacity(this.keyword.trim().length > 0 ? 1 : 0.45)
        .onClick(() => {
          this.createOrJoinGroup()
        })
    }
    .padding({ left: '12vp', right: '12vp', top: '10vp', bottom: '10vp' })
  }

  @Builder
  body() {
    List() {
      if (this.isLoading) {
        ListItem() {
          Text(AppSettings.isEnglish() ? 'Loading groups...' : '正在加载群聊...')
            .width('100%')
            .padding({ top: 30, bottom: 20 })
            .textAlign(TextAlign.Center)
            .fontSize(14)
            .fontColor(AppSettings.mutedTextColor())
        }
      }
      if (!this.isLoading && this.groups.length === 0) {
        ListItem() {
          Text(AppSettings.isEnglish() ? 'No groups yet' : '暂无群聊，输入名称创建一个')
            .width('100%')
            .padding({ top: 60 })
            .textAlign(TextAlign.Center)
            .fontSize(16)
            .fontColor(AppSettings.mutedTextColor())
        }
      } else {
        ForEach(this.groups, (item: RelayGroup) => {
          ListItem() {
            this.groupRow(item)
          }
        }, (item: RelayGroup) => item.id)
      }
    }
    .layoutWeight(1)
    .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
  }

  @Builder
  groupRow(item: RelayGroup) {
    Row() {
      this.avatar(item)
      Column() {
        Text(item.name || item.id)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppSettings.textColor())
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(`${item.memberCount}人 · ${item.joined ? '已加入' : '点击加入'}`)
          .fontSize(13)
          .fontColor(AppSettings.mutedTextColor())
          .margin({ top: 5 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Column({ space: 6 }) {
        Button(item.joined ? '进入' : '加入')
          .width('64vp')
          .height('34vp')
          .fontSize('14fp')
          .fontColor(Color.White)
          .backgroundColor(item.joined ? AppSettings.accentColor() : '#64748B')
          .onClick(() => {
            this.joinAndOpen(item)
          })
        if (item.joined) {
          Button('📊 榜')
            .width('64vp')
            .height('26vp')
            .fontSize('12fp')
            .fontColor(AppSettings.accentColor())
            .backgroundColor(AppSettings.softBgColor())
            .onClick(() => {
              this.showLeaderboard(item)
            })
        }
      }
    }
    .width('100%')
    .padding({ left: '14vp', right: '12vp', top: '12vp', bottom: '12vp' })
    .backgroundColor(AppSettings.cardColor())
    .onClick(() => {
      this.joinAndOpen(item)
    })
  }

  @Builder
  avatar(item: RelayGroup) {
    if (item.avatarUrl && item.avatarUrl !== '') {
      if (item.avatarUrl.startsWith('images/')) {
        Image($rawfile(item.avatarUrl))
          .width('48vp')
          .height('48vp')
          .borderRadius('12vp')
          .objectFit(ImageFit.Cover)
          .margin({ right: '12vp' })
      } else {
        Image(item.avatarUrl)
          .width('48vp')
          .height('48vp')
          .borderRadius('12vp')
          .objectFit(ImageFit.Cover)
          .margin({ right: '12vp' })
      }
    } else {
      Row() {
        Text((item.name || 'G').substring(0, 1))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .width('48vp')
      .height('48vp')
      .borderRadius('12vp')
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .backgroundColor(AppSettings.accentColor())
      .margin({ right: '12vp' })
    }
  }

  async loadGroups(): Promise<void> {
    this.isLoading = true
    this.selfUser = await CurrentUser.registerOnline()
    this.groups = await RelayService.fetchGroups(this.selfUser.id, this.keyword.trim(), 'all')
    this.isLoading = false
  }

  joinedCount(): number {
    return this.groups.filter((g: RelayGroup) => g.joined).length
  }

  checkGroupLimit(): boolean {
    if (AppSettings.isPro()) {
      return true
    }
    const limit = AppSettings.maxGroups()
    if (this.joinedCount() >= limit) {
      JhProgressHUD.showText(`免费版最多加入 ${limit} 个群聊，开通 Pro 可无限加群`)
      setTimeout(() => {
        router.pushUrl({ url: 'pages/four/pages/VipPage' })
      }, 1200)
      return false
    }
    return true
  }

  async createOrJoinGroup(): Promise<void> {
    const name = this.keyword.trim()
    if (name.length === 0) {
      return
    }
    if (!this.checkGroupLimit()) {
      return
    }
    this.selfUser = await CurrentUser.registerOnline()
    const group = await RelayService.createGroup(name, this.selfUser)
    if (!group) {
      JhProgressHUD.showError('中转服务不可用，无法创建群聊')
      return
    }
    this.keyword = ''
    await this.loadGroups()
    this.openGroup(group)
  }

  async joinAndOpen(group: RelayGroup): Promise<void> {
    this.selfUser = await CurrentUser.registerOnline()
    let target = group
    if (!group.joined) {
      if (!this.checkGroupLimit()) {
        return
      }
      const joined = await RelayService.joinGroup(group.id, this.selfUser)
      if (!joined) {
        JhProgressHUD.showError('加入群聊失败')
        return
      }
      target = joined
      await this.loadGroups()
    }
    this.openGroup(target)
  }

  openGroup(group: RelayGroup): void {
    const roomId = RelayService.makeGroupRoomId(group.id)
    ChatStore.upsertSession(group.name || group.id, `${group.memberCount}人`, group.time || this.currentTime(), false,
      group.avatarUrl || 'images/picture/touxiang_2.jpeg', roomId, group.id, group.avatarUrl)
    router.pushUrl({
      url: 'pages/chat/ChatPage',
      params: {
        title: group.name || group.id,
        roomId,
        peerId: group.id,
        avatarUrl: group.avatarUrl
      }
    })
  }

  showLeaderboard(group: RelayGroup): void {
    const roomId = RelayService.makeGroupRoomId(group.id)
    const messages = ChatStore.getMessages(roomId)
    // 按发言者统计发言数
    const countMap: Map<string, number> = new Map()
    for (const msg of messages) {
      const sender = msg.sender || '未知'
      countMap.set(sender, (countMap.get(sender) ?? 0) + 1)
    }
    // 排序取 Top5
    const entries: Array<{ name: string; count: number }> = []
    countMap.forEach((count, name) => {
      entries.push({ name, count })
    })
    entries.sort((a, b) => b.count - a.count)
    const top = entries.slice(0, 5)

    if (top.length === 0) {
      JhProgressHUD.showText('本群暂无消息记录')
      return
    }

    const medals = ['🥇', '🥈', '🥉', '4️⃣', '5️⃣']
    const lines = top.map((e, i) => `${medals[i]}  ${e.name}  ·  ${e.count} 条消息`)
    const content = lines.join('\n')
    JhDialog.show({
      title: `🏆 ${group.name || group.id} · 活跃榜`,
      message: content,
      hiddenCancel: true,
      rightText: '关闭'
    })
  }

  currentTime(): string {
    const now = new Date()
    const hour = now.getHours().toString().padStart(2, '0')
    const minute = now.getMinutes().toString().padStart(2, '0')
    return `${hour}:${minute}`
  }
}
