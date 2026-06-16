import { router } from '@kit.ArkUI';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { UserDBManager } from '../../../common/UserDBManager';
import { UserModel } from '../../model/UserModel';
import { BaseNavigation, JhAESPreferencesUtils, JhProgressHUD, KColors, kUserDefault_UserInfo } from 'JhCommon';
import { AppSettings } from '../../../common/AppSettings';
import { CurrentUser } from '../../../common/CurrentUser';
import { MediaSync } from '../../../common/MediaSync';
import { MomentStore } from '../../../common/MomentStore';

const AVATARS: string[] = [
  'images/picture/touxiang.jpeg',
  'images/picture/touxiang_1.jpeg',
  'images/picture/touxiang_2.jpeg',
  'images/picture/touxiang_3.jpeg',
  'images/picture/touxiang_4.jpeg',
  'images/picture/touxiang_5.jpeg',
  'images/picture/touxiang_6.jpg'
];

@Extend(TextInput)
function profileInputStyle() {
  .height('46vp')
  .fontSize('17fp')
  .backgroundColor('#EEF3F8')
  .borderRadius('8vp')
  .padding({ left: '12vp', right: '12vp' })
  .width('100%')
}

@Entry
@Preview
@Component
struct EditProfilePage {
  @State userName: string = '';
  @State avatarUrl: string = AVATARS[0];
  @State signature: string = '';
  @State address: string = '';
  private userInfo: UserModel = new UserModel();

  aboutToAppear() {
    const localUser = JhAESPreferencesUtils.getModel(kUserDefault_UserInfo) as UserModel;
    if (localUser) {
      this.userInfo = localUser;
      this.userName = localUser.userName || '';
      this.avatarUrl = localUser.avatarUrl || AVATARS[0];
      this.signature = localUser.signature || '';
      this.address = localUser.address || '';
    }
  }

  build() {
    Column() {
      BaseNavigation({ title: AppSettings.t('editProfile'), bgColor: Color.Transparent })
      Scroll() {
        Column() {
          Text(AppSettings.t('avatar'))
            .fontSize('16fp')
            .fontColor('#182431')
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .margin({ top: '24vp', bottom: '12vp' })
          Row() {
            this.avatarImage(this.avatarUrl)
            Blank().width('12vp')
            Text(this.isPresetAvatar(this.avatarUrl) ? '当前使用内置头像' : '当前使用上传头像')
              .fontSize('15fp')
              .fontColor('#666666')
          }
          .width('100%')
          .padding('16vp')
          .backgroundColor(Color.White)
          .borderRadius('8vp')
          .margin({ bottom: '12vp' })
          Grid() {
            ForEach(AVATARS, (item: string) => {
              GridItem() {
                Stack({ alignContent: Alignment.BottomEnd }) {
                  Image($rawfile(item))
                    .width('62vp')
                    .height('62vp')
                    .borderRadius('10vp')
                    .objectFit(ImageFit.Cover)
                  if (this.avatarUrl === item) {
                    Text('✓')
                      .fontSize('16fp')
                      .fontColor(Color.White)
                      .textAlign(TextAlign.Center)
                      .width('22vp')
                      .height('22vp')
                      .backgroundColor(AppSettings.accentColor())
                      .borderRadius('11vp')
                  }
                }
                .onClick(() => {
                  this.avatarUrl = item;
                })
              }
            }, (item: string) => item)
          }
          .columnsTemplate('1fr 1fr 1fr 1fr')
          .rowsGap('14vp')
          .columnsGap('14vp')
          .width('100%')
          .padding('16vp')
          .backgroundColor(Color.White)
          .borderRadius('8vp')

          Button(AppSettings.t('pickAvatar'), { type: ButtonType.Normal })
            .width('100%')
            .height('42vp')
            .fontSize('16fp')
            .fontColor(AppSettings.accentColor())
            .backgroundColor(Color.White)
            .margin({ top: '12vp' })
            .onClick(() => {
              this.pickAvatar();
            })

          if (!this.isPresetAvatar(this.avatarUrl)) {
            Text('已选择本机图片')
              .fontSize('13fp')
              .fontColor('#8A8A8A')
              .width('100%')
              .margin({ top: '8vp' })
          }

          Text(AppSettings.t('displayName'))
            .fontSize('16fp')
            .fontColor('#182431')
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .margin({ top: '24vp', bottom: '12vp' })
          TextInput({ text: this.userName, placeholder: '请输入用户名' })
            .profileInputStyle()
            .onChange((value: string) => {
              this.userName = value.trim();
            })

          Text(AppSettings.t('signature'))
            .fontSize('16fp')
            .fontColor('#182431')
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .margin({ top: '24vp', bottom: '12vp' })
          TextInput({ text: this.signature, placeholder: '写一句个性签名' })
            .profileInputStyle()
            .onChange((value: string) => {
              this.signature = value;
            })

          Text(AppSettings.t('address'))
            .fontSize('16fp')
            .fontColor('#182431')
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .margin({ top: '24vp', bottom: '12vp' })
          TextInput({ text: this.address, placeholder: '填写联系地址' })
            .profileInputStyle()
            .onChange((value: string) => {
              this.address = value;
            })

          Button(AppSettings.t('save'), { type: ButtonType.Capsule })
            .width('100%')
            .height('44vp')
            .fontSize('16fp')
            .fontWeight(FontWeight.Medium)
            .backgroundColor(AppSettings.accentColor())
            .margin({ top: '32vp' })
            .onClick(() => {
              this.save();
            })
        }
        .padding({ left: '20vp', right: '20vp', bottom: '28vp' })
      }
      .layoutWeight(1)
    }
    .height('100%')
    .width('100%')
    .backgroundColor(AppSettings.pageBgColor())
  }

  @Builder
  avatarImage(path: string) {
    if (this.isPresetAvatar(path)) {
      Image($rawfile(path))
        .width('62vp')
        .height('62vp')
        .borderRadius('10vp')
        .objectFit(ImageFit.Cover)
    } else {
      Image(path)
        .width('62vp')
        .height('62vp')
        .borderRadius('10vp')
        .objectFit(ImageFit.Cover)
    }
  }

  async pickAvatar(): Promise<void> {
    const photoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
    photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
    photoSelectOptions.maxSelectNumber = 1;
    const photoPicker = new photoAccessHelper.PhotoViewPicker();
    const result = await photoPicker.select(photoSelectOptions);
    if (result.photoUris.length > 0) {
      this.avatarUrl = result.photoUris[0];
    }
  }

  async save(): Promise<void> {
    if (this.userName.length < 2) {
      JhProgressHUD.showText('用户名至少2位');
      return;
    }
    const oldUserId = CurrentUser.id(this.userInfo);
    const userId = this.userInfo.userID || this.userInfo.phone || this.userInfo.email || '';
    const syncedAvatarUrl = await MediaSync.syncImage(this.avatarUrl, 'avatar');
    const success = await UserDBManager.getInstance()
      .updateProfile(userId, this.userName, syncedAvatarUrl, this.signature, this.address);
    if (!success) {
      JhProgressHUD.showError('用户名已存在或保存失败');
      return;
    }

    this.userInfo.userName = this.userName;
    this.avatarUrl = syncedAvatarUrl;
    this.userInfo.avatarUrl = syncedAvatarUrl;
    this.userInfo.signature = this.signature;
    this.userInfo.address = this.address;
    JhAESPreferencesUtils.saveModel(kUserDefault_UserInfo, this.userInfo);
    AppStorage.SetOrCreate<string>('profileAvatarUrl', syncedAvatarUrl);
    AppStorage.SetOrCreate<string>('profileDisplayName', this.userName);
    AppStorage.SetOrCreate<string>('profileAccount',
      this.userInfo.phone || this.userInfo.userID || this.userInfo.email || '');
    AppStorage.SetOrCreate<string>('profileSignature', this.signature);
    AppStorage.SetOrCreate<number>('profileVersion', new Date().getTime());
    this.updateLocalMomentProfiles(oldUserId, CurrentUser.id(this.userInfo), this.userName, syncedAvatarUrl);
    await CurrentUser.registerOnline();
    JhProgressHUD.showSuccess('资料已更新');
    router.back();
  }

  updateLocalMomentProfiles(oldUserId: string, newUserId: string, name: string, avatarUrl: string): void {
    const moments: ESObject[] = MomentStore.getMoments();
    let changed = false;
    for (let i = 0; i < moments.length; i++) {
      const item: ESObject = moments[i];
      const authorId = String(item['authorId'] || '');
      if (authorId === oldUserId || authorId === newUserId) {
        item['authorId'] = newUserId;
        item['name'] = name;
        item['avatarUrl'] = avatarUrl;
        changed = true;
      }
    }
    if (changed) {
      MomentStore.saveMoments(moments);
    }
  }

  isPresetAvatar(path: string): boolean {
    return path.startsWith('images/');
  }
}
