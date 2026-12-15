"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.miniAuth = void 0;
const jwt_1 = require("../utils/jwt.js");
const response_1 = require("../utils/response.js");
const miniAuth = (required) => {
    return (req, res, next) => {
        const header = req.headers.authorization || '';
        const token = header.startsWith('Bearer ') ? header.slice(7) : '';
        if (!token) {
            if (required)
                return res.status(401).json((0, response_1.MINI_UNAUTHORIZED)());
            return next();
        }
        const adminPayload = (0, jwt_1.verifyAdmin)(token);
        if (adminPayload) {
            req.admin = { id: adminPayload.id, username: adminPayload.username, role: adminPayload.role };
            return next();
        }
        const payload = (0, jwt_1.verifyMini)(token);
        if (!payload) {
            if (required)
                return res.status(401).json((0, response_1.MINI_UNAUTHORIZED)());
            return next();
        }
        req.miniUser = {
            userType: payload.userType,
            userId: payload.userId,
            openid: payload.openid,
            appId: payload.appId,
            role: payload.role,
        };
        next();
    };
};
exports.miniAuth = miniAuth;
