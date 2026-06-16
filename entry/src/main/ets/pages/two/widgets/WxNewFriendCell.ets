import { JhButton } from "JhCommon";
import { WxNewFriendModel } from "../models/WxNewFriendModel";
import { AppSettings } from "../../../common/AppSettings";


@Preview
@Component
export struct WxNewFriendCell {
  model: WxNewFriendModel = new WxNewFriendModel();
  public onClickCell?: (model: WxNewFriendModel) => void // 点击cell
  public onClickBtn?: (model: WxNewFriendModel) => void // 点击btn

  build() {
    Column() {
      Row() {
        this.avatar()

        Blank().width(10)
        Column() {
          Text(this.model.title)
            .fontSize(14)
            .fontColor(AppSettings.textColor())
            .fontWeight(FontWeight.Medium)
          Blank().height(5)
          Text(this.model.subtitle)
            .fontSize(14)
            .fontColor(Color.Gray)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Row() {
          if (this.model.isAdd) {
            Text(this.model.canAccept ? '已添加' : '待通过').width(55).fontSize(15).fontColor(AppSettings.mutedTextColor())
          } else {
            JhButton({
              text: '接受',
              btnWidth: 60,
              btnHeight: 30,
              btnFontSize: 14,
              onPressed: (): void => this.onClickBtn?.(this.model)
            })
          }
        }
      }
    }
    .padding({
      left: 15,
      right: 15,
      top: 20,
      bottom: 20
    })
    .backgroundColor(AppSettings.cardColor())
    .onClick(() => this.onClickCell?.(this.model))
  }

  @Builder
  avatar() {
    if (this.model.avatarUrl && this.model.avatarUrl !== '') {
      if (this.model.avatarUrl.startsWith('images/')) {
        Image($rawfile(this.model.avatarUrl))
          .width(40)
          .height(40)
          .borderRadius(10)
          .objectFit(ImageFit.Cover)
      } else {
        Image(this.model.avatarUrl)
          .width(40)
          .height(40)
          .borderRadius(10)
          .objectFit(ImageFit.Cover)
      }
    } else {
      Row() {
        Text((this.model.title || '新').substring(0, 1))
          .fontColor(Color.White)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
      }
      .width(40)
      .height(40)
      .borderRadius(10)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .backgroundColor(AppSettings.accentColor())
    }
  }
}
