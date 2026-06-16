import { router } from '@kit.ArkUI';
import { UserDBManager } from '../../../common/UserDBManager';
import { BaseNavigation, JhProgressHUD } from 'JhCommon';

const THEME_BLUE: ResourceColor = '#0A59F7';
const PAGE_BG: ResourceColor = '#F4F7FB';
const INPUT_BG: ResourceColor = '#EEF3F8';

@Extend(TextInput)
function passwordInputStyle() {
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
struct FindPwdPage {
  @State identifier: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';
  @State isShowProgress: boolean = false;

  build() {
    Column() {
      BaseNavigation({ title: '修改密码', bgColor: Color.Transparent })
      Scroll() {
        Column() {
          Text('重置登录密码')
            .fontSize('26fp')
            .fontWeight(FontWeight.Bold)
            .fontColor('#182431')
            .width('100%')
            .margin({ top: '28vp' })
          Text('可使用用户名、手机号或邮箱验证账号')
            .fontSize('14fp')
            .fontColor('#66717D')
            .width('100%')
            .margin({ top: '8vp', bottom: '18vp' })

          Column() {
            TextInput({ placeholder: '用户名 / 手机号 / 邮箱' })
              .passwordInputStyle()
              .onChange((value: string) => {
                this.identifier = value.trim();
              })

            TextInput({ placeholder: '请输入新密码' })
              .maxLength(16)
              .type(InputType.Password)
              .passwordInputStyle()
              .onChange((value: string) => {
                this.password = value;
              })

            TextInput({ placeholder: '再次输入新密码' })
              .maxLength(16)
              .type(InputType.Password)
              .passwordInputStyle()
              .onChange((value: string) => {
                this.confirmPassword = value;
              })

            Button('确认修改', { type: ButtonType.Capsule })
              .width('100%')
              .height('44vp')
              .fontSize('16fp')
              .fontWeight(FontWeight.Medium)
              .backgroundColor(THEME_BLUE)
              .margin({ top: '28vp' })
              .onClick(() => {
                this.updatePassword();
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

  async updatePassword(): Promise<void> {
    if (this.identifier === '') {
      JhProgressHUD.showText('请输入账号信息');
      return;
    }
    if (this.password.length < 6) {
      JhProgressHUD.showText('新密码至少6位');
      return;
    }
    if (this.password !== this.confirmPassword) {
      JhProgressHUD.showText('两次输入的密码不一致');
      return;
    }

    this.isShowProgress = true;
    const success = await UserDBManager.getInstance().updatePassword(this.identifier, this.password);
    this.isShowProgress = false;
    if (!success) {
      JhProgressHUD.showError('账号不存在');
      return;
    }

    JhProgressHUD.showSuccess('修改成功');
    router.back();
  }
}
