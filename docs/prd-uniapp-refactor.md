# 农飞侠 · uni-app 双角色小程序重构 PRD 规划方案
**PRD 版本**：v1.0.0
**规划日期**：2026-10-10
**规划人**：产品合伙人
**产品形态**：单小程序双角色（农场主 / 飞手内切换），appid=wx735e9a0ee1368fa0，1 套代码 1 个发布包
**替换目标**：彻底删除 apps/customer-mini / apps/pilot-mini 两套 Taro React 代码 → 迁移到 uni-app Vue3 + uni-ui
**后端约定**：`apps/server` 100% 保持不变，40 条 API / 13 张表 DDL 完全沿用（对照 [API-DB 规格文档](./api-db-spec.md)）

---

## 0. 执行摘要（供非技术快速理解）

### 0.1 为什么做这次重构
| 问题 | 现状（Taro） | 目标（uni-app） |
| --- | --- | --- |
| 启动白屏 | iOS 26.1 真机基础库 3.17.4 连续抛 bind 栈溢出 + dt.mw undefined，需在构建期写文件 hack 才能规避 | uni-app 官方维护，微信沙箱兼容度高，1 次 build 即过 |
| 双小程序冗余 | customer-mini / pilot-mini 两套独立工程，同一 user 要注册两次、切身份不便 | 单小程序启动双卡选身份，「我的」一键切换；同一 (appid,openid) 复用同一条 me |
| UI 一致性差 | PublishPanel / MapScene 手搓 scss，尺寸层级依赖人工计算 | uni-ui 组件库（Picker/SwipeCell/Card/Empty/Popup）统一交互 + Figma 再盖主题色 |
| 维护成本高 | Taro4 非 LTS，process.env getter 需自己手写注入；未来微信更新基础库还会踩坑 | uni-app 发行微信小程序是主赛道，官方跟随微信基础库迭代 |

### 0.2 重构范围（**严格遵守三不碰**）
- ✅ **不碰后端**：apps/server / apps/admin-web / SQLite DB 13 张表 40 条 API 原封不动
- ✅ **不碰业务逻辑**：订单 10 状态机、报价中标 → 验收 → 报告自动生成 全不变
- ✅ **不碰设计内容**：Figma 设计稿里双卡渐变、发布弹窗、作业流程 5 段时间线、4tab 底部菜单 1:1 复现
- ✅ **只换**：前端工程框架（Taro React → uni-app Vue3）+ 文件目录 + 组件写法
- ✅ **只加**：角色切换入口（我的 → 右上角「切到飞手/农场」按钮）

### 0.3 上线三阶段交付节奏
| 阶段 | 交付物 | 周期 | 验收标准 |
| --- | --- | --- | --- |
| **MVP 必做** | 启动选身份 + 农场首页 + 飞手抢单大厅 + 发布需求 + 我的（双份） + 真微信登录 4 步 | 2~3 天 | 不白屏、2 报错 0 条、真机登录成功、发单→接单链路闭环 |
| **二期迭代** | 订单详情 / 报价列表 / 中标 / 作业验收 / 报告留痕 / 实时监管地图 | 3~4 天 | 从发布到「completed」状态走通，报告自动生成 timeline 5 项正确 |
| **三期优化** | 踏勘 GIS、切角色平滑、我的收藏飞手、消息推送、性能埋点 | 2 天 | FCP ≤800ms、切换身份 ≤1.5s |

---

## 1. 需求分析（5 个 W）

### 1.1 业务目标（Why）
1. **上线可用**：先解决「真机调试白屏 / 两个致命报错」阻塞；确保能提审微信小程序
2. **身份双通**：同一手机号/微信号，农户想发布需求就切「农场」，自己有植保机也能接单切「飞手」
3. **长期维护**：升级到 uni-app Vue3 主流生态，后续接 uni-push / 小程序订阅消息 / 直播推流直接用官方插件

### 1.2 用户画像（Who）
| 用户群 | 场景 | 核心痛点 | 核心诉求 |
| --- | --- | --- | --- |
| **C1 农户**（50%） | 50 岁以上、手机基础操作；在海南热带作物基地有 50~300 亩芒果/水稻 | 找不到靠谱飞手；打药时间窗紧；被漫天要价 | 1 分钟下单 → 1 小时内有报价 → 飞手认证照片/距离/评分一眼可见 |
| **C2 飞手**（40%） | 20~40 岁男性；手里有 1~3 台大疆 T40/T50；兼职接单 | 单源不稳定；自己找地费时；收款难 | 抢单大厅实时看单 → 一键报价 → 干完就有报告留痕收款 |
| **C3 平台运营**（10%） | 后台审核认证、派单、处理投诉 | 登录循环、微信流水不清晰 | 数据看板一眼看今日单、在册飞手、登录失败原因 |

### 1.3 核心痛点（Pain）→ 产品价值主张（Value）
| Pain | 产品解决方案 |
| --- | --- |
| 真机启动白屏（两个致命报错） | 切 uni-app + 启动首帧**不调用任何 Taro/H5 特定 API**，0 次 process.env 运行时访问 |
| 双角色要装两个小程序 | 单包双卡 + 右上角切换角色（重刷 token 即可，不用重登） |
| 发布需求表单作物 / 服务空数组崩溃 | uni-ui Picker 统一包装 `<nfx-picker>` 组件空态兜底，永远不把 [] 直接传入 |
| 循环登录计数异常 | 登录用 Pinia 全局 `ensureLogin()` 单 Promise + 60s 缓存；再加 `wx_login_logs` 去重检查 middleware |

### 1.4 核心价值主张（一句话）
> 农户 1 分钟发植保需求，飞手 30 秒抢单报价，**同一微信账号双身份无缝切换**，靠 uni-app 工程稳定上线、长期维护低成本。

---

## 2. 功能规划（分 MVP / 二期 / 三期）

### 2.1 MVP 必做（第一阶段，验收通过才能进二期）
**验收公式**：`选身份 → 真微信登录 → 农场首页看精选单 → 农场主发布需求 → 切飞手抢单大厅看到单 → 飞手报价 → 农场确认中标 → 两方我的页正常展示 / 可退出`。

#### 模块 01：启动与身份选择（`pages/select-role/index.vue`）
| 功能 | 说明 | 优先级 |
| --- | --- | --- |
| 首屏身份卡双按钮 | 左右渐变卡：左「我是农场主」绿，右「我是飞手」蓝 | MVP 必做 |
| 真微信授权登录（4 步） | ① uni.login → code；② POST /mini/auth/wechat（带 role）→ 拿 token；③ GET me；④ 有 token 直接跳对应首页 tabBar；失败不做任何 md5 fallback，直接提示 + 返回双卡 | MVP 必做 |
| 手机号授权弹窗 | 用户登录成功 → 我的页显示「未绑定」徽章 → 点击按钮用 `<button open-type="getPhoneNumber">` → POST `/mini/auth/phone` → 写入本地 me.phone | MVP 必做 |
| 首帧防栈溢出 | ① 不做任何 reLaunch/redirectTo 第一帧；② 登录后 400ms 延迟再跳；③ useDidShow 节流 1500ms | MVP 必做 |

#### 模块 02：自定义 TabBar（双模式）
> uni-app 原生 tabBar 不能按角色动态切换，**推荐自定义 tabBar（`components/NfxTabBar.vue`）+ 页面 4 个顶级 tab 共用布局**，结构与 Figma 底部 4 个 icon 完全一致。
| 角色 | Tab1 | Tab2 | Tab3 | Tab4 |
| --- | --- | --- | --- | --- |
| **农场主** | 首页（发布入口 FAB） | 我的订单 | 实时监管 | 我的 |
| **飞手** | 抢单大厅 | 作业中 | 任务报告 | 我的 |

> **「推荐」自定义 tabBar**：好做双模式动态、圆角渐变 FAB 贴在第三个 tab 位置不生硬。「备选」原生 tabBar + 条件编译出两套 pages.json → 同一 appid 没法动态切，**不推荐**。

#### 模块 03：农场首页（`pages/farm/home/index.vue`）
| 功能 | 说明 | 接口 | 优先级 |
| --- | --- | --- | --- |
| 顶部轮播 banner 3~8 张 | 空态 Empty：「后台未配置 banner」 | K3 `/home/summary.banners` | MVP |
| 4 宫格服务图标（F1 前 4 项） | 空态：「暂无服务类型，联系后台配置」 | K3.services；空时不跳转 | MVP |
| 精选推荐任务 3 条卡片 | featured=1 | K3.featured | MVP |
| 最新需求 6 条瀑布流 | 按时间 | G2 `/orders/home`（或复用 K3.featured 合并） | MVP |
| 飞手地图 + 飞手列表 20 条 | 高德 amap-wx.js（从 libs 搬 uni-app 原生插件） | K3.pilots | MVP |
| 右下角悬浮渐变 FAB「+ 发布」 | 点击打开发布弹窗（不是新页面） | 本地组件 | MVP |
| 发布弹窗 PublishPanel | 8 字段表单（location/crop/ service/ acreage/ price（可选）/ note / 3 张图）；**空作物/空服务 Picker 兜底 PLACEHOLDER** | F1 服务 F2 作物 G5 POST /orders | MVP |

#### 模块 04：飞手抢单大厅（`pages/pilot/hall/index.vue`）
| 功能 | 说明 | 接口 | 优先级 |
| --- | --- | --- | --- |
| 顶部筛选条 | 作物（全部/水稻/芒果…）/ 距离（10km 内 / 不限）/ 服务类型（全部） | 本地 filter | MVP |
| 单卡列表（SwipeCell 左滑「1 键报价」） | 卡片：作物 / 亩数 / 地址 / 距离 / 已报价条数 / 置顶精选标签 | G2 + G1 featured | MVP |
| 点单卡进详情 | 需求完整描述 + 9 张图 + 报价列表 + 底部「立即报价」按钮 | G4 /orders/:id | MVP |
| 报价 Popup | 价格 / 到场时间 / 标签（自带装备 / 承保...）+ 提交 | H5 POST /quotes | MVP |

#### 模块 05：我的（双角色共用 `pages/profile/index.vue`，顶部展示按角色变）
| 功能 | 农场模式 | 飞手模式 | 接口 | 优先级 |
| --- | --- | --- | --- | --- |
| 顶部头像卡 | 昵称+认证徽章+「我是农场主」标签 | 姓名+认证徽章+「我是飞手」标签 + 评分/作业亩数 | B2 GET me | MVP |
| 入口 1：资料编辑 | 昵称 / 头像 / 地址 / 手机号绑定 | 姓名 / 头像 / 年龄 / 年限 / 认证上传入口 / 手机号 | B3 profile + B4 phone | MVP |
| 入口 2：订单聚合卡 | 全部 / 报价中 / 进行中 / 待验收 / 已完成（5 状态 Tab） | 全部 / 已抢 / 进行中 / 已完成 / 报告（5 Tab） | G3 /orders status filter | MVP |
| 入口 3：切换身份按钮 | 「切换为飞手」→ 清 token → 跳身份选择页 | 「切换为农场主」→ 同上 | 本地 | MVP |
| 入口 4：退出登录 | 清 token + 回到 select-role | 同左 | B5 logout | MVP |
| 空态 | 未登录时：引导去登录 | 同左 | 本地 Empty | MVP |

#### 模块 06：通用工具层（不可见但 MVP 必须）
| 工具 | 说明 | 优先级 |
| --- | --- | --- |
| Pinia `stores/auth.ts` | me / token / role 三核心 state；`ensureLogin(force)` 单 Promise + 60s 缓存；logout 原子 | MVP |
| Pinia `stores/home.ts` | banners/services/crops/featured/latestDemands；`refreshHome()` 调用 K3；900ms 首帧延迟防栈爆 | MVP |
| Pinia `stores/orders.ts` | myOrders / selected；createQuote / winQuote / acceptance 三个动作 | MVP |
| `utils/request.ts` | uni.request Promise 封装；自动 Bearer token；自动局域网 IP（编译时注入，跟 Taro 一样，192.168 > 10 > 172）；401 → 清 token 跳身份选择；**0 处 process.env**（写死在 env.ts 常量，Vite build 替换） | MVP |
| components/NfxEmpty.vue | 全端空态（缺数据/无网络/未登录）3 种图标+文案 | MVP |
| components/NfxPicker.vue | `<uni-data-picker>` + range 空 PLACEHOLDER + disabled；**不再空数组传入基础库**（根治 dt.mw） | MVP |

---

### 2.2 二期迭代（MVP 验收通过后做）

| 模块 | 功能点 | 接口 |
| --- | --- | --- |
| 订单详情（双角色同页） | 顶部状态条（10 状态 10 色）/ 信息区（作物/面积/地点/报价中标）/ 时间线 / Tab：需求描述 | 报价列表 / 作业报告 / 验收单；底部 CTA（报价 / 确认中标 / 作业开始 / 提交验收） | G4 + H2 + I1 + G7 status + H7 win + G8 acceptance |
| 农场订单列表 Tab 过滤 | 5 Tab + 下拉刷新 + 上拉分页 | G3 `/orders` 带 status/keyword |
| 飞手作业中 Tab | 进行中订单卡片；左滑：开始作业 / 完成作业 / 现场图上传 | G7 PATCH status |
| 验收页（独立页） | pass/fail 二选一 + 评语 + 9 张现场图 | G8 POST acceptance |
| 飞手报告 Tab | 报告卡片列表，timeline 5 段展开折叠 | I1 GET reports |
| 实时监管页（农场 Tab3） | 高德地图 + 飞手 marker（K3 pilots 经纬度）+ 点 marker 弹卡片；现场视频占位（下一版） | D1 GET pilots + 本地 amap SDK |
| 我的资料完整版（飞手） | 认证表单上传（身份证正反面 / CAAC 无人机驾驶证书 / 植保机型号 / 作业亩数历史累计） | B3 profile PUT |

---

### 2.3 三期优化

| 模块 | 功能 | 说明 |
| --- | --- | --- |
| 踏勘 GIS 页 | 作业前无人机飞一圈自动描地块 polygon → 算真实 acreage，回写 order | 三期 |
| 切换身份无感 | 同一 (appid,openid) 如果已有两条 wx_accounts 记录，直接替换 token 不重跳身份选择页（体验升级） | 三期 |
| 消息中心 + 订阅消息 | 「您有一条新报价」「飞手已到场签到」「验收已通过 请查收报告」（uni-subscribe + 微信模板消息） | 三期 |
| 性能埋点 | FCP / 启动到首屏可交互 / 关键事件（登录成功/发布成功/中标）上报到自建 statsd | 三期 |

---

## 3. 信息架构（IA，可直接对应 pages.json）

```
pages/
├── select-role/index.vue          ——— 启动首屏（entry page）
├── farm/
│   ├── home/index.vue             ——— 农场 Tab1：首页 + FAB 发布
│   ├── orders/index.vue           ——— 农场 Tab2：我的订单 5 Tab
│   ├── order-detail/index.vue     ——— 农场订单详情
│   ├── monitor/index.vue          ——— 农场 Tab3：实时监管地图
│   ├── quotes/index.vue           ——— 二期 报价对比列表
│   └── publish/Popup.vue          ——— 组件层发布弹窗（嵌入 home）
├── pilot/
│   ├── hall/index.vue             ——— 飞手 Tab1：抢单大厅
│   ├── work/index.vue             ——— 飞手 Tab2：作业中
│   ├── work-detail/index.vue      ——— 飞手作业详情（复用 order-detail）
│   ├── report/index.vue           ——— 飞手 Tab3：我的报告
│   ├── prepare/index.vue          ——— 二期 飞手备勤设置
│   └── quote-popup/Popup.vue      ——— 飞手报价弹窗组件
├── public/
│   ├── acceptance/index.vue       ——— 通用验收页（共用）
│   └── survey/index.vue           ——— 三期 通用踏勘页
├── profile/
│   └── index.vue                  ——— Tab4：我的（按 role 动态渲染）
components/
├── NfxTabBar.vue                  ——— 双模式自定义 TabBar
├── NfxEmpty.vue                   ——— 空态
├── NfxPicker.vue                  ——— 安全 Picker（永远不传空数组）
├── OrderCard.vue                  ——— 订单卡片
├── QuoteItem.vue                  ——— 报价条
├── ReportCard.vue                 ——— 报告卡片
├── PilotAvatarStack.vue           ——— 飞手头像+标签组
├── MapScene.vue                   ——— 高德地图封装（移 libs/amap-wx.js 到 uni_modules）
└── PublishPanel.vue               ——— 发布需求弹窗（MVP）
```

---

## 4. 核心业务流程 & 用户旅程（双角色）

### 4.1 角色切换流程（关键新增）
```
APP 启动
  ↓
uni.getStorageSync('nfx_role') 存在？
  ├─ YES → 直接进入对应 tabBar 首页 → onShow 中 ensureLogin()
  └─ NO  → 展示 pages/select-role/index.vue（双卡）
       ↓ 用户点击「我是农场主」
       ↓ uni.login() → 拿到 code
       ↓ POST /mini/auth/wechat { code, role:'customer' }
       ├─ 成功 → setStorageSync nfx_role='customer' + token + me → reLaunch('/pages/farm/home/index')
       └─ 失败 (errcode=40029 最常见) → toast「请杀掉微信重进再试」，不做 fallback

我的页面 → 右上角「切换身份」按钮
  ↓ uni.showModal 确认
  ↓ 调 logout()（服务端无状态）→ removeStorageSync('nfx_mini_token')
  ↓ 保留 nfx_last_role_ever（用于下次默认建议卡）
  ↓ reLaunch('/pages/select-role/index')
```
> **「推荐」简单方案（如上）**：不引入双 role 并行 DB 字段，切换身份 = 换 token + 重进首屏，100% 不碰现有 DB schema。「备选」在 wx_accounts 中同一 openid 查 2 条记录直接对换 userType，需要改造 /mini/auth/wechat 逻辑，DB 不动但服务端代码得改 → **不推荐**，先推 MVP 上了再评估是否加无感切换（三期）。

### 4.2 农场主 发单 → 中标 → 验收 旅程
```
进入 farm/home
  ↓ +FAB → PublishPanel
  ↓ 选地点(搜索或选择) / 作物(NfxPicker) / 服务 / 面积 / 可选定价 / 备注 → 提交
  ↓ POST /orders（成功 id=order-xxx-xxxx）
  ↓ 跳 order-detail
  ↓ 等待报价 → 收到 3 条报价 H2
  ↓ 农场点某条「确认中标」→ POST /quotes/:id/win → orders 状态 pending_supplement
  ↓ 飞手作业完，业主验收页 G8 POST acceptance result=pass
  ↓ orders=completed + reports 行自动生成 timeline/trace_grid/attachments
  ↓ 我的 Tab 报告入口可查 I1
```

### 4.3 飞手 抢单 → 报价 → 作业旅程
```
pilot/hall 抢单大厅
  ↓ 筛选附近单 → 点卡片进 work-detail
  ↓ 底部「立即报价」→ Popup 填 ¥/亩 + 到场时间 + 标签
  ↓ POST /quotes H5（成功）
  ↓ 回到 work 作业 Tab → 等业主选中中标 → orders.status pending_supplement / pending_start
  ↓ 到场作业 → 作业中 PATCH G7 working → 干完提交 PATCH pending_acceptance
  ↓ 验收通过 → 报告 I1 自动生成 → 我的报告 Tab3 展示
```

---

## 5. 原型交互建议（非 UI 稿 / 只说结构与关键逻辑）

### 5.1 启动页 select-role
- **页面结构**：顶部 Logo + 文案「请选择身份」1 行 + 中间 56% 高度两张 16:9 渐变大卡（左绿 #19b56b / 右蓝 #3b82f6）+ 底部小字灰文「首次进入需微信授权登录 · 同一账号可随时切换身份」。
- **交互**：点卡片 → uni.vibrateShort + 300ms light 缩放反馈 → uni.login code → 转菊花 loading → 跳首页。
- **失败回退**：微信返回 errcode != 0 → 顶部 toast + 卡恢复可点，不清空页面。**绝不 fallback 到假登录**（与用户真微信要求一致）。

### 5.2 自定义 TabBar（重点）
- **高度**：56 px（不含安全区）+ 34 px 底部安全区（iPhone）= 90 px 外层。
- **层级**：`z-index:999`；首页 FAB「+ 发布」在 2/3 Tab 交界悬浮 56 px 圆形渐变 `#19b56b → #22c55e` 50% 圆角，**不与 TabBar 组件绑定定位，直接写在 farm/home 根层 fixed**，便于像素级对齐 Figma。
- **切换动效**：点 Tab 先 icon 变激活色 120ms，再 250ms 内容页淡入；避免 reLaunch（会重扫白屏）→ 用 `uni.switchTab` + `nfx_tab` storage 当前 tab 做路由级缓存。

### 5.3 发布弹窗 PublishPanel（MVP 最易出坑的组件）
- **交互顺序**：先定位 → 再选作物 → 再选服务 → 面积 → 价格（选填，空=走报价模式）→ 备注 → 3 张图片。
- **必填校验**：location_name / crop / service_type / acreage 4 个任何空点提交 → 对应表单项 500ms 左右红边 shake + 顶 toast「请先填写 XX」。
- **最关键：空 Picker**：作物 / 服务 两种字典如果后端是空数组（新后台未配置），**`NfxPicker` 自动塞 placeholder 列表「暂无选项，请去后台配置」+ disabled=true**，onChange 提前 return 不写假值。绝对不把 `range=[]` 直接传入 `<uni-data-picker>` / `<picker>` 基础库组件（对应原 dt.mw undefined 错误 ②）。

### 5.4 订单详情时间线
- 10 状态 → 映射 5 个实线节点：已发布 → 已中标 → 作业中 → 待验收 → 已完成；其余 5 个状态（platform_guarantee / pending_supplement / pending_confirm / pending_start / canceled）渲染成小灰色虚线节点放在对应节点之间，不占主 CTA 位。

---

## 6. 商业落地与技术选型

### 6.1 技术选型（最终决策 = 用户已全部选推荐）

| 维度 | 选型 | 原因 |
| --- | --- | --- |
| 框架 | **uni-app Vue3 + Vite** | uni-app 微信小程序生态最成熟，跟随微信官方基础库升级 |
| 语法 | `<script setup> + TypeScript` | 最佳实践，代码量最少、可读性最强 |
| 状态管理 | Pinia 分模块（auth/home/orders/dicts） | 官方推荐；持久化插件 `pinia-plugin-persistedstate` 写入 uni.storage |
| UI 库 | **uni-ui（uni_modules 引入）** | 不额外加 nut-uniapp，避免两套样式混排；自定义组件 6~8 个补 uni-ui 不够的地方（NfxPicker/NfxEmpty 等） |
| 工程形态 | **HBuilderX 标准目录（apps/nfx-mini）** | 最稳；CLI `uni build:mp-weixin` 同时也支持自动化；HBuilderX 真机调试一键扫码无坑 |
| 请求层 | uni.request + Promise 封装（自己写 60 行） | 不用 luch-request；保持轻量；`utils/request.ts` 带 401、局域网 IP、限流、日志 |
| 地图 | amap-wx.js 搬过来放 uni_modules/amap-wx，加条件编译 `//#ifdef MP-WEIXIN` 仅微信小程序加载 | 符合高德小程序官方 SDK 集成 |
| 环境变量 | Vite `import.meta.env.VITE_*` + 编译时替换；`src/utils/env.ts` 只写常量 `'__VITE_API_BASE__'` 占位，`vite.config.ts` 用 `@rollup/plugin-replace` 再替换一层确保 **dist 0 处 process.env** | 双保险，彻底告别 bind 栈溢出 ① 报错 |

### 6.2 盈利模式（顺带）
> 目前业务阶段先把交易做起来，但产品规划必须预留商业化点，防止后续加不了。
| 阶段 | 模式 | 对应功能点 |
| --- | --- | --- |
| MVP → 二期 | **平台抽佣（5%~8%）** | 中标 price 写入 orders.selected_quote_price → 订单 completed 时自动计算应付飞手 / 平台佣金（后台 stats.dashboard 预留 completedAmount 字段可直接用） |
| 三期 | **飞手 VIP 月卡** | pilots.is_vip=1 → 抢单大厅首页置顶标签 + 排序加权（已在 D1 接口首页 pilots 排序） |
| 远期 | **作业报告 SaaS 导出 PDF** | reports 表 timeline/trace_grid/attachments 全结构化，直接打印 PDF 给农场主存档（涉农补贴申请必备） |

### 6.3 风险点与对应对策
| 风险 | 概率 | 影响 | 对策 |
| --- | --- | --- | --- |
| uni-app 首次构建 amap-wx.js 兼容问题 | 中 | 高（地图白屏） | 先 #ifdef MP-WEIXIN 才 require；不行就换 uni 原生高德插件 `uni-amap`，代码改动只在 MapScene.vue |
| 角色切换后同一 (appid, openid) 有两条 wx_accounts，/orders 列表返回混 | 低 | 中 | JWT 中 userType=customer/pilot 决定查哪张表；G3 已按当前 miniAuth.userId 过滤 → **天然隔离** |
| 自定义 tabBar 安卓低端机动画卡顿 | 中 | 中 | 切换用 opacity/transform，不用 display:block/none；列表页面开骨架屏 uni-skeleton |
| 微信审核"双角色混淆"打回 | 中 | 高 | 启动页 + 我的页明确标注两种身份不同功能；审核辅助材料附说明「农飞侠 = 农户 + 飞手 撮合平台」；最坏：条件编译出两个 pages.json 用同一个仓库打包两套代码发布双 appid（前期按"备选"双小程序保留脚本，随时能切） |

---

## 7. 验收标准（最硬的 KPI）

### 7.1 构建与代码层
- ✅ `apps/customer-mini/` 移动到 `apps/customer-mini.legacy/`；新建 `apps/nfx-mini/` uni-app 工程
- ✅ `uni build:mp-weixin` 0 error 0 warning，包体 ≤ 1.8MB（分包后主包 ≤ 1.2MB）
- ✅ dist 小程序代码 `grep -cE 'process\.env' dist/**/*.js` = 0 次
- ✅ TypeScript strict 模式下 `vue-tsc --noEmit` 0 error

### 7.2 真机调试（iOS 26.1 / 微信 8.0.75 / 基础库 3.17.4）
- ✅ 启动 ≤ 2.5s 进入选身份双卡（FCP ≤ 800ms）；**Console Error 栏 0 条**，特别是：
  - ❌ 不许出现 `Maximum call stack size exceeded bind@[native code]`
  - ❌ 不许出现 `undefined is not an object (evaluating '*.mw')`
- ✅ 身份卡点击 → 真微信登录 → `[WX_LOGIN in / wechat_http / out 200 success]` 3 条 server stdout 出现 → 跳首页成功，**不出现 `request:fail u`**（局域网 IP 自动探测正确）
- ✅ 「我的 → 切换身份」→ 清 token → 回双卡 → 点另一侧身份 → 再进对应 tabBar；**wx_login_logs 5 分钟内 ≤ 2 条 success / 单用户**（不复用缓存才会出现两条切换记录，循环登录 bug = 不允许）。

### 7.3 业务闭环
- ✅ 农场主发布需求 → 飞手抢单大厅能看到 → 飞手报价 → 农场主确认中标 → orders.status=pending_supplement → 双方「我的订单」中 30s 内刷新出该单
- ✅ 验收 PASS → 自动生成报告 5 段时间线 + trace_grid 6 指标 + 4 附件占位；我的报告列表 1 条新增

### 7.4 一致性（和旧设计对比）
- ✅ Figma 设计稿 6 屏核心页：身份双卡 / 农场首页 / 发布弹窗 / 飞手大厅 / 订单详情 / 我的 → **截图偏差 ≤ 2 px**（按 375 宽度比对）
- ✅ 渐变色彩、圆角、字体层级完全沿用 theme.scss（原 src/styles/theme.scss 变量直接搬到 uni.scss 全局变量）

---

## 8. 执行计划（按 Todo 顺序落地，不跳项）

| 序号 | 步骤 | 产出 | 预计时间 |
| --- | --- | --- | --- |
| 1 | 迁移备份：`mv apps/customer-mini apps/customer-mini.legacy`（若 pilot-mini 也同样） | 保留旧代码可随时回滚 | 10 分钟 |
| 2 | 初始化 apps/nfx-mini uni-app Vue3 + Vite + TS 工程，装 pinia / uni-ui / pinia-plugin-persistedstate 3 个依赖；pages.json + manifest.json 写好 appid=wx735e9a0ee1368fa0 | 可 build 的空工程 | 30 分钟 |
| 3 | 搭 4 个工具层：utils/request.ts + utils/env.ts + stores/auth.ts + stores/home.ts + NfxPicker/NfxEmpty 2 组件 | 通用工具就绪 | 1.5 小时 |
| 4 | 写 pages/select-role + 真微信 4 步登录 + 真机 2 报错 0 次确认 | 首屏能过 | 2 小时 |
| 5 | 写自定义 NfxTabBar + farm/home（K3 summary 拉 + FAB 发布 PublishPanel） | 农场主核心 | 3 小时 |
| 6 | 写 pilot/hall + 报价 Popup + 共用 order-detail 页 | 飞手核心链路 | 3 小时 |
| 7 | 写 profile/index（双模式）+ 切换身份入口 + 登出 | 我的闭环 | 1.5 小时 |
| 8 | 走业务闭环 + 真机测试 + 打包 1.8MB 校验 | MVP 验收完成 | 1 天 |
| 9~17 | 二期订单详情完整版 / 飞手 work / 验收 / 报告 / 监管地图（按上面二期表推进） | 二期上线 | 3~4 天 |
| 18~20 | 三期踏勘 / 无感切身份 / 订阅消息 / 埋点 | 三期优化 | 2 天 |

---

## 9. 参考文档（点击跳转）

- 📄 [农飞侠 API 与 DB 完整规格](./api-db-spec.md)（13 表 + 40 接口清单 + 速查表）
- 🎨 Figma 设计稿（冻结版）：`https://www.figma.com/file/oVNZXeOjp365X4zJDbBx45/`
- 🛠️ 本地目录约定：`/Users/mac/project/AIAPP/nongfeixia/apps/nfx-mini` 新建；旧工程移到 `.legacy`；server / admin-web 完全不动
- 🔐 凭证位置（不搬）：`apps/server/.env` 内真 appid / appsecret；小程序端 manifest.json 只填 appid=wx735e9a0ee1368fa0，**不要在小程序工程里存 appsecret**。
