# 农飞侠 · 服务端数据库 & API 完整规格文档
文档版本：1.0.0
数据库：SQLite 3.x（表结构与 MySQL 兼容，可 1:1 迁移）
小程序端框架：uni-app Vue3（替换原 Taro React）
**核心原则：本文件所有内容严格对应现有 `apps/server/src/routes/*` 真实代码 + `apps/server/data/schema.sql`，不虚构任何字段/接口。**

---

## 目录

1. 数据库 13 张表清单（字段含义 + 索引 + 关联关系）
2. API 分组规格（方法 / URL / 鉴权 / 入参 / 出参 / 对应数据表 / 业务含义）
   2.1 通用响应格式
   2.2 鉴权中间件说明
   2.3 分组 A：Admin 后台登录 / 密码
   2.4 分组 B：小程序登录 / 个人中心 / 手机号 / 登出
   2.5 分组 C：农场主档案 CRUD（后台用）
   2.6 分组 D：飞手档案 CRUD（后台用）
   2.7 分组 E：Banner 轮播图
   2.8 分组 F：字典服务（服务类型 / 作物类型，后台可管）
   2.9 分组 G：订单任务 CRUD + 状态流 + 验收（核心）
   2.10 分组 H：报价（投标）/ 中标确认
   2.11 分组 I：作业报告
   2.12 分组 J：统计看板 + 微信登录流水（后台）
   2.13 分组 K：上传 / 首页摘要
3. 角色合并设计提示（保持数据库 100% 不变）
4. 小程序 → 服务端 接口调用速查表（按页面）

---

## 1. 数据库 13 张表清单

> 统一：所有时间字段使用 **毫秒级 Unix 时间戳 INTEGER**；布尔类字段统一 INTEGER 0/1。

### 1.1 admins（后台管理员）
**用途**：管理端 5173 登录账号，非小程序侧。
| 字段 | 类型 | 必填 | 默认 | 说明 |
| --- | --- | --- | --- | --- |
| id | INTEGER PK AUTO | ✅ | — | 主键 |
| username | TEXT UNIQUE | ✅ | — | 登录账号，唯一 |
| password_hash | TEXT | ✅ | — | bcrypt/salted 哈希后的密码（**不存明文**） |
| nickname | TEXT | ❌ | '超级管理员' | 展示名 |
| avatar | TEXT | ❌ | NULL | 头像 URL |
| role | TEXT | ❌ | 'super' | 角色（预留：super/operator/auditor） |
| created_at | INTEGER | ✅ | — | 创建时间 ms |
| updated_at | INTEGER | ✅ | — | 最后更新 ms |

### 1.2 customers（农场主档案）
**用途**：小程序 role=customer 的用户档案。微信 openid 登录时会自动创建一行。
| 字段 | 类型 | 必填 | 默认 | 说明 |
| --- | --- | --- | --- | --- |
| id | INTEGER PK AUTO | ✅ | — | 主键 userId (customer 侧) |
| external_id | TEXT UNIQUE | ❌ | NULL | 外部系统同步号（预留） |
| nickname | TEXT | ✅ | — | 昵称；默认 `微信用户{openid后4}` |
| phone | TEXT | ❌ | '' | 真手机号（从 wx 手机号接口写入，或 profile 页面手填） |
| avatar | TEXT | ❌ | '' | 头像 URL |
| location | TEXT | ❌ | '' | 地址/所在地（农场地址） |
| certified | INTEGER | ❌ | 0 | 0=未实名；1=已实名/已认证 |
| status | INTEGER | ❌ | 1 | 1=正常；0=禁用 |
| gender | INTEGER | ❌ | 0 | 0=未知；1=男；2=女 |
| wechat_openid | TEXT | ❌ | '' | 微信登录返回的 openid（唯一标识同一小程序下用户） |
| wechat_unionid | TEXT | ❌ | '' | 跨公众号/小程序同主体 unionid（预留） |
| first_login_at | INTEGER | ❌ | NULL | 首次登录 ms |
| last_login_at | INTEGER | ❌ | NULL | 最近登录 ms |
| login_count | INTEGER | ❌ | 0 | 累计登录次数 |
| created_at | INTEGER | ✅ | — | 建档时间 ms |
| updated_at | INTEGER | ❌ | 0 | 最近更新 ms |

### 1.3 pilots（飞手档案）
**用途**：小程序 role=pilot 的用户档案。微信登录 role=pilot 时自动创建。
| 字段 | 类型 | 必填 | 默认 | 说明 |
| --- | --- | --- | --- | --- |
| id | INTEGER PK AUTO | ✅ | — | 主键 userId（pilot 侧） |
| external_id | TEXT UNIQUE | ❌ | NULL | 外部同步号（预留） |
| type | TEXT | ✅ | 'platformPilot' | platformPilot=平台在册飞手；socialPilot=社会化散飞手（默认新注册） |
| name | TEXT | ✅ | — | 飞手姓名；默认 `飞手{openid后4}` |
| organization | TEXT | ❌ | '' | 所属单位/团队 |
| phone | TEXT | ❌ | '' | 真手机号（wx 手机号接口 / 手填） |
| certified | INTEGER | ❌ | 0 | 0=未认证；1=已拿证 |
| age | INTEGER | ❌ | NULL | 年龄 |
| experience_years | INTEGER | ❌ | 0 | 作业年限（年） |
| rating | TEXT | ❌ | '4.8' | 评价星级（存字符串用于展示精度） |
| latitude | REAL | ❌ | NULL | 当前定位纬度，用于首页飞手地图 |
| longitude | REAL | ❌ | NULL | 定位经度 |
| subtitle | TEXT | ❌ | '' | 飞手卡片副标题（例："专注水稻飞防 8 年"） |
| tags | TEXT | ❌ | '[]' | 飞手标签 JSON 数组字符串 → 前端 JSON.parse |
| avatar | TEXT | ❌ | '' | 头像 URL |
| status | INTEGER | ❌ | 1 | 1=上线接单；0=停飞/禁用 |
| is_vip | INTEGER | ❌ | 0 | 1=VIP 飞手；0=普通（首页推荐加权） |
| gender | INTEGER | ❌ | 0 | 0 未知 /1 男 /2 女 |
| wechat_openid | TEXT | ❌ | '' | 微信 openid（用于切换角色回查） |
| wechat_unionid | TEXT | ❌ | '' | 预留 |
| first_login_at | INTEGER | ❌ | NULL | — |
| last_login_at | INTEGER | ❌ | NULL | — |
| login_count | INTEGER | ❌ | 0 | — |
| created_at | INTEGER | ✅ | — | — |
| updated_at | INTEGER | ❌ | 0 | — |
**索引**：(status, is_vip) 用于首页推荐列表排序。

### 1.4 orders（核心订单 / 任务）
**用途**：农场主发布 → 飞手投标报价 → 中标 → 作业 → 验收 → 归档，**业务主链路**。
| 字段 | 类型 | 必填 | 默认 | 说明 |
| --- | --- | --- | --- | --- |
| id | TEXT PK | ✅ | — | 订单号（由端生成：`order-{ts}-{rnd4}`） |
| customer_id | INTEGER | ❌ | NULL | 关联 customers.id（发布者） |
| location_id | TEXT | ❌ | '' | 地块 ID（预留对接 GIS） |
| location_name | TEXT | ✅ | — | 作业地址 / 地块名，首屏显示用 |
| crop | TEXT | ✅ | — | 作物名称（来源于 crop_categories.name） |
| acreage | REAL | ❌ | 0 | 作业面积（亩） |
| service_type | TEXT | ✅ | — | 服务类型 code（service_categories.code） |
| price | REAL | ❌ | NULL | 定价（发布方填写；为空 → 走报价模式 pending_quote） |
| note | TEXT | ❌ | '' | 备注（病虫害/需自备药等） |
| status | TEXT | ✅ | 'pending_quote' | **订单状态机（严格枚举，共 10 项）** → 见 2.9.6 |
| pilot_name | TEXT | ❌ | '' | 中标飞手姓名 |
| pilot_id | INTEGER | ❌ | NULL | 中标飞手 pilots.id |
| selected_quote_price | REAL | ❌ | NULL | 最终中标价（来自 quotes.price） |
| quotes_count | INTEGER | ❌ | 0 | 收到报价条数（统计） |
| can_edit | INTEGER | ❌ | 1 | 1=农场主还可编辑；0=已中标锁定 |
| featured | INTEGER | ❌ | 0 | 1=首页精选推荐单 |
| created_at | INTEGER | ✅ | — | 发布时间 |
| updated_at | INTEGER | ✅ | — | 最近状态变化时间 |
**索引**：(status, updated_at) 首页排序；(customer_id, updated_at) 农场主我的订单；(pilot_id, updated_at) 飞手我的订单。

### 1.5 quotes（报价 / 投标单）
**用途**：飞手针对订单出价 → 农场主选一条 win 中标。
| 字段 | 类型 | 必填 | 默认 | 说明 |
| --- | --- | --- | --- | --- |
| id | INTEGER PK AUTO | ✅ | — | 报价 id |
| order_id | TEXT NOT NULL | ✅ | — | 对应 orders.id（外键） |
| pilot_id | INTEGER | ❌ | NULL | 报价飞手 pilots.id |
| pilot_name | TEXT | ✅ | — | 冗余飞手姓名，方便列表直接展示 |
| type_label | TEXT | ❌ | '' | 报价标签（例："平台承保"） |
| distance | TEXT | ❌ | '' | 距作业地距离 km（字符串便于展示 "12.3 km"） |
| score | TEXT | ❌ | '' | 飞手评分冗余 |
| price | REAL | ✅ | — | 报价（元/亩 或 总价，以 acreage 做上下文） |
| arrival_hint | TEXT | ❌ | '' | 到场时间提示（例："明日上午可到"） |
| tags | TEXT | ❌ | '[]' | 飞手标签 JSON 数组字符串冗余 |
| is_won | INTEGER | ❌ | 0 | 1=已中标（同一 order 下只会 1 条 =1，其余置 0） |
| created_at | INTEGER | ✅ | — | 报价时间 |

### 1.6 reports（作业报告 / 验收留痕）
**用途**：验收 PASS 时自动生成一条；可后台人工编辑。
| 字段 | 类型 | 必填 | 默认 | 说明 |
| --- | --- | --- | --- | --- |
| id | INTEGER PK AUTO | ✅ | — | 主键 |
| order_id | TEXT UNIQUE | ✅ | — | 对应 orders.id（1:1） |
| pilot_id | INTEGER | ❌ | NULL | 作业飞手 |
| report_no | TEXT UNIQUE | ❌ | '' | 报告编号 NF-REP-{ts}-{rnd4} |
| location | TEXT | ✅ | — | 冗余作业地址 |
| acreage | REAL | ❌ | 0 | 实际作业亩数 |
| weather | TEXT | ❌ | '' | 天气（例："晴 28℃ 风力2级"） |
| rating | TEXT | ❌ | '5.0' | 业主打分 |
| tags | TEXT | ❌ | '[]' | 报告标签数组 |
| timeline | TEXT | ❌ | '[]' | 5 段式时间线 JSON 数组 {title,time,desc} |
| trace_grid | TEXT | ❌ | '{}' | 作业留痕指标 JSON 对象 {flightDuration,distance,sorties,...} |
| attachments | TEXT | ❌ | '[]' | 附件 JSON 数组 [{title,url,type}] |
| conclusion | TEXT | ❌ | '' | 验收结论（例："业主验收通过，平台认定归档"） |
| customer_sig_url | TEXT | ❌ | '' | 业主签字图（预留） |
| pilot_sig_url | TEXT | ❌ | '' | 飞手签字图（预留） |
| created_at | INTEGER | ✅ | — | 报告生成时间 |

### 1.7 acceptance_records（验收流水）
验收操作留痕。订单多次退回重验收时每条记录。
| 字段 | 类型 | 必填 | 默认 | 说明 |
| --- | --- | --- | --- | --- |
| id | INTEGER PK AUTO | ✅ | — | — |
| order_id | TEXT | ✅ | — | orders.id |
| result | TEXT | ✅ | — | 'pass' / 'fail' |
| comment | TEXT | ❌ | '' | 验收评语 |
| images | TEXT | ❌ | '[]' | 验收现场图数组 URL |
| created_at | INTEGER | ✅ | — | 验收时间 |

### 1.8 banners（首页轮播图）
| 字段 | 类型 | 必填 | 默认 | 说明 |
| --- | --- | --- | --- | --- |
| id | INTEGER PK AUTO | ✅ | — | — |
| title | TEXT | ✅ | — | 大标题 |
| subtitle | TEXT | ❌ | '' | 副标题 |
| image_url | TEXT | ✅ | — | 背景图 URL（/uploads/xxx.jpg 或 https） |
| tone | TEXT | ❌ | 'dark' | 'dark' / 'light'（前景文字样式） |
| target_type | TEXT | ❌ | 'demand' | 预留点击行为（none / order / page） |
| target_id | TEXT | ❌ | '' | 跳转目标 ID |
| sort | INTEGER | ❌ | 0 | 排序（越大越靠前） |
| status | INTEGER | ❌ | 1 | 1=显示；0=下架 |
| created_at | INTEGER | ✅ | — | — |

### 1.9 service_categories（字典：服务类型）
发布需求弹窗前 4 格图标 + Picker 选项来源。
| 字段 | 类型 | 必填 | 默认 | 说明 |
| --- | --- | --- | --- | --- |
| id | INTEGER PK AUTO | ✅ | — | — |
| name | TEXT | ✅ | — | 中文显示名（例：水稻飞防） |
| code | TEXT UNIQUE | ✅ | — | 英文代码，存 orders.service_type |
| icon_name | TEXT | ❌ | '' | 图标名 / 图标 Class |
| icon_color | TEXT | ❌ | '#19b56b' | 图标主色 |
| sort | INTEGER | ❌ | 0 | 升序 |
| status | INTEGER | ❌ | 1 | — |
| created_at | INTEGER | ✅ | — | — |

### 1.10 crop_categories（字典：作物类型）
发布弹窗前 Picker 作物选项来源。
| 字段 | 类型 | 必填 | 默认 | 说明 |
| --- | --- | --- | --- | --- |
| id | INTEGER PK AUTO | ✅ | — | — |
| name | TEXT UNIQUE | ✅ | — | 中文名（例：水稻/小麦/玉米） |
| sort | INTEGER | ❌ | 0 | 升序 |
| status | INTEGER | ❌ | 1 | — |
| created_at | INTEGER | ✅ | — | — |

### 1.11 wx_accounts（微信账号 ↔ 平台用户绑定表）
**这是角色合并后唯一需要在代码层关注的表**。
| 字段 | 类型 | 必填 | 默认 | 说明 |
| --- | --- | --- | --- | --- |
| id | INTEGER PK AUTO | ✅ | — | — |
| app_id | TEXT | ✅ | — | 小程序 appid（wx735e9a0ee1368fa0） |
| openid | TEXT | ✅ | — | 同 appid 下 openid，联合唯一 |
| unionid | TEXT | ❌ | '' | 预留跨主体 |
| session_key | TEXT | ❌ | '' | 微信 jscode2session 返回（用于解密手机号加密数据，目前用 code→access_token 方式直接取，保留冗余） |
| role | TEXT | ✅ | — | customer / pilot（**这就是"角色"字段！小程序首屏双卡选的就是这个值写进 wx_login_logs + 写/读 wx_accounts.role**） |
| user_type | TEXT | ✅ | — | 冗余 = role（customers ↔ 'customer'；pilots ↔ 'pilot'） |
| user_id | INTEGER | ✅ | 0 | customers.id 或 pilots.id，视 user_type 而定 |
| nick_name | TEXT | ❌ | '' | 冗余档案昵称 |
| avatar_url | TEXT | ❌ | '' | 冗余头像 |
| login_count | INTEGER | ❌ | 1 | 累计登录次数 |
| first_login_at | INTEGER | ❌ | NULL | — |
| last_login_at | INTEGER | ❌ | NULL | — |
| last_login_ip | TEXT | ❌ | '' | — |
| created_at | INTEGER | ✅ | — | — |
**唯一索引**：UNIQUE(app_id, openid)（已建）。
**角色合并提示**：同一 `(app_id,openid)` 目前是 1 行 1 role；要做"双角色切换"需要升级此表为 1 条 openid → 同时写 user_type='dual' 双 user_id，或 2 行 role。本规划**保持 DB 100% 不变**，切换角色走「重新登录 POST /mini/auth/wechat 带新 role」逻辑（见 2.4.1），简单可靠。

### 1.12 wx_login_logs（微信登录流水 / 循环登录排查表）
后台「小程序登录统计」页面最下面表格直接读。
| 字段 | 类型 | 必填 | 默认 | 说明 |
| --- | --- | --- | --- | --- |
| id | INTEGER PK AUTO | ✅ | — | — |
| wx_account_id | INTEGER | ❌ | NULL | wx_accounts.id（登录成功时写） |
| app_id | TEXT | ✅ | — | 来自请求参数 app_id |
| openid | TEXT | ✅ | — | 成功时写真 openid；失败写 ''（便于分组统计） |
| role | TEXT | ✅ | — | customer / pilot |
| login_ip | TEXT | ❌ | '' | X-Forwarded-For 首位 |
| login_ua | TEXT | ❌ | '' | User-Agent 前 512 |
| login_result | TEXT | ✅ | — | 'success' / 'fail_code_invalid' / 'fail_wechat_api' |
| fail_reason | TEXT | ❌ | '' | 失败原因原始信息 |
| created_at | INTEGER | ✅ | — | — |

### 1.13 wx_phone_binds（手机号授权绑定流水）
| 字段 | 类型 | 必填 | 默认 | 说明 |
| --- | --- | --- | --- | --- |
| id | INTEGER PK AUTO | ✅ | — | — |
| wx_account_id | INTEGER | ❌ | NULL | 预留关联 |
| app_id | TEXT | ✅ | — | — |
| openid | TEXT | ✅ | — | — |
| user_type | TEXT | ✅ | — | customer/pilot |
| user_id | INTEGER | ✅ | — | customers/pilots id |
| pure_phone | TEXT | ❌ | '' | 纯手机号 11 位（**唯一真号码**，页面展示用这个） |
| phone_number | TEXT | ❌ | '' | 微信返回原始带国家码 |
| country_code | TEXT | ❌ | '' | 例 "86" |
| watermark_appid | TEXT | ❌ | '' | 微信返回水印 appid，校验归属 |
| success | INTEGER | ❌ | 0 | 1=成功写入 phone；0=失败 |
| fail_reason | TEXT | ❌ | '' | 失败详情 |
| created_at | INTEGER | ✅ | — | — |

---

## 2. API 分组规格（总计 40 条）

### 2.1 通用响应格式
所有 HTTP 返回统一：
```json
{ "code": 0, "msg": "success", "data": ... }
```
- `code=0` 成功；其余全部为失败。
- 失败统一格式：`{ "code": 4xxxx|5xxxx, "msg": "错误说明", "data": null }`。
- 小程序直接判断 code===0 判定成功，非 0 直接 toast(msg)。
- 列表：`{ code:0, msg:'', data:[...] }` 直接取 data；分页：`{ code:0, data:{ list, total, page, pageSize } }`。

### 2.2 鉴权中间件说明
| 中间件 | Header 要求 | 含义 |
| --- | --- | --- |
| `miniAuth(required=true)` | Authorization: Bearer `<mini-jwt>` | 小程序 token。required=true 无 token 直接 401；false 可选。JWT.payload = `{type:'mini', userType:'customer'|'pilot', userId, openid, appId, role}` |
| `adminAuth` | Authorization: Bearer `<admin-jwt>` | 后台 5173 token。无 token/过期直接 401。 |
| 无鉴权 | — | 公开接口（首页、字典、登录） |
小程序端 token 统一存在 uni.storage `nfx_mini_token`，每次请求头注入。

---

### 2.3 分组 A：Admin 后台登录（3 条）

| # | 方法 | URL | 鉴权 | 入参 | 出参 data | 对应表 | 说明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| A1 | POST | `/api/admin/login` | — | `{ username, password }` | `{ token, expires_in, user:{id,username,nickname,avatar,role} }` | admins | 管理端登录；比对 password_hash 相等 |
| A2 | GET | `/api/admin/me` | adminAuth | — | `{ id, username, nickname, avatar, role }` | admins | 获取当前登录管理员信息 |
| A3 | PATCH | `/api/admin/password` | adminAuth | `{ old_password, new_password }` | `{ success:true }` | admins | 改密；先比对旧密码再写新 hash |

> 注意：server/app.use 统一挂载前缀是 `/api/admin/*` 与 `/api/*`，下文所有非管理端 URL 都省略 `/api` 前缀。小程序 BASE=http://10.30.21.168:3001 → 调 `/mini/auth/wechat` 就是 `POST http://10.30.21.168:3001/mini/auth/wechat`。

---

### 2.4 分组 B：小程序认证（5 条，首屏核心）

| # | 方法 | URL | 鉴权 | 入参 | 出参 data | 对应表 | 说明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B1 | POST | `/mini/auth/wechat` | — | **必填** `{ code, role }`；可选 `{ app_id, bind_user_id, nickname, avatar_url }` | `{ token, expires_in:604800, user:{id,userType,role,openid,appId,nickname,avatar,phone,region,gender,loginCount} }` | wx_accounts / wx_login_logs / customers / pilots | **【角色合并关键】首屏双卡点击时传 role='customer' 或 'pilot'。若同一 (appid,openid) 此前已登录另一角色，existAccount 会复用 user_id 并更新 last_login。切换角色 = 直接再调此接口带新 role 即可**。真 code 40029 时返回 `code=40101 msg='微信登录失败：40029 invalid code'`，小程序请"杀进程重进拿新 code 再点身份卡"。服务端 stdout 同时打印 `[WX_LOGIN in / wechat_http / out]` 3 行便于肉眼排查。 |
| B2 | GET | `/mini/auth/me` | miniAuth | — | `{ id, userType, role, openid, appId, nickname, avatar, phone, region, gender, loginCount, firstLoginAt, lastLoginAt }` | customers / pilots | 拉取"我的"页展示。userType=customer→读 customers；pilot→读 pilots |
| B3 | PUT | `/mini/auth/profile` | miniAuth | `{ nickname?, avatar_url?, phone?, region?, gender? }` | `{ id, userType, role, openid, nickname, avatar, phone, region, gender }` | customers / pilots | 昵称/头像/地址/性别修改保存 |
| B4 | POST | `/mini/auth/phone` | miniAuth | `{ code }` | `{ phone, phoneNumber, countryCode, user:{... 同步 me 结构, phone=新号码} }` | customers / pilots / wx_phone_binds | code 来自 `<button open-type="getPhoneNumber">`。成功 → 纯手机号写入 customers.phone 或 pilots.phone，同时写 wx_phone_binds 流水；失败 40015。code 前缀 `mock_phone_` 为本地调试假号码，其他走真微信 access_token + getuserphonenumber。 |
| B5 | POST | `/mini/auth/logout` | miniAuth(false) | — | `{ success:true }` | — | 服务端无状态登出；前端请清 `nfx_mini_token` + `nfx_me` 本地缓存即可。 |

**角色合并落地策略（不改变 DB）**：用户「我的 → 右上角切换身份」按钮点击 → 清本地 token → 跳回 select-role 双卡 → 点新身份卡 → wx.login 取新 code → POST B1 带 role=`pilot | customer` → JWT 中的 userType/role 就变了 → 下一次 me/profile/orders 自然返回对应身份数据。简单可靠，wx_accounts 同一 (app_id, openid) 会 2 条行（role 不同），完全合法。

---

### 2.5 分组 C：农场主档案（后台 5 条）

| # | 方法 | URL | 鉴权 | 入参 | 出参 data | 说明 |
| --- | --- | --- | --- | --- | --- | --- |
| C1 | GET | `/customers` | 公开 | query: `{ keyword?, status? }` | Customer[] | 列表；keyword 模糊 nickname/phone/location |
| C2 | GET | `/customers/:id` | 公开 | — | Customer 单行详情 | — |
| C3 | POST | `/customers` | adminAuth | body: `{ nickname, phone?, avatar?, location?, certified?, status?, gender? }` | `{ id }` | 后台建档案（例：农场主未注册先录） |
| C4 | PUT | `/customers/:id` | adminAuth | body：同 C3 | `null msg='更新成功'` | 后台改档案 |
| C5 | DELETE | `/customers/:id` | adminAuth | — | `null` | 后台删档案 |

---

### 2.6 分组 D：飞手档案（后台 5 条）

| # | 方法 | URL | 鉴权 | 入参 | 出参 data | 说明 |
| --- | --- | --- | --- | --- | --- | --- |
| D1 | GET | `/pilots` | 公开 | query: `{ keyword?, status?, type? }` | Pilot[]（含 tags 数组） | 首页飞手地图/推荐列表用 |
| D2 | GET | `/pilots/:id` | 公开 | — | Pilot 详情 | 飞手资料页 |
| D3 | POST | `/pilots` | adminAuth | body: `{ type, name, organization, phone?, certified, age?, experience_years?, rating?, latitude?, longitude?, subtitle?, tags[], avatar?, status?, is_vip? }` | `{ id }` | 后台新建立册飞手（platformPilot） |
| D4 | PUT | `/pilots/:id` | adminAuth | body：同 D3 | `null` | 后台改飞手资料 |
| D5 | DELETE | `/pilots/:id` | adminAuth | — | `null` | 后台删飞手 |

---

### 2.7 分组 E：Banner（4 条）

| # | 方法 | URL | 鉴权 | 入参 | 出参 data | 说明 |
| --- | --- | --- | --- | --- | --- | --- |
| E1 | GET | `/banners` | 公开 | — | Banner[] status=1，sort 降序 10 条 | 首页轮播 |
| E2 | POST | `/banners` | adminAuth | body: `{ title, subtitle?, image_url, tone?, target_type?, target_id?, sort?, status? }` | `{ id }` | 后台新建轮播 |
| E3 | PUT | `/banners/:id` | adminAuth | body：同 E2 | `null` | 后台编辑 |
| E4 | DELETE | `/banners/:id` | adminAuth | — | `null` | 后台删除 |

---

### 2.8 分组 F：字典（服务类型 / 作物）（8 条）

| # | 方法 | URL | 鉴权 | 入参 | 出参 data | 说明 |
| --- | --- | --- | --- | --- | --- | --- |
| F1 | GET | `/dicts/service-categories` | 公开 | query: `{ status? }`（空=全部） | ServiceCategory[] | 发布弹窗 4 格图标 + Picker；首页服务入口 |
| F2 | GET | `/dicts/crop-categories` | 公开 | query: `{ status? }` | CropCategory[] | 发布弹窗作物 Picker 来源 |
| F3 | POST | `/dicts/services` | adminAuth | body: `{ name, code, icon_name?, icon_color?, sort? }` | `{ id }` | 新增服务；code 唯一冲突返 40020 |
| F4 | PUT | `/dicts/services/:id` | adminAuth | body 同 F3 + status | `null` | 编辑服务 |
| F5 | DELETE | `/dicts/services/:id` | adminAuth | — | `null` | 删除服务 |
| F6 | POST | `/dicts/crops` | adminAuth | body: `{ name, sort? }` | `{ id }` | 新增作物；name 唯一冲突返 40021 |
| F7 | PUT | `/dicts/crops/:id` | adminAuth | body: `{ name?, sort?, status? }` | `null` | 编辑作物 |
| F8 | DELETE | `/dicts/crops/:id` | adminAuth | — | `null` | 删除作物 |

---

### 2.9 分组 G：订单（9 条，主链路）

状态机严格枚举（orders.status 可取值）：
```
pending_quote      — 报价中（发布时未填 price → 等飞手报价）
pending_pickup     — 待接单（发布方直接定价，等飞手直接认领，或 quotes_count>=1 自动升级）
platform_guarantee — 平台承保（预留）
pending_supplement — 待补签协议（中标确认后自动推进）
pending_confirm    — 业主待确认（飞手发起确认请求）
pending_start      — 待出发（业主确认后）
working            — 作业中
pending_acceptance — 待验收
completed          — 已完成（验收 pass）
canceled           — 已取消（仅业主 / 后台）
```
（共 10 项，orders/status PATCH 白名单）。

| # | 方法 | URL | 鉴权 | 入参 | 出参 data | 对应表 | 说明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| G1 | GET | `/orders/featured` | 公开 | query: `limit?`(默认3) | Order[] featured=1 | orders | 首页「精选推荐」3 单 |
| G2 | GET | `/orders/home` | 公开 | query: `limit?`(默认6) | Order[] 按 featured+时间 排序 6 条 | orders | 首页「最新需求」6 单 |
| G3 | GET | `/orders` | miniAuth(false) | query: `keyword?, status?` | Order[] | orders | 我的订单：customer 仅自己；pilot 仅 assigned；未登录=全部（按 filter 本地过滤） |
| G4 | GET | `/orders/:id` | miniAuth(false) | — | Order + `quotes: QuoteItem[]`（已 formatTags） | orders + quotes | 订单详情页；customer/pilot 非本人 403 Forbidden() |
| G5 | POST | `/orders` | miniAuth(false) | **必填** `{ location_name, crop, service_type }`；可选 `{ id?, location_id?, acreage?, price?, note?, customer_id?, status?, pilot_name?, pilot_id?, selected_quote_price?, featured? }` | `{ id, ...info }` | orders | 农场主「发布需求」提交。没填 price → status=pending_quote（报价）；填 price → pending_pickup（直接定价） |
| G6 | PUT | `/orders/:id` | miniAuth(false) | body 同 G5（增量） | `null msg='更新成功'` | orders | 编辑订单。can_edit=1 才能农场主编辑；can_edit=0 或 中标后 403 |
| G7 | PATCH | `/orders/:id/status` | miniAuth(false) | body: `{ status }`（10 枚举） | `null` | orders | 状态流转白名单权限：customer 仅能推 canceled/pending_confirm；pilot 仅能推自己订单其他合法状态；后台全能。非法值返 400 |
| G8 | POST | `/orders/:id/acceptance` | miniAuth(false) | body: `{ result: 'pass'\|'fail', comment?, images?[] }` | `null msg='验收通过'/'已退回作业中'` | acceptance_records / orders / reports | 农场主验收。result=pass → orders.status=completed + **自动生成 reports 一行（带 5 段时间线/飞防指标 JSON）**；result=fail → 回到 working |
| G9 | DELETE | `/orders/:id` | adminAuth | — | `null` | orders | 后台删单 |

---

### 2.10 分组 H：报价（7 条）

| # | 方法 | URL | 鉴权 | 入参 | 出参 data | 说明 |
| --- | --- | --- | --- | --- | --- | --- |
| H1 | GET | `/quotes/orders/:orderId/quotes` | 公开 | — | Quote[]（tags 已 parse） | 订单详情「报价列表」（路由别名 1） |
| H2 | GET | `/quotes/orders/:orderId` | 公开 | — | Quote[]（同 H1） | 订单详情「报价列表」（别名 2，便于 REST 风格记忆） |
| H3 | GET | `/quotes` | adminAuth | query: `order_id?` | Quote[]（后台按 order 过滤） | 后台报价查询 |
| H4 | GET | `/quotes/:id` | adminAuth | — | Quote 详情 | 后台报价详情 |
| H5 | POST | `/quotes` | miniAuth(false) | **必填** `{ order_id, pilot_name, price }`；可选 `{ pilot_id?, type_label?, distance?, score?, arrival_hint?, tags?[] }` | `{ id }` | 飞手提交报价 → orders.quotes_count+1，且若原状态 pending_pickup 则回退为 pending_quote |
| H6 | PUT | `/quotes/:id` | adminAuth | body: 同 H5 + is_won | `null` | 后台改报价 |
| H7 | POST | `/quotes/:id/win` | miniAuth(false) | — | `null msg='已确认中标'` | 农场主选标。① 先把同 order 下其他报价 is_won=0；② 目标 is_won=1；③ orders 推进到 `status='pending_supplement'`，pilot_name/pilot_id/selected_quote_price 全写入，can_edit=0。本人校验 customer_id≠me 时 403。 |
| H8 | DELETE | `/quotes/:id` | adminAuth | — | `null` | 后台删报价；orders.quotes_count-1 |

---

### 2.11 分组 I：作业报告（6 条）

| # | 方法 | URL | 鉴权 | 入参 | 出参 data | 说明 |
| --- | --- | --- | --- | --- | --- | --- |
| I1 | GET | `/reports/orders/:orderId/report` | 公开 | — | Report 单行（若验收未生成 → 404） | 详情页「作业报告」Tab |
| I2 | GET | `/reports` | adminAuth | query: `keyword?` | Report[] | 后台报告列表 |
| I3 | GET | `/reports/:id` | adminAuth | — | Report 详情 | 后台单条查看 |
| I4 | POST | `/reports` | adminAuth | body: `{ order_id, pilot_id?, report_no?, location, acreage?, weather?, rating?, tags?[], timeline?[], trace_grid?{}, attachments?[], conclusion?, customer_sig_url?, pilot_sig_url? }` | `{ id }` | 后台人工新建报告（补录用） |
| I5 | PUT | `/reports/:id` | adminAuth | body：同 I4（增量） | `null` | 后台编辑报告字段 |
| I6 | DELETE | `/reports/:id` | adminAuth | — | `null` | 后台删除 |

---

### 2.12 分组 J：统计 / 登录流水（后台 3 条）

| # | 方法 | URL | 鉴权 | 入参 | 出参 data | 说明 |
| --- | --- | --- | --- | --- | --- | --- |
| J1 | GET | `/stats/dashboard` | adminAuth | — | `{ cards, totals, statusDistribution, weekLine, servicePie, recentOrders, pilotsTop }` | 管理端首页卡片（今日任务/在作业中/在册飞手/本月成交）+ 柱状图 + 饼图 |
| J2 | GET | `/stats/mini-login-stats` | adminAuth | — | `{ accountCountByRole, sevenDay, thirtyDay, last30Days:{date,customer,pilot,total,success}[], failReasons, topCustomers, topPilots }` | 管理端「小程序登录统计」整页数据，30 日趋势柱、失败原因、top10 用户 |
| J3 | GET | `/stats/wx-login-logs` | adminAuth | query: `page? pageSize? keyword? role? result?` | `{ list, total, page, pageSize }`（list 中每行有 customer_id/nickname / pilot_id/name 左关联） | 登录流水表；keyword 打 nickname/openid/avatar_url；role=customer/pilot；result=success/fail_code_invalid/... 用于循环登录 bug 排查 |

---

### 2.13 分组 K：上传 / 首页摘要（3 条）

| # | 方法 | URL | 鉴权 | 入参 | 出参 data | 说明 |
| --- | --- | --- | --- | --- | --- | --- |
| K1 | POST | `/upload` | adminAuth | multipart/form-data `file` (单文件) | `{ url: '/uploads/general/ts-name.ext', size, name }` | 后台上传单图（banner/头像/作业图） |
| K2 | POST | `/upload/multi` | adminAuth | multipart/form-data `files` (最多 9) | `{ urls: string[], names, sizes }` | 验收图 9 张批量上传 |
| K3 | GET | `/home/summary` | 公开 | — | `{ banners, services, featured, crops, pilots }` | 小程序首页一键拉（合并 E1/F1/F2/G1 + 飞手列表 20 条），减少首屏请求；**真机首帧接口 1 次即可** |

---

## 3. 角色合并设计提示（保持 DB 100% 不变）

合并后「单小程序双角色」架构：
- 启动 entry = `/pages/select-role/index`（首屏双卡 + 左滑引导）。
- 本地持久化 3 个 key：`nfx_role(customer|pilot) / nfx_mini_token / nfx_me_json`。
- 我的页面右上角入口「切换身份」：点后保留 openid + me 缓存，`uni.removeStorageSync('nfx_mini_token')` → 重入 `/pages/select-role/index`；双卡点击再触发 `wx.login` 取新 code → **POST `/mini/auth/wechat` 携带 role** → JWT 的 userType 即变。
- TabBar 按当前 role 动态切换（uni-app 自定义 tabBar 更灵活）：
  - customer 模式：[首页 / 订单 / 监管 / 我的]
  - pilot 模式：[抢单大厅 / 作业中 / 任务报告 / 我的]
- 订单列表 G3 `/orders` 直接按 miniAuth.payload.userType 返回不同范围，无需改接口。

---

## 4. 小程序页面 → 服务端接口速查表（对照迁移）

| 页面（uni-app pages.json） | 调接口 | 优先级 |
| --- | --- | --- |
| pages/select-role/index（身份选择） | B1 /mini/auth/wechat | MVP 必做 |
| pages/farm/home/index（农场首页） | K3 /home/summary + F2 /dicts/crop-categories（若 summary crops 不够） | MVP |
| pages/farm/publish/index（发布需求弹窗页） | F1 服务类型 F2 作物类型 + G5 POST /orders | MVP |
| pages/farm/orders/index（我的订单） | G3 /orders | MVP |
| pages/farm/order-detail/index | G4 /orders/:id + H2 /quotes/orders/:orderId + H7 /quotes/:id/win + G8 /orders/:id/acceptance + I1 reports | MVP |
| pages/farm/quotes/index（报价管理） | H2 | 二期 |
| pages/farm/monitor/index | MapScene（高德小程序 SDK）+ 无外部接口 | 二期 |
| pages/farm/profile/index（我的农场） | B2 me + B3 profile + B4 phone + B5 logout + 角色切换入口 | MVP |
| pages/pilot/hall/index（抢单大厅） | G2 /orders/home + G1 featured + D1 /pilots 附近飞手 | MVP |
| pages/pilot/task-detail/index（任务详情） | G4 + H5 POST /quotes | MVP |
| pages/pilot/work/index（作业中） | G3 status=working/pending_acceptance + G7 PATCH status | MVP |
| pages/pilot/report/index（我的报告） | I1（每订单报告） | 二期 |
| pages/pilot/prepare/index（飞手备勤） | D2 /pilots/me + D4 profile PUT → 复用 B3 | 二期 |
| pages/pilot/profile/index（我的飞手） | B2 me + B3 profile + B4 phone + 角色切换入口 | MVP |
| pages/public/acceptance/index（通用验收页） | G8 acceptance | 二期 |
| pages/public/survey/index（通用 GIS 踏勘） | 高德本地 SDK，暂不调接口 | 三期 |

> 优先级：MVP 必做 11 条 → 二期 5 条 → 三期 1 条。
