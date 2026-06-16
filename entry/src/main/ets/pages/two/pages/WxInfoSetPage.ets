///  WxInfoSetPage.ets
///
///  Created by iotjin on 2025/01/16. 
///  description:  资料设置


import { router } from '@kit.ArkUI';
import { BaseNavigation, JhAlert, JhProgressHUD, JhSetCell, KColors } from 'JhCommon'
import { WxContactsModel } from '../models/WxContactsModel';
import { AppSettings } from '../../../common/AppSettings';
import { ContactMeta, ContactMetaStore } from '../../../common/ContactMetaStore';
import { CurrentUser } from '../../../common/CurrentUser';
import { RelayService } from '../../../common/RelayService';

const _cellH = 55.0;
const _rowSpace = 6.0;

@Entry
@Preview
@Component
struct WxInfoSetPage {
  jumpParams = (router.getParams() as Record<string, string>)['data']
  @State model: WxContactsModel = new WxContactsModel()
  @State switchSelected: boolean = false
  @State switchSelected2: boolean = false
  @State isEditingMeta: boolean = false
  @State remarkInput: string = ''
  @State labelInput: string = ''

  aboutToAppear() {
    console.error('jumpParams', JSON.stringify(this.jumpParams))
    console.error('用户名称：', JSON.stringify(this.jumpParams['name']))

    this.model = ContactMetaStore.apply(this.jumpParams as WxContactsModel)
    this.switchSelected = this.model.isStar || false;
    this.switchSelected2 = this.model.isBlocked || false;
    this.remarkInput = this.model.name || ''
    this.labelInput = this.model.label || ''
  }

  build() {
    Column() {
      BaseNavigation({ title: '资料设置', bgColor: Color.Transparent })
      this.body()
    }
    .backgroundColor(AppSettings.pageBgColor())
  }

  @Builder
  body() {
    List() {
      ListItem() {
        Column() {
          JhSetCell({
            cellHeight: _cellH,
            title: '备注和标签',
            text: this.model.label,
            clickCallBack: (): void => this.clickCell('备注和标签'),
          })
          if (this.isEditingMeta) {
            this.metaEditor()
          }
          JhSetCell({
            cellHeight: _cellH,
            title: '联系人权限',
            hiddenLine: true,
            clickCallBack: (): void => this.clickCell('联系人权限'),
          })
          Blank().height(_rowSpace)
          JhSetCell({
            cellHeight: _cellH,
            titleWidth: 150,
            title: this.model.sex == '0' ? '把他推荐给联系人' : '把她推荐给联系人',
            hiddenLine: true,
            clickCallBack: (): void => this.clickCell(this.model.sex == '0' ? '把他推荐给联系人' : '把她推荐给联系人'),
          })
          Blank().height(_rowSpace)
          JhSetCell({
            cellHeight: _cellH,
            title: '设为重点联系人',
            hiddenLine: true,
            hiddenArrow: true,
            rightWidget: () => {
              this.rightBuilder(this.switchSelected, false)
            },
            clickCallBack: (): void => this.clickCell('设为重点联系人'),
          })
          Blank().height(_rowSpace)
          JhSetCell({
            cellHeight: _cellH,
            title: '加入黑名单',
            hiddenArrow: true,
            rightWidget: () => {
              this.rightBuilder(this.switchSelected2, true)
            },
            clickCallBack: (): void => this.clickCell('加入黑名单'),
          })
          JhSetCell({
            cellHeight: _cellH,
            title: '投诉',
            hiddenLine: true,
            clickCallBack: (): void => this.clickCell('投诉'),
          })
          Blank().height(_rowSpace)
          Text('删除')
            .fontSize(18)
            .fontColor(Color.Red)
            .fontWeight(FontWeight.Bold)
            .textAlign(TextAlign.Center)
            .width('100%')
            .height(_cellH)
            .backgroundColor(KColors.kCellBgColor)
            .onClick(() => this.clickCell('删除'))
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
        this.saveMeta(false)
      })
  }

  @Builder
  metaEditor() {
    Column({ space: 10 }) {
      TextInput({ text: this.remarkInput, placeholder: '备注名' })
        .height(42)
        .fontSize(15)
        .backgroundColor(AppSettings.panelColor())
        .borderRadius(8)
        .padding({ left: 12, right: 12 })
        .onChange((value: string) => {
          this.remarkInput = value
        })
      TextInput({ text: this.labelInput, placeholder: '标签，例如：同学 / 项目组' })
        .height(42)
        .fontSize(15)
        .backgroundColor(AppSettings.panelColor())
        .borderRadius(8)
        .padding({ left: 12, right: 12 })
        .onChange((value: string) => {
          this.labelInput = value
        })
      Row({ space: 10 }) {
        Button('取消')
          .height(38)
          .layoutWeight(1)
          .fontColor(AppSettings.mutedTextColor())
          .backgroundColor(AppSettings.panelColor())
          .onClick(() => {
            this.isEditingMeta = false
          })
        Button('保存')
          .height(38)
          .layoutWeight(1)
          .backgroundColor(AppSettings.accentColor())
          .onClick(() => {
            this.saveMeta(true)
          })
      }
    }
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor(AppSettings.cardColor())
  }

  clickCell(text: string): void {
    if (text === '删除') {
      JhAlert.showSystemAlert({
        title: '删除联系人',
        message: `确认删除 ${this.model.name || '该联系人'} 吗`,
        onConfirm: () => {
          this.deleteContact()
        }
      })
    } else if (text === '备注和标签') {
      this.isEditingMeta = true
    } else if (text.includes('推荐给联系人')) {
      JhProgressHUD.showSuccess('已发送推荐')
    } else if (text === '联系人权限') {
      this.switchSelected2 = !this.switchSelected2
      this.saveMeta(true)
    } else if (text === '投诉') {
      JhProgressHUD.showSuccess('已提交')
    } else {
      router.pushUrl({ url: 'pages/feature/FeaturePage', params: { title: text } })
    }
  }

  async deleteContact(): Promise<void> {
    const ok = await RelayService.deleteFriend(CurrentUser.id(CurrentUser.get()), this.contactId())
    ContactMetaStore.remove(this.contactId())
    if (ok) {
      JhProgressHUD.showSuccess('已删除')
    } else {
      JhProgressHUD.showText('中转服务不可用，已删除本机资料')
    }
    router.back()
  }

  saveMeta(showToast: boolean): void {
    const meta = new ContactMeta()
    meta.userId = this.contactId()
    meta.remark = this.remarkInput.trim()
    meta.label = this.labelInput.trim()
    meta.isStar = this.switchSelected
    meta.isBlocked = this.switchSelected2
    ContactMetaStore.save(meta)
    this.model = ContactMetaStore.apply(this.jumpParams as WxContactsModel)
    this.isEditingMeta = false
    if (showToast) {
      JhProgressHUD.showSuccess('已保存')
    }
  }

  contactId(): string {
    return this.model.userId || this.model.phone || ''
  }
}
