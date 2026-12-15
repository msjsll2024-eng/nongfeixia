"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.verifyMini = exports.signMini = exports.verifyAdmin = exports.signAdmin = void 0;
const config_1 = __importDefault(require("../config.js"));
const jsonwebtoken_1 = __importDefault(require("jsonwebtoken"));
const ADMIN_SECRET = config_1.default.jwt.adminSecret;
const MINI_SECRET = config_1.default.jwt.miniSecret;
const signAdmin = (payload, expiresIn = '7d') => jsonwebtoken_1.default.sign(payload, ADMIN_SECRET, { expiresIn: expiresIn });
exports.signAdmin = signAdmin;
const verifyAdmin = (token) => {
    try {
        return jsonwebtoken_1.default.verify(token, ADMIN_SECRET);
    }
    catch {
        return null;
    }
};
exports.verifyAdmin = verifyAdmin;
const signMini = (payload, expiresIn = '7d') => jsonwebtoken_1.default.sign(payload, MINI_SECRET, { expiresIn: expiresIn });
exports.signMini = signMini;
const verifyMini = (token) => {
    try {
        return jsonwebtoken_1.default.verify(token, MINI_SECRET);
    }
    catch {
        return null;
    }
};
exports.verifyMini = verifyMini;
