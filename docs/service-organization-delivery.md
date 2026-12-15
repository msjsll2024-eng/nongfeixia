# 服务组织功能交付说明

## 技术栈与范围

- 小程序继续使用 uni-app + Vue 3，没有引入 Taro，也没有嵌入 WebView。
- PC 继续使用 Vue 3 + Element Plus；后端继续使用 Express + MySQL + Redis。
- PC 全局导航、颜色、卡片、表格、表单、弹窗已统一改版；驾驶舱、组织配置、登录页重点调整。
- 保留现有业务入口；未增加参考站的合同、信用分级、结算分账等业务。

## 使用方式

1. 在 PC「飞手库」为已有飞手设置所属组织。
2. 进入「服务组织 → 配置队长」，开启该成员的队长身份，按需配置成员管理和订单分派权限，点击保存。
3. 账号须已绑定微信且正常启用。一个组织可配置多个队长，一个账号归属一个组织。
4. 用户在小程序「切换身份」中选择「服务组织」，进入四菜单工作台。
5. 「管理 → 新增飞手」通过完整手机号查找并直接绑定已有账号，仅允许绑定正常启用且没有所属组织的飞手。
6. 「订单 → 分派飞手」选择内部已认证成员，确认后订单进入该成员原有作业任务列表。

## 四个菜单

| 菜单 | 已实现内容 |
| --- | --- |
| 总览 | 组织成员及认证数、订单状态分布、验收面积、订单金额、作业场景、成员已保存位置 |
| 管理 | 搜索、分页、手机拨打、直接绑定已有飞手、个人及资质档案、组织内作业统计 |
| 订单 | 全部、待作业、作业中、已作业、已验收筛选，搜索分页，详情与验收记录，本人订单分派 |
| 我的 | 队长资料、组织基础信息、已授权权限、修改昵称、接单大厅入口、身份切换及退出 |

总览支持前台定时刷新；列表支持下拉刷新和分页。页面加载失败与无权限状态会明确提示。
队长权限由平台配置，队长无法自行提升权限。组织、队长账号停用或队长标签撤销后，后端立即拒绝组织访问。

## 派单与数据边界

- 只允许分派本人承接、尚未分派的订单。
- 允许的阶段为待补充、待确认、待开始；存在任何作业准备记录时禁止分派。
- 目标必须是本组织其他正常启用、已通过认证的飞手。
- 事务中重新校验授权并锁定相关记录，更新执行人与写入分派记录同时提交或回滚。
- 已开始作业、已作业、已验收、取消订单不可分派；不提供二次改派和多飞手拆单。
- 接单/确认中标时保留承接人及组织快照。组织已快照订单不会因飞手后续更换组织而转移历史归属。
- 上线前没有快照的历史订单，以当前执行飞手所属组织确定可见范围；分派时补齐快照。
- 派单后原队长仅可通过组织权限查看订单，不能再通过飞手执行接口修改该订单。
- 原承接人有历史订单关联时也禁止删除账号，避免分派后遗漏关联。

## 统计口径

- 金额按订单记录的选定报价、否则订单价格汇总；不代表付款、到账、佣金或分账。
- 已验收面积取已验收订单的记录面积，不是无人机轨迹实测面积。
- 成员位置展示已有经纬度，不提供实时在线人数、实时轨迹或连续定位采集。
- 没有数据时展示空态，不生成虚构经营数据。

## 数据库与部署

新增内容通过[数据库初始化迁移](file:///Users/mac/project/AIAPP/nongfeixia/apps/server/src/db.ts)创建：

- 队长授权表，保存组织、飞手及两个独立操作权限。
- 派单记录表，保存订单、组织、原队长、执行飞手、姓名快照与时间；每单仅一条派单记录。
- 订单的组织快照和原承接人字段及索引。

部署顺序：

1. 备份生产数据库，确认部署账号具备建表、加列和索引权限。
2. 部署[后端构建目录](file:///Users/mac/project/AIAPP/nongfeixia/apps/server/dist)，保留生产环境配置及原有上传文件，重启后确认迁移成功。
3. 部署[PC 构建目录](file:///Users/mac/project/AIAPP/nongfeixia/apps/admin-web/dist)。
4. 通过微信开发者工具上传[小程序构建目录](file:///Users/mac/project/AIAPP/nongfeixia/apps/nfx-mini/dist/build/mp-weixin)，重新预览或发布。
5. 在 PC 配置队长，再用两个实际账号验证接单、分派及作业流程。

本次没有启动连接正式数据库的新后端，也没有向正式库写入测试数据或执行新迁移。
现有生产域名保持不变。测试预览地址只通过启动命令的环境变量传入，不进入微信生产构建。

## 验证

- 三端类型检查及生产构建。
- [隔离回归测试](file:///Users/mac/project/AIAPP/nongfeixia/apps/server/scripts/test-service-organizations.cjs)：21 项全部通过，覆盖鉴权、撤权、成员绑定、跨组织隔离、派单限制、并发重复派单、回滚及派单后执行权。
- 浏览器：PC 登录页、驾驶舱、组织权限抽屉、保存队长标签；小程序四菜单、成员列表、派单确认及结果、身份弹层。
- 浏览器测试使用[独立内存接口](file:///Users/mac/project/AIAPP/nongfeixia/scripts/organization-ui-fixture.cjs)，不是生产数据库集成测试。
- 真机微信登录、地图标记、图片预览、实际 MySQL 迁移及双账号完整作业仍需部署后验收。
- 开发验证修复了现有 H5 的 Vue 插槽只读异常：Vue 相关依赖对齐至 uni-app 内置的 3.4.21，uni-app 版本不变，临时诊断文件已清理。

## 核心实现

- [组织权限与业务接口](file:///Users/mac/project/AIAPP/nongfeixia/apps/server/src/routes/service-organizations.ts)
- [派单校验规则](file:///Users/mac/project/AIAPP/nongfeixia/apps/server/src/utils/serviceOrganization.ts)
- [PC 组织与队长配置](file:///Users/mac/project/AIAPP/nongfeixia/apps/admin-web/src/views/PilotOrganizations.vue)
- [组织工作台](file:///Users/mac/project/AIAPP/nongfeixia/apps/nfx-mini/src/pages/organization/index.vue)
- [成员与订单详情](file:///Users/mac/project/AIAPP/nongfeixia/apps/nfx-mini/src/pages/organization/detail.vue)
- [统一身份切换组件](file:///Users/mac/project/AIAPP/nongfeixia/apps/nfx-mini/src/components/RoleSwitcher.vue)
