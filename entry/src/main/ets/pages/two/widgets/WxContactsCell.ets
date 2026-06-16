import { JhSetCell, KColors } from "JhCommon";
import { WxContactsModel } from "../models/WxContactsModel";
import { AppSettings } from "../../../common/AppSettings";

const _cellHeight = 58
const _imgWH = 42
const _lRSpace = 15

@Preview
@Component
export struct WxContactsCell {
  index: number = 0;
  model: WxContactsModel = new WxContactsModel();
  searchController: SearchController = new SearchController()
  public onClickCell?: (model: WxContactsModel) => void // 点击cell
  public onClickTopCell?: (model: ESObject) => void // 点击cell

  build() {
    if (this.index == 0) {
      this.header()
    } else {
      Row() {
        Row() {
          this.avatar()
        }
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .width(_imgWH + _lRSpace * 2)
        .height(_cellHeight)

        Column() {
          Text(this.model.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppSettings.textColor())
          if (this.model.label && this.model.label !== '') {
            Text(this.model.label)
              .fontSize(12)
              .fontColor(AppSettings.mutedTextColor())
              .margin({ top: 3 })
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Center)
        .height('100%')
        .layoutWeight(1)
      }
      .justifyContent(FlexAlign.Start)
      .alignItems(VerticalAlign.Top)
      .width('100%')
      .height(_cellHeight)
      .backgroundColor(AppSettings.cardColor())
      .borderRadius(12)
      .margin({ left: 10, right: 10, top: 4, bottom: 4 })
      .onClick(() => this.onClickCell?.(this.model))
    }

  }

  @Builder
  header() {
    Column() {
      Row() {
        Search({ value: '', placeholder: '搜索联系人', controller: this.searchController })
          .id('WxContactsPageSearch_ID')
          .borderRadius(5)
          .margin(10)
          .onSubmit((value: string) => {
            console.log('搜索框 onSubmit 文字：', JSON.stringify(value))
          })
          .onChange((value: string) => {
            console.log('搜索框 onChange 文字：', JSON.stringify(value))
          })
      }
      .backgroundColor(AppSettings.pageBgColor())

      ForEach(this.topData, (item: ESObject, index: number) => {
        // JhSetCell({
        //   leftIcon: item['imgUrl'],
        //   leftImgWH: 40,
        //   title: item['title'],
        //   titleWidth: 300,
        //   lineLeftEdge: 65,
        //   hiddenArrow: true,
        //   cellHeight: _cellHeight,
        // })
        JhSetCell({
          leftWidget: (): void => this.leftBuilder(item),
          leftImgWH: 40,
          title: item['title'],
          titleWidth: 300,
          lineLeftEdge: 65,
          hiddenArrow: true,
          cellHeight: _cellHeight,
          clickCallBack: () => {
            this.onClickTopCell?.(item)
          },
        })

      })
    }
  }

  @Builder
  leftBuilder(item: ESObject) {
    Row() {
      Text(item['icon'])
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
    }
    .width(_imgWH)
    .height(_imgWH)
    .borderRadius(10)
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Center)
    .backgroundColor(item['color'])
  }

  topData: ESObject = [
    {
      'title': '新联系人',
      'icon': '+',
      'color': '#2563EB',
    },
    {
      'title': '群聊',
      'icon': '#',
      'color': '#7C3AED',
    },
    {
      'title': '标签',
      'icon': '*',
      'color': '#F59E0B',
    },
    {
      'title': '服务号',
      'icon': 'S',
      'color': '#10B981',
    },
  ];

  @Builder
  avatar() {
    if (this.model.avatarUrl && this.model.avatarUrl !== '') {
      if (this.model.avatarUrl.startsWith('images/')) {
        Image($rawfile(this.model.avatarUrl))
          .width(_imgWH)
          .height(_imgWH)
          .borderRadius(10)
          .objectFit(ImageFit.Cover)
      } else {
        Image(this.model.avatarUrl)
          .width(_imgWH)
          .height(_imgWH)
          .borderRadius(10)
          .objectFit(ImageFit.Cover)
      }
    } else {
      Row() {
        Text((this.model.name || '联').substring(0, 1))
          .fontColor(Color.White)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
      }
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .width(_imgWH)
      .height(_imgWH)
      .borderRadius(10)
      .backgroundColor(this.model.color || AppSettings.accentColor())
    }
  }
}
