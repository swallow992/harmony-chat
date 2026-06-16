import { router } from '@kit.ArkUI';
import { UserDBManager } from '../../../common/UserDBManager';
import { BaseNavigation, JhProgressHUD } from 'JhCommon';

const THEME_BLUE: ResourceColor = '#0A59F7';
const PAGE_BG: ResourceColor = '#F4F7FB';
const INPUT_BG: ResourceColor = '#EEF3F8';

@Extend(TextInput)
function registerInputStyle() {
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
struct RegisterPage {
  @State userName: string = '';
  @State phone: string = '';
  @State email: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';
  @State isShowProgress: boolean = false;

  build() {
    Column() {
      BaseNavigation({ title: '注册账号', bgColor: Color.Transparent })
      Scroll() {
        Column() {
          Text('创建统一账号')
            .fontSize('26fp')
            .fontWeight(FontWeight.Bold)
            .fontColor('#182431')
            .width('100%')
            .margin({ top: '28vp' })
          Text('填写后可使用密码、手机号验证码或邮箱验证码登录')
            .fontSize('14fp')
            .fontColor('#66717D')
            .width('100%')
            .margin({ top: '8vp', bottom: '18vp' })

          Column() {
            TextInput({ placeholder: '用户名' })
              .maxLength(20)
              .registerInputStyle()
              .onChange((value: string) => {
                this.userName = value.trim();
              })

            TextInput({ placeholder: '手机号' })
              .maxLength(11)
              .type(InputType.Number)
              .registerInputStyle()
              .onChange((value: string) => {
                this.phone = value.trim();
              })

            TextInput({ placeholder: '邮箱' })
              .registerInputStyle()
              .onChange((value: string) => {
                this.email = value.trim();
              })

            TextInput({ placeholder: '密码，至少6位' })
              .maxLength(16)
              .type(InputType.Password)
              .registerInputStyle()
              .onChange((value: string) => {
                this.password = value;
              })

            TextInput({ placeholder: '再次输入密码' })
              .maxLength(16)
              .type(InputType.Password)
              .registerInputStyle()
              .onChange((value: string) => {
                this.confirmPassword = value;
              })

            Button('立即注册', { type: ButtonType.Capsule })
              .width('100%')
              .height('44vp')
              .fontSize('16fp')
              .fontWeight(FontWeight.Medium)
              .backgroundColor(THEME_BLUE)
              .margin({ top: '28vp' })
              .onClick(() => {
                this.register();
              })

            Text('已有账号，返回登录')
              .fontColor(THEME_BLUE)
              .fontSize('15fp')
              .margin({ top: '18vp' })
              .onClick(() => {
                router.back();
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
        .padding({ left: '20vp', right: '20vp', bottom: '28vp' })
      }
      .layoutWeight(1)
    }
    .height('100%')
    .width('100%')
    .backgroundColor(PAGE_BG)
  }

  async register(): Promise<void> {
    if (this.userName.length < 2) {
      JhProgressHUD.showText('用户名至少2位');
      return;
    }
    if (this.phone.length !== 11) {
      JhProgressHUD.showText('请输入11位手机号');
      return;
    }
    if (!this.isEmail(this.email)) {
      JhProgressHUD.showText('请输入有效邮箱');
      return;
    }
    if (this.password.length < 6) {
      JhProgressHUD.showText('密码至少6位');
      return;
    }
    if (this.password !== this.confirmPassword) {
      JhProgressHUD.showText('两次输入的密码不一致');
      return;
    }

    this.isShowProgress = true;
    const success = await UserDBManager.getInstance().registerProfile(this.userName, this.phone, this.email, this.password);
    this.isShowProgress = false;
    if (!success) {
      JhProgressHUD.showError('用户名、手机号或邮箱已存在');
      return;
    }

    JhProgressHUD.showSuccess('注册成功');
    router.back();
  }

  isEmail(value: string): boolean {
    return value.indexOf('@') > 0 && value.indexOf('.') > value.indexOf('@') + 1;
  }
}
