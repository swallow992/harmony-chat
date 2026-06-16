import axios, { AxiosResponse } from '@ohos/axios';
import { AppSettings } from './AppSettings';

export class RelayMessage {
  id: number = 0;
  room: string = '';
  senderId: string = '';
  sender: string = '';
  content: string = '';
  time: string = '';
}

export class RelayMomentComment {
  id: number = 0;
  userId: string = '';
  userName: string = '';
  text: string = '';
  time: string = '';
}

export class RelayMoment {
  id: number = 0;
  authorId: string = '';
  author: string = '';
  avatarUrl: string = '';
  content: string = '';
  images: string[] = [];
  likes: string[] = [];
  likeUserIds: string[] = [];
  likeUserNames: string[] = [];
  comments: RelayMomentComment[] = [];
  time: string = '';
}

export class RelayUser {
  id: string = '';
  name: string = '';
  phone: string = '';
  avatarUrl: string = '';
  signature: string = '';
  address: string = '';
  time: string = '';
  online: boolean = false;
  lastSeen: number = 0;
}

export class RelayFriendRequest {
  id: number = 0;
  fromId: string = '';
  fromName: string = '';
  fromAvatarUrl: string = '';
  toId: string = '';
  toName: string = '';
  status: string = 'pending';
  time: string = '';
}

export class RelaySession {
  room: string = '';
  peerId: string = '';
  peerName: string = '';
  peerAvatarUrl: string = '';
  subtitle: string = '';
  time: string = '';
  type: string = 'direct';
}

export class RelayGroup {
  id: string = '';
  name: string = '';
  ownerId: string = '';
  ownerName: string = '';
  avatarUrl: string = '';
  members: string[] = [];
  memberCount: number = 0;
  joined: boolean = false;
  time: string = '';
}

class RelayMessagePayload {
  room: string = '';
  senderId: string = '';
  sender: string = '';
  content: string = '';
  time: string = '';
}

class RelayMomentPayload {
  authorId: string = '';
  author: string = '';
  avatarUrl: string = '';
  content: string = '';
  images: string[] = [];
  time: string = '';
}

class RelayUserPayload {
  id: string = '';
  name: string = '';
  phone: string = '';
  avatarUrl: string = '';
  signature: string = '';
  address: string = '';
  time: string = '';
}

class RelayOfflinePayload {
  userId: string = '';
}

class RelayMediaPayload {
  fileName: string = '';
  mimeType: string = '';
  base64: string = '';
}

class RelayMomentDeletePayload {
  momentId: number = 0;
  userId: string = '';
}

class RelayMomentCommentDeletePayload {
  momentId: number = 0;
  commentId: number = 0;
  userId: string = '';
}

class RelayGroupPayload {
  groupId: string = '';
  name: string = '';
  ownerId: string = '';
  ownerName: string = '';
  userId: string = '';
  userName: string = '';
  avatarUrl: string = '';
  time: string = '';
}

class RelayFriendRequestPayload {
  fromId: string = '';
  fromName: string = '';
  fromAvatarUrl: string = '';
  toId: string = '';
  toName: string = '';
  time: string = '';
}

class RelayAcceptFriendPayload {
  requestId: number = 0;
  userId: string = '';
}

class RelayFriendDeletePayload {
  userId: string = '';
  friendId: string = '';
}

class RelayMomentActionPayload {
  momentId: number = 0;
  userId: string = '';
  userName: string = '';
  text: string = '';
  time: string = '';
}

class RelayQueryParams {
  room?: string = '';
  after: number = 0;
  userId?: string = '';
  exclude?: string = '';
  q?: string = '';
  status?: string = '';
  scope?: string = '';
  online?: string = '';
}

class RelayQueryConfig {
  params: RelayQueryParams = new RelayQueryParams();
}

export class RelayService {
  public static async registerUser(user: RelayUser): Promise<boolean> {
    try {
      const payload = new RelayUserPayload();
      payload.id = user.id;
      payload.name = user.name;
      payload.phone = user.phone;
      payload.avatarUrl = user.avatarUrl;
      payload.signature = user.signature;
      payload.address = user.address;
      payload.time = RelayService.currentTime();
      await axios.post(`${RelayService.baseUrl()}/users`, payload) as AxiosResponse;
      return true;
    } catch (err) {
      console.error(`[RelayService] registerUser failed: ${JSON.stringify(err)}`);
      return false;
    }
  }

  public static async uploadMedia(fileName: string, mimeType: string, base64: string): Promise<string> {
    try {
      const payload = new RelayMediaPayload();
      payload.fileName = fileName;
      payload.mimeType = mimeType;
      payload.base64 = base64;
      const res: AxiosResponse = await axios.post(`${RelayService.baseUrl()}/media`, payload);
      const body: ESObject = res.data as ESObject;
      const data: ESObject = body['data'] as ESObject;
      return data['url'] as string || '';
    } catch (err) {
      console.error(`[RelayService] uploadMedia failed: ${JSON.stringify(err)}`);
      return '';
    }
  }

  public static async fetchUsers(excludeId: string, keyword: string = '', onlineOnly: boolean = false): Promise<RelayUser[]> {
    try {
      const config = new RelayQueryConfig();
      config.params.exclude = excludeId;
      config.params.q = keyword;
      config.params.online = onlineOnly ? '1' : '';
      const res: AxiosResponse = await axios.get(`${RelayService.baseUrl()}/users`, config);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelayUser[];
    } catch (err) {
      console.error(`[RelayService] fetchUsers failed: ${JSON.stringify(err)}`);
      return [];
    }
  }

  public static async markOffline(userId: string): Promise<boolean> {
    if (userId === '') {
      return true;
    }
    try {
      const payload = new RelayOfflinePayload();
      payload.userId = userId;
      await axios.post(`${RelayService.baseUrl()}/users/offline`, payload) as AxiosResponse;
      return true;
    } catch (err) {
      console.error(`[RelayService] markOffline failed: ${JSON.stringify(err)}`);
      return false;
    }
  }

  public static async fetchGroups(userId: string, keyword: string = '', scope: string = 'all'): Promise<RelayGroup[]> {
    try {
      const config = new RelayQueryConfig();
      config.params.userId = userId;
      config.params.q = keyword;
      config.params.scope = scope;
      const res: AxiosResponse = await axios.get(`${RelayService.baseUrl()}/groups`, config);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelayGroup[];
    } catch (err) {
      console.error(`[RelayService] fetchGroups failed: ${JSON.stringify(err)}`);
      return [];
    }
  }

  public static async createGroup(name: string, owner: RelayUser): Promise<RelayGroup | null> {
    try {
      const payload = new RelayGroupPayload();
      payload.name = name;
      payload.ownerId = owner.id;
      payload.ownerName = owner.name;
      payload.avatarUrl = owner.avatarUrl || 'images/picture/touxiang_2.jpeg';
      payload.time = RelayService.currentTime();
      const res: AxiosResponse = await axios.post(`${RelayService.baseUrl()}/groups`, payload);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelayGroup;
    } catch (err) {
      console.error(`[RelayService] createGroup failed: ${JSON.stringify(err)}`);
      return null;
    }
  }

  public static async joinGroup(groupId: string, user: RelayUser): Promise<RelayGroup | null> {
    try {
      const payload = new RelayGroupPayload();
      payload.groupId = groupId;
      payload.userId = user.id;
      payload.userName = user.name;
      payload.avatarUrl = user.avatarUrl;
      payload.time = RelayService.currentTime();
      const res: AxiosResponse = await axios.post(`${RelayService.baseUrl()}/groups/join`, payload);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelayGroup;
    } catch (err) {
      console.error(`[RelayService] joinGroup failed: ${JSON.stringify(err)}`);
      return null;
    }
  }

  public static async fetchFriends(userId: string): Promise<RelayUser[]> {
    try {
      const config = new RelayQueryConfig();
      config.params.userId = userId;
      const res: AxiosResponse = await axios.get(`${RelayService.baseUrl()}/friends`, config);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelayUser[];
    } catch (err) {
      console.error(`[RelayService] fetchFriends failed: ${JSON.stringify(err)}`);
      return [];
    }
  }

  public static async sendFriendRequest(from: RelayUser, to: RelayUser): Promise<RelayFriendRequest | null> {
    try {
      const payload = new RelayFriendRequestPayload();
      payload.fromId = from.id;
      payload.fromName = from.name;
      payload.fromAvatarUrl = from.avatarUrl;
      payload.toId = to.id;
      payload.toName = to.name;
      payload.time = RelayService.currentTime();
      const res: AxiosResponse = await axios.post(`${RelayService.baseUrl()}/friend-requests`, payload);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelayFriendRequest;
    } catch (err) {
      console.error(`[RelayService] sendFriendRequest failed: ${JSON.stringify(err)}`);
      return null;
    }
  }

  public static async fetchFriendRequests(userId: string, status: string = 'pending'): Promise<RelayFriendRequest[]> {
    try {
      const config = new RelayQueryConfig();
      config.params.userId = userId;
      config.params.status = status;
      const res: AxiosResponse = await axios.get(`${RelayService.baseUrl()}/friend-requests`, config);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelayFriendRequest[];
    } catch (err) {
      console.error(`[RelayService] fetchFriendRequests failed: ${JSON.stringify(err)}`);
      return [];
    }
  }

  public static async acceptFriendRequest(requestId: number, userId: string): Promise<boolean> {
    try {
      const payload = new RelayAcceptFriendPayload();
      payload.requestId = requestId;
      payload.userId = userId;
      await axios.post(`${RelayService.baseUrl()}/friend-requests/accept`, payload) as AxiosResponse;
      return true;
    } catch (err) {
      console.error(`[RelayService] acceptFriendRequest failed: ${JSON.stringify(err)}`);
      return false;
    }
  }

  public static async deleteFriend(userId: string, friendId: string): Promise<boolean> {
    try {
      const payload = new RelayFriendDeletePayload();
      payload.userId = userId;
      payload.friendId = friendId;
      await axios.post(`${RelayService.baseUrl()}/friends/delete`, payload) as AxiosResponse;
      return true;
    } catch (err) {
      console.error(`[RelayService] deleteFriend failed: ${JSON.stringify(err)}`);
      return false;
    }
  }

  public static async fetchSessions(userId: string): Promise<RelaySession[]> {
    try {
      const config = new RelayQueryConfig();
      config.params.userId = userId;
      const res: AxiosResponse = await axios.get(`${RelayService.baseUrl()}/sessions`, config);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelaySession[];
    } catch (err) {
      console.error(`[RelayService] fetchSessions failed: ${JSON.stringify(err)}`);
      return [];
    }
  }

  public static async sendMessage(room: string, sender: string, content: string,
    senderId: string = ''): Promise<RelayMessage | null> {
    try {
      const payload = new RelayMessagePayload();
      payload.room = room;
      payload.senderId = senderId;
      payload.sender = sender;
      payload.content = content;
      payload.time = RelayService.currentTime();
      const res: AxiosResponse = await axios.post(`${RelayService.baseUrl()}/messages`, payload);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelayMessage;
    } catch (err) {
      console.error(`[RelayService] sendMessage failed: ${JSON.stringify(err)}`);
      return null;
    }
  }

  public static async fetchMessages(room: string, afterId: number): Promise<RelayMessage[]> {
    try {
      const config = new RelayQueryConfig();
      config.params.room = room;
      config.params.after = afterId;
      const res: AxiosResponse = await axios.get(`${RelayService.baseUrl()}/messages`, config);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelayMessage[];
    } catch (err) {
      console.error(`[RelayService] fetchMessages failed: ${JSON.stringify(err)}`);
      return [];
    }
  }

  public static async sendMoment(author: string, content: string, images: string[], authorId: string = '',
    avatarUrl: string = ''): Promise<RelayMoment | null> {
    try {
      const payload = new RelayMomentPayload();
      payload.authorId = authorId;
      payload.author = author;
      payload.avatarUrl = avatarUrl;
      payload.content = content;
      payload.images = images;
      payload.time = RelayService.currentTime();
      const res: AxiosResponse = await axios.post(`${RelayService.baseUrl()}/moments`, payload);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelayMoment;
    } catch (err) {
      console.error(`[RelayService] sendMoment failed: ${JSON.stringify(err)}`);
      return null;
    }
  }

  public static async fetchMoments(afterId: number = 0): Promise<RelayMoment[]> {
    try {
      const config = new RelayQueryConfig();
      config.params.after = afterId;
      const res: AxiosResponse = await axios.get(`${RelayService.baseUrl()}/moments`, config);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelayMoment[];
    } catch (err) {
      console.error(`[RelayService] fetchMoments failed: ${JSON.stringify(err)}`);
      return [];
    }
  }

  public static async toggleMomentLike(momentId: number, userId: string, userName: string): Promise<RelayMoment | null> {
    try {
      const payload = new RelayMomentActionPayload();
      payload.momentId = momentId;
      payload.userId = userId;
      payload.userName = userName;
      payload.time = RelayService.currentTime();
      const res: AxiosResponse = await axios.post(`${RelayService.baseUrl()}/moments/like`, payload);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelayMoment;
    } catch (err) {
      console.error(`[RelayService] toggleMomentLike failed: ${JSON.stringify(err)}`);
      return null;
    }
  }

  public static async addMomentComment(momentId: number, userId: string, userName: string,
    text: string): Promise<RelayMoment | null> {
    try {
      const payload = new RelayMomentActionPayload();
      payload.momentId = momentId;
      payload.userId = userId;
      payload.userName = userName;
      payload.text = text;
      payload.time = RelayService.currentTime();
      const res: AxiosResponse = await axios.post(`${RelayService.baseUrl()}/moments/comment`, payload);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelayMoment;
    } catch (err) {
      console.error(`[RelayService] addMomentComment failed: ${JSON.stringify(err)}`);
      return null;
    }
  }

  public static async deleteMoment(momentId: number, userId: string): Promise<boolean> {
    try {
      const payload = new RelayMomentDeletePayload();
      payload.momentId = momentId;
      payload.userId = userId;
      await axios.post(`${RelayService.baseUrl()}/moments/delete`, payload) as AxiosResponse;
      return true;
    } catch (err) {
      console.error(`[RelayService] deleteMoment failed: ${JSON.stringify(err)}`);
      return false;
    }
  }

  public static async deleteMomentComment(momentId: number, commentId: number, userId: string): Promise<RelayMoment | null> {
    try {
      const payload = new RelayMomentCommentDeletePayload();
      payload.momentId = momentId;
      payload.commentId = commentId;
      payload.userId = userId;
      const res: AxiosResponse = await axios.post(`${RelayService.baseUrl()}/moments/comment/delete`, payload);
      const body: ESObject = res.data as ESObject;
      return body['data'] as RelayMoment;
    } catch (err) {
      console.error(`[RelayService] deleteMomentComment failed: ${JSON.stringify(err)}`);
      return null;
    }
  }

  public static async health(): Promise<boolean> {
    try {
      await axios.get(`${RelayService.baseUrl()}/health`) as AxiosResponse;
      return true;
    } catch (err) {
      console.error(`[RelayService] health failed: ${JSON.stringify(err)}`);
      return false;
    }
  }

  public static makeRoomId(userA: string, userB: string): string {
    if (userA === '' || userB === '') {
      return `${userA}${userB}`;
    }
    return userA < userB ? `${userA}__${userB}` : `${userB}__${userA}`;
  }

  public static makeGroupRoomId(groupId: string): string {
    return `group:${groupId}`;
  }

  private static baseUrl(): string {
    const url = AppSettings.get().relayUrl;
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  private static currentTime(): string {
    const now = new Date();
    const hour = now.getHours().toString().padStart(2, '0');
    const minute = now.getMinutes().toString().padStart(2, '0');
    return `${hour}:${minute}`;
  }
}
