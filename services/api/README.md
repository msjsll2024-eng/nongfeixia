# 农飞侠服务端

当前阶段先冻结服务端结构与核心模块：

1. auth：登录与身份识别
2. map：地图资源查询
3. orders：需求、报价、状态流转
4. pilots：飞手与设备
5. stations：驻点与绑定
6. telemetry：轨迹与监管数据
7. mock：模拟数据

建议技术栈：

- Node.js + TypeScript
- Fastify
- PostgreSQL
- WebSocket / MQTT 预留
