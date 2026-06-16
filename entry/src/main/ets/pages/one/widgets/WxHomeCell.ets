import { WxHomeModel } from "../models/WxHomeModel";
import { AppSettings } from "../../../common/AppSettings";


@Preview
@Component
export struct WxHomeCell {
  model: WxHomeModel = new WxHomeModel();
  public onClickCell?: (model: WxHomeModel) => void // 点击cell

  build() {
    Row() {
      Row() {
        Badge({ value: '', position: { x: 54 - 5, y: -5 }, style: { badgeSize: this.model.isNew ? 10 : 0, badgeColor: '#FA2A2D' } }) {
          this.avatar()
        }
      }
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .width(68)
      .height(68)

      Column() {
        Blank().height(10)
        Row() {
          Text(this.model.title)
            .layoutWeight(1)
            .fontSize(17)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppSettings.textColor())
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.model.time)
            .width(48)
            .fontSize(12)
            .fontColor(AppSettings.mutedTextColor())
            .textAlign(TextAlign.End)
            .maxLines(1)
        }
        .justifyContent(FlexAlign.Start)
        .width('100%')
        .padding({ right: 12 })

        Blank().height(7)

        Text(this.displaySubtitle())
          .fontSize(15)
          .fontColor(AppSettings.mutedTextColor())
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .padding({ right: 12 })
      }
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.Start)
      .layoutWeight(1)
    }
    .justifyContent(FlexAlign.Start)
    .alignItems(VerticalAlign.Top)
    .width('100%')
    .height(76)
    .backgroundColor(AppSettings.cardColor())
    .borderRadius(14)
    .margin({ left: 12, right: 12, top: 8 })
    .shadow({ radius: 8, color: 'rgba(31,41,55,0.08)', offsetX: 0, offsetY: 3 })
    .onClick(() => this.onClickCell?.(this.model))
  }

  @Builder
  avatar() {
    if (this.model.avatarUrl && this.model.avatarUrl !== '') {
      if (this.model.avatarUrl.startsWith('images/')) {
        Image($rawfile(this.model.avatarUrl))
          .width(54)
          .height(54)
          .borderRadius(14)
          .objectFit(ImageFit.Cover)
      } else {
        Image(this.model.avatarUrl)
          .width(54)
          .height(54)
          .borderRadius(14)
          .objectFit(ImageFit.Cover)
      }
    } else {
      Row() {
        Text((this.model.title || '会').substring(0, 1))
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .width(54)
      .height(54)
      .borderRadius(14)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .backgroundColor(AppSettings.accentColor())
    }
  }

  displaySubtitle(): string {
    const subtitle = this.model.subtitle || '';
    if (subtitle.startsWith('[[image]]')) {
      return AppSettings.isEnglish() ? '[Photo]' : '[图片]';
    }
    return subtitle;
  }
}
