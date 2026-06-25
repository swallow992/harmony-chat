import { router } from '@kit.ArkUI'
import { BaseNavigation, JhAESPreferencesUtils, JhAlert, JhPickerTool, JhProgressHUD, kUserDefault_UserInfo } from 'JhCommon'
import { AppSettings, AppSettingsModel } from '../../../common/AppSettings'
import { RelayService } from '../../../common/RelayService'
import { CurrentUser } from '../../../common/CurrentUser'

@Extend(TextInput)
function settingInputStyle() {
  .height('42vp')
  .fontSize('15fp')
  .backgroundColor('#F4F7FB')
  .borderRadius('6vp')
  .padding({ left: '10vp', right: '10vp' })
}

@Entry
@Preview
@Component
export struct SetPage {
  @State settings: AppSettingsModel = new AppSettingsModel()
  @State relayUrl: string = ''

  aboutToAppear() {
    this.settings = AppSettings.get()
    this.relayUrl = this.settings.relayUrl
  }

  build() {
    Column() {
      BaseNavigation({ title: AppSettings.t('settings'), bgColor: Color.Transparent })

      Scroll() {
        Column() {
          this.settingRow(AppSettings.t('theme'), this.themeText(), (): void => this.chooseTheme())
          this.settingRow(AppSettings.t('language'), this.languageText(), (): void => this.chooseLanguage())

          Column() {
            Text(AppSettings.t('relayUrl'))
              .fontSize('16fp')
              .fontColor('#182431')
              .width('100%')
            Text('本机两个项目可用 http://127.0.0.1:8787；真机或局域网设备请填 http://电脑局域网IP:8787，并用 -HostName 0.0.0.0 启动服务。')
              .fontSize('12fp')
              .fontColor(AppSettings.mutedTextColor())
              .margin({ top: '6vp' })
              .width('100%')
            TextInput({ text: this.relayUrl, placeholder: 'http://127.0.0.1:8787' })
              .settingInputStyle()
              .margin({ top: '10vp' })
              .onChange((value: string) => {
                this.relayUrl = value
                AppSettings.setRelayUrl(value)
              })
            Row({ space: 10 }) {
              Button('保存地址')
                .height('38vp')
                .layoutWeight(1)
                .backgroundColor(AppSettings.accentColor())
                .onClick(() => {
                  AppSettings.setRelayUrl(this.relayUrl)
                  JhProgressHUD.showSuccess('已保存')
                })
              Button('测试连接')
                .height('38vp')
                .layoutWeight(1)
                .fontColor(AppSettings.accentColor())
                .backgroundColor(Color.White)
                .onClick(() => {
                  this.testRelay()
                })
            }
            .margin({ top: '12vp' })
          }
          .width('100%')
          .padding('16vp')
          .backgroundColor(Color.White)
          .margin({ top: '8vp' })

          this.settingRow(AppSettings.t('cache'), '', (): void => {
            JhProgressHUD.showSuccess('缓存已清理')
          })
          this.settingRow(AppSettings.t('about'), '', (): void => this.showAbout())
          this.settingRow(AppSettings.t('logout'), '', (): void => this.confirmLogout(), Color.Red)
        }
      }
      .layoutWeight(1)
      .backgroundColor(AppSettings.softBgColor())
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppSettings.softBgColor())
  }

  @Builder
  settingRow(title: string, value: string, action: () => void, color: ResourceColor = '#182431') {
    Row() {
      Text(title)
        .fontSize('16fp')
        .fontColor(color)
      Blank()
      if (value !== '') {
        Text(value)
          .fontSize('14fp')
          .fontColor('#8A8A8A')
          .margin({ right: '8vp' })
      }
      Image($rawfile('JhForm/ic_arrow_right.svg'))
        .width('22vp')
        .height('22vp')
    }
    .width('100%')
    .height('54vp')
    .padding({ left: '16vp', right: '12vp' })
    .backgroundColor(Color.White)
    .onClick(action)
  }

  chooseTheme() {
    const isPro = AppSettings.isPro()
    const themeOptions = isPro
      ? ['清爽蓝色', '经典绿色', '✨ 优雅紫色 · Pro']
      : ['清爽蓝色', '经典绿色', '🔒 优雅紫色（Pro 专属）']
    JhPickerTool.showBottomSheet({
      title: AppSettings.t('theme'),
      data: themeOptions,
      clickCallback: (index: number) => {
        if (index === 2 && !isPro) {
          JhProgressHUD.showText('优雅紫色为 Pro 会员专属主题')
          setTimeout(() => {
            router.pushUrl({ url: 'pages/four/pages/VipPage' })
          }, 1000)
          return
        }
        const themes = ['modern', 'wechat', 'purple']
        AppSettings.setTheme(themes[index])
        this.settings = AppSettings.get()
        JhProgressHUD.showSuccess('主题已更新')
        router.replaceUrl({ url: 'pages/Index' })
      }
    })
  }

  chooseLanguage() {
    JhPickerTool.showBottomSheet({
      title: AppSettings.t('language'),
      data: ['中文', 'English'],
      clickCallback: (index: number) => {
        AppSettings.setLanguage(index === 1 ? 'en' : 'zh')
        this.settings = AppSettings.get()
        JhProgressHUD.showSuccess(index === 1 ? 'Language updated' : '语言已更新')
        router.replaceUrl({ url: 'pages/Index' })
      }
    })
  }

  async testRelay(): Promise<void> {
    AppSettings.setRelayUrl(this.relayUrl)
    JhProgressHUD.showLoadingText('正在连接...')
    const ok = await RelayService.health()
    JhProgressHUD.hide()
    if (ok) {
      JhProgressHUD.showSuccess('中转服务可用')
    } else {
      JhProgressHUD.showError('连接失败，请确认服务已启动')
    }
  }

  showAbout() {
    JhAlert.showSystemAlert({
      title: AppSettings.t('about'),
      message: '这是一个本地聊天工具，支持本机/局域网中转消息、动态发布、主题和语言设置。'
    })
  }

  confirmLogout() {
    JhAlert.showSystemAlert({
      title: '提示',
      message: '确认要退出登录吗',
      onConfirm: () => {
        this.exitLogin()
      }
    })
  }

  async exitLogin(): Promise<void> {
    JhProgressHUD.showLoadingText('正在退出...')
    const userId = CurrentUser.id(CurrentUser.get())
    await RelayService.markOffline(userId)
    JhAESPreferencesUtils.delete(kUserDefault_UserInfo)
    AppStorage.SetOrCreate<string>('profileAvatarUrl', '')
    AppStorage.SetOrCreate<string>('profileDisplayName', '')
    AppStorage.SetOrCreate<string>('profileAccount', '')
    AppStorage.SetOrCreate<string>('profileSignature', '')
    AppStorage.SetOrCreate<number>('profileVersion', new Date().getTime())
    router.replaceUrl({ url: 'pages/Index' })
    JhProgressHUD.hide()
  }

  themeText(): string {
    if (this.settings.theme === 'wechat') { return '经典绿色' }
    if (this.settings.theme === 'purple') { return '✨ 优雅紫色' }
    return '清爽蓝色'
  }

  languageText(): string {
    return this.settings.language === 'en' ? 'English' : '中文'
  }
}
