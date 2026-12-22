// Self-check: proves the Playwright agent tools can drive Crestron Construct through seed.spec.ts.
// Usage (Construct must be closed):  node agents/tools/check-agent-tools.js
const { spawn } = require('child_process');
const path = require('path');
const root = path.resolve(__dirname, '..', '..');
const server = spawn('npx', ['playwright', 'run-test-mcp-server'], { cwd: root, stdio: ['pipe', 'pipe', 'inherit'] });
let buffer = '', nextId = 0; const pending = {};
server.stdout.on('data', chunk => {
  buffer += chunk;
  let i;
  while ((i = buffer.indexOf('\n')) >= 0) {
    const line = buffer.slice(0, i); buffer = buffer.slice(i + 1);
    try { const msg = JSON.parse(line); if (msg.id && pending[msg.id]) { pending[msg.id](msg); delete pending[msg.id]; } } catch {}
  }
});
const call = (method, params) => new Promise(resolve => {
  const id = ++nextId; pending[id] = resolve;
  server.stdin.write(JSON.stringify({ jsonrpc: '2.0', id, method, params }) + '\n');
});
const text = r => (r.result?.content || []).map(c => c.text).join('\n');
(async () => {
  await call('initialize', { protocolVersion: '2025-06-18', capabilities: {}, clientInfo: { name: 'check', version: '1' } });
  server.stdin.write(JSON.stringify({ jsonrpc: '2.0', method: 'notifications/initialized' }) + '\n');
  const setup = await call('tools/call', { name: 'planner_setup_page', arguments: { seedFile: 'seed.spec.ts' } });
  const ok = !setup.result?.isError && text(setup).includes('Crestron Construct');
  console.log(ok ? 'OK: agent tools see the Crestron Construct start page' : 'FAILED:\n' + text(setup).slice(0, 1500));
  console.log(text(setup).split('\n').filter(l => /menuitem|button "/.test(l)).slice(0, 8).join('\n'));
  await call('tools/call', { name: 'browser_close', arguments: { intent: 'finish self-check' } });
  server.kill(); process.exit(ok ? 0 : 1);
})();
setTimeout(() => { console.log('TIMEOUT'); server.kill(); process.exit(1); }, 240000);
