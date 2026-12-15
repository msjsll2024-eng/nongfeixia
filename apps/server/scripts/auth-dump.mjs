import net from 'net';
import crypto from 'crypto';
const H='121.41.15.234', P=3307;
const U='feishou', DB='feishou';
const PWD = 'GPCdST34APadBFYE';
function xor(a,b){const out=Buffer.alloc(a.length);for(let i=0;i<a.length;i++)out[i]=a[i]^b[i%b.length];return out;}
// mysql_native_password: SHA1(password) XOR SHA1(scramble + SHA1(SHA1(password)))
function nativePwd(scramble, pwd){
  const sh1 = crypto.createHash('sha1').update(pwd).digest();
  const sh1sh1 = crypto.createHash('sha1').update(sh1).digest();
  const hash = crypto.createHash('sha1').update(scramble).update(sh1sh1).digest();
  return xor(sh1, hash);
}
const sock = net.connect({host:H,port:P,timeout:6000}, ()=>console.log('TCP connected'));
let scratch = Buffer.alloc(0);
let stage=0;
sock.on('data',(buf)=>{
  scratch = Buffer.concat([scratch, buf]);
  // TCP stream: 每个 mysql 包是 3 bytes length + 1 bytes sequence + payload
  while (scratch.length >= 4) {
    const len = scratch.readUIntLE(0,3);
    if (scratch.length < 4 + len) return;
    const seq = scratch[3];
    const p = scratch.slice(4, 4 + len);
    scratch = scratch.slice(4 + len);
    if (stage === 0) { // Server Greeting
      const proto = p[0];
      const end = p.indexOf(0,1);
      const ver = p.toString('utf8',1,end);
      console.log('Server version:', ver, 'protocol:', proto);
      const tid = p.readUInt32LE(end+1);
      let saltBuf = Buffer.alloc(20);
      let s1 = p.slice(end+1+4, end+1+4+8);
      s1.copy(saltBuf, 0);
      // skip filler: cap_low(2) + charset(1) + status(2) + cap_high(2) = 8
      const o2 = end+1+4+8;
      const cap = p.readUInt16LE(o2) | (p.readUInt16LE(o2+4)<<16);
      console.log('cap.secureConn=', !!(cap&(1<<15)), ' pluginAuth=', !!(cap&(1<<19)));
      const authLen = Math.max(13, p[o2+10] - 8);
      const o3 = o2 + 11 + 10;
      const s2 = p.slice(o3, o3+authLen);
      let s2end = s2.indexOf(0); if (s2end>0) s2 = s2.slice(0, s2end);
      s2.copy(saltBuf, 8);
      // 发送 HandshakeResponse41
      // cap: CLIENT_PLUGIN_AUTH (1<<19) + CLIENT_CONNECT_WITH_DB (1<<3) + CLIENT_PROTOCOL_41 (1<<9) + CLIENT_SECURE_CONNECTION (1<<15) + CLIENT_PLUGIN_AUTH_LENENC_CLIENT_DATA
      const capFlags = (1<<3)|(1<<9)|(1<<15)|(1<<19)|(1<<23)|0x8000000;
      const maxPkt = 16777215;
      const charset = 33; // utf8 / utf8mb4
      let pluginName = 'mysql_native_password';
      const hasDB = DB && DB.length;
      if (cap & (1<<19)) {
        const idx0 = p.indexOf(0, o3+authLen+1);
        if (idx0>0) pluginName = p.toString('utf8', o3+authLen+1, idx0) || pluginName;
      }
      console.log('server auth plugin:', pluginName);
      const resp = Buffer.alloc(4+4+1+23 + U.length+1 + 1 + nativePwd(saltBuf, PWD).length + 1 + (hasDB ? DB.length+1 : 0) + pluginName.length+1);
      let w=0;
      resp.writeUInt32LE(capFlags, w); w+=4;
      resp.writeUInt32LE(maxPkt, w); w+=4;
      resp[w++] = charset;
      resp.fill(0, w, w+23); w+=23;
      Buffer.from(U,'utf8').copy(resp, w); w += U.length; resp[w++] = 0;
      const auth = nativePwd(saltBuf, PWD);
      resp[w++] = auth.length;
      auth.copy(resp, w); w += auth.length;
      if (hasDB) { Buffer.from(DB,'utf8').copy(resp, w); w += DB.length; resp[w++] = 0; }
      Buffer.from(pluginName,'utf8').copy(resp, w); w += pluginName.length; resp[w++] = 0;
      const hdr = Buffer.alloc(4);
      hdr.writeUIntLE(w, 0, 3); hdr[3] = 1;
      sock.write(Buffer.concat([hdr, resp.slice(0,w)]));
      stage = 1;
    } else if (stage === 1) {
      // OK=first byte 0, ERR=0xff, AuthSwitch=0xfe
      const t = p[0];
      if (t === 0) {
        console.log('✅ MySQL OK packet:', Array.from(p.slice(1,32)));
        // 发个 SELECT 1
        const sql = Buffer.from('SELECT VERSION() AS v, USER() AS u, DATABASE() AS db');
        const sqlHdr = Buffer.alloc(4); sqlHdr.writeUIntLE(sql.length,0,3); sqlHdr[3]=0;
        sock.write(Buffer.concat([sqlHdr, Buffer.from([0x03]), sql]));
        stage = 2;
      } else if (t === 0xff) {
        const ec = p.readUInt16LE(1);
        const msg = p.toString('utf8', 3 + (p[3]==='#'?6:0));
        console.log('❌ MySQL ERR: code=', ec, ' SQLSTATE=', (p[3]==='#' ? p.toString('utf8',4,9) : '?'), ' message=', msg);
        sock.end(); process.exit(1);
      } else if (t === 0xfe && p.length>1) {
        // auth switch: 0xfe + plugin name \0 + scramble \0
        const idx0 = p.indexOf(0,1);
        const plugin = p.toString('utf8',1,idx0);
        const scramble = p.slice(idx0+1, p.length-1);
        console.log('Auth Switch Request → plugin=', plugin, 'scrambleLen=', scramble.length);
        const auth = plugin==='mysql_native_password' ? nativePwd(Buffer.concat([scramble.slice(0,8), scramble.slice(0,12)]), PWD) : nativePwd(Buffer.concat([scramble.slice(0,8), scramble.slice(0,12)]), PWD);
        const pl = Buffer.alloc(1 + auth.length);
        pl[0] = auth.length; auth.copy(pl, 1);
        const ah = Buffer.alloc(4); ah.writeUIntLE(pl.length,0,3); ah[3] = 2;
        sock.write(Buffer.concat([ah, pl]));
        // stay at stage 1
      } else {
        console.log('stage=1 unknown first byte', t.toString(16), p.slice(0,40).toString('hex'));
        sock.end(); process.exit(2);
      }
    } else if (stage === 2) {
      // result set: column count [varint] then col defs then eof then rows then eof. We just print rows text bytes.
      if (p[0] === 0xff) {
        const ec = p.readUInt16LE(1);
        const msg = p.toString('utf8', 3 + (p[3]==='#'?6:0));
        console.log('Query ERR:', ec, msg);
        sock.end(); process.exit(1);
      }
      console.log('Query result bytes (first 120 hex):', p.slice(0, Math.min(120,p.length)).toString('hex'));
      // Read all strings separated by 0xfb/0x00 (length encoded or null). Simple approach: slice & print utf8 if printable.
      console.log('Query result ASCII view:', p.toString('utf8').slice(0,300));
      sock.end(); process.exit(0);
    }
  }
});
sock.on('error',e=>console.error('sock err',e.code,e.message));
setTimeout(()=>{console.error('overall timeout');process.exit(3);},12000);
