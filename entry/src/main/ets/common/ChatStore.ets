import { JhAESPreferencesUtils } from 'JhCommon';
import { CurrentUser } from './CurrentUser';

const CHAT_SESSIONS_KEY = 'jh_chat_sessions';
const CHAT_MESSAGES_PREFIX = 'jh_chat_messages_';
const CHAT_CLEAR_AFTER_PREFIX = 'jh_chat_clear_after_';

export class ChatMessageModel {
  id: number = 0;
  remoteId: number = 0;
  content: string = '';
  sender: string = '';
  isMe: boolean = false;
  time: string = '';
}

export class ChatSessionModel {
  peerId: string = '';
  roomId: string = '';
  title: string = '';
  subtitle: string = '';
  time: string = '';
  isNew: boolean = false;
  img: string = 'images/picture/touxiang.jpeg';
  avatarUrl: string = '';
}

export class ChatStore {
  public static getSessions(): ChatSessionModel[] {
    const cache = JhAESPreferencesUtils.getModel(ChatStore.getSessionsKey());
    if (cache && Array.isArray(cache)) {
      return cache as ChatSessionModel[];
    }
    return [];
  }

  public static saveSessions(sessions: ChatSessionModel[]): void {
    JhAESPreferencesUtils.saveModel(ChatStore.getSessionsKey(), sessions);
  }

  public static upsertSession(title: string, subtitle: string, time: string, isNew: boolean,
    img: string = 'images/picture/touxiang.jpeg', roomId: string = title, peerId: string = '',
    avatarUrl: string = ''): void {
    if (title === '') {
      return;
    }
    const sessions = ChatStore.getSessions();
    const index = sessions.findIndex((item: ChatSessionModel) => (item.roomId || item.title) === roomId);
    const session = new ChatSessionModel();
    session.peerId = peerId;
    session.roomId = roomId;
    session.title = title;
    session.subtitle = subtitle;
    session.time = time;
    session.isNew = isNew;
    session.img = img;
    session.avatarUrl = avatarUrl;
    if (index >= 0) {
      sessions.splice(index, 1);
    }
    sessions.unshift(session);
    ChatStore.saveSessions(sessions);
  }

  public static removeSession(title: string): void {
    const sessions = ChatStore.getSessions().filter((item: ChatSessionModel) => item.title !== title && item.roomId !== title);
    ChatStore.saveSessions(sessions);
    JhAESPreferencesUtils.delete(ChatStore.getMessageKey(title));
    JhAESPreferencesUtils.delete(ChatStore.getClearAfterKey(title));
  }

  public static getMessages(title: string): ChatMessageModel[] {
    const cache = JhAESPreferencesUtils.getModel(ChatStore.getMessageKey(title));
    if (cache && Array.isArray(cache)) {
      return cache as ChatMessageModel[];
    }
    return [];
  }

  public static saveMessages(title: string, messages: ChatMessageModel[]): void {
    JhAESPreferencesUtils.saveModel(ChatStore.getMessageKey(title), messages);
  }

  public static getClearAfter(title: string): number {
    const cache = JhAESPreferencesUtils.getModel(ChatStore.getClearAfterKey(title));
    if (typeof cache === 'number') {
      return cache as number;
    }
    return 0;
  }

  public static setClearAfter(title: string, remoteId: number): void {
    JhAESPreferencesUtils.saveModel(ChatStore.getClearAfterKey(title), remoteId);
  }

  private static getSessionsKey(): string {
    return `${CHAT_SESSIONS_KEY}_${ChatStore.accountScope()}`;
  }

  private static getMessageKey(title: string): string {
    return `${CHAT_MESSAGES_PREFIX}${ChatStore.accountScope()}_${title}`;
  }

  private static getClearAfterKey(title: string): string {
    return `${CHAT_CLEAR_AFTER_PREFIX}${ChatStore.accountScope()}_${title}`;
  }

  private static accountScope(): string {
    return CurrentUser.id(CurrentUser.get());
  }
}
