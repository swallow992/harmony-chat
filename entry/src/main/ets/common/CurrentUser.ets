import { JhAESPreferencesUtils, kUserDefault_UserInfo } from 'JhCommon';
import { UserModel } from '../pages/model/UserModel';
import { RelayService, RelayUser } from './RelayService';

export class CurrentUser {
  public static get(): UserModel {
    const user = JhAESPreferencesUtils.getModel(kUserDefault_UserInfo) as UserModel;
    return user || new UserModel();
  }

  public static id(user: UserModel): string {
    if (user.phone && user.phone !== '') {
      return user.phone;
    }
    if (user.email && user.email !== '') {
      return user.email;
    }
    if (user.userName && user.userName !== '') {
      return user.userName;
    }
    if (user.userID && user.userID !== '') {
      return `local-${user.userID}`;
    }
    return 'local-user';
  }

  public static displayName(user: UserModel): string {
    if (user.userName && user.userName !== '') {
      return user.userName;
    }
    if (user.phone && user.phone !== '') {
      return user.phone;
    }
    if (user.email && user.email !== '') {
      return user.email;
    }
    return '未设置用户名';
  }

  public static avatar(user: UserModel): string {
    return user.avatarUrl && user.avatarUrl !== '' ? user.avatarUrl : 'images/picture/touxiang.jpeg';
  }

  public static toRelayUser(user: UserModel): RelayUser {
    const relayUser = new RelayUser();
    relayUser.id = CurrentUser.id(user);
    relayUser.name = CurrentUser.displayName(user);
    relayUser.phone = user.phone || '';
    relayUser.avatarUrl = CurrentUser.avatar(user);
    relayUser.signature = user.signature || '';
    relayUser.address = user.address || '';
    return relayUser;
  }

  public static async registerOnline(): Promise<RelayUser> {
    const relayUser = CurrentUser.toRelayUser(CurrentUser.get());
    await RelayService.registerUser(relayUser);
    return relayUser;
  }
}
