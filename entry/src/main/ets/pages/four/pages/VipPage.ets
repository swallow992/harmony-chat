///  VipPage.ets
///
///  description: 会员开通页 —— 套餐选择、权益展示、一键激活

import { router } from '@kit.ArkUI'
import { BaseNavigation, JhProgressHUD } from 'JhCommon'
import { AppSettings } from '../../../common/AppSettings'

// 权益列表数据
class BenefitItem {
  icon: string = '';
  title: string = '';
  free: string = '';
  pro: string = '';
}

@Entry
@Preview
@Component
export struct VipPage {
  @State selectedPlan: string = 'yearly'   // 'monthly' | 'yearly'
  @State isPro: boolean = false
  @State expireText: string = ''
  @StorageLink('vipVersion') vipVersion: number = 0

  aboutToAppear() {
    this.reload()
  }

  onPageShow() {
    this.reload()
  }

  reload() {
    this.isPro = AppSettings.isPro()
    this.expireText = AppSettings.vipExpireText()
  }

  build() {
    Column() {
      BaseNavigation({ title: '会员中心', bgColor: Color.Transparent })
      Scroll() {
        Column({ space: 0 }) {
          this.heroCard()
          if (!this.isPro) {
            this.planSelector()
            this.activateButton()
          }
          this.benefitTable()
          if (this.isPro) {
            this.cancelArea()
          }
          Blank().height(40)
        }
        .padding({ left: 16, right: 16, bottom: 20 })
      }
      .layoutWeight(1)
      .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppSettings.pageBgColor())
  }

  // ─── 顶部英雄卡片 ─────────────────────────────────────────────

  @Builder
  heroCard() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        Blank().height(28)
        Row({ space: 10 }) {
          Text('👑')
            .fontSize(36)
          Column() {
            Text(this.isPro ? 'HarmonyChat Pro' : 'HarmonyChat 会员')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text(this.isPro
              ? `尊贵会员 · 有效期至 ${this.expireText}`
              : '解锁全部功能，畅享无限体验')
              .fontSize(13)
              .fontColor('rgba(255,255,255,0.85)')
              .margin({ top: 6 })
          }
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .padding({ left: 20 })
        Blank().height(28)
      }
      .width('100%')
    }
    .width('100%')
    .borderRadius(16)
    .margin({ top: 16, bottom: 20 })
    .linearGradient({
      angle: 135,
      colors: [['#F59E0B', 0.0], ['#D97706', 0.5], ['#92400E', 1.0]]
    })
    .shadow({ radius: 12, color: '#40D97706', offsetX: 0, offsetY: 6 })
  }

  // ─── 套餐选择 ────────────────────────────────────────────────

  @Builder
  planSelector() {
    Text('选择套餐')
      .fontSize(16)
      .fontWeight(FontWeight.Bold)
      .fontColor(AppSettings.textColor())
      .width('100%')
      .margin({ bottom: 12 })

    Row({ space: 12 }) {
      this.planCard('monthly', '月度会员', '¥12', '/月', '灵活体验，随时取消')
      this.planCard('yearly', '年度会员', '¥88', '/年', '限时优惠，节省 56%')
    }
    .width('100%')
    .margin({ bottom: 20 })
  }

  @Builder
  planCard(plan: string, title: string, price: string, unit: string, desc: string) {
    Column({ space: 6 }) {
      if (plan === 'yearly') {
        Row() {
          Text('推荐')
            .fontSize(11)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .backgroundColor('#EF4444')
            .borderRadius(10)
        }
        .width('100%')
        .justifyContent(FlexAlign.End)
        .margin({ bottom: 2 })
      } else {
        Blank().height(22)
      }
      Text(title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.selectedPlan === plan ? '#92400E' : AppSettings.textColor())
      Row({ space: 2 }) {
        Text(price)
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.selectedPlan === plan ? '#D97706' : AppSettings.textColor())
        Text(unit)
          .fontSize(13)
          .fontColor(AppSettings.mutedTextColor())
          .margin({ top: 12 })
      }
      Text(desc)
        .fontSize(12)
        .fontColor(AppSettings.mutedTextColor())
        .textAlign(TextAlign.Center)
      Blank().height(8)
    }
    .layoutWeight(1)
    .padding({ top: 12, bottom: 16, left: 12, right: 12 })
    .backgroundColor(AppSettings.cardColor())
    .borderRadius(14)
    .border({
      width: this.selectedPlan === plan ? 2 : 1,
      color: this.selectedPlan === plan ? '#D97706' : AppSettings.lineColor()
    })
    .shadow(this.selectedPlan === plan
      ? { radius: 8, color: '#30D97706', offsetX: 0, offsetY: 4 }
      : { radius: 2, color: '#10000000', offsetX: 0, offsetY: 1 })
    .onClick(() => {
      this.selectedPlan = plan
    })
  }

  // ─── 开通按钮 ────────────────────────────────────────────────

  @Builder
  activateButton() {
    Button(this.selectedPlan === 'yearly' ? '立即开通  ¥88/年' : '立即开通  ¥12/月')
      .width('100%')
      .height(50)
      .fontSize(17)
      .fontWeight(FontWeight.Bold)
      .fontColor(Color.White)
      .borderRadius(14)
      .margin({ bottom: 8 })
      .linearGradient({
        angle: 135,
        colors: [['#F59E0B', 0.0], ['#D97706', 1.0]]
      })
      .shadow({ radius: 10, color: '#50D97706', offsetX: 0, offsetY: 5 })
      .onClick(() => {
        this.doActivate()
      })

    Text('演示模式 · 点击立即生效，无需支付')
      .fontSize(12)
      .fontColor(AppSettings.mutedTextColor())
      .width('100%')
      .textAlign(TextAlign.Center)
      .margin({ bottom: 24 })
  }

  doActivate() {
    AppSettings.activateVip(this.selectedPlan)
    AppStorage.setOrCreate<number>('vipVersion', new Date().getTime())
    this.reload()
    const planName = this.selectedPlan === 'yearly' ? '年度会员' : '月度会员'
    JhProgressHUD.showSuccess(`🎉 ${planName}开通成功！`)
  }

  // ─── 权益对比表 ───────────────────────────────────────────────

  @Builder
  benefitTable() {
    Text('权益对比')
      .fontSize(16)
      .fontWeight(FontWeight.Bold)
      .fontColor(AppSettings.textColor())
      .width('100%')
      .margin({ bottom: 12 })

    Column() {
      // 表头
      Row() {
        Text('功能').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#6B7280').layoutWeight(2)
        Text('免费版').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#6B7280').layoutWeight(1).textAlign(TextAlign.Center)
        Text('Pro 会员').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#D97706').layoutWeight(1).textAlign(TextAlign.Center)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      .backgroundColor('#FEF3C7')
      .borderRadius({ topLeft: 12, topRight: 12 })

      Divider().strokeWidth(0.5).color(AppSettings.lineColor())

      // 权益行
      ForEach(this.benefits(), (item: BenefitItem, index: number) => {
        Column() {
          Row() {
            Row({ space: 8 }) {
              Text(item.icon).fontSize(16)
              Text(item.title).fontSize(14).fontColor(AppSettings.textColor()).layoutWeight(1)
            }
            .layoutWeight(2)

            Text(item.free)
              .fontSize(13)
              .fontColor('#9CA3AF')
              .layoutWeight(1)
              .textAlign(TextAlign.Center)

            Text(item.pro)
              .fontSize(13)
              .fontColor('#059669')
              .fontWeight(FontWeight.Medium)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 13, bottom: 13 })
          .backgroundColor(index % 2 === 0 ? AppSettings.cardColor() : '#FAFAFA')

          if (index < this.benefits().length - 1) {
            Divider().strokeWidth(0.5).color(AppSettings.lineColor()).margin({ left: 16 })
          }
        }
      }, (item: BenefitItem) => item.title)

      Blank().height(0.5).backgroundColor(AppSettings.lineColor())
    }
    .width('100%')
    .borderRadius(12)
    .border({ width: 1, color: AppSettings.lineColor() })
    .clip(true)
    .margin({ bottom: 24 })
  }

  benefits(): BenefitItem[] {
    const list: BenefitItem[] = []

    const add = (icon: string, title: string, free: string, pro: string) => {
      const b = new BenefitItem()
      b.icon = icon; b.title = title; b.free = free; b.pro = pro
      list.push(b)
    }

    add('💬', '单聊消息', '✅ 无限', '✅ 无限')
    add('🖼️', '动态发图数量', '最多 1 张', '最多 9 张')
    add('👥', '加入群聊数量', '最多 1 个', '无限')
    add('🔍', '全局搜索结果', '显示 3 条', '显示全部')
    add('🎨', '专属主题皮肤', '2 套', '3 套（含紫色）')
    add('✨', '消息气泡样式', '纯色气泡', '渐变专属气泡')
    add('👑', '专属会员标识', '—', '昵称旁皇冠徽章')
    add('📁', '文件消息', '—', '✅ 支持')
    add('☁️', '聊天记录云备份', '—', '✅ 3 年')

    return list
  }

  // ─── 取消区域（已开通时展示）────────────────────────────────

  @Builder
  cancelArea() {
    Column({ space: 10 }) {
      Text('✅  当前已开通 Pro 会员')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#059669')
      Text('· 会员权益已全部解锁，尽情享用吧')
        .fontSize(13)
        .fontColor(AppSettings.mutedTextColor())
      Button('取消会员（演示用）')
        .width('100%')
        .height(42)
        .fontSize(14)
        .fontColor('#EF4444')
        .backgroundColor(AppSettings.cardColor())
        .border({ width: 1, color: '#FCA5A5' })
        .borderRadius(10)
        .margin({ top: 8 })
        .onClick(() => {
          AppSettings.cancelVip()
          AppStorage.setOrCreate<number>('vipVersion', new Date().getTime())
          this.reload()
          JhProgressHUD.showText('会员已取消')
        })
    }
    .width('100%')
    .padding(18)
    .backgroundColor(AppSettings.cardColor())
    .borderRadius(14)
    .border({ width: 1, color: '#D1FAE5' })
    .margin({ bottom: 16 })
  }
}

