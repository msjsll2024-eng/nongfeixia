import { defineConfig, type UserConfigExport } from '@tarojs/cli';
import TsconfigPathsPlugin from 'tsconfig-paths-webpack-plugin';
import devConfig from './dev';
import prodConfig from './prod';
import vitePluginImp from 'vite-plugin-imp';
import os from 'os';
import fs from 'fs';
import path from 'path';

const findLanIp = (): string => {
  try {
    const ifaces = os.networkInterfaces();
    const candidates: string[] = [];
    for (const name of Object.keys(ifaces || {})) {
      for (const iface of (ifaces[name] || []) as any[]) {
        if (iface.family !== 'IPv4' || iface.internal) continue;
        candidates.push(iface.address);
      }
    }
    const prio = (ip: string) => (ip.startsWith('192.168.') ? 0 : ip.startsWith('10.') ? 1 : ip.startsWith('172.') ? 2 : 3);
    candidates.sort((a, b) => prio(a) - prio(b));
    return candidates[0] || '127.0.0.1';
  } catch {
    return '127.0.0.1';
  }
};

const LAN_IP = process.env.TARO_APP_LAN_IP || findLanIp();
const DEFAULT_API_BASE = LAN_IP && LAN_IP !== '127.0.0.1' ? `http://${LAN_IP}:3001` : 'http://localhost:3001';
const FINAL_API_BASE = process.env.TARO_APP_API_BASE || DEFAULT_API_BASE;
const FINAL_APPID = process.env.TARO_APP_APPID || 'wx735e9a0ee1368fa0';
const FINAL_PILOT_APPID = process.env.TARO_APP_PILOT_APPID || 'wx-pilot-placeholder';
const FINAL_NODE_ENV = process.env.NODE_ENV || 'production';

const s = (v: string) => `'${v.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;

const ENV_TS_PATH = path.resolve(__dirname, '..', 'src', 'utils', 'env.ts');

const PLAIN_TEMPLATE: Record<string, string> = {
  "__TARO_APP_API_BASE__": FINAL_API_BASE,
  "__TARO_APP_LAN_IP__": LAN_IP,
  "__TARO_APP_APPID__": FINAL_APPID,
  "__TARO_APP_PILOT_APPID__": FINAL_PILOT_APPID,
  "__NODE_ENV__": FINAL_NODE_ENV,
};

const TEMPLATE: Record<string, string> = {};
Object.keys(PLAIN_TEMPLATE).forEach(k => {
  TEMPLATE[k] = s(PLAIN_TEMPLATE[k]);
});

const escapeReg = (str: string) => str.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

let INJECTED_MARK = false;

const applyEnvReplace = (content: string) => {
  let next = content;
  for (const k of Object.keys(TEMPLATE)) {
    next = next.replace(new RegExp(escapeReg(`'${k}'`), 'g'), TEMPLATE[k]);
    next = next.replace(new RegExp(escapeReg(`"${k}"`), 'g'), TEMPLATE[k]);
    next = next.replace(new RegExp(`\\b${escapeReg(k)}\\b`, 'g'), TEMPLATE[k]);
  }
  return next;
};
const restoreEnvTemplate = (content: string) => {
  const BY_VAL: Record<string, string> = {};
  Object.keys(TEMPLATE).forEach(k => { BY_VAL[TEMPLATE[k]] = `'${k}'`; });
  let next = content;
  for (const v of Object.keys(BY_VAL)) {
    next = next.replace(new RegExp(escapeReg(v), 'g'), BY_VAL[v]);
  }
  return next;
};
const writeInjected = (): boolean => {
  try {
    if (!fs.existsSync(ENV_TS_PATH)) return false;
    const original = fs.readFileSync(ENV_TS_PATH, 'utf8');
    if (/__TARO_APP_|__NODE_ENV__/.test(original)) {
      fs.writeFileSync(ENV_TS_PATH, applyEnvReplace(original), 'utf8');
      INJECTED_MARK = true;
      return true;
    }
  } catch {}
  return false;
};
const restoreTemplate = () => {
  try {
    if (!INJECTED_MARK || !fs.existsSync(ENV_TS_PATH)) return;
    const current = fs.readFileSync(ENV_TS_PATH, 'utf8');
    const restored = restoreEnvTemplate(current);
    if (restored !== current) fs.writeFileSync(ENV_TS_PATH, restored, 'utf8');
    INJECTED_MARK = false;
  } catch {}
};

const ENV_DEFS: Record<string, string> = {
  '__TARO_APP_API_BASE__': JSON.stringify(FINAL_API_BASE),
  '__TARO_APP_LAN_IP__': JSON.stringify(LAN_IP),
  '__TARO_APP_APPID__': JSON.stringify(FINAL_APPID),
  '__TARO_APP_PILOT_APPID__': JSON.stringify(FINAL_PILOT_APPID),
  '__NODE_ENV__': JSON.stringify(FINAL_NODE_ENV),
};

const patchDefinePlugin = (chain: any) => {
  try {
    const webpack = require('webpack');
    const hasDefine = chain.plugins && chain.plugins.has && chain.plugins.has('define');
    if (hasDefine) {
      try {
        chain.plugin('define').tap((args: any[]) => {
          const prev = (Array.isArray(args) && args[0] && typeof args[0] === 'object') ? args[0] : {};
          args[0] = { ...prev, ...ENV_DEFS };
          return args;
        });
      } catch {}
    } else {
      chain.plugin('env-inline-replace').use(webpack.DefinePlugin, [ENV_DEFS]);
    }
  } catch {}
  try {
    chain.plugin('env-template-restore').use(
      class EnvTemplateRestore {
        apply(compiler: any) {
          const restore = () => {
            try { restoreTemplate(); } catch {}
          };
          if (compiler && compiler.hooks) {
            compiler.hooks.done.tap('env-template-restore', restore);
            compiler.hooks.failed.tap('env-template-restore', restore);
            compiler.hooks.watchClose.tap('env-template-restore', restore);
          }
        }
      },
      [],
    );
  } catch {}
  chain.resolve.plugin('tsconfig-paths').use(TsconfigPathsPlugin);
};

export default defineConfig<'webpack5'>(async (merge, { command, mode }) => {
  writeInjected();
  process.on('SIGINT', restoreTemplate);
  process.on('beforeExit', restoreTemplate);

  const baseConfig: UserConfigExport<'webpack5'> = {
    projectName: 'taro_template',
    date: '2025-12-10',
    designWidth: 375,
    deviceRatio: {
      640: 2.34 / 2,
      750: 1,
      375: 2,
      828: 1.81 / 2,
    },
    sourceRoot: 'src',
    outputRoot: process.env.TARO_OUTPUT_DIR || 'dist',
    plugins: ['@tarojs/plugin-html'],
    defineConstants: {},
    copy: {
      patterns: [],
      options: {},
    },
    framework: 'react',
    compiler: {
      type: 'webpack5',
      prebundle: {
        enable: false,
      },
    },
    cache: {
      enable: false,
    },
    mini: {
      postcss: {
        pxtransform: {
          enable: true,
          config: {
            selectorBlackList: ['nut-'],
          },
        },
        cssModules: {
          enable: true,
          config: {
            namingPattern: 'module',
            generateScopedName: '[name]__[local]___[hash:base64:5]',
          },
        },
      },
      webpackChain(chain) {
        patchDefinePlugin(chain);
      },
    },
    h5: {
      publicPath: '/',
      staticDirectory: 'static',
      output: {
        filename: 'js/[name].[hash:8].js',
        chunkFilename: 'js/[name].[chunkhash:8].js',
      },
      miniCssExtractPluginOption: {
        ignoreOrder: true,
        filename: 'css/[name].[hash].css',
        chunkFilename: 'css/[name].[chunkhash].css',
      },
      postcss: {
        autoprefixer: {
          enable: true,
          config: {},
        },
        cssModules: {
          enable: true,
          config: {
            namingPattern: 'module',
            generateScopedName: '[name]__[local]___[hash:base64:5]',
          },
        },
        pxtransform: {
          enable: true,
          config: {
            selectorBlackList: ['body'],
            baseFontSize: 37.5,
            unitPrecision: 5,
          },
        },
      },
      webpackChain(chain) {
        patchDefinePlugin(chain);
      },
    },
    rn: {
      appName: 'taroDemo',
      postcss: {
        cssModules: {
          enable: true,
        },
      },
    },
  };
  if (process.env.NODE_ENV === 'development') {
    return merge({}, baseConfig, devConfig);
  }
  return merge({}, baseConfig, prodConfig);
});
