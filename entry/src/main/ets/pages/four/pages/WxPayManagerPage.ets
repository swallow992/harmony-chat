///  WxPayManagerPage.ets
///
///  Created by iotjin on 2025/01/02.
///  description:  服务管理

import { router } from '@kit.ArkUI'
import { BaseNavigation, JhAlert, JhProgressHUD, JhSetCell, KColors } from 'JhCommon'
import { AppSettings } from '../../../common/AppSettings';

const _cellH = 55.0;
const _rowSpace = 6.0;

@Entry
@Preview
@Component
struct WxPayManagerPage {
  @State switchSelected: boolean = false
  @State switchSelected2: boolean = true

  build() {
    Column() {
      BaseNavigation({ title: '服务管理', bgColor: Color.Transparent })
      this.body()
    }
    .backgroundColor(AppSettings.pageBgColor())
  }

  @Builder
  body() {
    List() {
      ListItem() {
        Column() {
          Blank().height(_rowSpace)
          JhSetCell({
            cellHeight: _cellH,
            title: '实名认证',
            text: '已认证',
            hiddenLine: true,
            clickCallBack: (): void => this.clickCell('实名认证'),
          })
          Blank().height(_rowSpace)
          JhSetCell({
            cellHeight: _cellH,
            title: '修改安全密码',
            clickCallBack: (): void => this.clickCell('修改安全密码'),
          })
          JhSetCell({
            cellHeight: _cellH,
            title: '忘记安全密码',
            hiddenLine: true,
            clickCallBack: (): void => this.clickCell('忘记安全密码'),
          })
          Blank().height(_rowSpace)
          JhSetCell({
            cellHeight: _cellH,
            title: '指纹验证',
            hiddenLine: true,
            hiddenArrow: true,
            rightWidget: () => {
              this.rightBuilder(this.switchSelected, false)
            }
          })
          Text('开启后，敏感操作可使用 Touch ID 验证指纹快速完成确认')
            .padding({
              left: 20,
              top: 5,
              right: 25,
              bottom: 15
            })
            .fontColor(Color.Gray)
            .fontSize(15)
          JhSetCell({
            cellHeight: _cellH,
            titleWidth: 200,
            title: '允许通过手机号找到我',
            hiddenLine: true,
            hiddenArrow: true,
            rightWidget: () => {
              this.rightBuilder(this.switchSelected2, true)
            }
          })
          Text() {
            Span('他人可通过手机号搜索你的账号并发起联系。开启即同意')
              .fontColor(Color.Gray)
              .fontSize(15)
            Span('服务协议')
              .fontColor(Color.Blue)
              .fontSize(15)
              .onClick(() => {
                this.clickCell('服务协议')
              })
          }
          .padding({
            left: 20,
            top: 5,
            right: 25,
            bottom: 15
          })

          JhSetCell({
            cellHeight: _cellH,
            title: '自动服务',
            clickCallBack: (): void => this.clickCell('自动服务'),
          })
          JhSetCell({
            cellHeight: _cellH,
            title: '通知触达时间',
            text: '实时触达',
            clickCallBack: (): void => this.clickCell('通知触达时间'),
          })
          JhSetCell({
            cellHeight: _cellH,
            title: '退款方式',
            text: '退回原渠道',
            clickCallBack: (): void => this.clickCell('退款方式'),
          })
          Blank().height(_rowSpace)
          JhSetCell({
            cellHeight: _cellH,
            title: '服务管理',
            hiddenLine: true,
            clickCallBack: (): void => this.clickCell('服务管理'),
          })
          Blank().height(_rowSpace)
          JhSetCell({
            cellHeight: _cellH,
            title: '注销服务账户',
            hiddenLine: true,
            clickCallBack: (): void => this.clickCell('注销服务账户'),
          })
          Blank().height(_rowSpace)
          JhSetCell({
            cellHeight: _cellH,
            titleWidth: 150,
            title: '商家服务版',
            hiddenLine: true,
            clickCallBack: (): void => this.clickCell('商家服务版'),
          })
          Blank().height(15)
        }
      }
    }
    .layoutWeight(1)
    .edgeEffect(EdgeEffect.Spring, {
      alwaysEnabled: true
    })
  }

  @Builder
  rightBuilder(value: boolean, isTwo: boolean) {
    Toggle({ type: ToggleType.Switch, isOn: value })//
      // .selectedColor('#007DFF')
      .selectedColor(AppSettings.accentColor())
      .switchPointColor(Color.White)
      .onChange((isOn: boolean) => {
        console.error('Component status:' + isOn)
        if (isTwo) {
          this.switchSelected2 = isOn
        } else {
          this.switchSelected = isOn
        }
      })
  }

  clickCell(title: string) {
    console.error('点击cell', title)
    if (title === '注销服务账户') {
      JhAlert.showSystemAlert({
        title: '注销服务账户',
        message: '确认注销当前服务账户吗',
        onConfirm: () => {
          JhProgressHUD.showSuccess('服务账户已注销')
        }
      })
    } else {
      router.pushUrl({ url: 'pages/feature/FeaturePage', params: { title: title } })
    }
  }
}
