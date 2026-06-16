import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { relationalStore, ValuesBucket } from '@kit.ArkData';
import { UserModel } from '../pages/model/UserModel';

const DEFAULT_AVATAR = 'images/picture/touxiang.jpeg';

export class UserDBManager {
  private static instance: UserDBManager;
  private rdbStore: relationalStore.RdbStore | null = null;

  private static readonly STORE_CONFIG: relationalStore.StoreConfig = {
    name: 'UserAccount.db',
    securityLevel: relationalStore.SecurityLevel.S1
  };

  private static readonly TABLE_NAME = 'USER_INFO';
  private static readonly SQL_CREATE_TABLE = `CREATE TABLE IF NOT EXISTS ${UserDBManager.TABLE_NAME} (
    ID INTEGER PRIMARY KEY AUTOINCREMENT,
    USERNAME TEXT,
    PHONE TEXT,
    EMAIL TEXT,
    AVATAR_URL TEXT,
    SIGNATURE TEXT,
    ADDRESS TEXT,
    PASSWORD TEXT NOT NULL
  )`;

  private constructor() {}

  public static getInstance(): UserDBManager {
    if (!UserDBManager.instance) {
      UserDBManager.instance = new UserDBManager();
    }
    return UserDBManager.instance;
  }

  public async initRdb(context: common.UIAbilityContext): Promise<void> {
    if (this.rdbStore) {
      return;
    }

    try {
      this.rdbStore = await relationalStore.getRdbStore(context, UserDBManager.STORE_CONFIG);
      await this.rdbStore.executeSql(UserDBManager.SQL_CREATE_TABLE);
      await this.ensureColumn('EMAIL', 'TEXT');
      await this.ensureColumn('AVATAR_URL', 'TEXT');
      await this.ensureColumn('SIGNATURE', 'TEXT');
      await this.ensureColumn('ADDRESS', 'TEXT');
      console.info('[UserDB] database initialized.');
    } catch (err) {
      const error = err as BusinessError;
      console.error(`[UserDB] init failed, code: ${error.code}, message: ${error.message}`);
    }
  }

  public async registerUser(user: ValuesBucket): Promise<number> {
    if (!this.rdbStore) {
      console.error('[UserDB] rdbStore is not initialized.');
      return -1;
    }

    try {
      const rowId = await this.rdbStore.insert(UserDBManager.TABLE_NAME, user);
      console.info(`[UserDB] user inserted, rowId: ${rowId}`);
      return rowId;
    } catch (err) {
      console.error(`[UserDB] insert failed, err: ${JSON.stringify(err)}`);
      return -1;
    }
  }

  public async register(account: string, password: string): Promise<boolean> {
    return this.registerProfile(account, account, '', password);
  }

  public async registerProfile(userName: string, phone: string, email: string, password: string): Promise<boolean> {
    if (!this.rdbStore || await this.userExists(userName) || await this.userExists(phone) ||
    (email !== '' && await this.userExists(email))) {
      return false;
    }

    const user: ValuesBucket = {
      USERNAME: userName,
      PHONE: phone,
      EMAIL: email,
      AVATAR_URL: DEFAULT_AVATAR,
      SIGNATURE: '',
      ADDRESS: '',
      PASSWORD: password
    };
    return await this.registerUser(user) > 0;
  }

  public async getUser(identifier: string): Promise<UserModel | null> {
    if (!this.rdbStore || identifier === '') {
      return null;
    }

    return await this.getUserByColumn('USERNAME', identifier) ??
      await this.getUserByColumn('PHONE', identifier) ??
      await this.getUserByColumn('EMAIL', identifier);
  }

  public async login(identifier: string, password: string): Promise<boolean> {
    if (!this.rdbStore || identifier === '') {
      return false;
    }

    return await this.loginByColumn('USERNAME', identifier, password) ||
      await this.loginByColumn('PHONE', identifier, password) ||
      await this.loginByColumn('EMAIL', identifier, password);
  }

  public async updatePassword(identifier: string, password: string): Promise<boolean> {
    if (!this.rdbStore || !await this.userExists(identifier)) {
      return false;
    }

    const predicates = new relationalStore.RdbPredicates(UserDBManager.TABLE_NAME);
    this.addIdentifierPredicates(predicates, identifier);
    const valueBucket: ValuesBucket = {
      PASSWORD: password
    };
    const rows = await this.rdbStore.update(valueBucket, predicates);
    return rows > 0;
  }

  public async updateProfile(userId: string, userName: string, avatarUrl: string, signature: string = '',
    address: string = ''): Promise<boolean> {
    if (!this.rdbStore || userId === '') {
      return false;
    }

    const currentUser = await this.getUserByColumn('ID', userId) ?? await this.getUser(userId);
    if (currentUser === null) {
      return false;
    }

    const sameNameUser = await this.getUser(userName);
    if (sameNameUser !== null && sameNameUser.userID !== currentUser.userID) {
      return false;
    }

    const predicates = new relationalStore.RdbPredicates(UserDBManager.TABLE_NAME);
    predicates.equalTo('ID', currentUser.userID ?? '');
    const valueBucket: ValuesBucket = {
      USERNAME: userName,
      AVATAR_URL: avatarUrl,
      SIGNATURE: signature,
      ADDRESS: address
    };
    const rows = await this.rdbStore.update(valueBucket, predicates);
    return rows > 0;
  }

  public async userExists(identifier: string): Promise<boolean> {
    if (identifier === '') {
      return false;
    }
    if (!this.rdbStore) {
      return false;
    }

    return await this.existsByColumn('USERNAME', identifier) ||
      await this.existsByColumn('PHONE', identifier) ||
      await this.existsByColumn('EMAIL', identifier);
  }

  private addIdentifierPredicates(predicates: relationalStore.RdbPredicates, identifier: string): void {
    predicates.equalTo('USERNAME', identifier).or().equalTo('PHONE', identifier).or().equalTo('EMAIL', identifier);
  }

  private async existsByColumn(column: string, value: string): Promise<boolean> {
    if (!this.rdbStore || value === '') {
      return false;
    }

    const predicates = new relationalStore.RdbPredicates(UserDBManager.TABLE_NAME);
    predicates.equalTo(column, value);
    const resultSet = await this.rdbStore.query(predicates, ['ID']);
    const exists = resultSet.rowCount > 0;
    resultSet.close();
    return exists;
  }

  private async loginByColumn(column: string, value: string, password: string): Promise<boolean> {
    if (!this.rdbStore || value === '') {
      return false;
    }

    const predicates = new relationalStore.RdbPredicates(UserDBManager.TABLE_NAME);
    predicates.equalTo(column, value).and().equalTo('PASSWORD', password);
    const resultSet = await this.rdbStore.query(predicates, ['ID']);
    const exists = resultSet.rowCount > 0;
    resultSet.close();
    return exists;
  }

  private async getUserByColumn(column: string, value: string): Promise<UserModel | null> {
    if (!this.rdbStore || value === '') {
      return null;
    }

    const predicates = new relationalStore.RdbPredicates(UserDBManager.TABLE_NAME);
    predicates.equalTo(column, value);
    const resultSet = await this.rdbStore.query(predicates,
      ['ID', 'USERNAME', 'PHONE', 'EMAIL', 'AVATAR_URL', 'SIGNATURE', 'ADDRESS', 'PASSWORD']);
    if (resultSet.rowCount <= 0 || !resultSet.goToFirstRow()) {
      resultSet.close();
      return null;
    }

    const user = new UserModel();
    user.userID = resultSet.getLong(resultSet.getColumnIndex('ID')).toString();
    user.userName = resultSet.getString(resultSet.getColumnIndex('USERNAME'));
    user.phone = resultSet.getString(resultSet.getColumnIndex('PHONE'));
    user.email = resultSet.getString(resultSet.getColumnIndex('EMAIL'));
    user.avatarUrl = resultSet.getString(resultSet.getColumnIndex('AVATAR_URL')) || DEFAULT_AVATAR;
    user.signature = resultSet.getString(resultSet.getColumnIndex('SIGNATURE'));
    user.address = resultSet.getString(resultSet.getColumnIndex('ADDRESS'));
    user.pwd = resultSet.getString(resultSet.getColumnIndex('PASSWORD'));
    resultSet.close();
    return user;
  }

  private async ensureColumn(column: string, type: string): Promise<void> {
    if (!this.rdbStore) {
      return;
    }

    try {
      await this.rdbStore.executeSql(`ALTER TABLE ${UserDBManager.TABLE_NAME} ADD COLUMN ${column} ${type}`);
    } catch (err) {
      console.info(`[UserDB] column ${column} already exists or cannot be added.`);
    }
  }
}
