import { BaseNavigation, JhAESPreferencesUtils, JhProgressHUD, KColors, kUserDefault_UserInfo } from 'JhCommon';
import { router } from '@kit.ArkUI';
import { WxMinePage } from './pages/WxMinePage';
import { AppSettings } from '../../common/AppSettings';
import { CurrentUser } from '../../common/CurrentUser';
import { RelayService } from '../../common/RelayService';

@Entry
@Component
export struct FourPage {
  @State message: string = 'Four'

  aboutToAppear() {
    let useInfo = JhAESPreferencesUtils.getModel(kUserDefault_UserInfo)
    // console.log('useInfo: ', JSON.stringify(useInfo))
  }

  build() {
    Column() {
      WxMinePage()
      // this.body()
    }
    .height('100%')
    .width('100%')
    .backgroundColor(AppSettings.pageBgColor())
  }

  @Builder
  body() {
    Column() {
      BaseNavigation({ title: "Four", leftItem: {} })
      Button('退出登录').onClick((event: ClickEvent) => {
        this.exitLogin()
      })

      RelativeContainer() {
        Text(this.message)
          .id('FourPage')
          .fontSize(50)
          .fontWeight(FontWeight.Bold)
          .alignRules({
            center: { anchor: '__container__', align: VerticalAlign.Center },
            middle: { anchor: '__container__', align: HorizontalAlign.Center }
          })
      }
      .height('100%')
      .width('100%')
    }
  }

  async exitLogin(): Promise<void> {
    JhProgressHUD.showLoadingText('正在退出...')
    const userId = CurrentUser.id(CurrentUser.get())
    await RelayService.markOffline(userId)
    JhAESPreferencesUtils.delete(kUserDefault_UserInfo)
    router.replaceUrl({ url: 'pages/login/pages/LoginPage' })
    JhProgressHUD.hide()
  }
}
