import { WxAddFriendModel } from "../models/WxAddFriendModel";
import { AppSettings } from "../../../common/AppSettings";


@Preview
@Component
export struct WxAddFriendCell {
  model: WxAddFriendModel = new WxAddFriendModel();
  public onClickCell?: (model: WxAddFriendModel) => void // 点击cell

  build() {
    Row() {
      this.avatar()
      Column() {
        Text(this.model.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppSettings.textColor())
        Text(this.model.subtitle)
          .fontSize(13)
          .fontColor(AppSettings.mutedTextColor())
          .margin({ top: 4 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      Text(this.model.isFriend ? '已添加' : '添加')
        .fontSize(13)
        .fontColor(this.model.isFriend ? AppSettings.mutedTextColor() : Color.White)
        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        .backgroundColor(this.model.isFriend ? '#EEF2F7' : AppSettings.accentColor())
        .borderRadius(16)
    }
    .width('100%')
    .padding({ left: 15, right: 15, top: 12, bottom: 12 })
    .backgroundColor(AppSettings.cardColor())
    .onClick(() => this.onClickCell?.(this.model))
  }

  @Builder
  avatar() {
    if (this.model.avatarUrl && this.model.avatarUrl !== '') {
      if (this.model.avatarUrl.startsWith('images/')) {
        Image($rawfile(this.model.avatarUrl))
          .width(44)
          .height(44)
          .borderRadius(12)
          .objectFit(ImageFit.Cover)
          .margin({ right: 12 })
      } else {
        Image(this.model.avatarUrl)
          .width(44)
          .height(44)
          .borderRadius(12)
          .objectFit(ImageFit.Cover)
          .margin({ right: 12 })
      }
    } else {
      Row() {
        Text((this.model.title || '用').substring(0, 1))
          .fontColor(Color.White)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
      }
      .width(44)
      .height(44)
      .borderRadius(12)
      .margin({ right: 12 })
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .backgroundColor(AppSettings.accentColor())
    }
  }
}
