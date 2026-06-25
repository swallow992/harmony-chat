import { router } from '@kit.ArkUI';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { BaseNavigation, JhPickerTool, JhProgressHUD } from 'JhCommon';
import { ChatMessageModel, ChatStore } from '../../common/ChatStore';
import { AppSettings } from '../../common/AppSettings';
import { RelayMessage, RelayService } from '../../common/RelayService';
import { CurrentUser } from '../../common/CurrentUser';
import { MediaSync } from '../../common/MediaSync';
import { ContactMetaStore } from '../../common/ContactMetaStore';

const IMAGE_MESSAGE_PREFIX = '[[image]]';

@Entry
@Preview
@Component
struct ChatPage {
  @State title: string = '聊天';
  @State inputText: string = '';
  @State messages: ChatMessageModel[] = [];
  private nextId: number = 1;
  private remoteAfterId: number = 0;
  private pollTimer: number = -1;
  private selfName: string = 'me';
  private selfId: string = '';
  private peerId: string = '';
  private roomId: string = '';
  private peerAvatarUrl: string = '';

  aboutToAppear() {
    const user = CurrentUser.get();
    this.selfName = CurrentUser.displayName(user);
    this.selfId = CurrentUser.id(user);
    const params: ESObject = router.getParams() as ESObject;
    if (params && params['title']) {
      this.title = params['title'] as string;
    }
    if (params && params['peerId']) {
      this.peerId = params['peerId'] as string;
    }
    if (params && params['avatarUrl']) {
      this.peerAvatarUrl = params['avatarUrl'] as string;
    }
    if (params && params['roomId']) {
      this.roomId = params['roomId'] as string;
    } else if (this.peerId !== '') {
      this.roomId = RelayService.makeRoomId(this.selfId, this.peerId);
    } else {
      this.roomId = this.title;
    }
    CurrentUser.registerOnline();
    const cachedMessages = ChatStore.getMessages(this.roomId);
    this.messages = this.cleanCachedMessages(cachedMessages);
    if (this.messages.length !== cachedMessages.length) {
      ChatStore.saveMessages(this.roomId, this.messages);
    }
    this.nextId = this.getNextId();
    this.remoteAfterId = Math.max(this.getRemoteAfterId(), ChatStore.getClearAfter(this.roomId));
    this.syncRemote();
    this.pollTimer = setInterval(() => {
      this.syncRemote();
    }, 3000);
  }

  aboutToDisappear() {
    if (this.pollTimer >= 0) {
      clearInterval(this.pollTimer);
      this.pollTimer = -1;
    }
  }

  build() {
    Column() {
      BaseNavigation({
        title: this.title,
        bgColor: Color.Transparent,
        rightImgPath: $rawfile("images/ic_more_black.png"),
        rightItemCallBack: () => {
          this.showChatActions();
        },
      })
      List() {
        ForEach(this.messages, (item: ChatMessageModel) => {
          ListItem() {
            this.messageBubble(item)
          }
        }, (item: ChatMessageModel) => item.id.toString())
      }
      .layoutWeight(1)
      .padding({ left: 12, right: 12, top: 10, bottom: 10 })
      .backgroundColor(AppSettings.pageBgColor())
      .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })

      Row({ space: 8 }) {
        Button('+')
          .width(42)
          .height(42)
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppSettings.accentColor())
          .backgroundColor(AppSettings.cardColor())
          .onClick(() => {
            this.pickAndSendImage();
          })
        TextInput({ text: this.inputText, placeholder: '输入消息' })
          .height(42)
          .fontSize(16)
          .backgroundColor(AppSettings.cardColor())
          .borderRadius(8)
          .layoutWeight(1)
          .onChange((value: string) => {
            this.inputText = value;
          })
        Button(AppSettings.t('send'))
          .width(72)
          .height(42)
          .fontSize(16)
          .backgroundColor(AppSettings.accentColor())
          .enabled(this.inputText.trim().length > 0)
          .opacity(this.inputText.trim().length > 0 ? 1 : 0.45)
          .onClick(() => {
            this.sendMessage();
          })
      }
      .padding({ left: 10, right: 10, top: 8, bottom: 8 })
      .backgroundColor(AppSettings.panelColor())
    }
    .height('100%')
    .width('100%')
    .backgroundColor(AppSettings.pageBgColor())
  }

  @Builder
  messageBubble(item: ChatMessageModel) {
    Row() {
      if (item.isMe) {
        Blank().layoutWeight(1)
      }
      Column() {
        if (!item.isMe && this.roomId.startsWith('group:')) {
          Text(item.sender)
            .fontSize(12)
            .fontColor(AppSettings.mutedTextColor())
            .margin({ bottom: 3 })
        }
        if (this.isImageMessage(item)) {
          this.imageBubble(item)
        } else {
          if (item.isMe && AppSettings.isPro()) {
            // Pro 会员：渐变气泡
            Text(item.content)
              .fontSize(16)
              .fontColor(Color.White)
              .padding({ left: 12, right: 12, top: 9, bottom: 9 })
              .linearGradient({
                angle: 135,
                colors: [[AppSettings.proBubbleStartColor(), 0.0], [AppSettings.proBubbleEndColor(), 1.0]]
              })
              .borderRadius(8)
          } else {
            Text(item.content)
              .fontSize(16)
              .fontColor(item.isMe ? Color.White : '#182431')
              .padding({ left: 12, right: 12, top: 9, bottom: 9 })
              .backgroundColor(item.isMe ? AppSettings.accentColor() : Color.White)
              .borderRadius(8)
          }
        }
        Text(item.time)
          .fontSize(11)
          .fontColor('#8A96A3')
          .margin({ top: 4 })
      }
      .alignItems(item.isMe ? HorizontalAlign.End : HorizontalAlign.Start)
      .constraintSize({ maxWidth: '76%' })
      if (!item.isMe) {
        Blank().layoutWeight(1)
      }
    }
    .width('100%')
    .padding({ top: 6, bottom: 6 })
  }

  async sendMessage(): Promise<void> {
    const text = this.inputText.trim();
    if (text.length === 0) {
      return;
    }
    if (this.isPeerBlocked()) {
      JhProgressHUD.showText('该联系人已在黑名单中');
      return;
    }
    this.inputText = '';
    const relayMessage = await RelayService.sendMessage(this.roomId, this.selfName, text, this.selfId);
    if (relayMessage) {
      this.appendRelayMessage(relayMessage);
    } else {
      const localMessage = this.createMessage(text, true, this.selfName);
      this.appendLocalMessage(localMessage, false);
      JhProgressHUD.showText('中转服务不可用，消息已保存在本机');
    }
  }

  async pickAndSendImage(): Promise<void> {
    if (this.isPeerBlocked()) {
      JhProgressHUD.showText('该联系人已在黑名单中');
      return;
    }
    const photoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
    photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
    photoSelectOptions.maxSelectNumber = 1;
    const photoPicker = new photoAccessHelper.PhotoViewPicker();
    const result = await photoPicker.select(photoSelectOptions);
    if (result.photoUris.length === 0) {
      return;
    }
    const localPath = result.photoUris[0];
    const syncedPath = await MediaSync.syncImage(localPath, 'chat');
    const content = `${IMAGE_MESSAGE_PREFIX}${syncedPath}`;
    const relayMessage = await RelayService.sendMessage(this.roomId, this.selfName, content, this.selfId);
    if (relayMessage) {
      this.appendRelayMessage(relayMessage);
    } else {
      const localMessage = this.createMessage(content, true, this.selfName);
      this.appendLocalMessage(localMessage, false);
      JhProgressHUD.showText('中转服务不可用，图片已保存在本机');
    }
  }

  showChatActions(): void {
    const actions: string[] = ['刷新消息', '清空本机记录'];
    JhPickerTool.showBottomSheet({
      title: '会话操作',
      data: actions,
      clickCallback: (selectIndex: number) => {
        if (actions[selectIndex] === '刷新消息') {
          this.syncRemote();
        } else {
          this.clearLocalMessages();
        }
      }
    })
  }

  clearLocalMessages(): void {
    const maxRemoteId = this.getRemoteAfterId();
    this.messages = [];
    this.remoteAfterId = maxRemoteId;
    ChatStore.saveMessages(this.roomId, []);
    ChatStore.setClearAfter(this.roomId, maxRemoteId);
    ChatStore.upsertSession(this.title, '', this.currentTime(), false, 'images/picture/touxiang.jpeg',
      this.roomId, this.peerId, this.peerAvatarUrl);
    JhProgressHUD.showSuccess('已清空本机记录');
  }

  @Builder
  imageBubble(item: ChatMessageModel) {
    if (this.imagePath(item).startsWith('images/')) {
      Image($rawfile(this.imagePath(item)))
        .width(150)
        .height(150)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)
        .backgroundColor(AppSettings.cardColor())
    } else {
      Image(this.imagePath(item))
        .width(150)
        .height(150)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)
        .backgroundColor(AppSettings.cardColor())
    }
  }

  createMessage(content: string, isMe: boolean, sender: string): ChatMessageModel {
    const model = new ChatMessageModel();
    model.id = this.nextId++;
    model.content = content;
    model.isMe = isMe;
    model.sender = sender;
    model.time = this.currentTime();
    return model;
  }

  cleanCachedMessages(messages: ChatMessageModel[]): ChatMessageModel[] {
    const result: ChatMessageModel[] = [];
    for (let i = 0; i < messages.length; i++) {
      if (!this.isDefaultPrompt(messages[i])) {
        result.push(messages[i]);
      }
    }
    return result;
  }

  isDefaultPrompt(item: ChatMessageModel): boolean {
    return item.sender === 'system' ||
      item.content === '连接同一个中转服务后，可与局域网内其他项目互发消息。';
  }

  getNextId(): number {
    let maxId = 0;
    for (let i = 0; i < this.messages.length; i++) {
      if (this.messages[i].id > maxId) {
        maxId = this.messages[i].id;
      }
    }
    return maxId + 1;
  }

  getRemoteAfterId(): number {
    let maxId = 0;
    for (let i = 0; i < this.messages.length; i++) {
      if (this.messages[i].remoteId > maxId) {
        maxId = this.messages[i].remoteId;
      }
    }
    return maxId;
  }

  async syncRemote(): Promise<void> {
    await CurrentUser.registerOnline();
    const list = await RelayService.fetchMessages(this.roomId, this.remoteAfterId);
    if (list.length === 0) {
      return;
    }
    for (let i = 0; i < list.length; i++) {
      this.appendRelayMessage(list[i]);
    }
  }

  appendRelayMessage(relayMessage: RelayMessage): void {
    if (this.messages.findIndex((item: ChatMessageModel) => item.remoteId === relayMessage.id) >= 0) {
      return;
    }
    const model = new ChatMessageModel();
    model.id = this.nextId++;
    model.remoteId = relayMessage.id;
    model.content = relayMessage.content;
    model.sender = relayMessage.sender;
    model.isMe = relayMessage.senderId === this.selfId || relayMessage.sender === this.selfName;
    model.time = relayMessage.time;
    this.remoteAfterId = Math.max(this.remoteAfterId, relayMessage.id);
    this.appendLocalMessage(model, !model.isMe);
  }

  appendLocalMessage(model: ChatMessageModel, isNew: boolean): void {
    const newMessages = this.messages.slice();
    newMessages.push(model);
    this.messages = newMessages;
    this.saveConversation(model.content, isNew);
  }

  saveConversation(subtitle: string, isNew: boolean): void {
    ChatStore.saveMessages(this.roomId, this.messages);
    ChatStore.upsertSession(this.title, this.messageSummary(subtitle), this.currentTime(), isNew, 'images/picture/touxiang.jpeg',
      this.roomId, this.peerId, this.peerAvatarUrl);
  }

  isImageMessage(item: ChatMessageModel): boolean {
    return item.content.startsWith(IMAGE_MESSAGE_PREFIX);
  }

  imagePath(item: ChatMessageModel): string {
    return item.content.substring(IMAGE_MESSAGE_PREFIX.length);
  }

  messageSummary(content: string): string {
    if (content.startsWith(IMAGE_MESSAGE_PREFIX)) {
      return AppSettings.isEnglish() ? '[Photo]' : '[图片]';
    }
    return content;
  }

  isPeerBlocked(): boolean {
    if (this.peerId === '' || this.roomId.startsWith('group:')) {
      return false;
    }
    return ContactMetaStore.get(this.peerId).isBlocked;
  }

  currentTime(): string {
    const now = new Date();
    const hour = now.getHours().toString().padStart(2, '0');
    const minute = now.getMinutes().toString().padStart(2, '0');
    return `${hour}:${minute}`;
  }
}
