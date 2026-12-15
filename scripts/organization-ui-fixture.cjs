// Isolated browser-test API. No application imports, databases, or outbound requests.
const express = require('../apps/server/node_modules/express');
const app = express();
app.use(require('../apps/server/node_modules/cors')());
app.use(express.json());
let member = { id: 12, name: '隔离测试飞手', phone: '13800000000', status: 1, has_account: 1, is_captain: 0, can_manage_members: 1, can_dispatch: 1 };
const organization = { id: 7, name: '隔离测试组织', org_code: 'TEST-ONLY', status: 1, contact_name: '测试联系人', contact_phone: '13800000000', pilot_count: 1, created_at: Date.now() };
const worker = { id: 13, name: '隔离测试成员', phone: '13900000000', status: 1, certified: 1, certification_status: 'approved', order_count: 0 };
let order = { id: 'UI-TEST-ORDER', location_name: '隔离测试地块', crop: '水稻', service_type: '打药', acreage: 50, price: 500, pilot_id: 12, pilot_name: member.name, status: 'pending_start', can_dispatch: true };
app.get('/__test/state', (req, res) => res.json(member));
app.get('/api/pilot-organizations', (req, res) => res.json({ code: 0, data: { list: [{ ...organization, captain_names: member.is_captain ? member.name : '' }], total: 1 } }));
app.get('/api/pilot-organizations/7/captains', (req, res) => res.json({ code: 0, data: [member] }));
app.put('/api/pilot-organizations/7/captains/12', (req, res) => {
  member = { ...member, ...req.body };
  res.json({ code: 0, data: null });
});
app.get('/api/stats/dashboard', (req, res) => res.json({ code: 0, data: {
  totals: { ordersTotal: 0, pilotsTotal: 1, certifiedPilots: 1, vipPilots: 0, completedAcreage: 0, completedAmount: 0 },
  statusDistribution: [], servicePie: [], recentOrders: [], pilotsTop: [],
  weekLine: { labels: ['11-10','11-11','11-12','11-13','11-14','11-15','11-16'], values: [0,0,0,0,0,0,0] },
  organizations: [{ ...organization, member_count: 1, captain_count: member.is_captain ? 1 : 0 }],
} }));
app.get('/api/service-organizations/check', (req, res) => res.json({ code: 0, data: { is_captain: true, organization } }));
app.get('/api/service-organizations/mine', (req, res) => res.json({ code: 0, data: { organization, captain: { id: 12, name: member.name }, permissions: { manage_members: true, dispatch: true, configure_permissions: false } } }));
app.get('/api/service-organizations/dashboard', (req, res) => res.json({ code: 0, data: {
  members: { total: 2, certified: 2, enabled: 2 }, states: [{ status: 'pending_start', count: 1, acreage: 50 }],
  amounts: { order_amount: 500, accepted_amount: 0 }, services: [{ service_type: '打药', count: 1, acreage: 50 }],
  locations: [], amount_note: '隔离测试数据，非实际到账', location_note: '成员最近保存的位置，非实时定位', updated_at: Date.now(),
} }));
app.get('/api/service-organizations/members', (req, res) => res.json({ code: 0, data: { list: [{ ...member, is_captain: 1, certified: 1 }, worker], total: 2, page: 1, pageSize: 20 } }));
app.get('/api/service-organizations/members/:id', (req, res) => res.json({ code: 0, data: { ...worker, certificates: [] } }));
app.get('/api/service-organizations/orders', (req, res) => res.json({ code: 0, data: { list: [order], total: 1, page: 1, pageSize: 20 } }));
app.get('/api/service-organizations/orders/:id', (req, res) => res.json({ code: 0, data: { ...order, acceptance: [], dispatches: [] } }));
app.post('/api/service-organizations/orders/:id/dispatch', (req, res) => {
  order = { ...order, pilot_id: worker.id, pilot_name: worker.name, can_dispatch: false, dispatched_to: worker.name, dispatched_by: member.name };
  res.json({ code: 0, data: null });
});
app.get('/api/pilots/mine/profile', (req, res) => res.json({ code: 0, data: { pilot: { id: 12, name: member.name, certified: 1, certification_status: 'approved' } } }));
app.use('/api', (req, res) => res.json({ code: 0, data: { list: [], total: 0 } }));
app.listen(6181, '127.0.0.1', () => console.log('Isolated UI fixtures: http://127.0.0.1:6181 (no production access)'));
