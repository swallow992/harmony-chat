import { common } from '@kit.AbilityKit';
import { BaseTabBar } from './BaseTabBar';
import { LoginPage } from './login/pages/LoginPage';
import { UserDBManager } from '../common/UserDBManager';
import { JhAESPreferencesUtils, kUserDefault_UserInfo } from 'JhCommon';
import { JhAlert, JhDialog, JhProgressHUD } from 'JhCommon';

@Entry
@Component
struct Index {
  aboutToAppear() {
    const uiContext: UIContext = this.getUIContext();
    JhDialog.initConfig(uiContext);
    JhProgressHUD.initUIConfig(uiContext);
    JhAlert.initConfig();

    const context = uiContext.getHostContext() as common.UIAbilityContext;
    if (context) {
      UserDBManager.getInstance().initRdb(context);
    }
  }

  build() {
    Column() {
      if (this.switchRootPage() === 'BaseTabBar') {
        BaseTabBar()
      } else {
        LoginPage()
      }
    }
    .backgroundColor('#eeeeee')
    .width('100%')
    .height('100%')
  }

  switchRootPage(): 'BaseTabBar' | 'LoginPage' {
    const userInfo = JhAESPreferencesUtils.getModel(kUserDefault_UserInfo);
    if (userInfo) {
      console.log('local userInfo', JSON.stringify(userInfo));
      return 'BaseTabBar';
    }
    return 'LoginPage';
  }
}
