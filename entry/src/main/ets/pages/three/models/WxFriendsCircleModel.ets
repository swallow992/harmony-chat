export class WxFriendsCircleModel {
  id?: number
  remoteId?: number
  authorId?: string
  name?: string
  color?: string
  avatarUrl?: string
  content?: string
  time?: string
  images?: ResourceStr[]
  liked?: boolean
  likeCount?: number
  likeNames?: string[]
  comments?: string[]
  commentIds?: number[]
  commentUserIds?: string[]
}
