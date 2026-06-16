export class WxHomeModel {
  peerId?: string
  roomId?: string
  title?: string
  subtitle?: string
  img?: string
  avatarUrl?: string
  time?: string
  isNew?: boolean
  type?: string // 0,1,2,3
}

// type 0 没有侧滑
// type 1 删除
// type 2 标为未读和删除
// type 3 不在关注和删除

export interface WxHomeItemType {
  peerId?: string
  roomId?: string
  title?: string
  subtitle?: string
  img?: string
  avatarUrl?: string
  time?: string
  isNew?: boolean
  type?: string
}
