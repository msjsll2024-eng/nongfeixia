const assert = require('node:assert/strict');
const { test, before, after, beforeEach } = require('node:test');
const path = require('node:path');
const Module = require('node:module');
const express = require('express');

// Do not import the application's DB: it initializes the configured production schema.
process.env.DOTENV_CONFIG_PATH = path.join(__dirname, '__no_env_for_tests__');
process.env.JWT_MINI_SECRET = 'isolated-mini-test-secret';
process.env.JWT_ADMIN_SECRET = 'isolated-admin-test-secret';
const dbPath = path.resolve(__dirname, '../dist/db.js');
let state;
function reset() {
  state = {
    captain: { id: 7, name: '测试服务组织', pilot_id: 11, pilot_name: '测试队长', can_manage_members: 1, can_dispatch: 1 },
    pilots: [
      { id: 11, name: '测试队长', pilot_organization_id: 7, wechat_openid: 'captain-openid', status: 1, certified: 1, certification_status: 'approved' },
      { id: 12, name: '测试飞手', pilot_organization_id: 7, wechat_openid: 'pilot-openid', status: 1, certified: 1, certification_status: 'approved' },
      { id: 13, name: '待加入飞手', pilot_organization_id: null, wechat_openid: 'new-openid', status: 1, certified: 1, certification_status: 'approved' },
    ],
    order: { id: 'test-order', pilot_id: 11, pilot_name: '测试队长', status: 'pending_start', service_organization_id: 7, contracting_pilot_id: 11 },
    dispatches: [], preparation: false, writes: [], failAudit: false,
  };
}
reset();
async function queryOne(sql, params = []) {
  if (sql.includes('FROM organization_captains oc JOIN pilots p')) {
    return params[0] === 'captain-openid' && state.captain && state.pilots[0].status === 1
      ? { ...state.captain } : null;
  }
  if (sql.includes('FROM pilot_organizations')) return { id: 7, name: '测试服务组织' };
  if (sql.includes('FROM organization_dispatches')) return state.dispatches[0] || null;
  if (sql.includes('FROM reports')) return null;
  if (sql.includes('FROM order_flight_tracks')) return { n: 0 };
  if (sql.includes('FROM order_preparations')) return { id: 1, order_id: 'test-order', required_contents: [] };
  if (sql.includes('FROM prep_check_records')) return state.preparation ? { id: 1 } : null;
  if (sql.includes('FROM orders')) return params[0] === state.order.id ? { ...state.order } : null;
  if (sql.includes('FROM pilots')) {
    const p = state.pilots.find(p => p.id === Number(params[0]));
    if (sql.includes('AND pilot_organization_id = ?') && p?.pilot_organization_id !== Number(params[1])) return null;
    return p ? { ...p } : null;
  }
  throw new Error(`Unexpected SQL in isolated test: ${sql}`);
}
async function exec(sql, params = []) {
  state.writes.push({ sql, params });
  if (sql.startsWith('UPDATE orders SET pilot_id')) {
    Object.assign(state.order, { pilot_id: params[0], pilot_name: params[1], contracting_pilot_id: params[2], service_organization_id: params[3] });
  } else if (sql.startsWith('UPDATE orders SET status')) {
    state.order.status = params[0];
  } else if (sql.startsWith('INSERT INTO organization_dispatches')) {
    if (state.failAudit) throw new Error('simulated audit failure');
    state.dispatches.push({ id: 1, order_id: params[0], captain_id: params[2], pilot_id: params[3] });
  } else if (sql.startsWith('UPDATE pilots SET pilot_organization_id')) {
    state.pilots.find(p => p.id === params[3]).pilot_organization_id = params[0];
  }
  return { affectedRows: 1, insertId: 1 };
}
let queue = Promise.resolve();
const mockDb = {
  queryOne, query: async () => [], exec,
  connWrap: () => ({ queryOne, query: async () => [], exec }),
  tx: fn => {
    const result = queue.then(async () => {
      const previous = structuredClone(state);
      try { return await fn({}); } catch (error) { state = previous; throw error; }
    });
    queue = result.catch(() => {});
    return result;
  },
  Cache: { delPattern: async () => {} },
};
const originalLoad = Module._load;
Module._load = function(request, parent, isMain) {
  if (Module._resolveFilename(request, parent) === dbPath) return { __esModule: true, default: mockDb };
  return originalLoad.apply(this, arguments);
};
const router = require('../dist/routes/service-organizations.js').default;
const adminRouter = require('../dist/routes/pilot-organizations.js').default;
const ordersRouter = require('../dist/routes/orders.js').default;
const { signMini, signAdmin } = require('../dist/utils/jwt.js');
const { dispatchError, photoUrls } = require('../dist/utils/serviceOrganization.js');
Module._load = originalLoad;

let server, base;
const token = (id = 11, userType = 'pilot', openid = 'captain-openid') =>
  signMini({ type: 'mini', userType, userId: id, openid, appId: 'isolated-test', role: userType });
async function api(url, options = {}) {
  const { auth = token(), ...rest } = options;
  const response = await fetch(base + url, { signal: AbortSignal.timeout(3000), ...rest, headers: { 'Content-Type': 'application/json', ...(auth ? { Authorization: `Bearer ${auth}` } : {}) } });
  return { status: response.status, body: await response.json() };
}
const dispatch = pilotId => api('/org/orders/test-order/dispatch', { method: 'POST', body: JSON.stringify({ pilot_id: pilotId }) });
before(async () => {
  const app = express();
  app.use(express.json());
  app.use('/org', router);
  app.use('/admin-org', adminRouter);
  app.use('/orders', ordersRouter);
  app.use((error, req, res, next) => res.status(500).json({ code: 500, msg: error.message }));
  server = await new Promise(resolve => { const listener = app.listen(0, '127.0.0.1', () => resolve(listener)); });
  base = `http://127.0.0.1:${server.address().port}`;
});
after(() => new Promise(resolve => server.close(resolve)));
beforeEach(reset);

test('未登录不可读取组织数据', async () => assert.equal((await api('/org/mine', { auth: null })).status, 401));
test('普通飞手无队长权限', async () => assert.equal((await api('/org/mine', { auth: token(12, 'pilot', 'pilot-openid') })).status, 403));
test('需求方身份可以发现队长标签但不能直接管理组织', async () => {
  const auth = token(51, 'customer');
  assert.equal((await api('/org/check', { auth })).body.data.is_captain, true);
  assert.equal((await api('/org/mine', { auth })).status, 403);
});
test('账号ID与队长不一致时拒绝访问', async () => assert.equal((await api('/org/mine', { auth: token(99) })).status, 403));
test('撤销队长后立即失去访问权限', async () => {
  state.captain = null;
  assert.equal((await api('/org/check')).body.data.is_captain, false);
  assert.equal((await api('/org/mine')).status, 403);
});
test('停用账号后立即失去权限', async () => {
  state.pilots[0].status = 0;
  assert.equal((await api('/org/mine')).status, 403);
});
test('跨组织成员详情返回404', async () => {
  state.pilots[1].pilot_organization_id = 8;
  assert.equal((await api('/org/members/12')).status, 404);
});
test('缺少成员管理权限不能搜索和绑定飞手', async () => {
  state.captain.can_manage_members = 0;
  assert.equal((await api('/org/member-search?phone=13800000000')).status, 403);
  assert.equal((await api('/org/members', { method: 'POST', body: '{"pilot_id":13}' })).status, 400);
  assert.equal(state.writes.length, 0);
});
test('绑定已有无组织飞手，拒绝重复绑定', async () => {
  assert.equal((await api('/org/members', { method: 'POST', body: '{"pilot_id":13}' })).status, 200);
  assert.equal(state.pilots[2].pilot_organization_id, 7);
  assert.equal((await api('/org/members', { method: 'POST', body: '{"pilot_id":13}' })).status, 400);
});
test('队长不能自行授予管理员权限', async () => {
  assert.equal((await api('/admin-org/7/captains/12', { method: 'PUT', body: '{"is_captain":true,"can_manage_members":true,"can_dispatch":true}' })).status, 401);
});
test('后台只能授权本组织成员且校验布尔参数', async () => {
  const auth = signAdmin({ type: 'admin', id: 1, username: 'isolated', role: 'super' });
  assert.equal((await api('/admin-org/7/captains/12', { auth, method: 'PUT', body: '{"is_captain":"true"}' })).status, 400);
  state.pilots[1].pilot_organization_id = 8;
  assert.equal((await api('/admin-org/7/captains/12', { auth, method: 'PUT', body: '{"is_captain":true,"can_manage_members":true,"can_dispatch":true}' })).status, 400);
});
test('缺少分派权限时不写入数据库', async () => {
  state.captain.can_dispatch = 0;
  assert.equal((await dispatch(12)).status, 400);
  assert.equal(state.writes.length, 0);
});
test('合法分派更新执行人并保留原接单人和组织快照', async () => {
  assert.equal((await dispatch(12)).status, 200);
  assert.equal(state.order.pilot_id, 12);
  assert.equal(state.order.contracting_pilot_id, 11);
  assert.equal(state.order.service_organization_id, 7);
  assert.equal(state.dispatches.length, 1);
});
test('重复并发分派只有一次成功', async () => {
  const results = await Promise.all([dispatch(12), dispatch(12)]);
  assert.deepEqual(results.map(result => result.status).sort(), [200, 400]);
  assert.equal(state.dispatches.length, 1);
});
test('分派后旧队长不能再以执行人身份查看或操作订单，新飞手可以', async () => {
  await dispatch(12);
  assert.equal((await api('/orders/test-order')).status, 403);
  const auth = token(12, 'pilot', 'pilot-openid');
  assert.equal((await api('/orders/test-order', { auth })).status, 200);
  assert.equal((await api('/orders/test-order/status', { method: 'PATCH', body: '{"status":"working"}' })).status, 403);
  assert.equal((await api('/orders/test-order/status', { auth, method: 'PATCH', body: '{"status":"working"}' })).status, 200);
});
test('分派后旧队长不可提交作业准备记录', async () => {
  await dispatch(12);
  assert.equal((await api('/orders/preparations/1/check', { method: 'POST', body: '{"check_type":"photo","result":{"checked":true}}' })).status, 403);
});
test('已有准备记录不允许分派', async () => {
  state.preparation = true;
  assert.equal((await dispatch(12)).status, 400);
  assert.equal(state.writes.length, 0);
});
test('审计记录写入失败时回滚执行人变更', async () => {
  state.failAudit = true;
  assert.equal((await dispatch(12)).status, 500);
  assert.equal(state.order.pilot_id, 11);
});
test('拒绝已开工、已作业、已验收、取消及未接订单', () => {
  for (const status of ['working', 'pending_acceptance', 'completed', 'canceled', 'pending_pickup', 'pending_quote', 'acceptance_failed']) {
    assert.ok(dispatchError({ ...state.order, status }, state.pilots[1], 11, 7), status);
  }
});
test('拒绝跨组织、未认证、停用、自派及非本人承接订单', () => {
  const pilot = state.pilots[1];
  for (const target of [{ ...pilot, pilot_organization_id: 8 }, { ...pilot, certified: 0, certification_status: 'pending' }, { ...pilot, status: 0 }, { ...pilot, id: 11 }]) {
    assert.ok(dispatchError(state.order, target, 11, 7));
  }
  assert.ok(dispatchError({ ...state.order, pilot_id: 12 }, pilot, 11, 7));
  assert.ok(dispatchError({ ...state.order, service_organization_id: 8 }, pilot, 11, 7));
  assert.ok(dispatchError({ ...state.order, contracting_pilot_id: 99 }, pilot, 11, 7));
});
test('兼容历史图片数组并过滤损坏证照内容', () => {
  assert.deepEqual(photoUrls('["/uploads/a.jpg"]'), ['/uploads/a.jpg']);
  assert.deepEqual(photoUrls([{ url: '/uploads/b.jpg' }, null, 17]), ['/uploads/b.jpg']);
  assert.deepEqual(photoUrls('invalid'), []);
});
