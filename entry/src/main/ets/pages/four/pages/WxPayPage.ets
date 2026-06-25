///  WxPayPage.ets
///
///  Created by iotjin on 2025/01/03.
///  description:  工具中心

import { BaseNavigation, KColors } from 'JhCommon'
import { router } from '@kit.ArkUI'
import { AppSettings } from '../../../common/AppSettings'


@Entry
@Preview
@Component
struct WxPayPage {
  @State dataArr: ESObject[] = []

  aboutToAppear() {
    this.dataArr = this.getData()
    console.error('data', JSON.stringify(this.dataArr))
  }

  getData() {
    let dataArr: ESObject[] = [];
    for (let i = 0; i < 3; i++) {
      const maxCount = i == 0 ? 6 : (i == 1 ? 4 : 3)
      const title = i == 0 ? '聊天工具' : (i == 1 ? '资料与同步' : '系统设置')
      let map: Record<string, ESObject> = {}
      map['groupName'] = title
      let groups: ESObject = [];
      for (let j = 0; j < maxCount; j++) {
        let item: Record<string, ESObject> = {}
        item['text'] = this.serviceTitle(i, j)
        // item['imageUrl'] = 'https://gitee.com/iotjh/Picture/raw/master/lufei.png'
        item['imageUrl'] = $rawfile("images/ic_func.png")
        groups.push(item)
      }
      map['groups'] = groups;
      dataArr.push(map);
    }
    return dataArr;
  }

  build() {
    Column() {
      BaseNavigation({
        title: '工具中心',
        bgColor: Color.Transparent,
        rightImgPath: $rawfile("images/ic_more_black.png"),
        rightItemCallBack: () => {
          router.pushUrl({ url: 'pages/four/pages/WxPayManagerPage' })
        },
      })
      this.body()
    }
    .backgroundColor(AppSettings.pageBgColor())
  }

  @Builder
  header() {
    Row() {
      Column() {
        Blank().height(30)
        Text('Hub').fontColor(Color.White).fontSize(20).fontWeight(FontWeight.Bold)
        Blank().height(8)
        Text('快速入口').fontColor(Color.White).fontSize(16)
      }
      .alignItems(HorizontalAlign.Center)
      .flexGrow(1)

      Column() {
        Blank().height(30)
        Text('Sync').fontColor(Color.White).fontSize(24).fontWeight(FontWeight.Bold)
        Blank().height(8)
        Text('局域网聊天').fontColor(Color.White).fontSize(16)
        Blank().height(5)
        Text('联系人、群聊、动态实时同步').fontColor(Color.White).fontSize(14).opacity(0.75)
      }
      .alignItems(HorizontalAlign.Center)
      .flexGrow(1)
    }
    .width('100%')
    .height(150)
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Top)
    .margin({ top: 10 })
    .borderRadius(10)
    .backgroundColor(AppSettings.accentColor())
    .shadow({
      radius: 5,
      color: '#bebebe',
      offsetX: 0,
      offsetY: 5
    })
  }

  @Builder
  body() {
    List({ space: 10 }) {
      this.header()

      ForEach(this.dataArr, (item: ESObject, index: number) => {
        ListItemGroup({ header: this.itemHead(item['groupName']) }) {
          ListItem() {
            Grid() {
              ForEach(item['groups'], (groupItem: string, index2: number) => {
                GridItem() {
                  this.cell(groupItem, index2)
                }
              })
            }
            .columnsTemplate("1fr 1fr 1fr") // 设置3列，每列均分
            .columnsGap(1) // 设置列间距
            .rowsGap(1) // 设置行间距
            .padding({
              top: 1,
              bottom: 1,
              left: 1,
              right: 1
            })
            .width('calc(100% - 5px)')
          }
        }
        .divider({ strokeWidth: 1, color: Color.Blue }) // 每行之间的分界线
        .backgroundColor(Color.White)
        .borderRadius(5)
        .shadow({
          radius: 5,
          color: '#bebebe',
          offsetX: 0,
          offsetY: 5
        })
      })
    }
    .padding({ left: 10, right: 10 })
    .layoutWeight(1)
    .edgeEffect(EdgeEffect.Spring, {
      alwaysEnabled: true
    })
    // .sticky(StickyStyle.Header | StickyStyle.Footer)
    .scrollBar(BarState.Off)
  }

  @Builder
  itemHead(text: string) {
    Text(text)
      .fontSize(16)
      .width("100%")
      .padding(10)
    // .backgroundColor(0xAABBCC)
  }

  @Builder
  cell(item: ESObject, index: number) {
    Column() {
      Image(item['imageUrl']).width(25).height(25)
      Blank().height(10)
      Text(item['text'])
        .fontSize(13)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
        .width('100%')
    }
    .padding(15)
    // .backgroundColor('#F2F3F7')
    .borderRadius(5)
    .border({ width: 0.5, color: '#D2D2D2' })
    .onClick(() => {
      console.error('data', JSON.stringify(item))
      const title = item['text'] as string
      if (title === '文件助手') {
        router.pushUrl({ url: 'pages/chat/ChatPage', params: { title: '文件助手' } })
      } else if (title === '添加联系人') {
        router.pushUrl({ url: 'pages/two/pages/WxAddFriendPage' })
      } else if (title === '群聊') {
        router.pushUrl({ url: 'pages/two/pages/WxGroupChatPage' })
      } else if (title === '动态圈') {
        router.pushUrl({ url: 'pages/three/pages/WxFriendsCirclePage' })
      } else if (title === '全局搜索') {
        router.pushUrl({ url: 'pages/feature/FeaturePage', params: { title: '全局搜索' } })
      } else if (title === '中转设置') {
        router.pushUrl({ url: 'pages/four/pages/SetPage' })
      } else if (title === '我的名片') {
        router.pushUrl({ url: 'pages/four/pages/QRCodePage' })
      } else if (title === '个人资料') {
        router.pushUrl({ url: 'pages/four/pages/WxPersonInfoPage' })
      } else {
        router.pushUrl({ url: 'pages/feature/FeaturePage', params: { title: title } })
      }
    })
  }

  serviceTitle(groupIndex: number, itemIndex: number): string {
    const titles: string[][] = [
      ['添加联系人', '群聊', '动态圈', '全局搜索', '我的名片', '中转设置'],
      ['个人资料', '资料同步', '黑名单', '重点联系人'],
      ['主题设置', '语言设置', '缓存管理']
    ]
    return titles[groupIndex][itemIndex]
  }
}
