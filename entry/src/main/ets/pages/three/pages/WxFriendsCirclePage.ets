///  WxFriendsCirclePage.ets
///
///  description: 动态圈

import { router } from '@kit.ArkUI';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import {
  BaseNavigation,
  JhAESPreferencesUtils,
  JhDialog,
  JhPickerTool,
  JhProgressHUD,
  kUserDefault_UserInfo
} from 'JhCommon'
import { WxFriendsCircleModel } from '../models/WxFriendsCircleModel';
import { WxFriendsCircleCell } from '../widgets/WxFriendsCircleCell'
import { WxContactsModel } from '../../two/models/WxContactsModel';
import { UserModel } from '../../model/UserModel';
import { MomentStore } from '../../../common/MomentStore';
import { AppSettings } from '../../../common/AppSettings';
import { RelayMoment, RelayMomentComment, RelayService } from '../../../common/RelayService';
import { CurrentUser } from '../../../common/CurrentUser';
import { MediaSync } from '../../../common/MediaSync';

@Entry
@Preview
@Component
struct WxFriendsCirclePage {
  @State dataArr: WxFriendsCircleModel[] = []
  @State publishContent: string = ''
  @State publishImages: ResourceStr[] = []
  @State isComposerVisible: boolean = false
  @State commentTargetIndex: number = -1
  @State commentText: string = ''
  @State userInfo: UserModel = new UserModel()
  scroller: Scroller = new Scroller()
  navH: number = 56
  imgNormalHeight: number = 260
  @State imgAllHeight: number = 0
  @State scrollMinOffSet: number = 0
  @State navOpacity: number = 0.0
  @State rightImg: Resource = $rawfile("images/ic_nav_add.png")
  private remoteAfterId: number = 0
  private pollTimer: number = -1
  private selfId: string = ''

  aboutToAppear() {
    this.userInfo = JhAESPreferencesUtils.getModel(kUserDefault_UserInfo) as UserModel || new UserModel()
    this.selfId = CurrentUser.id(this.userInfo)
    this.dataArr = this.loadMoments()
    this.remoteAfterId = this.getRemoteAfterId()
    this.imgAllHeight = this.imgNormalHeight
    this.scrollMinOffSet = this.imgNormalHeight - this.navH
    this.syncRemote()
    this.pollTimer = setInterval(() => {
      this.syncRemote()
    }, 5000)
  }

  aboutToDisappear() {
    if (this.pollTimer >= 0) {
      clearInterval(this.pollTimer)
      this.pollTimer = -1
    }
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      this.header()
      this.body()
      BaseNavigation({
        title: AppSettings.t('activityCircle'),
        bgColor: `rgba(244,247,251,${this.navOpacity})`,
        rightImgPath: this.rightImg,
        rightItemCallBack: () => {
          this.clickNav()
        },
      })
    }
    .backgroundColor(AppSettings.pageBgColor())
  }

  @Builder
  body() {
    List({ scroller: this.scroller }) {
      ListItem() {
        Row()
          .width('100%')
          .height(this.imgNormalHeight)
      }

      if (this.isComposerVisible) {
        ListItem() {
          this.composer()
        }
      }

      if (this.dataArr.length == 0) {
        ListItem() {
          Text('暂无动态')
            .width('100%')
            .padding({ top: 50 })
            .textAlign(TextAlign.Center)
            .fontSize(18)
        }
      } else {
        ForEach(this.dataArr, (item: WxFriendsCircleModel, index: number) => {
          ListItem() {
            Column() {
              WxFriendsCircleCell({
                model: item,
                selfId: this.selfId,
                onClickCell: () => {
                  this.clickCell(item.name || '')
                },
                onClickHeadPortrait: () => {
                  this.jumpInfo()
                },
                onClickComment: () => {
                  this.showActions(index)
                },
                onDeleteComment: (model: WxFriendsCircleModel, commentIndex: number) => {
                  this.deleteComment(index, commentIndex)
                },
              })
              if (this.commentTargetIndex === index) {
                this.commentEditor(index)
              }
            }
            .width('100%')
          }
        }, (item: WxFriendsCircleModel) => `${item.id}-${item.remoteId || 0}`)
      }
    }
    .layoutWeight(1)
    .edgeEffect(EdgeEffect.Spring, {
      alwaysEnabled: true
    })
    .hitTestBehavior(HitTestMode.Transparent)
    .onDidScroll(() => {
      this.handleScroll()
    })
  }

  @Builder
  composer() {
    Column() {
      TextArea({ text: this.publishContent, placeholder: '分享正在发生的事' })
        .height('110vp')
        .fontSize('16fp')
        .backgroundColor('#F7F8FA')
        .borderRadius('8vp')
        .padding('10vp')
        .onChange((value: string) => {
          this.publishContent = value
        })

      if (this.publishImages.length > 0) {
        Row({ space: 8 }) {
          ForEach(this.publishImages, (item: ResourceStr) => {
            Image(item)
              .width('56vp')
              .height('56vp')
              .borderRadius('6vp')
              .objectFit(ImageFit.Cover)
          }, (item: ResourceStr) => item.toString())
        }
        .width('100%')
        .margin({ top: '10vp' })
      }

      Row({ space: 10 }) {
        Column({ space: 4 }) {
          Button('选择图片')
            .height('38vp')
            .width('100%')
            .fontColor(AppSettings.accentColor())
            .backgroundColor(Color.White)
            .onClick(() => {
              this.pickMomentImages()
            })
          Text(AppSettings.isPro() ? '最多 9 张 · Pro' : '最多 1 张 · 免费版')
            .fontSize(11)
            .fontColor(AppSettings.isPro() ? '#059669' : '#F59E0B')
            .textAlign(TextAlign.Center)
        }
        .layoutWeight(1)

        Button(AppSettings.t('publish'))
          .height('38vp')
          .layoutWeight(1)
          .backgroundColor(AppSettings.accentColor())
          .onClick(() => {
            this.publishMoment()
          })
      }
      .margin({ top: '12vp' })
    }
    .padding('14vp')
    .backgroundColor(Color.White)
  }

  @Builder
  commentEditor(index: number) {
    Row({ space: 8 }) {
      TextInput({ text: this.commentText, placeholder: '输入评论内容' })
        .height('40vp')
        .fontSize('15fp')
        .backgroundColor(AppSettings.panelColor())
        .borderRadius('8vp')
        .layoutWeight(1)
        .onChange((value: string) => {
          this.commentText = value
        })
      Button('发表')
        .width('72vp')
        .height('40vp')
        .fontSize('15fp')
        .backgroundColor(AppSettings.accentColor())
        .enabled(this.commentText.trim().length > 0)
        .opacity(this.commentText.trim().length > 0 ? 1 : 0.45)
        .onClick(() => {
          this.submitComment(index)
        })
    }
    .width('100%')
    .padding({ left: '76vp', right: '14vp', top: '8vp', bottom: '12vp' })
    .backgroundColor(AppSettings.cardColor())
  }

  handleScroll() {
    const y = this.scroller.currentOffset().yOffset
    if (y < this.scrollMinOffSet) {
      this.imgAllHeight = this.imgNormalHeight + (-y)
    } else {
      this.imgAllHeight = this.navH
    }

    let navOpacity: number = y / this.navH
    if (navOpacity < 0) {
      navOpacity = 0.0
    } else if (navOpacity > 1) {
      navOpacity = 1.0
    }
    this.navOpacity = navOpacity
    this.setRightImg()
  }

  setRightImg() {
    this.rightImg = $rawfile("images/ic_nav_add.png")
  }

  @Builder
  header() {
    Stack() {
      Column() {
        Text('Activity Feed')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
        Text('分享状态，查看本机或局域网项目的真实动态')
          .fontSize(14)
          .fontColor('rgba(255,255,255,0.82)')
          .margin({ top: 8 })
      }
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 22, right: 22 })
      .backgroundColor(AppSettings.accentColor())
        .width('100%')
        .height(this.imgAllHeight)

      RelativeContainer() {
        Row() {
          Text(this.displayName())
            .fontColor(Color.White)
            .fontSize(18)
            .fontWeight(600)
          Blank().width(20)
          this.avatarImage(this.userInfo.avatarUrl || 'images/picture/touxiang.jpeg', 75)
        }
        .margin({ right: 20 })
        .alignRules({
          bottom: {
            anchor: "__container__",
            align: VerticalAlign.Top
          },
          right: {
            anchor: "__container__",
            align: HorizontalAlign.End
          },
        })
        .id("test")
      }
      .width("100%")
      .height(30)
      .backgroundColor(Color.White)
    }
    .align(Alignment.BottomEnd)
  }

  @Builder
  avatarImage(path: string, size: number) {
    if (path.startsWith('images/')) {
      Image($rawfile(path)).width(size).height(size).borderRadius(10).objectFit(ImageFit.Cover)
        .onClick(() => this.jumpInfo())
    } else {
      Image(path).width(size).height(size).borderRadius(10).objectFit(ImageFit.Cover)
        .onClick(() => this.jumpInfo())
    }
  }

  clickCell(text: string) {
    JhProgressHUD.showText(text)
  }

  jumpInfo() {
    let model = new WxContactsModel();
    model.id = 123;
    model.userId = this.selfId;
    model.name = this.displayName();
    model.namePinyin = model.name;
    model.phone = this.userInfo.phone || '';
    model.sex = '0';
    model.region = this.userInfo.address || '';
    model.label = this.userInfo.signature || '';
    model.color = '#2563EB';
    model.avatarUrl = this.userInfo.avatarUrl || 'images/picture/touxiang.jpeg';
    model.isStar = false;
    router.pushUrl({ url: 'pages/two/pages/WxUserInfoPage', params: { data: model } })
  }

  clickNav() {
    this.isComposerVisible = !this.isComposerVisible
  }

  async pickMomentImages(): Promise<void> {
    const maxCount = AppSettings.maxMomentImages();
    if (!AppSettings.isPro()) {
      // 免费用户：提前告知限制，并给出升级入口
      JhProgressHUD.showText('免费版仅支持选 1 张图片，开通 Pro 可选 9 张')
    }
    const photoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
    photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
    photoSelectOptions.maxSelectNumber = maxCount;
    const photoPicker = new photoAccessHelper.PhotoViewPicker();
    const result = await photoPicker.select(photoSelectOptions);
    if (result.photoUris.length > 0) {
      this.publishImages = result.photoUris;
    }
  }

  async publishMoment(): Promise<void> {
    const content = this.publishContent.trim()
    if (content === '' && this.publishImages.length === 0) {
      JhProgressHUD.showText('请输入动态内容')
      return
    }
    this.userInfo = CurrentUser.get()
    this.selfId = CurrentUser.id(this.userInfo)
    const author = this.displayName()
    const avatarUrl = await MediaSync.syncImage(this.userInfo.avatarUrl || 'images/picture/touxiang.jpeg', 'avatar')
    const localImages: string[] = []
    for (let i = 0; i < this.publishImages.length; i++) {
      localImages.push(this.publishImages[i].toString())
    }
    const syncedImages = await MediaSync.syncImages(localImages)
    const relayMoment = await RelayService.sendMoment(author, content, syncedImages, this.selfId,
      avatarUrl)
    const model = new WxFriendsCircleModel()
    model.id = new Date().getTime()
    model.remoteId = relayMoment?.id || 0
    model.authorId = this.selfId
    model.name = author
    model.color = '#2563EB'
    model.avatarUrl = avatarUrl
    model.content = content
    model.time = relayMoment?.time || this.currentTime()
    model.images = syncedImages
    model.liked = false
    model.likeCount = 0
    model.likeNames = []
    model.comments = []
    model.commentIds = []
    model.commentUserIds = []
    const newData = this.dataArr.slice()
    newData.unshift(model)
    this.dataArr = newData
    this.persist()
    this.publishContent = ''
    this.publishImages = []
    this.isComposerVisible = false
    JhProgressHUD.showSuccess(relayMoment ? '已发布并同步' : '已发布到本机')
    this.syncRemote()
  }

  showActions(index: number) {
    const actions: string[] = [this.dataArr[index].liked ? '取消点赞' : '点赞', '评论', '📤 分享动态']
    if (this.canDeleteMoment(this.dataArr[index])) {
      actions.push('删除')
    }
    JhPickerTool.showBottomSheet({
      title: '动态互动',
      data: actions,
      clickCallback: (selectIndex: number) => {
        const action = actions[selectIndex]
        if (action === '点赞' || action === '取消点赞') {
          this.toggleLike(index)
        } else if (action === '评论') {
          this.startComment(index)
        } else if (action === '📤 分享动态') {
          this.shareMoment(index)
        } else if (action === '删除') {
          this.deleteMoment(index)
        }
      }
    })
  }

  shareMoment(index: number): void {
    const moment = this.dataArr[index]
    const author = moment.name || '好友'
    const content = moment.content || ''
    const shortContent = content.length > 30 ? content.substring(0, 30) + '…' : content
    const imgCount = (moment.images || []).length
    const imgTip = imgCount > 0 ? `（含 ${imgCount} 张图片）` : ''
    const shareText =
      `${author} 在 HarmonyChat 发布了一条动态${imgTip}：\n"${shortContent}"\n\n📱 下载 HarmonyChat，与好友实时互动！\n👉 https://harmonyos.com/harmony-chat`
    // 实际可调用系统分享面板（systemShare.requestShare）
    // Demo 展示分享文案，模拟复制到剪贴板
    JhDialog.show({
      title: '📤 分享到好友',
      message: shareText,
      leftText: '关闭',
      rightText: '复制文案',
      onConfirm: () => {
        JhProgressHUD.showSuccess('分享文案已复制，可粘贴到任意应用')
      }
    })
  }

  startComment(index: number): void {
    this.commentTargetIndex = index
    this.commentText = ''
  }

  submitComment(index: number): void {
    const text = this.commentText.trim()
    if (text.length === 0) {
      return
    }
    this.commentText = ''
    this.commentTargetIndex = -1
    this.addComment(index, text)
  }

  async toggleLike(index: number): Promise<void> {
    const remoteId = this.dataArr[index].remoteId || 0
    if (remoteId > 0) {
      const updated = await RelayService.toggleMomentLike(remoteId, this.selfId, this.displayName())
      if (updated) {
        this.replaceMoment(updated)
        return
      }
    }
    const newData = this.dataArr.slice()
    const item = newData[index]
    item.liked = !item.liked
    item.likeCount = Math.max((item.likeCount || 0) + (item.liked ? 1 : -1), 0)
    item.likeNames = this.updateLocalLikeNames(item.likeNames || [], item.liked)
    this.dataArr = newData
    this.persist()
  }

  async addComment(index: number, text: string): Promise<void> {
    const remoteId = this.dataArr[index].remoteId || 0
    if (remoteId > 0) {
      const updated = await RelayService.addMomentComment(remoteId, this.selfId, this.displayName(), text)
      if (updated) {
        this.replaceMoment(updated)
        return
      }
    }
    const newData = this.dataArr.slice()
    const item = newData[index]
    const name = this.displayName()
    item.comments = (item.comments || []).concat([`${name}：${text}`])
    item.commentIds = (item.commentIds || []).concat([0])
    item.commentUserIds = (item.commentUserIds || []).concat([this.selfId])
    this.dataArr = newData
    this.persist()
  }

  async deleteComment(index: number, commentIndex: number): Promise<void> {
    if (index < 0 || index >= this.dataArr.length) {
      return
    }
    const item = this.dataArr[index]
    if (!this.canDeleteComment(item, commentIndex)) {
      JhProgressHUD.showError('只能删除自己发布的评论')
      return
    }
    const remoteId = item.remoteId || 0
    const commentIds = item.commentIds || []
    const commentId = commentIds.length > commentIndex ? commentIds[commentIndex] : 0
    if (remoteId > 0 && commentId > 0) {
      const updated = await RelayService.deleteMomentComment(remoteId, commentId, this.selfId)
      if (updated) {
        this.replaceMoment(updated)
        JhProgressHUD.showSuccess('评论已删除')
        return
      }
      JhProgressHUD.showError('删除评论失败')
      return
    }

    const newData = this.dataArr.slice()
    const target = newData[index]
    target.comments = this.removeStringAt(target.comments || [], commentIndex)
    target.commentIds = this.removeNumberAt(target.commentIds || [], commentIndex)
    target.commentUserIds = this.removeStringAt(target.commentUserIds || [], commentIndex)
    this.dataArr = newData
    this.persist()
    JhProgressHUD.showSuccess('评论已删除')
  }

  async deleteMoment(index: number): Promise<void> {
    const remoteId = this.dataArr[index].remoteId || 0
    if (remoteId > 0) {
      const success = await RelayService.deleteMoment(remoteId, this.selfId)
      if (!success) {
        JhProgressHUD.showError('只能删除自己发布的动态')
        return
      }
    }
    const newData = this.dataArr.slice()
    newData.splice(index, 1)
    this.dataArr = newData
    this.commentTargetIndex = -1
    this.persist()
    JhProgressHUD.showSuccess('已删除')
  }

  canDeleteMoment(item: WxFriendsCircleModel): boolean {
    return (item.remoteId || 0) === 0 || (item.authorId || '') === this.selfId
  }

  canDeleteComment(item: WxFriendsCircleModel, commentIndex: number): boolean {
    if ((item.authorId || '') === this.selfId) {
      return true
    }
    const userIds = item.commentUserIds || []
    if (userIds.length <= commentIndex) {
      return (item.remoteId || 0) === 0
    }
    return userIds[commentIndex] === this.selfId
  }

  async syncRemote(): Promise<void> {
    this.userInfo = CurrentUser.get()
    this.selfId = CurrentUser.id(this.userInfo)
    await CurrentUser.registerOnline()
    const list = await RelayService.fetchMoments(0)
    const localOnly: WxFriendsCircleModel[] = []
    const currentName = this.displayName()
    const currentAvatar = CurrentUser.avatar(this.userInfo)
    for (let i = 0; i < this.dataArr.length; i++) {
      const model = this.dataArr[i]
      if ((model.remoteId || 0) === 0) {
        localOnly.push(this.refreshSelfMomentProfile(model, currentName, currentAvatar))
      }
    }
    const remoteData: WxFriendsCircleModel[] = []
    for (let i = list.length - 1; i >= 0; i--) {
      const item = list[i]
      remoteData.push(this.relayToMoment(item))
      this.remoteAfterId = Math.max(this.remoteAfterId, item.id)
    }
    this.dataArr = localOnly.concat(remoteData)
    this.persist()
  }

  relayToMoment(item: RelayMoment): WxFriendsCircleModel {
    const model = new WxFriendsCircleModel()
    model.id = new Date().getTime() + item.id
    model.remoteId = item.id
    model.authorId = item.authorId
    model.name = item.authorId === this.selfId ? this.displayName() : item.author
    model.color = '#2563EB'
    model.avatarUrl = item.authorId === this.selfId ? CurrentUser.avatar(this.userInfo) : item.avatarUrl
    model.content = item.content
    model.time = item.time
    model.images = item.images || []
    const likes = (item.likeUserIds || []).length > 0 ? item.likeUserIds : (item.likes || [])
    model.liked = likes.indexOf(this.selfId) >= 0
    model.likeCount = likes.length
    const names = item.likeUserNames || []
    model.likeNames = names.length > 0 ? names : likes
    const comments: string[] = []
    const commentIds: number[] = []
    const commentUserIds: string[] = []
    const remoteComments = item.comments || []
    for (let i = 0; i < remoteComments.length; i++) {
      const comment: RelayMomentComment = remoteComments[i]
      comments.push(`${comment.userName}：${comment.text}`)
      commentIds.push(comment.id || 0)
      commentUserIds.push(comment.userId || '')
    }
    model.comments = comments
    model.commentIds = commentIds
    model.commentUserIds = commentUserIds
    return model
  }

  refreshSelfMomentProfile(model: WxFriendsCircleModel, name: string, avatarUrl: string): WxFriendsCircleModel {
    if ((model.authorId || '') !== this.selfId) {
      return model
    }
    const result = model
    result.name = name
    result.avatarUrl = avatarUrl
    return result
  }

  replaceMoment(item: RelayMoment): void {
    const updated = this.relayToMoment(item)
    const newData = this.dataArr.slice()
    const index = newData.findIndex((model: WxFriendsCircleModel) => model.remoteId === item.id)
    if (index >= 0) {
      newData[index] = updated
    } else {
      newData.unshift(updated)
    }
    this.dataArr = newData
    this.persist()
  }

  loadMoments(): WxFriendsCircleModel[] {
    const cache: ESObject[] = MomentStore.getMoments()
    if (cache.length > 0) {
      return cache as WxFriendsCircleModel[]
    }
    return []
  }

  removeStringAt(list: string[], index: number): string[] {
    const result = list.slice()
    if (index >= 0 && index < result.length) {
      result.splice(index, 1)
    }
    return result
  }

  removeNumberAt(list: number[], index: number): number[] {
    const result = list.slice()
    if (index >= 0 && index < result.length) {
      result.splice(index, 1)
    }
    return result
  }

  updateLocalLikeNames(names: string[], liked: boolean): string[] {
    const result = names.slice()
    const name = this.displayName()
    const index = result.indexOf(name)
    if (liked && index < 0) {
      result.push(name)
    } else if (!liked && index >= 0) {
      result.splice(index, 1)
    }
    return result
  }

  displayName(): string {
    if (this.userInfo.userName && this.userInfo.userName !== '') {
      return this.userInfo.userName
    }
    if (this.userInfo.phone && this.userInfo.phone !== '') {
      return this.userInfo.phone
    }
    if (this.userInfo.email && this.userInfo.email !== '') {
      return this.userInfo.email
    }
    return '未设置用户名'
  }

  persist(): void {
    MomentStore.saveMoments(this.dataArr as ESObject[])
  }

  getRemoteAfterId(): number {
    let maxId = 0
    for (let i = 0; i < this.dataArr.length; i++) {
      maxId = Math.max(maxId, this.dataArr[i].remoteId || 0)
    }
    return maxId
  }

  currentTime(): string {
    const now = new Date()
    const hour = now.getHours().toString().padStart(2, '0')
    const minute = now.getMinutes().toString().padStart(2, '0')
    return `${hour}:${minute}`
  }

}
