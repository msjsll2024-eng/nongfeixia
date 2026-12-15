"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.adminAuth = void 0;
const jwt_1 = require("../utils/jwt.js");
const response_1 = require("../utils/response.js");
const adminAuth = (req, res, next) => {
    const header = req.headers.authorization || '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : '';
    if (!token)
        return res.status(401).json((0, response_1.UNAUTHORIZED)());
    const payload = (0, jwt_1.verifyAdmin)(token);
    if (!payload)
        return res.status(401).json((0, response_1.UNAUTHORIZED)());
    req.admin = { id: payload.id, username: payload.username, role: payload.role };
    next();
};
exports.adminAuth = adminAuth;
