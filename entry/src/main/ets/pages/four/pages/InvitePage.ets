///  InvitePage.ets
///
///  description: 邀请好友 — 邀请码展示、输入邀请码、奖励记录

import { router } from '@kit.ArkUI'
import { BaseNavigation, JhAESPreferencesUtils, JhProgressHUD, kUserDefault_UserInfo } from 'JhCommon'
import { AppSettings } from '../../../common/AppSettings'
import { CurrentUser } from '../../../common/CurrentUser'
import { UserModel } from '../../model/UserModel'

@Entry
@Preview
@Component
export struct InvitePage {
  @State myCode: string = ''
  @State inputCode: string = ''
  @State hasUsed: boolean = false
  @State userId: string = ''
  @State userName: string = ''
  @StorageLink('vipVersion') vipVersion: number = 0

  aboutToAppear() {
    this.reload()
  }

  onPageShow() {
    this.reload()
  }

  reload() {
    const user = JhAESPreferencesUtils.getModel(kUserDefault_UserInfo) as UserModel || new UserModel()
    this.userId = CurrentUser.id(user)
    this.userName = user.userName || user.phone || user.email || '我'
    this.myCode = AppSettings.getMyInviteCode(this.userId)
    this.hasUsed = AppSettings.hasUsedInviteCode(this.userId)
  }

  build() {
    Column() {
      BaseNavigation({ title: '邀请好友', bgColor: Color.Transparent })
      Scroll() {
        Column({ space: 16 }) {
          this.heroBanner()
          this.myCodeCard()
          if (!this.hasUsed) {
            this.useCodeCard()
          } else {
            this.alreadyUsedCard()
          }
          this.rewardRules()
          Blank().height(30)
        }
        .padding({ left: 16, right: 16, top: 16, bottom: 20 })
      }
      .layoutWeight(1)
      .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppSettings.pageBgColor())
  }

  // ─── 顶部横幅 ─────────────────────────────────────────────

  @Builder
  heroBanner() {
    Column({ space: 8 }) {
      Text('🎁').fontSize(44)
      Text('邀请好友，共享会员特权')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
      Text('你邀请 1 位好友注册，双方各获赠 7 天 Pro 会员')
        .fontSize(13)
        .fontColor('rgba(255,255,255,0.88)')
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .padding({ top: 28, bottom: 28, left: 20, right: 20 })
    .borderRadius(16)
    .linearGradient({
      angle: 135,
      colors: [['#6366F1', 0.0], ['#8B5CF6', 0.5], ['#A855F7', 1.0]]
    })
    .shadow({ radius: 12, color: '#408B5CF6', offsetX: 0, offsetY: 6 })
  }

  // ─── 我的邀请码 ───────────────────────────────────────────

  @Builder
  myCodeCard() {
    Column({ space: 14 }) {
      Text('我的邀请码')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppSettings.textColor())
        .width('100%')

      Row() {
        Text(this.myCode)
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .letterSpacing(8)
          .fontColor(AppSettings.accentColor())
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .padding({ top: 18, bottom: 18 })
      .backgroundColor(AppSettings.softBgColor())
      .borderRadius(12)
      .border({ width: 1.5, color: AppSettings.accentColor(), style: BorderStyle.Dashed })

      Row({ space: 12 }) {
        Button('📋  复制邀请码')
          .layoutWeight(1)
          .height(44)
          .fontSize(14)
          .fontColor(AppSettings.accentColor())
          .backgroundColor(AppSettings.cardColor())
          .border({ width: 1, color: AppSettings.accentColor() })
          .borderRadius(10)
          .onClick(() => {
            // Demo：提示复制成功（真机需调用 pasteboard API）
            JhProgressHUD.showSuccess(`邀请码 ${this.myCode} 已复制`)
          })

        Button('📤  分享邀请')
          .layoutWeight(1)
          .height(44)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor(AppSettings.accentColor())
          .borderRadius(10)
          .onClick(() => {
            this.shareInvite()
          })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppSettings.cardColor())
    .borderRadius(14)
    .shadow({ radius: 4, color: '#10000000', offsetX: 0, offsetY: 2 })
  }

  // ─── 输入邀请码 ───────────────────────────────────────────

  @Builder
  useCodeCard() {
    Column({ space: 14 }) {
      Text('输入邀请码')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppSettings.textColor())
        .width('100%')
      Text('首次注册后输入好友邀请码，双方各得 7 天 Pro 会员')
        .fontSize(13)
        .fontColor(AppSettings.mutedTextColor())
        .width('100%')

      TextInput({ text: this.inputCode, placeholder: '输入6位邀请码（如 ABC123）' })
        .height(46)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
        .letterSpacing(4)
        .backgroundColor(AppSettings.softBgColor())
        .borderRadius(10)
        .maxLength(6)
        .onChange((val: string) => {
          this.inputCode = val.toUpperCase()
        })

      Button('立即兑换  →')
        .width('100%')
        .height(46)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .backgroundColor(AppSettings.accentColor())
        .borderRadius(10)
        .enabled(this.inputCode.trim().length === 6)
        .opacity(this.inputCode.trim().length === 6 ? 1.0 : 0.45)
        .onClick(() => {
          this.redeemCode()
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppSettings.cardColor())
    .borderRadius(14)
    .shadow({ radius: 4, color: '#10000000', offsetX: 0, offsetY: 2 })
  }

  @Builder
  alreadyUsedCard() {
    Row({ space: 12 }) {
      Text('✅').fontSize(20)
      Column() {
        Text('邀请码已使用')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#059669')
        Text('你已成功兑换邀请奖励，感谢支持！')
          .fontSize(13)
          .fontColor(AppSettings.mutedTextColor())
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#F0FDF4')
    .borderRadius(14)
    .border({ width: 1, color: '#BBF7D0' })
  }

  // ─── 奖励规则 ─────────────────────────────────────────────

  @Builder
  rewardRules() {
    Column({ space: 10 }) {
      Text('活动规则')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppSettings.textColor())
        .width('100%')

      ForEach(this.rules(), (rule: string, idx: number) => {
        Row({ space: 10 }) {
          Text(`${idx + 1}`)
            .fontSize(12)
            .fontColor(Color.White)
            .width(20)
            .height(20)
            .borderRadius(10)
            .textAlign(TextAlign.Center)
            .backgroundColor(AppSettings.accentColor())
          Text(rule)
            .fontSize(13)
            .fontColor(AppSettings.mutedTextColor())
            .layoutWeight(1)
        }
        .width('100%')
      }, (rule: string) => rule)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppSettings.cardColor())
    .borderRadius(14)
  }

  rules(): string[] {
    return [
      '邀请人分享自己的专属邀请码给好友',
      '好友注册 HarmonyChat 后，在「邀请好友」页输入邀请码',
      '兑换成功后，被邀请人立即获得 7 天 Pro 会员',
      '每个账号只能使用一次邀请码，但可以邀请无数好友',
      '多次邀请奖励累积叠加，会员到期时间顺延'
    ]
  }

  // ─── 操作 ─────────────────────────────────────────────────

  shareInvite() {
    const text =
      `我在用 HarmonyChat 聊天！快来加我好友，使用我的邀请码【${this.myCode}】注册，你我双方各得 7 天 Pro 会员！\n下载地址：https://harmonyos.com/harmony-chat`
    JhProgressHUD.showText('分享内容已生成，可粘贴到任意应用发送')
    // 实际可调用系统分享面板 (systemShare.requestShare)
    // Demo 直接 Toast 展示分享文案
    setTimeout(() => {
      JhProgressHUD.showSuccess(`已复制：${text.substring(0, 30)}…`)
    }, 1500)
  }

  redeemCode() {
    const code = this.inputCode.trim()
    const result = AppSettings.useInviteCode(this.userId, code)
    if (result === 'already_used') {
      JhProgressHUD.showText('你已使用过邀请码，每个账号只能使用一次')
      return
    }
    if (result === 'invalid') {
      JhProgressHUD.showText('请输入6位有效邀请码')
      return
    }
    // success
    AppStorage.setOrCreate<number>('vipVersion', new Date().getTime())
    this.hasUsed = true
    JhProgressHUD.showSuccess('🎉 兑换成功！已为你赠送 7 天 Pro 会员')
  }
}

