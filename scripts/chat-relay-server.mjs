import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const scriptDir = path.dirname(fileURLToPath(import.meta.url));

function argValue(name, fallback) {
  const index = process.argv.indexOf(`--${name}`);
  if (index >= 0 && index + 1 < process.argv.length) {
    return process.argv[index + 1];
  }
  return fallback;
}

const port = Number(argValue('port', '8787'));
let host = argValue('host', '127.0.0.1');
if (host === '+' || host === '*') {
  host = '0.0.0.0';
}
const dataPath = argValue('data', path.join(scriptDir, 'chat-relay-data.json'));
const mediaDir = argValue('media', path.join(scriptDir, 'chat-relay-media'));
const ONLINE_TIMEOUT_MS = 90 * 1000;

function newStore() {
  return {
    nextMessageId: 1,
    nextMomentId: 1,
    nextCommentId: 1,
    nextRequestId: 1,
    nextGroupId: 1,
    users: {},
    friends: {},
    friendRequests: [],
    messages: [],
    moments: [],
    groups: {}
  };
}

function readStore() {
  if (!fs.existsSync(dataPath)) {
    return newStore();
  }

  const raw = fs.readFileSync(dataPath, 'utf8').trim();
  if (!raw) {
    return newStore();
  }

  let store;
  try {
    store = JSON.parse(raw);
  } catch (err) {
    backupBrokenStore(err);
    return newStore();
  }
  const normalized = {
    nextMessageId: Number(store.nextMessageId || 1),
    nextMomentId: Number(store.nextMomentId || 1),
    nextCommentId: Number(store.nextCommentId || 1),
    nextRequestId: Number(store.nextRequestId || 1),
    nextGroupId: Number(store.nextGroupId || 1),
    users: store.users && typeof store.users === 'object' ? store.users : {},
    friends: store.friends && typeof store.friends === 'object' ? store.friends : {},
    friendRequests: Array.isArray(store.friendRequests) ? store.friendRequests : [],
    messages: Array.isArray(store.messages) ? store.messages : [],
    moments: Array.isArray(store.moments) ? store.moments : [],
    groups: store.groups && typeof store.groups === 'object' ? store.groups : {}
  };

  for (const moment of normalized.moments) {
    moment.likes = Array.isArray(moment.likes) ? uniqueIds(moment.likes.map(id => String(id)), '') : [];
    moment.likeNames = moment.likeNames && typeof moment.likeNames === 'object' && !Array.isArray(moment.likeNames)
      ? moment.likeNames
      : {};
    moment.comments = Array.isArray(moment.comments) ? moment.comments : [];
    for (const comment of moment.comments) {
      if (Number(comment.id || 0) <= 0) {
        comment.id = normalized.nextCommentId;
        normalized.nextCommentId += 1;
      }
    }
  }

  for (const user of Object.values(normalized.users)) {
    user.id = String(user.id || '');
    user.online = Boolean(user.online);
    user.lastSeen = Number(user.lastSeen || 0);
  }

  return normalized;
}

function saveStore(store) {
  const tempPath = `${dataPath}.tmp`;
  fs.writeFileSync(tempPath, JSON.stringify(store, null, 2), 'utf8');
  fs.renameSync(tempPath, dataPath);
}

function backupBrokenStore(err) {
  try {
    const backupPath = `${dataPath}.corrupt-${Date.now()}.json`;
    fs.copyFileSync(dataPath, backupPath);
    fs.writeFileSync(dataPath, JSON.stringify(newStore(), null, 2), 'utf8');
    console.error(`Broken relay data was backed up to ${backupPath}: ${err instanceof Error ? err.message : String(err)}`);
  } catch (backupErr) {
    console.error(`Failed to recover relay data: ${backupErr instanceof Error ? backupErr.message : String(backupErr)}`);
  }
}

function sendJson(res, statusCode, payload) {
  const body = JSON.stringify(payload);
  res.writeHead(statusCode, {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'Content-Type',
    'Access-Control-Allow-Methods': 'GET,POST,OPTIONS',
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': Buffer.byteLength(body)
  });
  res.end(body);
}

function readBody(req) {
  return new Promise((resolve, reject) => {
    let raw = '';
    req.setEncoding('utf8');
    req.on('data', chunk => {
      raw += chunk;
    });
    req.on('end', () => {
      if (!raw.trim()) {
        resolve({});
        return;
      }

      try {
        resolve(JSON.parse(raw));
      } catch (err) {
        reject(err);
      }
    });
    req.on('error', reject);
  });
}

function currentTime() {
  const now = new Date();
  const hour = String(now.getHours()).padStart(2, '0');
  const minute = String(now.getMinutes()).padStart(2, '0');
  return `${hour}:${minute}`;
}

function isUserOnline(user) {
  const lastSeen = Number(user?.lastSeen || 0);
  return Boolean(user?.online) && lastSeen > 0 && Date.now() - lastSeen <= ONLINE_TIMEOUT_MS;
}

function userSummary(user) {
  return {
    ...user,
    online: isUserOnline(user),
    lastSeen: Number(user?.lastSeen || 0)
  };
}

function momentSummary(store, moment) {
  const likes = Array.isArray(moment.likes) ? uniqueIds(moment.likes.map(id => String(id)), '') : [];
  const likeNames = moment.likeNames && typeof moment.likeNames === 'object' && !Array.isArray(moment.likeNames)
    ? moment.likeNames
    : {};
  const likeUserNames = likes.map(id => String(likeNames[id] || store.users[id]?.name || id));
  return {
    ...moment,
    likes,
    likeUserIds: likes,
    likeUserNames
  };
}

function updateUserReferences(store, user) {
  const userId = String(user.id || '');
  if (!userId) {
    return;
  }
  for (const moment of store.moments) {
    if (String(moment.authorId || '') === userId) {
      moment.author = String(user.name || moment.author || userId);
      moment.avatarUrl = String(user.avatarUrl || moment.avatarUrl || '');
    }
  }
  for (const request of store.friendRequests) {
    if (request.fromId === userId) {
      request.fromName = String(user.name || request.fromName || userId);
      request.fromAvatarUrl = String(user.avatarUrl || request.fromAvatarUrl || '');
    }
    if (request.toId === userId) {
      request.toName = String(user.name || request.toName || userId);
    }
  }
  for (const group of Object.values(store.groups)) {
    if (String(group.ownerId || '') === userId) {
      group.ownerName = String(user.name || group.ownerName || userId);
      group.avatarUrl = String(user.avatarUrl || group.avatarUrl || 'images/picture/touxiang_2.jpeg');
    }
  }
}

function ensureFriendList(store, userId) {
  if (!Array.isArray(store.friends[userId])) {
    store.friends[userId] = [];
  }
  return store.friends[userId];
}

function addFriend(store, userA, userB) {
  if (!userA || !userB || userA === userB) {
    return;
  }
  const listA = ensureFriendList(store, userA);
  const listB = ensureFriendList(store, userB);
  if (!listA.includes(userB)) {
    listA.push(userB);
  }
  if (!listB.includes(userA)) {
    listB.push(userA);
  }
}

function areFriends(store, userA, userB) {
  return ensureFriendList(store, userA).includes(userB);
}

function uniqueIds(list, selfId) {
  return [...new Set(list.filter(id => id && id !== selfId))];
}

function migrateUserId(store, oldId, newId) {
  if (!oldId || !newId || oldId === newId || !store.users[oldId]) {
    return;
  }

  const oldUser = store.users[oldId];
  const oldFriends = ensureFriendList(store, oldId).slice();
  delete store.users[oldId];
  delete store.friends[oldId];

  const newFriends = ensureFriendList(store, newId);
  for (const friendId of oldFriends) {
    if (friendId !== newId) {
      newFriends.push(friendId === oldId ? newId : friendId);
    }
  }
  store.friends[newId] = uniqueIds(newFriends, newId);

  for (const userId of Object.keys(store.friends)) {
    store.friends[userId] = uniqueIds(store.friends[userId].map(id => id === oldId ? newId : id), userId);
  }

  for (const request of store.friendRequests) {
    if (request.fromId === oldId) {
      request.fromId = newId;
    }
    if (request.toId === oldId) {
      request.toId = newId;
    }
  }

  for (const message of store.messages) {
    if (message.senderId === oldId) {
      message.senderId = newId;
    }
    if (!isGroupRoom(message.room)) {
      const parts = String(message.room || '').split('__');
      if (parts.length === 2 && (parts[0] === oldId || parts[1] === oldId)) {
        const nextA = parts[0] === oldId ? newId : parts[0];
        const nextB = parts[1] === oldId ? newId : parts[1];
        message.room = nextA < nextB ? `${nextA}__${nextB}` : `${nextB}__${nextA}`;
      }
    }
  }

  for (const moment of store.moments) {
    if (moment.authorId === oldId) {
      moment.authorId = newId;
    }
    moment.likes = Array.isArray(moment.likes) ? moment.likes.map(id => id === oldId ? newId : id) : [];
    moment.likes = uniqueIds(moment.likes, '');
    if (moment.likeNames && typeof moment.likeNames === 'object' && !Array.isArray(moment.likeNames)) {
      if (moment.likeNames[oldId]) {
        moment.likeNames[newId] = moment.likeNames[oldId];
        delete moment.likeNames[oldId];
      }
    }
    moment.comments = Array.isArray(moment.comments) ? moment.comments : [];
    for (const comment of moment.comments) {
      if (comment.userId === oldId) {
        comment.userId = newId;
      }
    }
  }

  for (const group of Object.values(store.groups)) {
    if (group.ownerId === oldId) {
      group.ownerId = newId;
    }
    group.members = uniqueIds(ensureGroupMembers(group).map(id => id === oldId ? newId : id), '');
  }

  store.users[newId] = {
    ...oldUser,
    ...(store.users[newId] || {}),
    id: newId
  };
}

function findUserIdByPhone(store, phone, excludeId) {
  if (!phone) {
    return '';
  }
  return Object.keys(store.users).find(id => id !== excludeId && String(store.users[id].phone || '') === phone) || '';
}

function findMoment(store, momentId) {
  return store.moments.find(item => Number(item.id) === Number(momentId)) || null;
}

function isGroupRoom(room) {
  return String(room || '').startsWith('group:');
}

function groupIdFromRoom(room) {
  return String(room || '').replace(/^group:/, '');
}

function roomPeer(room, userId) {
  const parts = String(room || '').split('__');
  if (parts.length !== 2) {
    return '';
  }
  return parts[0] === userId ? parts[1] : parts[1] === userId ? parts[0] : '';
}

function ensureGroupMembers(group) {
  if (!Array.isArray(group.members)) {
    group.members = [];
  }
  return group.members;
}

function addGroupMember(group, userId) {
  if (!group || !userId) {
    return;
  }
  const members = ensureGroupMembers(group);
  if (!members.includes(userId)) {
    members.push(userId);
  }
}

function groupSummary(group, userId) {
  const members = ensureGroupMembers(group);
  return {
    id: String(group.id || ''),
    name: String(group.name || group.id || ''),
    ownerId: String(group.ownerId || ''),
    ownerName: String(group.ownerName || ''),
    avatarUrl: String(group.avatarUrl || 'images/picture/touxiang_2.jpeg'),
    members,
    memberCount: members.length,
    joined: userId ? members.includes(userId) : false,
    time: String(group.time || '')
  };
}

function mediaExt(rawName, mimeType) {
  const ext = path.extname(String(rawName || '')).toLowerCase();
  if (['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp'].includes(ext)) {
    return ext;
  }
  const mime = String(mimeType || '').toLowerCase();
  if (mime.includes('png')) {
    return '.png';
  }
  if (mime.includes('gif')) {
    return '.gif';
  }
  if (mime.includes('webp')) {
    return '.webp';
  }
  if (mime.includes('bmp')) {
    return '.bmp';
  }
  return '.jpg';
}

function safeMediaName(rawName, mimeType) {
  const ext = mediaExt(rawName, mimeType);
  const base = path.basename(String(rawName || 'media'), path.extname(String(rawName || '')))
    .replace(/[^a-zA-Z0-9_-]/g, '_')
    .slice(0, 48) || 'media';
  const random = Math.random().toString(36).slice(2, 8);
  return `${Date.now()}_${random}_${base}${ext}`;
}

function mediaType(fileName) {
  const ext = path.extname(fileName).toLowerCase();
  if (ext === '.png') {
    return 'image/png';
  }
  if (ext === '.gif') {
    return 'image/gif';
  }
  if (ext === '.webp') {
    return 'image/webp';
  }
  if (ext === '.bmp') {
    return 'image/bmp';
  }
  return 'image/jpeg';
}

const server = http.createServer(async (req, res) => {
  try {
    const url = new URL(req.url || '/', `http://${req.headers.host || `${host}:${port}`}`);
    const rawPathname = url.pathname;
    const pathname = rawPathname.toLowerCase();
    const method = (req.method || 'GET').toUpperCase();

    if (method === 'OPTIONS') {
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: {} });
      return;
    }

    const store = readStore();

    if (pathname.startsWith('/media/') && method === 'GET') {
      const name = path.basename(decodeURIComponent(rawPathname.substring('/media/'.length)));
      const filePath = path.join(mediaDir, name);
      if (!fs.existsSync(filePath)) {
        sendJson(res, 404, { code: 404, suc: false, msg: 'media not found', data: {} });
        return;
      }
      const stat = fs.statSync(filePath);
      res.writeHead(200, {
        'Access-Control-Allow-Origin': '*',
        'Content-Type': mediaType(name),
        'Content-Length': stat.size
      });
      fs.createReadStream(filePath).pipe(res);
      return;
    }

    if (pathname === '/health' && method === 'GET') {
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: { time: new Date().toISOString() } });
      return;
    }

    if (pathname === '/media' && method === 'POST') {
      const body = await readBody(req);
      const rawBase64 = String(body.base64 || '').trim();
      const base64 = rawBase64.replace(/^data:[^;]+;base64,/, '');
      if (!base64) {
        sendJson(res, 400, { code: 400, suc: false, msg: 'missing media data', data: {} });
        return;
      }
      fs.mkdirSync(mediaDir, { recursive: true });
      const fileName = safeMediaName(body.fileName, body.mimeType);
      const filePath = path.join(mediaDir, fileName);
      fs.writeFileSync(filePath, Buffer.from(base64, 'base64'));
      const publicUrl = `http://${req.headers.host || `${host}:${port}`}/media/${encodeURIComponent(fileName)}`;
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: { url: publicUrl } });
      return;
    }

    if (pathname === '/users' && method === 'GET') {
      const exclude = url.searchParams.get('exclude') || '';
      const keyword = (url.searchParams.get('q') || '').trim().toLowerCase();
      const onlineOnly = url.searchParams.get('online') === '1';
      const users = Object.values(store.users)
        .map(item => userSummary(item))
        .filter(item => item.id !== exclude)
        .filter(item => !onlineOnly || item.online)
        .filter(item => {
          if (!keyword) {
            return true;
          }
          return String(item.name || '').toLowerCase().includes(keyword) ||
            String(item.phone || '').toLowerCase().includes(keyword) ||
            String(item.id || '').toLowerCase().includes(keyword);
        })
        .sort((a, b) => String(a.name || '').localeCompare(String(b.name || '')));
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: users });
      return;
    }

    if (pathname === '/users' && method === 'POST') {
      const body = await readBody(req);
      const userId = String(body.id || '');
      if (!userId) {
        sendJson(res, 400, { code: 400, suc: false, msg: 'missing user id', data: {} });
        return;
      }
      const phone = String(body.phone || '');
      const oldId = findUserIdByPhone(store, phone, userId);
      if (oldId) {
        migrateUserId(store, oldId, userId);
      }
      const previous = store.users[userId] || {};
      const user = {
        ...previous,
        id: userId,
        name: String(body.name || body.id || ''),
        phone,
        avatarUrl: String(body.avatarUrl || ''),
        signature: String(body.signature || ''),
        address: String(body.address || ''),
        time: body.time ? String(body.time) : currentTime(),
        online: true,
        lastSeen: Date.now()
      };
      store.users[user.id] = user;
      updateUserReferences(store, user);
      ensureFriendList(store, user.id);
      saveStore(store);
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: userSummary(user) });
      return;
    }

    if (pathname === '/users/offline' && method === 'POST') {
      const body = await readBody(req);
      const userId = String(body.userId || '');
      if (!userId || !store.users[userId]) {
        sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: { userId } });
        return;
      }
      store.users[userId].online = false;
      store.users[userId].lastSeen = 0;
      store.users[userId].time = currentTime();
      saveStore(store);
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: userSummary(store.users[userId]) });
      return;
    }

    if (pathname === '/groups' && method === 'GET') {
      const userId = url.searchParams.get('userId') || '';
      const keyword = (url.searchParams.get('q') || '').trim().toLowerCase();
      const scope = url.searchParams.get('scope') || 'all';
      const groups = Object.values(store.groups)
        .filter(group => {
          const members = ensureGroupMembers(group);
          if (scope === 'joined' && !members.includes(userId)) {
            return false;
          }
          if (!keyword) {
            return true;
          }
          return String(group.name || '').toLowerCase().includes(keyword) ||
            String(group.id || '').toLowerCase().includes(keyword);
        })
        .map(group => groupSummary(group, userId))
        .sort((a, b) => String(b.time || '').localeCompare(String(a.time || '')));
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: groups });
      return;
    }

    if (pathname === '/groups' && method === 'POST') {
      const body = await readBody(req);
      const name = String(body.name || '').trim();
      const ownerId = String(body.ownerId || '');
      if (!name || !ownerId) {
        sendJson(res, 400, { code: 400, suc: false, msg: 'invalid group', data: {} });
        return;
      }
      let group = Object.values(store.groups).find(item => String(item.name || '') === name) || null;
      if (!group) {
        const id = String(store.nextGroupId);
        group = {
          id,
          name,
          ownerId,
          ownerName: String(body.ownerName || ownerId),
          avatarUrl: String(body.avatarUrl || 'images/picture/touxiang_2.jpeg'),
          members: [],
          time: currentTime()
        };
        store.groups[id] = group;
        store.nextGroupId += 1;
      }
      addGroupMember(group, ownerId);
      saveStore(store);
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: groupSummary(group, ownerId) });
      return;
    }

    if (pathname === '/groups/join' && method === 'POST') {
      const body = await readBody(req);
      const groupId = String(body.groupId || '');
      const userId = String(body.userId || '');
      const group = store.groups[groupId];
      if (!group || !userId) {
        sendJson(res, 404, { code: 404, suc: false, msg: 'group not found', data: {} });
        return;
      }
      addGroupMember(group, userId);
      group.time = currentTime();
      saveStore(store);
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: groupSummary(group, userId) });
      return;
    }

    if (pathname === '/friends' && method === 'GET') {
      const userId = url.searchParams.get('userId') || '';
      const ids = ensureFriendList(store, userId);
      const users = ids
        .map(id => store.users[id])
        .filter(Boolean)
        .map(item => userSummary(item))
        .sort((a, b) => String(a.name || '').localeCompare(String(b.name || '')));
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: users });
      return;
    }

    if (pathname === '/friends/delete' && method === 'POST') {
      const body = await readBody(req);
      const userId = String(body.userId || '');
      const friendId = String(body.friendId || '');
      if (!userId || !friendId) {
        sendJson(res, 400, { code: 400, suc: false, msg: 'invalid friend', data: {} });
        return;
      }
      store.friends[userId] = ensureFriendList(store, userId).filter(id => id !== friendId);
      store.friends[friendId] = ensureFriendList(store, friendId).filter(id => id !== userId);
      saveStore(store);
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: { userId, friendId } });
      return;
    }

    if (pathname === '/friend-requests' && method === 'GET') {
      const userId = url.searchParams.get('userId') || '';
      const status = url.searchParams.get('status') || '';
      const items = store.friendRequests
        .filter(item => item.toId === userId || item.fromId === userId)
        .filter(item => !status || item.status === status)
        .sort((a, b) => Number(b.id) - Number(a.id));
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: items });
      return;
    }

    if (pathname === '/friend-requests' && method === 'POST') {
      const body = await readBody(req);
      const fromId = String(body.fromId || '');
      const toId = String(body.toId || '');
      if (!fromId || !toId || fromId === toId) {
        sendJson(res, 400, { code: 400, suc: false, msg: 'invalid friend request', data: {} });
        return;
      }
      if (areFriends(store, fromId, toId)) {
        const accepted = {
          id: 0,
          fromId,
          fromName: String(body.fromName || ''),
          fromAvatarUrl: String(body.fromAvatarUrl || ''),
          toId,
          toName: String(body.toName || ''),
          status: 'accepted',
          time: currentTime()
        };
        sendJson(res, 200, { code: 200, suc: true, msg: 'already friends', data: accepted });
        return;
      }
      const existing = store.friendRequests.find(item =>
        item.status === 'pending' &&
        ((item.fromId === fromId && item.toId === toId) || (item.fromId === toId && item.toId === fromId))
      );
      if (existing) {
        sendJson(res, 200, { code: 200, suc: true, msg: 'pending', data: existing });
        return;
      }
      const item = {
        id: store.nextRequestId,
        fromId,
        fromName: String(body.fromName || ''),
        fromAvatarUrl: String(body.fromAvatarUrl || ''),
        toId,
        toName: String(body.toName || ''),
        status: 'pending',
        time: body.time ? String(body.time) : currentTime()
      };
      store.nextRequestId += 1;
      store.friendRequests.push(item);
      saveStore(store);
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: item });
      return;
    }

    if (pathname === '/friend-requests/accept' && method === 'POST') {
      const body = await readBody(req);
      const requestId = Number(body.requestId || 0);
      const userId = String(body.userId || '');
      const item = store.friendRequests.find(item => Number(item.id) === requestId);
      if (!item || item.toId !== userId) {
        sendJson(res, 404, { code: 404, suc: false, msg: 'request not found', data: {} });
        return;
      }
      item.status = 'accepted';
      addFriend(store, item.fromId, item.toId);
      saveStore(store);
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: item });
      return;
    }

    if (pathname === '/sessions' && method === 'GET') {
      const userId = url.searchParams.get('userId') || '';
      const grouped = {};
      for (const message of store.messages) {
        if (isGroupRoom(message.room)) {
          const group = store.groups[groupIdFromRoom(message.room)];
          if (!group || !ensureGroupMembers(group).includes(userId)) {
            continue;
          }
          grouped[message.room] = message;
          continue;
        }
        const peerId = roomPeer(message.room, userId);
        if (!peerId) {
          continue;
        }
        grouped[message.room] = message;
      }
      const sessions = Object.values(grouped).map(message => {
        if (isGroupRoom(message.room)) {
          const group = store.groups[groupIdFromRoom(message.room)] || {};
          return {
            room: message.room,
            peerId: String(group.id || ''),
            peerName: String(group.name || message.room),
            peerAvatarUrl: String(group.avatarUrl || 'images/picture/touxiang_2.jpeg'),
            subtitle: `${String(message.sender || '')}: ${String(message.content || '')}`,
            time: String(message.time || ''),
            type: 'group'
          };
        }
        const peerId = roomPeer(message.room, userId);
        const peer = store.users[peerId] || {};
        return {
          room: message.room,
          peerId,
          peerName: String(peer.name || peerId),
          peerAvatarUrl: String(peer.avatarUrl || ''),
          subtitle: String(message.content || ''),
          time: String(message.time || ''),
          type: 'direct'
        };
      });
      for (const group of Object.values(store.groups)) {
        const summary = groupSummary(group, userId);
        const room = `group:${summary.id}`;
        if (summary.joined && !grouped[room]) {
          sessions.push({
            room,
            peerId: summary.id,
            peerName: summary.name,
            peerAvatarUrl: summary.avatarUrl,
            subtitle: `${summary.memberCount} members`,
            time: summary.time,
            type: 'group'
          });
        }
      }
      sessions.sort((a, b) => String(b.time || '').localeCompare(String(a.time || '')));
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: sessions });
      return;
    }

    if (pathname === '/messages' && method === 'GET') {
      const room = url.searchParams.get('room') || '';
      const after = Number(url.searchParams.get('after') || '0');
      const items = store.messages
        .filter(item => item.room === room && Number(item.id) > after)
        .sort((a, b) => Number(a.id) - Number(b.id));
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: items });
      return;
    }

    if (pathname === '/messages' && method === 'POST') {
      const body = await readBody(req);
      const item = {
        id: store.nextMessageId,
        room: String(body.room || ''),
        senderId: String(body.senderId || ''),
        sender: String(body.sender || ''),
        content: String(body.content || ''),
        time: body.time ? String(body.time) : currentTime()
      };
      if (isGroupRoom(item.room)) {
        const group = store.groups[groupIdFromRoom(item.room)];
        if (group) {
          addGroupMember(group, item.senderId);
          group.time = item.time;
        }
      }
      store.nextMessageId += 1;
      store.messages.push(item);
      saveStore(store);
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: item });
      return;
    }

    if (pathname === '/moments' && method === 'GET') {
      const after = Number(url.searchParams.get('after') || '0');
      const items = store.moments
        .filter(item => Number(item.id) > after)
        .sort((a, b) => Number(a.id) - Number(b.id))
        .map(item => momentSummary(store, item));
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: items });
      return;
    }

    if (pathname === '/moments' && method === 'POST') {
      const body = await readBody(req);
      const item = {
        id: store.nextMomentId,
        authorId: String(body.authorId || ''),
        author: String(body.author || ''),
        avatarUrl: String(body.avatarUrl || ''),
        content: String(body.content || ''),
        images: Array.isArray(body.images) ? body.images.map(item => String(item)) : [],
        likes: [],
        likeNames: {},
        comments: [],
        time: body.time ? String(body.time) : currentTime()
      };
      store.nextMomentId += 1;
      store.moments.push(item);
      saveStore(store);
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: momentSummary(store, item) });
      return;
    }

    if (pathname === '/moments/delete' && method === 'POST') {
      const body = await readBody(req);
      const momentId = Number(body.momentId || 0);
      const userId = String(body.userId || '');
      const index = store.moments.findIndex(item => Number(item.id) === momentId);
      if (index < 0) {
        sendJson(res, 404, { code: 404, suc: false, msg: 'moment not found', data: {} });
        return;
      }
      const item = store.moments[index];
      if (String(item.authorId || '') !== userId) {
        sendJson(res, 403, { code: 403, suc: false, msg: 'only author can delete moment', data: {} });
        return;
      }
      store.moments.splice(index, 1);
      saveStore(store);
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: { id: momentId } });
      return;
    }

    if (pathname === '/moments/like' && method === 'POST') {
      const body = await readBody(req);
      const item = findMoment(store, body.momentId);
      const userId = String(body.userId || '');
      if (!item || !userId) {
        sendJson(res, 404, { code: 404, suc: false, msg: 'moment not found', data: {} });
        return;
      }
      item.likes = Array.isArray(item.likes) ? item.likes : [];
      item.likeNames = item.likeNames && typeof item.likeNames === 'object' && !Array.isArray(item.likeNames)
        ? item.likeNames
        : {};
      const index = item.likes.indexOf(userId);
      if (index >= 0) {
        item.likes.splice(index, 1);
        delete item.likeNames[userId];
      } else {
        item.likes.push(userId);
        item.likeNames[userId] = String(body.userName || store.users[userId]?.name || userId);
      }
      saveStore(store);
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: momentSummary(store, item) });
      return;
    }

    if (pathname === '/moments/comment' && method === 'POST') {
      const body = await readBody(req);
      const item = findMoment(store, body.momentId);
      const userId = String(body.userId || '');
      const text = String(body.text || '').trim();
      if (!item || !userId || !text) {
        sendJson(res, 404, { code: 404, suc: false, msg: 'moment not found', data: {} });
        return;
      }
      item.comments = Array.isArray(item.comments) ? item.comments : [];
      item.comments.push({
        id: store.nextCommentId,
        userId,
        userName: String(body.userName || userId),
        text,
        time: body.time ? String(body.time) : currentTime()
      });
      store.nextCommentId += 1;
      saveStore(store);
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: momentSummary(store, item) });
      return;
    }

    if (pathname === '/moments/comment/delete' && method === 'POST') {
      const body = await readBody(req);
      const item = findMoment(store, body.momentId);
      const commentId = Number(body.commentId || 0);
      const userId = String(body.userId || '');
      if (!item || !commentId || !userId) {
        sendJson(res, 404, { code: 404, suc: false, msg: 'comment not found', data: {} });
        return;
      }
      item.comments = Array.isArray(item.comments) ? item.comments : [];
      const index = item.comments.findIndex(comment => Number(comment.id || 0) === commentId);
      if (index < 0) {
        sendJson(res, 404, { code: 404, suc: false, msg: 'comment not found', data: {} });
        return;
      }
      const comment = item.comments[index];
      const isAuthor = String(item.authorId || '') === userId;
      const isCommenter = String(comment.userId || '') === userId;
      if (!isAuthor && !isCommenter) {
        sendJson(res, 403, { code: 403, suc: false, msg: 'only author or commenter can delete comment', data: {} });
        return;
      }
      item.comments.splice(index, 1);
      saveStore(store);
      sendJson(res, 200, { code: 200, suc: true, msg: 'ok', data: momentSummary(store, item) });
      return;
    }

    sendJson(res, 404, { code: 404, suc: false, msg: 'not found', data: {} });
  } catch (err) {
    sendJson(res, 500, {
      code: 500,
      suc: false,
      msg: err instanceof Error ? err.message : String(err),
      data: {}
    });
  }
});

server.listen(port, host, () => {
  const displayHost = host === '0.0.0.0' ? '<your LAN IP>' : host;
  console.log(`Chat relay listening at http://${displayHost}:${port}`);
  console.log(`Data file: ${dataPath}`);
  console.log(`For LAN usage: powershell -ExecutionPolicy Bypass -File scripts\\chat-relay-server.ps1 -HostName 0.0.0.0 -Port ${port}`);
});
