import { router } from '@kit.ArkUI';
import { BaseNavigation, JhProgressHUD, KColors } from 'JhCommon';
import { AppSettings } from '../../common/AppSettings';
import { ChatSessionModel, ChatStore } from '../../common/ChatStore';
import { CurrentUser } from '../../common/CurrentUser';
import { MomentStore } from '../../common/MomentStore';
import { RelayGroup, RelayMoment, RelayService, RelaySession, RelayUser } from '../../common/RelayService';
import { WxContactsModel } from '../two/models/WxContactsModel';

class FeatureItem {
  title: string = '';
  subtitle: string = '';
  action: string = '';
  roomId: string = '';
  peerId: string = '';
  userId: string = '';
  groupId: string = '';
  avatarUrl: string = '';
}

@Entry
@Preview
@Component
struct FeaturePage {
  @State title: string = '功能';
  @State keyword: string = '';
  @State items: FeatureItem[] = [];
  @State isLoading: boolean = false;

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>;
    if (params && params['title']) {
      this.title = params['title'];
    }
    this.reloadItems();
  }

  build() {
    Column() {
      BaseNavigation({ title: this.title, bgColor: Color.Transparent })
      if (this.showSearch()) {
        Search({ value: this.keyword, placeholder: '搜索' })
          .height(42)
          .borderRadius(6)
          .backgroundColor(Color.White)
          .margin({ left: 12, right: 12, top: 10, bottom: 8 })
          .onChange((value: string) => {
            this.keyword = value;
            if (this.title === '全局搜索') {
              this.reloadItems();
            }
          })
      }
      if (this.isLoading) {
        Text('正在搜索...')
          .width('100%')
          .fontSize(13)
          .fontColor(AppSettings.mutedTextColor())
          .textAlign(TextAlign.Center)
          .padding({ top: 6, bottom: 6 })
      }
      List() {
        if (!this.isLoading && this.filteredItems().length === 0) {
          ListItem() {
            Text('没有找到相关内容')
              .width('100%')
              .padding({ top: 60 })
              .fontSize(16)
              .fontColor(AppSettings.mutedTextColor())
              .textAlign(TextAlign.Center)
          }
        } else {
          ForEach(this.filteredItems(), (item: FeatureItem) => {
            ListItem() {
              if (item.action === 'vip') {
                // 升级引导条
                Row() {
                  Text('👑').fontSize(18).margin({ right: 10 })
                  Column() {
                    Text(item.title)
                      .fontSize(14)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#92400E')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text(item.subtitle)
                      .fontSize(12)
                      .fontColor('#B45309')
                      .margin({ top: 3 })
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                  Text('›').fontSize(20).fontColor('#D97706')
                }
                .height(62)
                .padding({ left: 16, right: 12 })
                .linearGradient({ angle: 135, colors: [['#FEF3C7', 0.0], ['#FDE68A', 1.0]] })
                .border({ width: 1, color: '#FCD34D' })
                .onClick(() => {
                  this.openItem(item);
                })
              } else {
                Row() {
                  Column() {
                    Text(item.title)
                      .fontSize(17)
                      .fontColor('#182431')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text(item.subtitle)
                      .fontSize(14)
                      .fontColor('#8A8A8A')
                      .margin({ top: 5 })
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                  .layoutWeight(1)
                  Image($rawfile('JhForm/ic_arrow_right.svg'))
                    .width(22)
                    .height(22)
                }
                .height(68)
                .padding({ left: 16, right: 12 })
                .backgroundColor(AppSettings.cardColor())
                .onClick(() => {
                  this.openItem(item);
                })
              }
            }
          }, (item: FeatureItem) => `${item.action}-${item.roomId}-${item.userId}-${item.groupId}-${item.title}`)
        }
      }
      .layoutWeight(1)
      .divider({ strokeWidth: 0.5, startMargin: 16, endMargin: 0, color: KColors.kLineColor })
      .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppSettings.pageBgColor())
  }

  showSearch(): boolean {
    return this.title === '全局搜索' || this.title === '添加联系人' || this.title === '手机联系人' ||
      this.title === '附近用户';
  }

  filteredItems(): FeatureItem[] {
    const keyword = this.keyword.trim();
    let result = keyword === ''
      ? this.items
      : this.items.filter((item: FeatureItem) => item.title.includes(keyword) || item.subtitle.includes(keyword));

    if (this.title === '全局搜索') {
      const limit = AppSettings.searchResultLimit();
      if (limit > 0 && result.length > limit) {
        result = result.slice(0, limit);
        // 末尾加一个升级引导条
        const tip = new FeatureItem();
        tip.title = `还有 ${this.items.length - limit} 条结果被隐藏`;
        tip.subtitle = '开通 Pro 会员查看全部搜索结果 →';
        tip.action = 'vip';
        result.push(tip);
      }
    }
    return result;
  }

  openItem(item: FeatureItem): void {
    if (item.action === 'vip') {
      router.pushUrl({ url: 'pages/four/pages/VipPage' });
      return;
    }
    if (item.action === 'chat' || item.action === 'session') {
      router.pushUrl({
        url: 'pages/chat/ChatPage',
        params: {
          title: item.title,
          roomId: item.roomId,
          peerId: item.peerId,
          avatarUrl: item.avatarUrl
        }
      });
    } else if (item.action === 'user') {
      router.pushUrl({ url: 'pages/two/pages/WxUserInfoPage', params: { data: this.itemToContact(item) } });
    } else if (item.action === 'group') {
      this.openGroup(item);
    } else if (item.action === 'friends' || item.action === 'moment') {
      router.pushUrl({ url: 'pages/three/pages/WxFriendsCirclePage' });
    } else if (item.action === 'addFriend') {
      router.pushUrl({
        url: 'pages/two/pages/WxAddFriendPage',
        params: { onlineOnly: this.title === '附近用户' || this.title === '附近联系人' ? '1' : '' }
      });
    } else if (item.action === 'groupList') {
      router.pushUrl({ url: 'pages/two/pages/WxGroupChatPage' });
    } else if (item.action === 'settings') {
      router.pushUrl({ url: 'pages/four/pages/SetPage' });
    } else if (item.action === 'profile') {
      router.pushUrl({ url: 'pages/four/pages/WxPersonInfoPage' });
    } else {
      JhProgressHUD.showSuccess(`${item.title}已完成`);
    }
  }

  async openGroup(item: FeatureItem): Promise<void> {
    const self = await CurrentUser.registerOnline();
    if (item.groupId !== '') {
      await RelayService.joinGroup(item.groupId, self);
    }
    router.pushUrl({
      url: 'pages/chat/ChatPage',
      params: {
        title: item.title,
        roomId: item.roomId || RelayService.makeGroupRoomId(item.groupId),
        peerId: item.groupId,
        avatarUrl: item.avatarUrl
      }
    });
  }

  itemToContact(item: FeatureItem): WxContactsModel {
    const model = new WxContactsModel();
    model.userId = item.userId;
    model.name = item.title;
    model.namePinyin = item.title;
    model.phone = item.subtitle;
    model.avatarUrl = item.avatarUrl;
    model.color = AppSettings.accentColor() as string;
    model.sex = '0';
    model.isStar = false;
    return model;
  }

  reloadItems(): void {
    if (this.title === '全局搜索') {
      this.loadGlobalItems();
      return;
    }
    this.items = this.createItems(this.title);
  }

  async loadGlobalItems(): Promise<void> {
    this.isLoading = true;
    const result: FeatureItem[] = [];
    const self = await CurrentUser.registerOnline();

    const cachedSessions = ChatStore.getSessions();
    for (let i = 0; i < cachedSessions.length; i++) {
      this.pushSession(result, cachedSessions[i]);
    }

    const sessions = await RelayService.fetchSessions(self.id);
    for (let i = 0; i < sessions.length; i++) {
      this.pushRelaySession(result, sessions[i]);
    }

    const friends = await RelayService.fetchFriends(self.id);
    for (let i = 0; i < friends.length; i++) {
      result.push(this.userItem(friends[i]));
    }

    const groups = await RelayService.fetchGroups(self.id, this.keyword.trim(), 'all');
    for (let i = 0; i < groups.length; i++) {
      result.push(this.groupItem(groups[i]));
    }

    const moments = await RelayService.fetchMoments(0);
    for (let i = moments.length - 1; i >= 0; i--) {
      result.push(this.momentItem(moments[i]));
    }

    const cachedMoments: ESObject[] = MomentStore.getMoments();
    for (let i = 0; i < cachedMoments.length; i++) {
      result.push(this.cachedMomentItem(cachedMoments[i]));
    }

    this.items = result;
    this.isLoading = false;
  }

  pushSession(result: FeatureItem[], session: ChatSessionModel): void {
    if (this.hasRoom(result, session.roomId || session.title)) {
      return;
    }
    const item = new FeatureItem();
    item.title = session.title;
    item.subtitle = `本机会话 · ${session.subtitle}`;
    item.action = 'session';
    item.roomId = session.roomId || session.title;
    item.peerId = session.peerId;
    item.avatarUrl = session.avatarUrl;
    result.push(item);
  }

  pushRelaySession(result: FeatureItem[], session: RelaySession): void {
    if (this.hasRoom(result, session.room)) {
      return;
    }
    const item = new FeatureItem();
    item.title = session.peerName || session.peerId;
    item.subtitle = `${session.type === 'group' ? '群聊' : '会话'} · ${session.subtitle}`;
    item.action = 'session';
    item.roomId = session.room;
    item.peerId = session.peerId;
    item.avatarUrl = session.peerAvatarUrl;
    result.push(item);
  }

  userItem(user: RelayUser): FeatureItem {
    const item = new FeatureItem();
    item.title = user.name || user.id;
    item.subtitle = `联系人 · ${user.phone || user.signature || user.id}`;
    item.action = 'user';
    item.userId = user.id;
    item.avatarUrl = user.avatarUrl;
    return item;
  }

  groupItem(group: RelayGroup): FeatureItem {
    const item = new FeatureItem();
    item.title = group.name || group.id;
    item.subtitle = `群聊 · ${group.memberCount}人 · ${group.joined ? '已加入' : '点击加入'}`;
    item.action = 'group';
    item.groupId = group.id;
    item.roomId = RelayService.makeGroupRoomId(group.id);
    item.avatarUrl = group.avatarUrl;
    return item;
  }

  momentItem(moment: RelayMoment): FeatureItem {
    const item = new FeatureItem();
    item.title = moment.author || '动态';
    item.subtitle = `动态 · ${moment.content || '[图片]'}`;
    item.action = 'moment';
    item.userId = moment.authorId;
    item.avatarUrl = moment.avatarUrl;
    return item;
  }

  cachedMomentItem(moment: ESObject): FeatureItem {
    const item = new FeatureItem();
    item.title = String(moment['name'] || '本机动态');
    item.subtitle = `本机动态 · ${String(moment['content'] || '[图片]')}`;
    item.action = 'moment';
    item.userId = String(moment['authorId'] || '');
    item.avatarUrl = String(moment['avatarUrl'] || '');
    return item;
  }

  hasRoom(result: FeatureItem[], roomId: string): boolean {
    if (roomId === '') {
      return false;
    }
    return result.findIndex((item: FeatureItem) => item.roomId === roomId) >= 0;
  }

  createItems(title: string): FeatureItem[] {
    if (title === '扫码') {
      return [
        this.item('添加联系人', '通过账号搜索真实用户', 'addFriend'),
        this.item('群聊', '创建或加入真实群聊', 'groupList')
      ];
    }
    if (title === '附近用户' || title === '附近联系人') {
      return [
        this.item('添加联系人', '查看同一中转服务中的真实在线用户', 'addFriend'),
        this.item('群聊', '查看可加入的真实群聊', 'groupList')
      ];
    }
    if (title === '面对面建群') {
      return [
        this.item('群聊', '输入群名称创建或加入', 'groupList')
      ];
    }
    if (title === '视频动态' || title === '看一看') {
      return [
        this.item('动态圈', '查看真实发布、评论和点赞', 'friends')
      ];
    }
    if (title === '全局搜索') {
      return [];
    }
    if (title === '手机联系人' || title === '添加联系人') {
      return [
        this.item('添加联系人', '通过账号搜索真实用户', 'addFriend')
      ];
    }
    if (title === '主题设置' || title === '语言设置' || title === '缓存管理' || title === '资料同步') {
      return [
        this.item('设置', '进入设置页完成配置', 'settings'),
        this.item('个人资料', '检查本机资料同步状态', 'profile')
      ];
    }
    if (title === '黑名单' || title === '重点联系人') {
      return [
        this.item('联系人', '在联系人资料设置中管理该状态', 'addFriend')
      ];
    }
    return [
      this.item('设置', '配置主题、语言和中转服务', 'settings'),
      this.item('动态圈', '查看真实动态内容', 'friends')
    ];
  }

  item(title: string, subtitle: string, action: string): FeatureItem {
    const model = new FeatureItem();
    model.title = title;
    model.subtitle = subtitle;
    model.action = action;
    return model;
  }
}
