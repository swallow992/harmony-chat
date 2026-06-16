import { router } from '@kit.ArkUI';
import { UserDBManager } from '../../../common/UserDBManager';
import { UserModel } from '../../model/UserModel';
import { JhAESPreferencesUtils, JhCountDownBtn, JhProgressHUD, kUserDefault_UserInfo } from 'JhCommon';

const THEME_BLUE: ResourceColor = '#0A59F7';
const PAGE_BG: ResourceColor = '#F4F7FB';
const CARD_BG: ResourceColor = '#FFFFFF';
const INPUT_BG: ResourceColor = '#EEF3F8';
const DEMO_CODE: string = '123456';

@Extend(TextInput)
function accountInputStyle() {
  .placeholderColor('#8A96A3')
  .height('46vp')
  .fontSize('17fp')
  .backgroundColor(INPUT_BG)
  .borderRadius('8vp')
  .padding({ left: '12vp', right: '12vp' })
  .width('100%')
  .margin({ top: '12vp' })
}

@Entry
@Component
export struct LoginPage {
  @State loginMode: number = 0;
  @State account: string = '';
  @State password: string = '';
  @State codeTarget: string = '';
  @State code: string = '';
  @State isShowProgress: boolean = false;

  build() {
    Scroll() {
      Column() {
        Image($r('app.media.logo'))
          .width('76vp')
          .height('76vp')
          .margin({ top: '72vp', bottom: '12vp' })
        Text('欢迎回来')
          .fontSize('28fp')
          .fontWeight(FontWeight.Bold)
          .fontColor('#182431')
        Text('一个账号资料可用于密码、短信和邮箱验证码登录')
          .fontSize('14fp')
          .fontColor('#66717D')
          .textAlign(TextAlign.Center)
          .margin({ top: '8vp', bottom: '24vp' })

        Column() {
          Row({ space: 8 }) {
            this.modeButton('密码登录', 0)
            this.modeButton('短信登录', 1)
            this.modeButton('邮箱登录', 2)
          }
          .width('100%')
          .padding('4vp')
          .backgroundColor('#E8EEF5')
          .borderRadius('10vp')

          if (this.loginMode === 0) {
            this.passwordLoginForm()
          } else {
            this.codeLoginForm()
          }

          Button(this.loginMode === 0 ? '登录' : '验证码登录', { type: ButtonType.Capsule })
            .width('100%')
            .height('44vp')
            .fontSize('16fp')
            .fontWeight(FontWeight.Medium)
            .backgroundColor(THEME_BLUE)
            .margin({ top: '28vp', bottom: '12vp' })
            .onClick(() => {
              this.login();
            })

          Row() {
            Text('忘记密码')
              .fontColor(THEME_BLUE)
              .fontSize('15fp')
              .onClick(() => {
                router.pushUrl({ url: 'pages/login/pages/FindPwdPage' });
              })
            Text('注册账号')
              .fontColor(THEME_BLUE)
              .fontSize('15fp')
              .fontWeight(FontWeight.Medium)
              .onClick(() => {
                router.pushUrl({ url: 'pages/login/pages/RegisterPage' });
              })
          }
          .justifyContent(FlexAlign.SpaceBetween)
          .width('100%')

          if (this.isShowProgress) {
            LoadingProgress()
              .color('#182431')
              .width('28vp')
              .height('28vp')
              .margin({ top: '18vp' })
          }
        }
        .width('100%')
        .padding('18vp')
        .backgroundColor(CARD_BG)
        .borderRadius('8vp')
        .shadow({
          radius: 16,
          color: '#1A1D2333',
          offsetX: 0,
          offsetY: 6
        })

        Blank().height('32vp')
      }
      .width('100%')
      .padding({ left: '20vp', right: '20vp' })
    }
    .height('100%')
    .width('100%')
    .backgroundColor(PAGE_BG)
  }

  @Builder
  modeButton(title: string, index: number) {
    Text(title)
      .fontSize('14fp')
      .fontWeight(this.loginMode === index ? FontWeight.Medium : FontWeight.Regular)
      .fontColor(this.loginMode === index ? THEME_BLUE : '#65717D')
      .textAlign(TextAlign.Center)
      .height('34vp')
      .layoutWeight(1)
      .backgroundColor(this.loginMode === index ? Color.White : Color.Transparent)
      .borderRadius('8vp')
      .onClick(() => {
        this.loginMode = index;
      })
  }

  @Builder
  passwordLoginForm() {
    TextInput({ placeholder: '用户名 / 手机号 / 邮箱' })
      .accountInputStyle()
      .onChange((value: string) => {
        this.account = value.trim();
      })
    TextInput({ placeholder: '密码' })
      .maxLength(16)
      .type(InputType.Password)
      .accountInputStyle()
      .onChange((value: string) => {
        this.password = value;
      })
  }

  @Builder
  codeLoginForm() {
    if (this.loginMode === 1) {
      TextInput({ placeholder: '注册手机号' })
        .maxLength(11)
        .type(InputType.Number)
        .accountInputStyle()
        .onChange((value: string) => {
          this.codeTarget = value.trim();
        })
    } else {
      TextInput({ placeholder: '注册邮箱' })
        .accountInputStyle()
        .onChange((value: string) => {
          this.codeTarget = value.trim();
        })
    }

    Row() {
      TextInput({ placeholder: '验证码' })
        .maxLength(6)
        .type(InputType.Number)
        .height('46vp')
        .fontSize('17fp')
        .backgroundColor(INPUT_BG)
        .padding({ left: '12vp' })
        .layoutWeight(1)
        .onChange((value: string) => {
          this.code = value;
        })
      this.codeButton()
    }
    .width('100%')
    .height('46vp')
    .backgroundColor(INPUT_BG)
    .borderRadius('8vp')
    .margin({ top: '12vp' })
  }

  @Builder
  codeButton() {
    JhCountDownBtn({
      getCodeText: '获取验证码',
      resendAfterText: '重新获取',
      showBorder: true,
      textColor: THEME_BLUE,
      btnBorderColor: THEME_BLUE,
      getVCode: (): Promise<boolean> => {
        return this.sendCode();
      }
    })
  }

  async sendCode(): Promise<boolean> {
    if (!this.validateCodeTarget()) {
      return false;
    }
    const exists = await UserDBManager.getInstance().userExists(this.codeTarget);
    if (!exists) {
      JhProgressHUD.showError('该账号未注册');
      return false;
    }
    JhProgressHUD.showText(`验证码已发送，演示码：${DEMO_CODE}`);
    return true;
  }

  async login(): Promise<void> {
    if (this.loginMode === 0) {
      await this.passwordLogin();
      return;
    }
    await this.codeLogin();
  }

  async passwordLogin(): Promise<void> {
    if (this.account === '' || this.password === '') {
      JhProgressHUD.showText('账号和密码不能为空');
      return;
    }

    this.isShowProgress = true;
    const success = await UserDBManager.getInstance().login(this.account, this.password);
    this.isShowProgress = false;
    if (!success) {
      JhProgressHUD.showError('账号或密码错误');
      return;
    }
    const userInfo = await UserDBManager.getInstance().getUser(this.account);
    if (userInfo === null) {
      JhProgressHUD.showError('用户资料读取失败');
      return;
    }
    this.saveLoginInfo(userInfo, '密码登录');
  }

  async codeLogin(): Promise<void> {
    if (!this.validateCodeTarget()) {
      return;
    }
    if (this.code !== DEMO_CODE) {
      JhProgressHUD.showText(`请输入演示验证码 ${DEMO_CODE}`);
      return;
    }

    this.isShowProgress = true;
    const exists = await UserDBManager.getInstance().userExists(this.codeTarget);
    this.isShowProgress = false;
    if (!exists) {
      JhProgressHUD.showError('该账号未注册');
      return;
    }
    const userInfo = await UserDBManager.getInstance().getUser(this.codeTarget);
    if (userInfo === null) {
      JhProgressHUD.showError('用户资料读取失败');
      return;
    }
    this.saveLoginInfo(userInfo, this.loginMode === 1 ? '短信登录' : '邮箱登录');
  }

  validateCodeTarget(): boolean {
    if (this.loginMode === 1 && this.codeTarget.length !== 11) {
      JhProgressHUD.showText('请输入11位手机号');
      return false;
    }
    if (this.loginMode === 2 && (this.codeTarget.indexOf('@') < 1 || this.codeTarget.indexOf('.') < 3)) {
      JhProgressHUD.showText('请输入有效邮箱');
      return false;
    }
    return true;
  }

  saveLoginInfo(userInfo: UserModel, loginType: string): void {
    userInfo.token = `${loginType}_${Date.now()}`;
    if (!userInfo.avatarUrl) {
      userInfo.avatarUrl = 'images/picture/touxiang.jpeg';
    }
    JhAESPreferencesUtils.saveModel(kUserDefault_UserInfo, userInfo);
    JhProgressHUD.showSuccess(`${loginType}成功`);
    router.replaceUrl({ url: 'pages/Index' });
  }
}
