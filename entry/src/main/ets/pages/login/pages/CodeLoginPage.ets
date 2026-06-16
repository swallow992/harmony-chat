import { router } from '@kit.ArkUI';
import { UserDBManager } from '../../../common/UserDBManager';
import { BaseNavigation, JhCountDownBtn, JhProgressHUD } from 'JhCommon';
import { JhAESPreferencesUtils, kUserDefault_UserInfo } from 'JhCommon';

const THEME_BLUE: ResourceColor = '#0A59F7';
const PAGE_BG: ResourceColor = '#F4F7FB';
const INPUT_BG: ResourceColor = '#EEF3F8';
const DEMO_CODE: string = '123456';

@Extend(TextInput)
function codeInputStyle() {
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
@Preview
@Component
struct CodeLoginPage {
  @State mode: number = 0;
  @State identifier: string = '';
  @State code: string = '';
  @State isShowProgress: boolean = false;

  build() {
    Column() {
      BaseNavigation({ title: '', bgColor: Color.Transparent })
      Column() {
        Text('验证码登录')
          .fontSize('26fp')
          .fontWeight(FontWeight.Bold)
          .fontColor('#182431')
          .width('100%')
          .margin({ top: '42vp' })
        Text('使用注册手机号或邮箱接收演示验证码')
          .fontSize('14fp')
          .fontColor('#66717D')
          .width('100%')
          .margin({ top: '8vp', bottom: '18vp' })

        Column() {
          Row({ space: 8 }) {
            this.modeButton('手机号', 0)
            this.modeButton('邮箱', 1)
          }
          .width('100%')
          .padding('4vp')
          .backgroundColor('#E8EEF5')
          .borderRadius('10vp')

          if (this.mode === 0) {
            TextInput({ placeholder: '注册手机号' })
              .maxLength(11)
              .type(InputType.Number)
              .codeInputStyle()
              .onChange((value: string) => {
                this.identifier = value.trim();
              })
          } else {
            TextInput({ placeholder: '注册邮箱' })
              .codeInputStyle()
              .onChange((value: string) => {
                this.identifier = value.trim();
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

          Button('登录', { type: ButtonType.Capsule })
            .width('100%')
            .height('44vp')
            .fontSize('16fp')
            .fontWeight(FontWeight.Medium)
            .backgroundColor(THEME_BLUE)
            .margin({ top: '28vp' })
            .onClick(() => {
              this.login();
            })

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
        .backgroundColor(Color.White)
        .borderRadius('8vp')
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
      .fontColor(this.mode === index ? THEME_BLUE : '#65717D')
      .fontWeight(this.mode === index ? FontWeight.Medium : FontWeight.Regular)
      .textAlign(TextAlign.Center)
      .height('34vp')
      .layoutWeight(1)
      .backgroundColor(this.mode === index ? Color.White : Color.Transparent)
      .borderRadius('8vp')
      .onClick(() => {
        this.mode = index;
      })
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
    if (!this.validateIdentifier()) {
      return false;
    }
    const exists = await UserDBManager.getInstance().userExists(this.identifier);
    if (!exists) {
      JhProgressHUD.showError('该账号未注册');
      return false;
    }
    JhProgressHUD.showText(`验证码已发送，演示码：${DEMO_CODE}`);
    return true;
  }

  async login(): Promise<void> {
    if (!this.validateIdentifier()) {
      return;
    }
    if (this.code !== DEMO_CODE) {
      JhProgressHUD.showText(`请输入演示验证码 ${DEMO_CODE}`);
      return;
    }

    this.isShowProgress = true;
    const exists = await UserDBManager.getInstance().userExists(this.identifier);
    this.isShowProgress = false;
    if (!exists) {
      JhProgressHUD.showError('该账号未注册');
      return;
    }

    const userInfo = await UserDBManager.getInstance().getUser(this.identifier);
    if (userInfo === null) {
      JhProgressHUD.showError('用户资料读取失败');
      return;
    }
    userInfo.token = `code_${Date.now()}`;
    if (!userInfo.avatarUrl) {
      userInfo.avatarUrl = 'images/picture/touxiang.jpeg';
    }
    JhAESPreferencesUtils.saveModel(kUserDefault_UserInfo, userInfo);
    JhProgressHUD.showSuccess('登录成功');
    router.replaceUrl({ url: 'pages/Index' });
  }

  validateIdentifier(): boolean {
    if (this.mode === 0 && this.identifier.length !== 11) {
      JhProgressHUD.showText('请输入11位手机号');
      return false;
    }
    if (this.mode === 1 && (this.identifier.indexOf('@') < 1 || this.identifier.indexOf('.') < 3)) {
      JhProgressHUD.showText('请输入有效邮箱');
      return false;
    }
    return true;
  }
}
