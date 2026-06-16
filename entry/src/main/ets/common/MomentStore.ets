import { JhAESPreferencesUtils } from 'JhCommon';
import { CurrentUser } from './CurrentUser';

const MOMENTS_KEY = 'jh_activity_moments_v2';

export class MomentStore {
  public static getMoments(): ESObject[] {
    const cache = JhAESPreferencesUtils.getModel(MomentStore.getKey());
    if (cache && Array.isArray(cache)) {
      return cache as ESObject[];
    }
    return [];
  }

  public static saveMoments(data: ESObject[]): void {
    JhAESPreferencesUtils.saveModel(MomentStore.getKey(), data);
  }

  private static getKey(): string {
    return `${MOMENTS_KEY}_${CurrentUser.id(CurrentUser.get())}`;
  }
}
