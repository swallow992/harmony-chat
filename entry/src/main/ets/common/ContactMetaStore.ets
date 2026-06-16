import { JhAESPreferencesUtils } from 'JhCommon';
import { WxContactsModel } from '../pages/two/models/WxContactsModel';
import { CurrentUser } from './CurrentUser';

const CONTACT_META_KEY = 'jh_contact_meta_v1';

export class ContactMeta {
  userId: string = '';
  remark: string = '';
  label: string = '';
  isStar: boolean = false;
  isBlocked: boolean = false;
}

export class ContactMetaStore {
  public static getAll(): ContactMeta[] {
    const cache = JhAESPreferencesUtils.getModel(ContactMetaStore.getKey());
    if (cache && Array.isArray(cache)) {
      return cache as ContactMeta[];
    }
    return [];
  }

  public static get(userId: string): ContactMeta {
    const list = ContactMetaStore.getAll();
    const index = list.findIndex((item: ContactMeta) => item.userId === userId);
    if (index >= 0) {
      return list[index];
    }
    const meta = new ContactMeta();
    meta.userId = userId;
    return meta;
  }

  public static save(meta: ContactMeta): void {
    if (meta.userId === '') {
      return;
    }
    const list = ContactMetaStore.getAll();
    const index = list.findIndex((item: ContactMeta) => item.userId === meta.userId);
    if (index >= 0) {
      list[index] = meta;
    } else {
      list.push(meta);
    }
    JhAESPreferencesUtils.saveModel(ContactMetaStore.getKey(), list);
  }

  public static remove(userId: string): void {
    if (userId === '') {
      return;
    }
    const list = ContactMetaStore.getAll().filter((item: ContactMeta) => item.userId !== userId);
    JhAESPreferencesUtils.saveModel(ContactMetaStore.getKey(), list);
  }

  public static apply(model: WxContactsModel): WxContactsModel {
    const meta = ContactMetaStore.get(model.userId || model.phone || '');
    if (meta.remark !== '') {
      model.namePinyin = model.name || '';
      model.name = meta.remark;
    }
    if (meta.label !== '') {
      model.label = meta.label;
    }
    model.isStar = meta.isStar;
    model.isBlocked = meta.isBlocked;
    return model;
  }

  private static getKey(): string {
    return `${CONTACT_META_KEY}_${CurrentUser.id(CurrentUser.get())}`;
  }
}
