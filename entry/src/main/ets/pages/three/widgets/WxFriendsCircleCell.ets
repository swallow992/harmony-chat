import { JhNinePicture, KColors } from "JhCommon";
import { WxFriendsCircleModel } from "../models/WxFriendsCircleModel";
import { AppSettings } from "../../../common/AppSettings";


@Preview
@Component
export struct WxFriendsCircleCell {
  model: WxFriendsCircleModel = new WxFriendsCircleModel();
  public onClickCell?: (model: WxFriendsCircleModel) => void // 点击cell
  public onClickHeadPortrait?: (model: WxFriendsCircleModel) => void
  public onClickComment?: (model: WxFriendsCircleModel) => void
  public onDeleteComment?: (model: WxFriendsCircleModel, index: number) => void
  selfId: string = ''

  build() {
    Column() {
      Row() {
        this.avatar()

        Column() {
          Text(this.model.name)
            .fontSize(15)
            .fontColor(AppSettings.accentColor())
            .margin({ top: 13 })
          Text(this.model.content)
            .fontSize(13)
            .margin({ top: 5, right: 15, bottom: 5 })
          this.imagesWidget()
          Row() {
            Text(this.model.time)
              .fontSize(13)
              .fontColor(KColors.kLightGreyTextColor)

            Text(`${this.model.liked ? '已赞' : '互动'} · ${this.model.likeCount || 0}`)
              .fontSize(13)
              .fontColor(AppSettings.accentColor())
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .backgroundColor('rgba(240,240,240,1)')
              .borderRadius(5)
              .onClick(() => this.onClickComment?.(this.model))
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)

          if ((this.model.likeNames || []).length > 0 || (this.model.comments || []).length > 0) {
            Column() {
              if ((this.model.likeNames || []).length > 0) {
                Text(this.likeUsersText())
                  .fontSize(13)
                  .fontColor(AppSettings.accentColor())
                  .width('100%')
                  .padding({ top: 3, bottom: 3 })
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              ForEach(this.model.comments || [], (item: string, index: number) => {
                Row({ space: 8 }) {
                  Text(item)
                    .fontSize(13)
                    .fontColor('#333333')
                    .layoutWeight(1)
                    .padding({ top: 3, bottom: 3 })
                  if (this.canDeleteComment(index)) {
                    Text('删除')
                      .fontSize(12)
                      .fontColor('#EF4444')
                      .padding({ left: 6, right: 6, top: 3, bottom: 3 })
                      .onClick(() => {
                        this.onDeleteComment?.(this.model, index)
                      })
                  }
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)
              }, (item: string, index: number) => `${index}-${item}`)
            }
            .width('100%')
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .margin({ top: 5, right: 15 })
            .backgroundColor(AppSettings.panelColor())
            .borderRadius(4)
          }
        }
        .margin({ top: 5, right: 15, bottom: 10 })
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .alignItems(VerticalAlign.Top)

      Divider().color(KColors.kLineColor).strokeWidth(0.5)
    }
    .backgroundColor(AppSettings.cardColor())
    .onClick(() => this.onClickCell?.(this.model))
  }

  @Builder
  imagesWidget() {
    JhNinePicture({
      images: this.model.images,
      onPress: (index: number) => {
        console.error('index', JSON.stringify(index))
      }
    })
  }

  @Builder
  avatar() {
    if (this.model.avatarUrl && this.model.avatarUrl !== '') {
      if (this.model.avatarUrl.startsWith('images/')) {
        Image($rawfile(this.model.avatarUrl))
          .width(50)
          .height(50)
          .margin(15)
          .borderRadius(12)
          .objectFit(ImageFit.Cover)
          .onClick(() => this.onClickHeadPortrait?.(this.model))
      } else {
        Image(this.model.avatarUrl)
          .width(50)
          .height(50)
          .margin(15)
          .borderRadius(12)
          .objectFit(ImageFit.Cover)
          .onClick(() => this.onClickHeadPortrait?.(this.model))
      }
    } else {
      Row() {
        Text((this.model.name || '动').substring(0, 1))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .width(50)
      .height(50)
      .margin(15)
      .borderRadius(12)
      .backgroundColor(this.model.color || AppSettings.accentColor())
      .onClick(() => this.onClickHeadPortrait?.(this.model))
    }
  }

  canDeleteComment(index: number): boolean {
    if (this.selfId === '') {
      return false
    }
    if ((this.model.authorId || '') === this.selfId) {
      return true
    }
    const userIds = this.model.commentUserIds || []
    return userIds.length > index && userIds[index] === this.selfId
  }

  likeUsersText(): string {
    const names = this.model.likeNames || []
    return `赞：${names.join('、')}`
  }
}
