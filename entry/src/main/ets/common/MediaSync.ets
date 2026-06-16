import { fileIo } from '@kit.CoreFileKit';
import { buffer } from '@kit.ArkTS';
import { RelayService } from './RelayService';

export class MediaSync {
  public static isBundled(path: string): boolean {
    return path.startsWith('images/');
  }

  public static isRemote(path: string): boolean {
    return path.startsWith('http://') || path.startsWith('https://') || path.startsWith('/media/');
  }

  public static async syncImage(path: string, purpose: string = 'media'): Promise<string> {
    if (path === '' || MediaSync.isBundled(path) || MediaSync.isRemote(path)) {
      return path;
    }

    try {
      const base64 = MediaSync.readBase64(path);
      if (base64 === '') {
        return path;
      }
      const fileName = `${purpose}_${new Date().getTime()}${MediaSync.extensionFromPath(path)}`;
      const url = await RelayService.uploadMedia(fileName, MediaSync.mimeFromPath(path), base64);
      return url === '' ? path : url;
    } catch (err) {
      console.error(`[MediaSync] syncImage failed: ${JSON.stringify(err)}`);
      return path;
    }
  }

  public static async syncImages(paths: string[]): Promise<string[]> {
    const result: string[] = [];
    for (let i = 0; i < paths.length; i++) {
      result.push(await MediaSync.syncImage(paths[i], `moment_${i}`));
    }
    return result;
  }

  private static readBase64(uri: string): string {
    const file = fileIo.openSync(uri, fileIo.OpenMode.READ_ONLY);
    try {
      const stat = fileIo.statSync(file.fd);
      if (stat.size <= 0) {
        return '';
      }
      const data = new ArrayBuffer(stat.size);
      const bytesRead = fileIo.readSync(file.fd, data);
      return buffer.from(data, 0, bytesRead).toString('base64');
    } finally {
      fileIo.closeSync(file);
    }
  }

  private static extensionFromPath(path: string): string {
    const lowerPath = path.toLowerCase();
    if (lowerPath.endsWith('.png')) {
      return '.png';
    }
    if (lowerPath.endsWith('.gif')) {
      return '.gif';
    }
    if (lowerPath.endsWith('.webp')) {
      return '.webp';
    }
    if (lowerPath.endsWith('.bmp')) {
      return '.bmp';
    }
    return '.jpg';
  }

  private static mimeFromPath(path: string): string {
    const extension = MediaSync.extensionFromPath(path);
    if (extension === '.png') {
      return 'image/png';
    }
    if (extension === '.gif') {
      return 'image/gif';
    }
    if (extension === '.webp') {
      return 'image/webp';
    }
    if (extension === '.bmp') {
      return 'image/bmp';
    }
    return 'image/jpeg';
  }
}
